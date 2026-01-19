########################################
# Azure Databricks Workspace Module
# Purpose: Create a Databricks workspace with optional VNet injection.
# Private Endpoint & DNS are handled in root module.
########################################

resource "azurerm_databricks_workspace" "workspace" {
  name                                  = var.databricks_workspace_name
  resource_group_name                   = var.resource_group_name
  location                              = var.location
  sku                                   = var.sku
  public_network_access_enabled         = var.public_network_access_enabled
  network_security_group_rules_required = var.network_security_group_rules_required

  # Use provided managed RG or auto-generate
  managed_resource_group_name = var.managed_resource_group_name != "" ? var.managed_resource_group_name : "${var.databricks_workspace_name}-mngd-rg"

  custom_parameters {
    no_public_ip                                         = var.no_public_ip
    virtual_network_id                                   = var.vnet_id
    private_subnet_name                                  = var.private_subnet_name
    public_subnet_name                                   = var.public_subnet_name
    private_subnet_network_security_group_association_id = var.private_nsg_assoc_id
    public_subnet_network_security_group_association_id  = var.public_nsg_assoc_id
  }

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# -------------------------------------
# Diagnostic Settings for Logging & Metrics
# -------------------------------------
resource "azurerm_monitor_diagnostic_setting" "databricks_diagnostics" {
  name                       = "${var.databricks_workspace_name}-diag"
  target_resource_id         = azurerm_databricks_workspace.workspace.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # Logs only
  enabled_log { category = "accounts" }
  enabled_log { category = "workspace" }
  enabled_log { category = "Groups" }
  enabled_log { category = "RBAC" }
  enabled_log { category = "genie" }
  enabled_log { category = "unityCatalog" }
  enabled_log { category = "clusters" }
  enabled_log { category = "instancePools" }
  enabled_log { category = "globalInitScripts" }
  enabled_log { category = "ssh" }
  enabled_log { category = "webTerminal" }
  enabled_log { category = "jobs" }
  enabled_log { category = "deltaPipelines" }
  enabled_log { category = "notebook" }
  enabled_log { category = "repos" }
  enabled_log { category = "gitCredentials" }
  enabled_log { category = "dbfs" }
  enabled_log { category = "Files" }
  enabled_log { category = "secrets" }
  enabled_log { category = "databrickssql" }
  enabled_log { category = "sqlPermissions" }
  enabled_log { category = "featureStore" }
  enabled_log { category = "mlflowExperiment" }
  enabled_log { category = "mlflowAcledArtifact" }
  enabled_log { category = "modelRegistry" }

  lifecycle { prevent_destroy = true }
}
