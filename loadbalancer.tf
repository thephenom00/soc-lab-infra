resource "azurerm_public_ip" "lb" {
    name = "soc-lb"
    location = azurerm_resource_group.soc.location
    resource_group_name = azurerm_resource_group.soc.name

    allocation_method = "Static"
    sku = "Standard"
}

resource "azurerm_lb" "soc" {
    name = "soc-lb"
    location = azurerm_resource_group.soc.location
    resource_group_name = azurerm_resource_group.soc.name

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

// associate web servers with the backend pool
resource "azurerm_network_interface_backend_address_pool_association" "web" {
    for_each = module.webservers
    network_interface_id = each.value.nic_id
    ip_configuration_name = "internal"
    backend_address_pool_id = azurerm_lb_backend_address_pool.web.id
}

resource "azurerm_lb_probe" "http" {
    name = "tcp-80-probe"
    loadbalancer_id = azurerm_lb.soc.id
    protocol = "Tcp"
    port = 80
    interval_in_seconds = 5
    number_of_probes = 2
}

resource "azurerm_lb_rule" "http" {
    name = "http-80"
    loadbalancer_id = azurerm_lb.soc.id

    protocol = "Tcp"
    frontend_port = 80
    backend_port = 80

    frontend_ip_configuration_name = "soc-lb-frontend"
    backend_address_pool_ids = [
        azurerm_lb_backend_address_pool.web.id
    ]

    // only healthy backends receive new connections
    probe_id = azurerm_lb_probe.http.id

    // session persistence
    load_distribution = "SourceIP"
    disable_outbound_snat = true
    idle_timeout_in_minutes = 4
    tcp_reset_enabled = true
}

// able to create outbound internet connections through LB public IP
resource "azurerm_lb_outbound_rule" "web" {
    name = "web-outbound"
    loadbalancer_id = azurerm_lb.soc.id

    # which protocols are supported
    protocol = "All"

    # who can access the internet
    backend_address_pool_id = azurerm_lb_backend_address_pool.web.id
    allocated_outbound_ports = 1024
    idle_timeout_in_minutes = 4
    tcp_reset_enabled = true

    # which public IP is used to access the internet
    frontend_ip_configuration {
        name = "soc-lb-frontend"
    }

    depends_on = [
        azurerm_lb_rule.http,
        azurerm_network_interface_backend_address_pool_association.web
    ]

}
