










resource "azurerm_network_interface" "gitea" {

 name                 =  "gitea_nic"    
 location             =  module.vnet.resource_group.location
 resource_group_name  =  module.vnet.resource_group.name 
 
 ip_configuration {
 
   name                          = "gitea_private_ip"
   subnet_id                     = module.vnet.public_subnet.id
   private_ip_address_allocation = "Static"
   private_ip_address            = "10.0.0.5"
   public_ip_address_id          = azurerm_public_ip.gitea.id 
  }  

 	
  depends_on = [
               azurerm_public_ip.gitea
		]

}



resource "azurerm_public_ip" "gitea" {
  name                = "gitea-public-ip"
  location            = module.vnet.resource_group.location 
  resource_group_name = module.vnet.resource_group.name 
  allocation_method   = "Static"
  sku                 = "Standard"
}





resource "azurerm_network_security_group" "gitea" {
  name                = "gitea-nsg"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name

  
  depends_on = [
                 azurerm_network_interface.gitea
              ]


}

resource "azurerm_network_security_rule" "gitea" {
  name                        = "gitea-SSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.gitea.name
  resource_group_name         = module.vnet.resource_group.name

}


resource "azurerm_network_security_rule" "gitea_1" {
  name                        = "gitea-HTTP"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.gitea.name
  resource_group_name         = module.vnet.resource_group.name
}



resource "azurerm_network_security_rule" "gitea_2" {
  name                        = "gitea-HTTPS"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  network_security_group_name = azurerm_network_security_group.gitea.name
  resource_group_name         = module.vnet.resource_group.name
}



resource "azurerm_network_interface_security_group_association" "gitea_nic_nsg" {
  network_interface_id      = azurerm_network_interface.gitea.id
  network_security_group_id = azurerm_network_security_group.gitea.id

   depends_on = [

                   azurerm_network_security_group.gitea 
                ] 


}






resource "azurerm_linux_virtual_machine" "gitea" {
  name                = "gitea-host"
  location            = module.vnet.resource_group.location
  resource_group_name = module.vnet.resource_group.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.gitea.id
  ]

  disable_password_authentication = false 
  admin_password = "HURAcan45678"
  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa_2.pub")  # ← SSH 공개키 파일 경로
  }

  os_disk {
    name                 = "gitea-ubuntu"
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
                 azurerm_network_interface_security_group_association.gitea_nic_nsg
              ]

}

























