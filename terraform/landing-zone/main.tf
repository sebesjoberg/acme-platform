resource "azurerm_resource_group" "rg-acme-hub" {
  name     = "rg-${var.prefix}-hub"
  location = var.location
  tags     = local.tags["hub"]
}

resource "azurerm_virtual_network" "vnet-acme-hub" {
  name                = "vnet-${var.prefix}-hub"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg-acme-hub.name
  tags                = local.tags["hub"]
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "subnets" {
  for_each             = var.hub_subnets
  name                 = "snet-${each.key}"
  virtual_network_name = azurerm_virtual_network.vnet-acme-hub.name
  resource_group_name  = azurerm_resource_group.rg-acme-hub.name
  address_prefixes     = [each.value.prefix]
}

resource "azurerm_network_security_group" "nw-security-groups" {
  for_each            = var.hub_subnets
  resource_group_name = azurerm_resource_group.rg-acme-hub.name
  location            = var.location
  name                = "nsg-${var.prefix}-hub-${each.key}"
}
