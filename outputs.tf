output "jumpbox_public_ip" {
  value = module.jumpbox.public_ip
}

output "jumpbox_private_ip" {
  value = module.jumpbox.private_ip
}

output "web_server_private_ips" {
  value = { for name, vm in module.webservers : name => vm.private_ip }
}

output "load_balancer_public_ip" {
  description = "Public IP address of the SOC load balancer"
  value = azurerm_public_ip.lb.ip_address
}

output "dvwa_url" {
  description = "Public URL of DVWA"
  value = "http://${azurerm_public_ip.lb.ip_address}"
}

output "elk_private_ip" {
  value = module.elk.private_ip
}

output "elk_public_ip" {
  value = module.elk.public_ip
}