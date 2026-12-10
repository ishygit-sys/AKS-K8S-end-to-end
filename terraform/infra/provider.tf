provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id     = var.subscription_id
  storage_use_azuread = true
}



terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-nm"
    storage_account_name = "sttfstatenm2026"
    container_name       = "tfstate"
    key                  = "faved-aks/infra.tfstate"
    use_azuread_auth     = true
  }
}



