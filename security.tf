resource "azurerm_network_security_group" "soc" {
  name = "soc-nsg"
  location = azurerm_resource_group.soc.location
  resource_group_name = azurerm_resource_group.soc.name

  security_rule {
    name = "Allow-SSH-Home-JumpBox"
    priority = 100
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "22"
    source_address_prefix = var.home_cidr
    destination_address_prefix = "10.0.0.4"
  }

  security_rule {
    name = "Allow-SSH-JumpBox-Web"
    priority = 110
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "22"
    source_address_prefix = "10.0.0.4"
    destination_address_prefixes = ["10.0.0.5", "10.0.0.6"]
  }

  security_rule {
    name = "Deny-Other-SSH"
    priority = 120
    direction = "Inbound"
    access = "Deny"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "22"
    source_address_prefix = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name = "Allow-HTTP-Home-Web"
    priority = 130
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "80"
    source_address_prefix = var.home_cidr
    destination_address_prefixes = ["10.0.0.5", "10.0.0.6"]
  }

  security_rule {
    name = "Allow-LB-Health-Probe"
    priority = 140
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "80"
    source_address_prefix = "AzureLoadBalancer"
    destination_address_prefixes = ["10.0.0.5", "10.0.0.6"]
  }

  security_rule {
    name = "Deny-Other-HTTP-Web"
    priority = 150
    direction = "Inbound"
    access = "Deny"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "80"
    source_address_prefix = "*"
    destination_address_prefixes = ["10.0.0.5", "10.0.0.6"]
  }
}

resource "azurerm_subnet_network_security_group_association" "soc" {
  subnet_id = azurerm_subnet.soc.id
  network_security_group_id = azurerm_network_security_group.soc.id
}
