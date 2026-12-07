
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

resource "azurerm_user_assigned_identity" "id-acme-github-ci" {
  location            = "swedencentral"
  resource_group_name = azurerm_resource_group.rg-acme-tfstate.name
  name                = "id-acme-github-ci"
  tags = {
    "owner"    = "sebastian"
    "env"      = "platform"
    managed_by = "terraform"
  }
}

resource "azurerm_federated_identity_credential" "github" {
  for_each = local.gh_federated_subjects

  name                      = each.key
  subject                   = each.value
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  user_assigned_identity_id = azurerm_user_assigned_identity.id-acme-github-ci.id
}

locals {
  gh_sub_prefix = "repo:sebesjoberg@70593470/acme-platform@1471719847"

  gh_federated_subjects = {
    gh-main     = "${local.gh_sub_prefix}:ref:refs/heads/main"
    gh-pr       = "${local.gh_sub_prefix}:pull_request"
    gh-env-prod = "${local.gh_sub_prefix}:environment:prod"
  }
}

data "azurerm_subscription" "current" {}

resource "azurerm_role_assignment" "ci_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.id-acme-github-ci.principal_id
  principal_type       = "ServicePrincipal"
}

data "azurerm_role_definition" "ci_delegable" {
  for_each = toset(["AcrPull", "Key Vault Secrets User", "Reader", "Storage Blob Data Contributor"])
  name     = each.value
}

locals {
  ci_delegable_role_guids = join(", ", [for r in data.azurerm_role_definition.ci_delegable : basename(r.id)])
}


resource "azurerm_role_assignment" "ci_rbac_admin" {
  scope                = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.id-acme-github-ci.principal_id
  principal_type       = "ServicePrincipal"
  condition_version    = "2.0"
  condition            = <<-EOT
    (
      (
        !(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})
      )
      OR
      (
        @Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.ci_delegable_role_guids}}
      )
    )
    AND
    (
      (
        !(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})
      )
      OR
      (
        @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.ci_delegable_role_guids}}
      )
    )
  EOT
}

resource "azurerm_role_assignment" "ci_tfstate_blob" {
  scope                = "${azurerm_storage_account.stacmetfstatetel99p.id}/blobServices/default/containers/${azurerm_storage_container.tfstate.name}"
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.id-acme-github-ci.principal_id
  principal_type       = "ServicePrincipal"
}
