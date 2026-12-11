# Resource addresses renamed from kebab-case to snake_case.
# These blocks tell Terraform the old and new addresses are the same object,
# so a rename updates state instead of destroying and recreating the resource.
# A block whose "from" address is not in state is a no-op.

moved {
  from = azurerm_resource_group.rg-acme-hub
  to   = azurerm_resource_group.rg_acme_hub
}

moved {
  from = azurerm_virtual_network.vnet-acme-hub
  to   = azurerm_virtual_network.vnet_acme_hub
}

moved {
  from = azurerm_network_security_group.nw-security-groups
  to   = azurerm_network_security_group.nw_security_groups
}
