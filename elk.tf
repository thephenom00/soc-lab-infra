resource "azurerm_virtual_network" "elk" {
  name = "elk-vnet"
  location = var.elk_location
  resource_group_name = azurerm_resource_group.soc.name
  address_space = ["10.1.0.0/16"]
}

resource "azurerm_subnet" "elk" {
  name = "default"
  resource_group_name = azurerm_resource_group.soc.name
  virtual_network_name = azurerm_virtual_network.elk.name
  address_prefixes = ["10.1.0.0/24"]
  default_outbound_access_enabled = false
}

resource "azurerm_network_security_group" "elk" {
  name = "elk-nsg"
  location = var.elk_location
  resource_group_name = azurerm_resource_group.soc.name

  security_rule {
    name = "Allow-JumpBox"
    priority = 100
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_ranges = ["22", "5601"]
    source_address_prefix = "10.0.0.4"
    destination_address_prefix = "10.1.0.4"
  }

  security_rule {
    name = "Allow-WebServers"
    priority = 110
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_ranges = ["9200", "5601"]
    source_address_prefixes = ["10.0.0.5", "10.0.0.6"]
    destination_address_prefix = "10.1.0.4"
  }

  security_rule {
    name = "Deny-All-Inbound"
    priority = 4096
    direction = "Inbound"
    access = "Deny"
    protocol = "*"
    source_port_range = "*"
    destination_port_range = "*"
    source_address_prefix = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "elk" {
  subnet_id = azurerm_subnet.elk.id
  network_security_group_id = azurerm_network_security_group.elk.id
}

module "elk" {
  source = "./modules/vm"

  name = "ELK-Server"
  location = var.elk_location
  resource_group_name = azurerm_resource_group.soc.name
  subnet_id = azurerm_subnet.elk.id

  private_ip = "10.1.0.4"
  // installing docker
  public_ip = true
  size = var.elk_size
  admin_username = var.admin_username

  ssh_public_key = trimspace(
    file(pathexpand(var.ansible_public_key_path))
  )

  depends_on = [
    azurerm_subnet_network_security_group_association.elk
  ]
}
