locals {
  full_name = "${var.name}-${var.environment}"
  tags = merge(var.tags, {
    service     = var.name
    environment = var.environment
    managed-by  = "opentofu"
  })
  error_budget = 1 - var.slo_availability_target
}

check "memory_matches_cpu" {
  assert {
    condition     = var.memory_gb == var.cpu * 2
    error_message = "memory_gb debe ser 2x cpu (regla de Container Apps en perfil Consumption)."
  }
}

check "image_from_acr" {
  assert {
    condition     = startswith(var.image, var.acr_login_server)
    error_message = "La imagen debe venir del ACR del bootstrap (promoción por digest)."
  }
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.full_name}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "log-${local.full_name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = max(var.log_retention_days, 30)
  tags                = local.tags
}

resource "azurerm_application_insights" "this" {
  name                = "appi-${local.full_name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"
  tags                = local.tags
}
