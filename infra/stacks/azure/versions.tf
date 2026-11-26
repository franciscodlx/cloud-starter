terraform {
  required_version = ">= 1.10.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  # Configuración parcial: `tofu init -backend-config=envs/<env>.azurerm.hcl`.
  # Blob Storage con lease (bloqueo nativo) y autenticación Entra ID vía OIDC.
  backend "azurerm" {}
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id     = var.subscription_id
  use_oidc            = true
  storage_use_azuread = true
}
