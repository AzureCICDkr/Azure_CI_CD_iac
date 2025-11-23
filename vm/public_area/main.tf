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
  features {
    
        resource_group {
        
        #리소스 그룹에 리소스가 있어도 삭제  
       prevent_deletion_if_contains_resources = false   
     }


  }
}



variable "prefix" {

  default = "jenkins"

}






resource "azurerm_network_interface" "jenkins" {

 name                 =  "${var.prefix}_nic"    
 location             =  module.vnet.resource_group.location
 resource_group_name  =  module.vnet.resource_group.name 
 
 ip_configuration {
 
   name                          = "${var.prefix}_private_ip"
   subnet_id                     = module.vnet.public_subnet.id
   private_ip_address_allocation = "Static"
   private_ip_address            = "10.0.0.4"
   public_ip_address_id          = azurerm_public_ip.jenkins.id 
  }  

 	
  depends_on = [
               azurerm_public_ip.jenkins
		]

}



resource "azurerm_public_ip" "jenkins" {
  name                = "${var.prefix}-public-ip"
  location            = module.vnet.resource_group.location 
  resource_group_name = module.vnet.resource_group.name 
  allocation_method   = "Static"
  sku                 = "Standard"
}





resource "azurerm_network_security_group" "jenkins" {
  name                = "${var.prefix}-nsg"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name

  
  depends_on = [
                 azurerm_network_interface.jenkins 
              ]


}

resource "azurerm_network_security_rule" "jenkins_1" {
  name                        = "jenkins-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.jenkins.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "jenkins_2" {
  name                        = "jenkins-HTTP"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.jenkins.name
  resource_group_name         = module.vnet.resource_group.name
}



resource "azurerm_network_security_rule" "jenkins_3" {
  name                        = "jenkins-HTTPS"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.jenkins.name
  resource_group_name         = module.vnet.resource_group.name
}



resource "azurerm_network_interface_security_group_association" "jenkins_nic_nsg" {
  network_interface_id      = azurerm_network_interface.jenkins.id
  network_security_group_id = azurerm_network_security_group.jenkins.id

   depends_on = [

                   azurerm_network_security_group.jenkins
                ] 


}






resource "azurerm_linux_virtual_machine" "jenkins" {
  name                = "${var.prefix}-host"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.jenkins.id
  ]

  disable_password_authentication = false 
  admin_password = "HURAcan45678"
  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")  # ← SSH 공개키 파일 경로
  }

  os_disk {
    name                 = "jenkins-ubuntu"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"   # ← Standard HDD
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }


 depends_on = [
                 azurerm_network_interface_security_group_association.jenkins_nic_nsg
              ]

}





module "vnet" {

  source = "../../modules/vnet"
	

}


output "private_subnet" {

value = module.vnet.private_subnet

}

output "public_subnet" {

value = module.vnet.public_subnet

}


output "location" {

value = module.vnet.resource_group.location 

}


output "resource_group_name" {

value = module.vnet.resource_group.name

}










