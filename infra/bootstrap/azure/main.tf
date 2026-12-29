# Bootstrap de Azure (se aplica UNA vez por suscripción, con un usuario Owner):
#   - Storage Account de estado (sin claves compartidas, solo Entra ID, versionado + soft delete).
#   - Azure Container Registry.
#   - Identidades administradas con credenciales federadas OIDC para GitHub Actions.
terraform {
  required_version = ">= 1.10.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id     = var.subscription_id
  storage_use_azuread = true
}

variable "subscription_id" {
  description = "ID de la suscripción de Azure."
  type        = string
}

variable "location" {
  description = "Región de Azure."
  type        = string
  default     = "mexicocentral"
}

variable "github_repository" {
  description = "owner/repo autorizado a desplegar."
  type        = string
}

variable "environments" {
  description = "Environments de GitHub con permiso de despliegue."
  type        = list(string)
  default     = ["dev", "prod"]
}

data "azurerm_subscription" "current" {}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_resource_group" "shared" {
  name     = "rg-cloud-starter-shared"
  location = var.location
}

# ── Estado remoto ────────────────────────────────────────────────────────────
resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV_AZURE_206:Ya usa ZRS (tres zonas); no se replica a otra región por coste.
  #checkov:skip=CKV_AZURE_33:La cuenta solo guarda el estado en blobs; no usa colas.
  #checkov:skip=CKV_AZURE_59:Los runners de GitHub entran por la red pública; acceso solo con Entra ID, sin claves.
  #checkov:skip=CKV2_AZURE_33:Los runners alojados por GitHub no alcanzan un private endpoint.
  #checkov:skip=CKV2_AZURE_1:Cifrado con llaves de la plataforma; CMK opcional por coste.
  name                            = "stcloudstarter${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.shared.name
  location                        = azurerm_resource_group.shared.location
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 30
    }
    container_delete_retention_policy {
      days = 30
    }
  }
}

resource "azurerm_storage_container" "state" {
  #checkov:skip=CKV2_AZURE_21:Registro de lecturas de blobs opcional por coste; hay versionado y soft delete.
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# ── Registro de imágenes ─────────────────────────────────────────────────────
resource "azurerm_container_registry" "this" {
  #checkov:skip=CKV_AZURE_237:Requiere SKU Premium; la plantilla usa Standard por coste.
  #checkov:skip=CKV_AZURE_165:Requiere SKU Premium; la plantilla usa Standard por coste.
  #checkov:skip=CKV_AZURE_167:Requiere SKU Premium; la plantilla usa Standard por coste.
  #checkov:skip=CKV_AZURE_139:Requiere SKU Premium; la plantilla usa Standard por coste.
  #checkov:skip=CKV_AZURE_233:Requiere SKU Premium; la plantilla usa Standard por coste.
  #checkov:skip=CKV_AZURE_164:Requiere SKU Premium; la firma se verifica con cosign antes de desplegar (ADR-0003).
  #checkov:skip=CKV_AZURE_166:Requiere SKU Premium; Trivy escanea la imagen en CI.
  name                   = "crcloudstarter${random_string.suffix.result}"
  resource_group_name    = azurerm_resource_group.shared.name
  location               = azurerm_resource_group.shared.location
  sku                    = "Standard"
  admin_enabled          = false
  anonymous_pull_enabled = false
}

# ── Identidades OIDC para GitHub Actions ─────────────────────────────────────
resource "azurerm_user_assigned_identity" "plan" {
  name                = "id-cloud-starter-github-plan"
  resource_group_name = azurerm_resource_group.shared.name
  location            = azurerm_resource_group.shared.location
}

resource "azurerm_user_assigned_identity" "deploy" {
  name                = "id-cloud-starter-github-deploy"
  resource_group_name = azurerm_resource_group.shared.name
  location            = azurerm_resource_group.shared.location
}

resource "azurerm_federated_identity_credential" "plan_pr" {
  name                = "github-pull-request"
  resource_group_name = azurerm_resource_group.shared.name
  parent_id           = azurerm_user_assigned_identity.plan.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_repository}:pull_request"
}

resource "azurerm_federated_identity_credential" "deploy_env" {
  for_each            = toset(var.environments)
  name                = "github-env-${each.key}"
  resource_group_name = azurerm_resource_group.shared.name
  parent_id           = azurerm_user_assigned_identity.deploy.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_repository}:environment:${each.key}"
}

# Plan: lector de la suscripción + datos del estado.
resource "azurerm_role_assignment" "plan_reader" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.plan.principal_id
}

resource "azurerm_role_assignment" "plan_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.plan.principal_id
}

# Deploy: Contributor + RBAC Admin restringido a asignar solo AcrPull (condición ABAC).
resource "azurerm_role_assignment" "deploy_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.deploy.principal_id
}

resource "azurerm_role_assignment" "deploy_rbac_acrpull_only" {
  scope                = azurerm_container_registry.this.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.deploy.principal_id
  condition_version    = "2.0"
  condition            = <<-EOT
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
      OR
      (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {7f951dda-4ed3-4680-a7ca-43fe172d538d})
    )
  EOT
}

resource "azurerm_role_assignment" "deploy_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.deploy.principal_id
}

resource "azurerm_role_assignment" "deploy_acr_push" {
  scope                = azurerm_container_registry.this.id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.deploy.principal_id
}

output "backend_resource_group" {
  value = azurerm_resource_group.shared.name
}

output "backend_storage_account" {
  value = azurerm_storage_account.state.name
}

output "acr_id" {
  value = azurerm_container_registry.this.id
}

output "acr_login_server" {
  value = azurerm_container_registry.this.login_server
}

output "github_variables" {
  description = "Variables a crear en GitHub (Settings → Variables)."
  value = {
    AZURE_TENANT_ID        = data.azurerm_subscription.current.tenant_id
    AZURE_SUBSCRIPTION_ID  = data.azurerm_subscription.current.subscription_id
    AZURE_PLAN_CLIENT_ID   = azurerm_user_assigned_identity.plan.client_id
    AZURE_DEPLOY_CLIENT_ID = azurerm_user_assigned_identity.deploy.client_id
    AZURE_ACR_LOGIN_SERVER = azurerm_container_registry.this.login_server
    AZURE_ACR_ID           = azurerm_container_registry.this.id
  }
}
