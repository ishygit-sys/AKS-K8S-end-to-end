provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}


resource "azurerm_resource_group" "resource_group" {
  name     = "rg-tfstate-nm"
  location = "uksouth"

}

resource "azurerm_storage_account" "storage_account" {
  name                     = "sttfstatenm2026"
  resource_group_name      = azurerm_resource_group.resource_group.name
  account_tier             = "Standard"
  location                 = "uksouth"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

}


resource "azurerm_storage_container" "storage_container" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.storage_account.id
  container_access_type = "private"

}


