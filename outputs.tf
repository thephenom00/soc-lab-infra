output "jumpbox_public_ip" {
  value = module.jumpbox.public_ip
}

output "jumpbox_private_ip" {
  value = module.jumpbox.private_ip
}

output "web_server_private_ips" {
  value = { for name, vm in module.webservers : name => vm.private_ip }
}
