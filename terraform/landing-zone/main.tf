resource "azurerm_resource_group" "rg-acme-hub" {
  name     = "rg-acme-hub"
  location = "swedencentral"
  tags = {
    "owner"      = "sebastian"
    "env"        = "hub"
    "managed_by" = "terraform"
  }
}
