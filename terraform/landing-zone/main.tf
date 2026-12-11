resource "azurerm_resource_group" "rg_acme_hub" {
  name     = "rg-${var.prefix}-hub"
  location = var.location
  tags     = local.tags["hub"]
}

resource "azurerm_virtual_network" "vnet_acme_hub" {
  name                = "vnet-${var.prefix}-hub"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg_acme_hub.name
  tags                = local.tags["hub"]
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "subnets" {
  for_each             = var.hub_subnets
  name                 = "snet-${each.key}"
  virtual_network_name = azurerm_virtual_network.vnet_acme_hub.name
  resource_group_name  = azurerm_resource_group.rg_acme_hub.name
  address_prefixes     = [each.value.prefix]
}

resource "azurerm_network_security_group" "nw_security_groups" {
  for_each            = var.hub_subnets
  resource_group_name = azurerm_resource_group.rg_acme_hub.name
  location            = var.location
  name                = "nsg-${var.prefix}-hub-${each.key}"
  tags                = local.tags["hub"]
}

resource "azurerm_subnet_network_security_group_association" "nw_subnet_associations" {
  for_each                  = var.hub_subnets
  subnet_id                 = azurerm_subnet.subnets[each.key].id
  network_security_group_id = azurerm_network_security_group.nw_security_groups[each.key].id
}
