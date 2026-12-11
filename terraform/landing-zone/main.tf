resource "azurerm_resource_group" "rg-acme-hub" {
  name     = "rg-acme-hub"
  location = "swedencentral"
  tags     = local.tags["hub"]
}
