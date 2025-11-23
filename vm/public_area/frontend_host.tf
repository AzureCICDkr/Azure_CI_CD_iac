resource "azurerm_network_interface" "frontend_host" {

 name                 =  "frontend_host_nic"    
 location             =  module.vnet.resource_group.location
 resource_group_name  =  module.vnet.resource_group.name 
 
 ip_configuration {
 
   name                          = "frontend_host_private_ip"
   subnet_id                     = module.vnet.public_subnet.id
   private_ip_address_allocation = "Static"
   private_ip_address            = "10.0.0.8"
   public_ip_address_id          = azurerm_public_ip.frontend_host.id 
  }  

 	
  depends_on = [
               azurerm_public_ip.frontend_host
		]

}



resource "azurerm_public_ip" "frontend_host" {
  name                = "frontend_host-public-ip"
  location            = module.vnet.resource_group.location 
  resource_group_name = module.vnet.resource_group.name 
  allocation_method   = "Static"
  sku                 = "Standard"
}





resource "azurerm_network_security_group" "frontend_host" {
  name                = "frontend_host-nsg"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name

  
  depends_on = [
                 azurerm_network_interface.frontend_host
              ]


}

resource "azurerm_network_security_rule" "frontend_host_1" {
  name                        = "frontend-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.frontend_host.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "frontend_host_2" {
  name                        = "frontend-http"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.frontend_host.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "frontend_host_3" {
  name                        = "frontend-https"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.frontend_host.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "frontend_host_4" {
  name                        = "allow-3000"
  priority                    = 130
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3000"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.frontend_host.name
  resource_group_name         = module.vnet.resource_group.name

}



resource "azurerm_network_interface_security_group_association" "frontend_host_nic_nsg" {
  network_interface_id      = azurerm_network_interface.frontend_host.id
  network_security_group_id = azurerm_network_security_group.frontend_host.id

   depends_on = [

                   azurerm_network_security_group.frontend_host
                ] 


}






resource "azurerm_linux_virtual_machine" "frontend_host" {
  name                = "frontend-host"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.frontend_host.id
  ]

  disable_password_authentication = false 
  admin_password = "HURAcan45678"
  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")  # ← SSH 공개키 파일 경로
  }

  os_disk {
    name                 = "frontend-ubuntu"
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
                 azurerm_network_interface_security_group_association.frontend_host_nic_nsg
              ]

}

