resource "azurerm_public_ip" "lb" {
    name = "soc-lb"
    location = azurerm_resource_group.soc.location
    resource_group_name = azurerm_resource_group.name

    allocation_method = "Static"
    sku = "Standard"
}

resource "azurerm_lb" "soc" {
    name = "soc-lb"
    location = azurerm_resource_group.soc.location
    resource_group_name azurerm_resource_group.soc.name

    sku = "Standard"
    sku_tier = "Regional"

    frontend_ip_configuration {
        name = "soc-lb-frontend"
        public_ip_address_id = azurerm_public_ip.lb.id
    }
}

// collection of servers that the load balancer can send traffic to
resource "azurerm_lb_backend_address_pool" "web" {
    name = "web-backend-pool"
    loadbalancer_id = azurerm_lb.soc.id
}

resource "azurerm_network_interface_backend_pool_association" "web" {
    for_each = module.webservers
    network_interface_id = each.value.nic_id
    ip_configuration_name = "internal"
    backend_address_pool_id = azurerm_lb_backend_address_pool.web.id
}