// Resources

resource "azurerm_resource_group" "rg_test_1" {
  location = "centralus"
  name     = "rg-test-1"
}

resource "azurerm_storage_account" "sttest31562" {
  access_tier                   = "Hot"
  account_replication_type      = "LRS"
  account_tier                  = "Standard"
  location                      = "centralus"
  name                          = "sttest31562"
  public_network_access_enabled = false
  resource_group_name           = azurerm_resource_group.rg_test_1.name
}

resource "azurerm_storage_container" "testcontainer" {
  name                  = "testcontainer"
  storage_account_id    = azurerm_storage_account.sttest31562.id
  container_access_type = "private"
}