# Astronomer Module

This Terraform module creates and manages Astronomer workspaces and deployments on Azure. Astronomer is a managed Apache Airflow platform that provides a fully managed Airflow service.

## Features

- **Workspace Management**: Create new workspaces or use existing ones
- **Deployment Configuration**: Configure Airflow deployments with customizable resources
- **Azure Integration**: Deployments are provisioned on Azure infrastructure
- **CI/CD Support**: Optional CI/CD enforcement for deployments
- **High Availability**: Support for high availability configurations
- **Resource Quotas**: Configurable CPU and memory quotas
- **Worker Queues**: Configurable worker queues with auto-scaling

## Usage

```hcl
module "astronomer" {
  source = "../../module/azure/astronomer"

  # Workspace Configuration
  workspace_name        = "my-astronomer-workspace"
  workspace_description = "Production Airflow workspace"
  cicd_enforced_default = false

  # Deployment Configuration
  deployment_name        = "prod-airflow"
  deployment_description = "Production Airflow deployment"
  deployment_type        = "STANDARD"
  is_cicd_enforced      = true
  contact_emails         = ["admin@example.com"]

  # Azure Configuration
  azure_region = "eastus"

  # Executor and Scheduler
  executor       = "CELERY"
  scheduler_size = "MEDIUM"

  # Performance Settings
  is_high_availability = true
  resource_quota_cpu   = "4"
  resource_quota_memory = "8Gi"
  default_task_pod_cpu = "1"
  default_task_pod_memory = "2Gi"

  # Worker Configuration
  astro_machine      = "A5"
  worker_concurrency = 16
  min_worker_count   = 2
  max_worker_count   = 8

  # Airflow Version
  airflow_version = "2.7.0"

  # Environment Variables
  environment_variables = [
    {
      key       = "ENV"
      value     = "production"
      is_secret = false
    }
  ]

  is_dag_deploy_enabled = true
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| workspace_name | The name of the Astronomer workspace to create | string | yes | - |
| workspace_description | A short description of the Astronomer workspace | string | yes | - |
| cicd_enforced_default | Whether CI/CD enforcement is enabled by default for all deployments | bool | no | false |
| deployment_name | The name of the Astronomer deployment | string | yes | - |
| deployment_description | A short description of the Astronomer deployment | string | yes | - |
| deployment_type | Type of deployment: STANDARD or DEDICATED | string | no | "STANDARD" |
| is_cicd_enforced | Whether CI/CD enforcement is enabled for this deployment | bool | no | false |
| contact_emails | List of email addresses to receive deployment notifications | list(string) | yes | - |
| azure_region | The Azure region where the deployment will be provisioned | string | no | "eastus" |
| executor | Airflow executor type (e.g., CELERY, KUBERNETES) | string | no | "CELERY" |
| scheduler_size | Size of the Airflow scheduler (e.g., SMALL, MEDIUM, LARGE) | string | no | "SMALL" |
| is_high_availability | Enable high availability mode for the deployment | bool | no | false |
| is_development_mode | Enable development mode for the deployment | bool | no | true |
| resource_quota_cpu | Total CPU allocation for the deployment (in CPU units) | string | no | "2" |
| resource_quota_memory | Total memory allocation for the deployment (in Gi) | string | no | "4Gi" |
| default_task_pod_cpu | Default CPU allocation for individual task pods | string | no | "0.5" |
| default_task_pod_memory | Default memory allocation for individual task pods (in Gi) | string | no | "1Gi" |
| astro_machine | Worker machine type for the Astronomer deployment | string | no | "A5" |
| worker_concurrency | Maximum number of tasks a single worker can execute concurrently | number | no | 8 |
| min_worker_count | Minimum number of worker pods for the deployment | number | no | 1 |
| max_worker_count | Maximum number of worker pods for the deployment | number | no | 4 |
| environment_variables | List of environment variables to inject into the deployment | list(object) | no | [] |
| is_dag_deploy_enabled | Whether DAG deployments via Astronomer CI/CD are enabled | bool | no | true |
| existing_workspace_id | Optional existing workspace ID to attach the deployment to | string | no | null |
| airflow_version | The Apache Airflow version to be used in the deployment | string | no | "12.4.0" |

## Outputs

| Name | Description |
|------|-------------|
| workspace_id | The ID of the Astronomer workspace (existing or newly created) |
| deployment_id | The ID of the Astronomer deployment |
| deployment_name | The name of the Astronomer deployment |
| airflow_version | The Apache Airflow version used in this deployment |

## Examples

### Basic Deployment

```hcl
module "astronomer" {
  source = "../../module/azure/astronomer"

  workspace_name        = "my-workspace"
  workspace_description = "My Astronomer workspace"
  deployment_name       = "my-deployment"
  deployment_description = "My Airflow deployment"
  contact_emails         = ["admin@example.com"]
  azure_region          = "eastus"
}
```

### High Availability Deployment

```hcl
module "astronomer" {
  source = "../../module/azure/astronomer"

  workspace_name        = "prod-workspace"
  workspace_description = "Production workspace"
  deployment_name       = "prod-deployment"
  deployment_description = "Production Airflow"
  contact_emails         = ["ops@example.com"]
  azure_region          = "eastus"

  is_high_availability = true
  resource_quota_cpu   = "8"
  resource_quota_memory = "16Gi"
  scheduler_size       = "LARGE"
  min_worker_count     = 4
  max_worker_count     = 16
}
```

### Using Existing Workspace

```hcl
module "astronomer" {
  source = "../../module/azure/astronomer"

  existing_workspace_id = "workspace-12345"
  deployment_name       = "new-deployment"
  deployment_description = "New deployment in existing workspace"
  contact_emails         = ["admin@example.com"]
  azure_region          = "eastus"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| astro | >= 1.0.0 |

## Notes

- The Astronomer provider must be configured with appropriate API credentials
- Workspaces can be created new or referenced from existing ones
- Resource quotas should be sized appropriately for your workload
- Memory allocation should generally be 2x the CPU allocation
- Worker concurrency affects how many tasks can run simultaneously per worker
- CI/CD enforcement can be set at workspace or deployment level
