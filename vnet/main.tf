# Configure the Azure provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0.2"
    }
  }

  required_version = ">= 1.1.0"
}

provider "azurerm" {
  features {}
}



resource "azurerm_resource_group" "rg_dev" {
  name     = "rg_dev"
  location = "koreacentral"
}


resource "azurerm_virtual_network" "addr_space" {
  name                = "rg_dev_addr_space"
  address_space       = ["10.0.0.0/26"]
  location            = azurerm_resource_group.rg_dev.location
  resource_group_name = azurerm_resource_group.rg_dev.name
}



resource "azurerm_subnet" "public" {
 name                 = "public-subnet"
 resource_group_name  = azurerm_resource_group.rg_dev.name
 virtual_network_name = azurerm_virtual_network.addr_space.name
 address_prefixes     = ["10.0.0.0/28"]

}


resource "azurerm_subnet" "private" {
 name                 = "private-subnet"
 resource_group_name  = azurerm_resource_group.rg_dev.name
 virtual_network_name = azurerm_virtual_network.addr_space.name
 address_prefixes     = ["10.0.0.32/29"]

}
        






output "public_subnet" {

value = azurerm_subnet.public

}


output "private_subnet" {

value = azurerm_subnet.private

}



output "resource_group" {

value = azurerm_resource_group.rg_dev

}



	




