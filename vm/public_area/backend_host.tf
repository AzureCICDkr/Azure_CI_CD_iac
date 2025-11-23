resource "azurerm_network_interface" "backend_host" {

 name                 =  "backend_host_nic"    
 location             =  module.vnet.resource_group.location
 resource_group_name  =  module.vnet.resource_group.name 
 
 ip_configuration {
 
   name                          = "backend_host_private_ip"
   subnet_id                     = module.vnet.public_subnet.id
   private_ip_address_allocation = "Static"
   private_ip_address            = "10.0.0.9"
   public_ip_address_id          = azurerm_public_ip.backend_host.id 
  }  

 	
  depends_on = [
               azurerm_public_ip.backend_host
		]

}



resource "azurerm_public_ip" "backend_host" {
  name                = "backend_host-public-ip"
  location            = module.vnet.resource_group.location 
  resource_group_name = module.vnet.resource_group.name 
  allocation_method   = "Static"
  sku                 = "Standard"
}





resource "azurerm_network_security_group" "backend_host" {
  name                = "backend_host-nsg"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name

  
  depends_on = [
                 azurerm_network_interface.backend_host
              ]


}

resource "azurerm_network_security_rule" "backend_host_1" {
  name                        = "backend-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.backend_host.name
  resource_group_name         = module.vnet.resource_group.name

}

resource "azurerm_network_security_rule" "backend_host_2" {
  name                        = "backend-3306"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3306"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.backend_host.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "backend_host_3" {
  name                        = "backend-8888"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "8888"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.backend_host.name
  resource_group_name         = module.vnet.resource_group.name

}



resource "azurerm_network_interface_security_group_association" "backend_host_nic_nsg" {
  network_interface_id      = azurerm_network_interface.backend_host.id
  network_security_group_id = azurerm_network_security_group.backend_host.id

   depends_on = [

                   azurerm_network_security_group.backend_host
                ] 


}






resource "azurerm_linux_virtual_machine" "backend_host" {
  name                = "backend-host"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.backend_host.id
  ]

  disable_password_authentication = false 
  admin_password = "HURAcan45678"
  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa_2.pub")  # ← SSH 공개키 파일 경로
  }

  os_disk {
    name                 = "backend-ubuntu"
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
                 azurerm_network_interface_security_group_association.backend_host_nic_nsg
              ]

}

