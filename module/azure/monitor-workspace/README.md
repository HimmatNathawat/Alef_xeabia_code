### Azure Monitor Workspace module

Provision or reference an Azure Monitor workspace and define one or more Data Collection Endpoints (DCE) and Data Collection Rules (DCR). Designed to be generic and flexible while supporting managed Prometheus via `prometheus_forwarders`.

### Features
- Create a new workspace or use an existing one
- Define multiple DCEs via a map
- Define multiple DCRs via a map with dynamic destinations, data flows, and data sources
- Built-in support for Prometheus forwarder
- Destination types: Monitor Account, Log Analytics, Event Hub, Storage Blob, Azure Monitor Metrics
- Data source types: Prometheus forwarder, Syslog, Windows Event Log, Performance Counters (Windows/Linux)
- Optional Azure Managed Grafana with role assignment to workspace
- Exposes IDs for workspace, DCEs, DCRs, and Grafana endpoint (when enabled)

### Inputs
- `name` (string): Workspace name (used when creating)
- `resource_group_name` (string)
- `location` (string)
- `tags` (map(string))
- `create_new_workspace` (bool): default `true`
- `existing_workspace_name` (string): used when `create_new_workspace=false`
- `data_collection_endpoints` (map): keyed objects: `{ name, kind?, description?, tags? }`
- `data_collection_rules` (map): keyed objects:
  - `name` (string)
  - `location?` (string)
  - `data_collection_endpoint_key` (string)
  - `description?` (string)
  - `tags?` (map)
  - `destinations` (object):
    - `use_monitor_account?` (bool, default true)
    - `log_analytics?` (list): `[{ name, workspace_resource_id }]`
    - `event_hub?` (list): `[{ name, event_hub_id }]`
    - `storage_blob?` (list): `[{ name, storage_account_id, container_name }]`
    - `azure_monitor_metrics?` (list): `[{ name }]`
  - `data_flows` (list): `[{ streams, destinations, output_stream? }]`
  - Data sources (all optional lists):
    - `prometheus_forwarders`: `[{ name, streams }]`
    - `syslog`: `[{ name, streams, facility_names, log_levels }]`
    - `windows_event_logs`: `[{ name, streams, x_path_queries }]`
    - `performance_counters`: `[{ name, streams, counter_specifiers, sampling_frequency_in_seconds }]`

- Managed Grafana (optional):
  - `enable_managed_grafana` (bool) default `false`
  - `grafana_name` (string) default `"mg-monitor"`
  - `grafana_sku` (string) default `"Standard"`
  - `grafana_public_network_access_enabled` (bool) default `true`
  - `grafana_api_key_enabled` (bool) default `false`

### Outputs
- `id`: Workspace ID
- `name`: Workspace name
- `data_collection_endpoint_ids`: map of DCE IDs keyed by input map keys
- `data_collection_rule_ids`: map of DCR IDs keyed by input map keys
- `managed_grafana_endpoint`: Grafana endpoint (when enabled)

### Example: Create workspace + managed Prometheus
```hcl
module "monitor" {
  source                  = "../../../../module/azure/monitor-workspace"
  name                    = "prometheus-devops"
  resource_group_name     = "rg-devops"
  location                = var.location
  tags                    = var.tags
  create_new_workspace    = true

  data_collection_endpoints = {
    prom = {
      name        = "MSProm-${var.location}-prometheus-devops"
      kind        = "Linux"
      description = "Data Collection Endpoint for Prometheus metrics"
    }
  }

  data_collection_rules = {
    prom = {
      name                         = "MSProm-${var.location}-prometheus-devops"
      data_collection_endpoint_key = "prom"
      destinations = { use_monitor_account = true }
      data_flows = [{
        streams       = ["Microsoft-PrometheusMetrics"]
        destinations  = ["MonitorAccount"]
        output_stream = "Microsoft-PrometheusMetrics"
      }]
      prometheus_forwarders = [{
        name    = "PrometheusDataSource"
        streams = ["Microsoft-PrometheusMetrics"]
      }]
    }
  }
}
```

### How to associate to AKS
For AKS with managed Prometheus, you typically need two associations:
1) DCE association named exactly `configurationAccessEndpoint`
2) DCR association for your rule

```hcl
data "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-nprd"
  resource_group_name = "rg-nprd"
}

resource "azurerm_monitor_data_collection_rule_association" "aks_prom_dce" {
  name                        = "configurationAccessEndpoint"
  target_resource_id          = data.azurerm_kubernetes_cluster.aks.id
  data_collection_endpoint_id = module.monitor.data_collection_endpoint_ids["prom"]
  description                 = "Associate DCE to AKS (required name)"
}

resource "azurerm_monitor_data_collection_rule_association" "aks_prom_dcr" {
  name                    = "aks-nprd-prometheus"
  target_resource_id      = data.azurerm_kubernetes_cluster.aks.id
  data_collection_rule_id = module.monitor.data_collection_rule_ids["prom"]
  description             = "Associate Prometheus DCR to AKS cluster"
  depends_on              = [azurerm_monitor_data_collection_rule_association.aks_prom_dce]
}
```

Variables you may want to parameterize in your environment module:
- `aks_cluster_name`, `aks_cluster_rg`
- Toggle via a boolean (e.g., `associate_aks`) to enable/disable association.

### Example: Use existing workspace
```hcl
module "monitor" {
  source                  = "../../../../module/azure/monitor-workspace"
  name                    = "ignored-when-existing"
  resource_group_name     = "rg-devops"
  location                = var.location
  tags                    = var.tags
  create_new_workspace    = false
  existing_workspace_name = "existing-monitor-workspace"

  data_collection_endpoints = {
    dce1 = { name = "generic-dce-${var.location}" }
  }

  data_collection_rules = {
    dcr1 = {
      name                         = "generic-dcr-${var.location}"
      data_collection_endpoint_key = "dce1"
      destinations = { use_monitor_account = true }
      data_flows = [{
        streams      = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
        destinations = ["MonitorAccount"]
      }]
    }
  }
}
```

### Notes
- Keys in `data_collection_endpoints` and `data_collection_rules` are used to cross-reference which DCE a DCR should bind to.
- `destinations.use_monitor_account` routes data to this module's workspace Monitor Account. Add more destinations later as needed.
