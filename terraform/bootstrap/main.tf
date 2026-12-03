
resource "azurerm_resource_group" "rg-acme-tfstate" {
  location = "swedencentral"
  name     = "rg-acme-tfstate"
  tags = {
    "owner"    = "sebastian"
    "env"      = "platform"
    managed_by = "terraform"
  }
}

resource "azurerm_storage_account" "stacmetfstatetel99p" {
  name                            = "stacmetfstatetel99p"
  resource_group_name             = azurerm_resource_group.rg-acme-tfstate.name
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  location                        = "swedencentral"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  tags = {
    "owner"    = "sebastian"
    "env"      = "platform"
    managed_by = "terraform"
  }
  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.stacmetfstatetel99p.id
  container_access_type = "private"
}

data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "terraformRole" {
  scope                = azurerm_storage_account.stacmetfstatetel99p.id
  principal_id         = data.azurerm_client_config.current.object_id
  role_definition_name = "Storage Blob Data Contributor"
}
