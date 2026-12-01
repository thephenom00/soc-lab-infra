variable "resource_group_name" {
  type    = string
  default = "soc-lab"
}

variable "location" {
  type    = string
  default = "austriaeast"
}

variable "admin_username" {
  type    = string
  default = "azadmin"
}

variable "home_cidr" {
  description = "Your public IPv4 address with a /32 prefix."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.home_cidr)) && endswith(var.home_cidr, "/32")
    error_message = "Enter your public IPv4 address as a /32 CIDR."
  }
}

variable "jumpbox_size" {
  type    = string
  default = "Standard_B2ats_v2"
}

variable "web_size" {
  type    = string
  default = "Standard_B2als_v2"
}

variable "azure_cli_public_key_path" {
  type    = string
  default = "~/.ssh/soc-azure-cli.pub"
}

variable "ansible_public_key_path" {
  type    = string
  default = "~/.ssh/soc-ansible.pub"
}
