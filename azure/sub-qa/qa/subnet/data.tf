data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = "rg-qa"
}
