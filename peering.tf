resource "azurerm_virtual_network_peering" "soc_to_elk" {
  name = "soc-to-elk"
  resource_group_name = azurerm_resource_group.soc.name
  virtual_network_name = azurerm_virtual_network.soc.name
  remote_virtual_network_id = azurerm_virtual_network.elk.id

  allow_virtual_network_access = true
}

resource "azurerm_virtual_network_peering" "elk_to_soc" {
  name = "elk-to-soc"
  resource_group_name = azurerm_resource_group.soc.name
  virtual_network_name = azurerm_virtual_network.elk.name
  remote_virtual_network_id = azurerm_virtual_network.soc.id

  allow_virtual_network_access = true

  depends_on = [
    azurerm_virtual_network_peering.soc_to_elk
  ]
}