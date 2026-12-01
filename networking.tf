resource "azurerm_resource_group" "soc" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "soc" {
  name                = "soc-vnet"
  location            = azurerm_resource_group.soc.location
  resource_group_name = azurerm_resource_group.soc.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "soc" {
  name                            = "default"
  resource_group_name             = azurerm_resource_group.soc.name
  virtual_network_name            = azurerm_virtual_network.soc.name
  address_prefixes                = ["10.0.0.0/24"]
  default_outbound_access_enabled = false
}
