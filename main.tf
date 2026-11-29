
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

resource "azurerm_resource_group" "test" {
  name     = "rg-terraform-smoke-test"
  location = "westeurope"

  tags = {
    environment = "test"
    managed_by  = "terraform"
  }
}

output "resource_group_name" {
  value = azurerm_resource_group.test.name
}

output "resource_group_id" {
  value = azurerm_resource_group.test.id
}

