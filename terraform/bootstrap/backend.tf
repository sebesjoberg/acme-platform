terraform {
  backend "azurerm" {
    resource_group_name  = "rg-acme-tfstate"
    storage_account_name = "stacmetfstatetel99p"
    container_name       = "tfstate"
    key                  = "bootstrap.tfstate"
    use_azuread_auth     = true
  }
}
