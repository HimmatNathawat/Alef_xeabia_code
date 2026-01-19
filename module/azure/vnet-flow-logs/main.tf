# Use existing Network Watchers
data "azurerm_network_watcher" "watcher" {
  for_each            = toset(var.regions)
  name                = "NetworkWatcher_${each.value}"
  resource_group_name = var.network_watcher_resource_group
}

resource "azurerm_network_watcher_flow_log" "vnet_flow_logs" {
  for_each = var.vnet_ids

  name                 = "flowlog-${each.key}"
  network_watcher_name = data.azurerm_network_watcher.watcher[var.vnet_region_map[each.key]].name
  resource_group_name  = data.azurerm_network_watcher.watcher[var.vnet_region_map[each.key]].resource_group_name
  target_resource_id   = each.value
  storage_account_id   = var.storage_account_id
  enabled              = true
  version              = 2

  retention_policy {
    enabled = var.retention_days > 0
    days    = var.retention_days
  }

  traffic_analytics {
    enabled               = var.traffic_analytics_enabled
    workspace_id          = var.law_workspace_id
    workspace_region      = var.law_workspace_region
    workspace_resource_id = var.law_workspace_resource_id
    interval_in_minutes   = var.traffic_analytics_interval_minutes
  }

  tags                    = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}
