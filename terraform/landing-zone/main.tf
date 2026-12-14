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

resource "azurerm_resource_group" "resource_groups" {
  for_each = var.envs
  name     = "rg-${var.prefix}-${each.key}"
  location = var.location
  tags     = local.tags[each.key]
}

resource "azurerm_virtual_network" "vnets" {
  for_each            = var.envs
  name                = "vnet-${var.prefix}-${each.key}"
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_groups[each.key].name
  tags                = local.tags[each.key]
  address_space       = [each.value.address_space]
}

resource "azurerm_subnet" "spoke_subnets" {
  for_each             = local.spoke_subnets
  name                 = "snet-${each.value.name}"
  virtual_network_name = azurerm_virtual_network.vnets[each.value.env].name
  resource_group_name  = azurerm_resource_group.resource_groups[each.value.env].name
  address_prefixes     = [each.value.prefix]

  dynamic "delegation" {
    for_each = each.value.delegation != null ? [each.value.delegation] : []
    content {
      name = "delegation"

      service_delegation {
        name    = delegation.value
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
}

resource "azurerm_network_security_group" "spoke_nsg" {
  for_each            = local.spoke_subnets
  resource_group_name = azurerm_resource_group.resource_groups[each.value.env].name
  location            = var.location
  name                = "nsg-${var.prefix}-${each.value.env}-${each.value.name}"
  tags                = local.tags[each.value.env]
}

resource "azurerm_subnet_network_security_group_association" "nw_spoke_associations" {
  for_each                  = local.spoke_subnets
  subnet_id                 = azurerm_subnet.spoke_subnets[each.key].id
  network_security_group_id = azurerm_network_security_group.spoke_nsg[each.key].id
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each                  = var.envs
  name                      = "peer-hub-to-${each.key}"
  virtual_network_name      = azurerm_virtual_network.vnet_acme_hub.name
  resource_group_name       = azurerm_resource_group.rg_acme_hub.name
  remote_virtual_network_id = azurerm_virtual_network.vnets[each.key].id
}

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each                  = var.envs
  name                      = "peer-${each.key}-to-hub"
  virtual_network_name      = azurerm_virtual_network.vnets[each.key].name
  resource_group_name       = azurerm_resource_group.resource_groups[each.key].name
  remote_virtual_network_id = azurerm_virtual_network.vnet_acme_hub.id
}
