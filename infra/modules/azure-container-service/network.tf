resource "azurerm_virtual_network" "this" {
  name                = "vnet-${local.full_name}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = [var.vnet_cidr]
  tags                = local.tags
}

# Subred dedicada al entorno de Container Apps (perfiles de carga de trabajo: mínimo /27).
resource "azurerm_subnet" "apps" {
  #checkov:skip=CKV2_AZURE_31:Sin NSG por ahora: subred delegada al ingress público de Container Apps.
  name                 = "snet-apps"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [cidrsubnet(var.vnet_cidr, 7, 0)] # /23

  delegation {
    name = "container-apps"
    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}
