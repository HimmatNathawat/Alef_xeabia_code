resource "azurerm_dns_ns_record" "delegation" {
  name                = var.record_name
  zone_name           = var.parent_zone_name
  resource_group_name = var.parent_resource_group_name
  ttl                 = var.ttl
  records             = var.name_servers

  tags = var.tags
}
