// Variables

variable "admin_password" {
  description = "Password for the vm-test-1 Windows VM"
  type        = string
  sensitive   = true
}

// Resources

resource "azurerm_resource_group" "rg_test_2" {
  location = "centralus"
  name     = "rg-test-2"
}

resource "azurerm_public_ip" "nat_test_1_pip" {
  allocation_method   = "Static"
  location            = "centralus"
  name                = "nat-test-1-pip"
  resource_group_name = azurerm_resource_group.rg_test_2.name
  sku                 = "Standard"
}

resource "azurerm_public_ip" "vnet_test_1_bastion_pip" {
  allocation_method   = "Static"
  location            = "centralus"
  name                = "vnet-test-1-bastion-pip"
  resource_group_name = azurerm_resource_group.rg_test_2.name
  sku                 = "Standard"
}

resource "azurerm_virtual_network" "vnet_test_1" {
  address_space       = ["10.0.0.0/16"]
  location            = "centralus"
  name                = "vnet-test-1"
  resource_group_name = azurerm_resource_group.rg_test_2.name
}

resource "azurerm_subnet" "vnet_test_1_default" {
  address_prefixes                = ["10.0.0.0/24"]
  default_outbound_access_enabled = false
  name                            = "default"
  resource_group_name             = azurerm_resource_group.rg_test_2.name
  virtual_network_name            = azurerm_virtual_network.vnet_test_1.name
}

resource "azurerm_subnet" "vnet_test_1_AzureBastionSubnet" {
  address_prefixes                = ["10.0.1.0/26"]
  default_outbound_access_enabled = false
  name                            = "AzureBastionSubnet"
  resource_group_name             = azurerm_resource_group.rg_test_2.name
  virtual_network_name            = azurerm_virtual_network.vnet_test_1.name
}

resource "azurerm_windows_virtual_machine" "vm_test_1" {
  admin_username             = "Testuser1234"
  admin_password             = var.admin_password
  allow_extension_operations = true
  automatic_updates_enabled  = true
  computer_name              = "vm-test-1"
  disk_controller_type       = "NVMe"
  license_type               = "Windows_Client"
  location                   = "centralus"
  name                       = "vm-test-1"
  network_interface_ids      = [azurerm_network_interface.vm_test_1_nic.id]
  patch_assessment_mode      = "ImageDefault"
  patch_mode                 = "AutomaticByOS"
  provision_vm_agent         = true
  resource_group_name        = azurerm_resource_group.rg_test_2.name
  secure_boot_enabled        = true
  size                       = "Standard_D2als_v7"
  vtpm_enabled               = true
  zone                       = "1"

  boot_diagnostics {}

  os_disk {
    caching              = "ReadWrite"
    disk_size_gb         = 127
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    offer     = "windows-11"
    publisher = "microsoftwindowsdesktop"
    sku       = "win11-26h2-pro"
    version   = "latest"
  }
}

resource "azurerm_network_interface" "vm_test_1_nic" {
  accelerated_networking_enabled = true
  location                       = "centralus"
  name                           = "vm-test-1-nic"
  resource_group_name            = azurerm_resource_group.rg_test_2.name

  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.vnet_test_1_default.id
  }
}

resource "azurerm_nat_gateway" "nat_test_1" {
  location            = "centralus"
  name                = "nat-test-1"
  resource_group_name = azurerm_resource_group.rg_test_2.name
}

resource "azurerm_nat_gateway_public_ip_association" "nat_test_1_pip_a" {
  nat_gateway_id       = azurerm_nat_gateway.nat_test_1.id
  public_ip_address_id = azurerm_public_ip.nat_test_1_pip.id
}

resource "azurerm_subnet_nat_gateway_association" "nat_test_1_subnet_a" {
  nat_gateway_id = azurerm_nat_gateway.nat_test_1.id
  subnet_id      = azurerm_subnet.vnet_test_1_default.id
}

resource "azurerm_bastion_host" "vnet_test_1_bastion" {
  location            = "centralus"
  name                = "vnet-test-1-bastion"
  resource_group_name = azurerm_resource_group.rg_test_2.name

  ip_configuration {
    name                 = "ipconfig1"
    public_ip_address_id = azurerm_public_ip.vnet_test_1_bastion_pip.id
    subnet_id            = azurerm_subnet.vnet_test_1_AzureBastionSubnet.id
  }
}

resource "azurerm_private_dns_zone" "dns_blob_test_1" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.rg_test_2.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "vnet_test_1_link" {
  name                  = "vnet-test-1-link"
  private_dns_zone_name = azurerm_private_dns_zone.dns_blob_test_1.name
  resource_group_name   = azurerm_resource_group.rg_test_2.name
  virtual_network_id    = azurerm_virtual_network.vnet_test_1.id
  resolution_policy     = "Default"
}

resource "azurerm_private_endpoint" "pe_test_1" {
  custom_network_interface_name = "pe-test-1-nic"
  location                      = "centralus"
  name                          = "pe-test-1"
  resource_group_name           = azurerm_resource_group.rg_test_2.name
  subnet_id                     = azurerm_subnet.vnet_test_1_default.id

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.dns_blob_test_1.id]
  }

  private_service_connection {
    is_manual_connection           = false
    name                           = "pe-test-1"
    private_connection_resource_id = "/subscriptions/d43cfc00-05ff-466d-b805-0e7aaf4f309b/resourceGroups/rg-test-1/providers/Microsoft.Storage/storageAccounts/sttest31562"
    subresource_names              = ["blob"]
  }
}