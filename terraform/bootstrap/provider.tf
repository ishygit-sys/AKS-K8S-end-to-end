terraform {
  required_version = ">= 1.10"

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-nm"
    storage_account_name = "sttfstatenm2026"
    container_name       = "tfstate"
    key                  = "bootstrap.terraform.tfstate"
    use_azuread_auth     = true
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id     = var.subscription_id
  storage_use_azuread = true
}

resource "azurerm_resource_group" "resource_group" {
  name     = "rg-tfstate-nm"
  location = "uksouth"
}

resource "azurerm_storage_account" "storage_account" {
  name                            = "sttfstatenm2026"
  resource_group_name             = azurerm_resource_group.resource_group.name
  account_tier                    = "Standard"
  location                        = "uksouth"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_container" "storage_container" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.storage_account.id
  container_access_type = "private"
}



