# ---------------------------------------------------
# SPOKE 1 VM NIC
# ---------------------------------------------------

resource "azurerm_network_interface" "spoke1_vm_nic" {
  name                = "nic-spoke1-vm"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.spoke1.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}


# ---------------------------------------------------
# SPOKE 1 VM
# ---------------------------------------------------

resource "azurerm_linux_virtual_machine" "spoke1_vm" {
  name                = "vm-spoke1-test"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name
  size                = "Standard_D2alds_v6"

  admin_username = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.spoke1_vm_nic.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}


# ---------------------------------------------------
# SPOKE 2 VM NIC
# ---------------------------------------------------

resource "azurerm_network_interface" "spoke2_vm_nic" {
  name                = "nic-spoke2-vm"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.spoke2.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}


# ---------------------------------------------------
# SPOKE 2 VM
# ---------------------------------------------------

resource "azurerm_linux_virtual_machine" "spoke2_vm" {
  name                = "vm-spoke2-test"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name
  size                = "Standard_D2alds_v6"

  admin_username = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.spoke2_vm_nic.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}