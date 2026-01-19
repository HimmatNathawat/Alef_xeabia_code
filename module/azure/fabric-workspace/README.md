# Fabric Workspace Module

This Terraform module creates a Microsoft Fabric workspace. Microsoft Fabric is an all-in-one analytics platform that brings together data integration, data engineering, data warehousing, data science, real-time analytics, and business intelligence.

## Features

- **Workspace Creation**: Creates a new Fabric workspace
- **Capacity Integration**: Links workspace to existing Fabric capacity
- **Simple Configuration**: Minimal configuration required
- **Description Support**: Optional workspace description

## Usage

```hcl
module "fabric_workspace" {
  source = "../../module/azure/fabric-workspace"

  workspace_name        = "fabric-workspace-prod"
  capacity_display_name  = "F2"
  description          = "Production Fabric workspace for analytics"
}
```

## Prerequisites

- A Fabric capacity must exist before creating the workspace
- The capacity display name must match an existing capacity
- Required provider: `microsoft/fabric` version ~> 1.6

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| workspace_name | Display name for the Fabric workspace | string | yes | - |
| capacity_display_name | Display name of the Fabric capacity | string | yes | - |
| description | Description of the Fabric workspace | string | no | "Fabric workspace" |

## Outputs

| Name | Description |
|------|-------------|
| workspace_id | The ID of the Fabric workspace |

## Examples

### Basic Workspace

```hcl
module "fabric_workspace" {
  source = "../../module/azure/fabric-workspace"

  workspace_name       = "fabric-analytics"
  capacity_display_name = "F2"
}
```

### Workspace with Description

```hcl
module "fabric_workspace" {
  source = "../../module/azure/fabric-workspace"

  workspace_name       = "fabric-prod"
  capacity_display_name = "F64"
  description         = "Production workspace for enterprise analytics and reporting"
}
```

### Multiple Workspaces

```hcl
module "fabric_workspace_dev" {
  source = "../../module/azure/fabric-workspace"

  workspace_name       = "fabric-dev"
  capacity_display_name = "F2"
  description         = "Development workspace"
}

module "fabric_workspace_prod" {
  source = "../../module/azure/fabric-workspace"

  workspace_name       = "fabric-prod"
  capacity_display_name = "F64"
  description         = "Production workspace"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| fabric | ~> 1.6 |

## Notes

- The workspace is linked to a Fabric capacity by display name
- Ensure the capacity exists before creating the workspace
- Workspace names should be descriptive and follow naming conventions
- The module uses a data source to look up the capacity by display name
- Fabric workspaces provide a collaborative environment for analytics workloads
- Different capacity SKUs (F2, F4, F8, F16, F32, F64, F128, F256) offer different performance levels
