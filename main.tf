module "jumpbox" {
  source = "./modules/linux-vm"

  name                = "JumpBox"
  location            = azurerm_resource_group.soc.location
  resource_group_name = azurerm_resource_group.soc.name
  subnet_id           = azurerm_subnet.soc.id
  private_ip          = "10.0.0.4"
  public_ip           = true
  size                = var.jumpbox_size
  admin_username      = var.admin_username
  ssh_public_key      = trimspace(file(pathexpand(var.azure_cli_public_key_path)))

  depends_on = [azurerm_subnet_network_security_group_association.soc]
}

module "webservers" {
  source = "./modules/linux-vm"

  for_each = {
    "Web-1" = "10.0.0.5"
    "Web-2" = "10.0.0.6"
  }

  name                = each.key
  location            = azurerm_resource_group.soc.location
  resource_group_name = azurerm_resource_group.soc.name
  subnet_id           = azurerm_subnet.soc.id
  private_ip          = each.value
  public_ip           = false
  size                = var.web_size
  admin_username      = var.admin_username
  ssh_public_key      = trimspace(file(pathexpand(var.ansible_public_key_path)))

  depends_on = [azurerm_subnet_network_security_group_association.soc]
}
