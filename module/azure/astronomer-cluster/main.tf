terraform {
  required_providers {
    astro = {
      source  = "astronomer/astro"
      version = ">= 1.0.11"
    }
  }
}

# ============================================================
# Astronomer Workspace
# ============================================================

resource "astro_workspace" "astro_workspace" {
  count                 = var.create_workspace ? 1 : 0
  name                  = var.workspace_name
  description           = var.workspace_description
  cicd_enforced_default = var.cicd_enforced_default
}

# ============================================================
# Astronomer Deployment
# ============================================================

resource "astro_deployment" "astro_deployment" {
  count        = var.enable_deployment ? 1 : 0
  name         = var.deployment_name
  description  = var.deployment_description
  workspace_id = var.existing_workspace_id != null ? var.existing_workspace_id : (length(astro_workspace.astro_workspace) > 0 ? astro_workspace.astro_workspace[0].id : null)

  type             = var.deployment_type
  is_cicd_enforced = var.is_cicd_enforced
  contact_emails   = var.contact_emails

  cloud_provider = var.deployment_type == "STANDARD" ? "AZURE" : null
  region         = var.deployment_type == "STANDARD" ? var.azure_region : null
  cluster_id     = var.deployment_type == "DEDICATED" ? (var.enable_cluster ? astro_cluster.astro_cluster[0].id : var.cluster_id) : null
  executor       = var.executor
  scheduler_size = var.scheduler_size

  original_astro_runtime_version = var.airflow_version

  is_high_availability    = var.is_high_availability
  is_development_mode     = var.is_development_mode
  resource_quota_cpu      = var.resource_quota_cpu
  resource_quota_memory   = var.resource_quota_memory
  default_task_pod_cpu    = var.default_task_pod_cpu
  default_task_pod_memory = var.default_task_pod_memory

  worker_queues = [
    {
      name               = "default"
      astro_machine      = var.astro_machine
      worker_concurrency = var.worker_concurrency
      min_worker_count   = var.min_worker_count
      max_worker_count   = var.max_worker_count
      is_default         = true
    }
  ]

  environment_variables = var.environment_variables
  is_dag_deploy_enabled = var.is_dag_deploy_enabled

  scaling_spec = length(var.hibernation_schedules) > 0 || var.hibernation_override != null ? {
    hibernation_spec = {
      override  = var.hibernation_override
      schedules = var.hibernation_schedules
    }
  } : null

  lifecycle {
    ignore_changes = [
      environment_variables,
      scaling_spec
    ]
  }
}

# ============================================================
# Astronomer Alerts and Notifications
# ============================================================

resource "astro_notification_channel" "email" {
  count       = var.enable_alerts && length(var.contact_emails) > 0 ? 1 : 0
  name        = "${var.deployment_name}-email-channel"
  type        = "EMAIL"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"

  definition = {
    recipients = var.contact_emails
  }
}

# DAG Failure Alerts
resource "astro_alert" "dag_failure_alert" {
  for_each    = var.enable_alerts ? toset(var.alert_dag_ids) : []
  name        = "${var.deployment_name}-dag-failure-${each.key == "*" ? "all" : each.key}"
  type        = "DAG_FAILURE"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"
  severity    = "CRITICAL"

  rules = {
    properties = {
      deployment_id = astro_deployment.astro_deployment[0].id
    }
    pattern_matches = [
      {
        entity_type   = "DAG_ID"
        operator_type = each.key == "*" ? "IS" : "INCLUDES"
        values        = [each.key]
      }
    ]
  }

  notification_channel_ids = [astro_notification_channel.email[0].id]
}

# Task Failure Alerts
resource "astro_alert" "task_failure_alert" {
  for_each    = var.enable_alerts ? toset(var.alert_dag_ids) : []
  name        = "${var.deployment_name}-task-failure-${each.key == "*" ? "all" : each.key}"
  type        = "TASK_FAILURE"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"
  severity    = "CRITICAL"

  rules = {
    properties = {
      deployment_id = astro_deployment.astro_deployment[0].id
    }
    pattern_matches = [
      {
        entity_type   = "DAG_ID"
        operator_type = each.key == "*" ? "IS" : "INCLUDES"
        values        = [each.key]
      },
      {
        entity_type   = "TASK_ID"
        operator_type = "IS"
        values        = ["*"]
      }
    ]
  }

  notification_channel_ids = [astro_notification_channel.email[0].id]
}

# DAG Duration Alerts
resource "astro_alert" "dag_duration_alert" {
  for_each    = var.enable_alerts ? toset(var.alert_dag_ids) : []
  name        = "${var.deployment_name}-dag-duration-${each.key == "*" ? "all" : each.key}"
  type        = "DAG_DURATION"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"
  severity    = "WARNING"

  rules = {
    properties = {
      deployment_id        = astro_deployment.astro_deployment[0].id
      dag_duration_seconds = var.alert_dag_duration_minutes * 60
    }
    pattern_matches = [
      {
        entity_type   = "DAG_ID"
        operator_type = each.key == "*" ? "IS" : "INCLUDES"
        values        = [each.key]
      }
    ]
  }

  notification_channel_ids = [astro_notification_channel.email[0].id]
}

# Task Duration Alerts
resource "astro_alert" "task_duration_alert" {
  for_each    = var.enable_alerts ? toset(var.alert_dag_ids) : []
  name        = "${var.deployment_name}-task-duration-${each.key == "*" ? "all" : each.key}"
  type        = "TASK_DURATION"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"
  severity    = "WARNING"

  rules = {
    properties = {
      deployment_id         = astro_deployment.astro_deployment[0].id
      task_duration_seconds = var.alert_task_duration_minutes * 60
    }
    pattern_matches = [
      {
        entity_type   = "DAG_ID"
        operator_type = each.key == "*" ? "IS" : "INCLUDES"
        values        = [each.key]
      },
      {
        entity_type   = "TASK_ID"
        operator_type = "IS"
        values        = ["*"]
      }
    ]
  }

  notification_channel_ids = [astro_notification_channel.email[0].id]
}

# DAG Timeliness Alerts
resource "astro_alert" "dag_timeliness_alert" {
  for_each    = var.enable_alerts ? toset([for id in var.alert_dag_ids : id if id != "*"]) : []
  name        = "${var.deployment_name}-dag-timeliness-${each.key}"
  type        = "DAG_TIMELINESS"
  entity_id   = astro_deployment.astro_deployment[0].id
  entity_type = "DEPLOYMENT"
  severity    = "WARNING"

  rules = {
    properties = {
      deployment_id            = astro_deployment.astro_deployment[0].id
      dag_deadline             = var.alert_dag_timeliness_verification_time
      look_back_period_minutes = var.alert_dag_timeliness_lookback_minutes
      days_of_week             = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"]
    }
    pattern_matches = [
      {
        entity_type   = "DAG_ID"
        operator_type = each.key == "*" ? "IS" : "INCLUDES"
        values        = [each.key]
      }
    ]
  }

  notification_channel_ids = [astro_notification_channel.email[0].id]
}

# ============================================================
# Astronomer Cluster
# ============================================================

resource "astro_cluster" "astro_cluster" {
  count            = var.enable_cluster ? 1 : 0
  name             = var.cluster_name
  region           = var.cluster_region
  cloud_provider   = "AZURE"
  type             = var.cluster_type
  vpc_subnet_range = var.cluster_vpc_subnet_range
  workspace_ids    = [var.existing_workspace_id != null ? var.existing_workspace_id : astro_workspace.astro_workspace[0].id]
}

