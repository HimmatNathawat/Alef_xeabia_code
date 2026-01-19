# ============================================================
# Variables with Descriptions
# ============================================================

# ----------------------------
# Workspace Variables
# ----------------------------
variable "workspace_name" {
  description = "The name of the Astronomer workspace to create."
  type        = string
}

variable "workspace_description" {
  description = "A short description of the Astronomer workspace."
  type        = string
}

variable "create_workspace" {
  description = "Whether to create a new Astronomer workspace."
  type        = bool
  default     = true
}

variable "cicd_enforced_default" {
  description = "Whether CI/CD enforcement is enabled by default for all deployments in this workspace."
  type        = bool
  default     = false
}

# ----------------------------
# Deployment Variables
# ----------------------------
variable "deployment_name" {
  description = "The name of the Astronomer deployment."
  type        = string
}

variable "deployment_description" {
  description = "A short description of the Astronomer deployment."
  type        = string
}

variable "deployment_type" {
  description = "Type of deployment: STANDARD or DEDICATED."
  type        = string
  default     = "STANDARD"
}

variable "enable_deployment" {
  description = "Whether to create an Astronomer deployment."
  type        = bool
  default     = true
}

variable "is_cicd_enforced" {
  description = "Whether CI/CD enforcement is enabled for this deployment."
  type        = bool
  default     = false
}

variable "contact_emails" {
  description = "List of email addresses to receive deployment notifications."
  type        = list(string)
}

variable "azure_region" {
  description = "The Azure region where the deployment will be provisioned."
  type        = string
  default     = "eastus"
}

# ----------------------------
# Scheduler and Executor
# ----------------------------
variable "executor" {
  description = "Airflow executor type (e.g., CELERY, KUBERNETES)."
  type        = string
  default     = "CELERY"
}

variable "scheduler_size" {
  description = "Size of the Airflow scheduler (e.g., SMALL, MEDIUM, LARGE)."
  type        = string
  default     = "SMALL"
}

# ----------------------------
# Performance and Resource Settings
# ----------------------------
variable "is_high_availability" {
  description = "Enable high availability mode for the deployment."
  type        = bool
  default     = false
}

variable "is_development_mode" {
  description = "Enable development mode for the deployment (less strict resource limits, debugging enabled)."
  type        = bool
  default     = true
}

variable "resource_quota_cpu" {
  description = "Total CPU allocation for the deployment (in CPU units)."
  type        = string
  default     = "2"
}

variable "resource_quota_memory" {
  description = "Total memory allocation for the deployment (in Gi). Must generally be 2x CPU."
  type        = string
  default     = "4Gi"
}

variable "default_task_pod_cpu" {
  description = "Default CPU allocation for individual task pods."
  type        = string
  default     = "0.5"
}

variable "default_task_pod_memory" {
  description = "Default memory allocation for individual task pods (in Gi)."
  type        = string
  default     = "1Gi"
}

# ----------------------------
# Worker Queue Settings
# ----------------------------
variable "astro_machine" {
  description = "Worker machine type for the Astronomer deployment."
  type        = string
  default     = "A5"
}

variable "worker_concurrency" {
  description = "Maximum number of tasks a single worker can execute concurrently."
  type        = number
  default     = 8
}

variable "min_worker_count" {
  description = "Minimum number of worker pods for the deployment."
  type        = number
  default     = 1
}

variable "max_worker_count" {
  description = "Maximum number of worker pods for the deployment."
  type        = number
  default     = 4
}

# ----------------------------
# Environment Variables
# ----------------------------
variable "environment_variables" {
  description = "List of environment variables to inject into the deployment. Each variable can be marked as secret."
  type = list(object({
    key       = string
    value     = string
    is_secret = bool
  }))
  default = []
}

variable "is_dag_deploy_enabled" {
  description = "Whether DAG deployments via Astronomer CI/CD are enabled for this deployment."
  type        = bool
  default     = true
}

variable "existing_workspace_id" {
  description = "Optional existing workspace ID to attach the deployment to instead of creating a new one."
  type        = string
  default     = null
}

variable "airflow_version" {
  description = "The Apache Airflow version to be used in the deployment."
  type        = string
  default     = "12.4.0"
}

# ----------------------------
# Cluster Variables
# ----------------------------
variable "enable_cluster" {
  description = "Whether to create an Astronomer cluster."
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "The name of the Astronomer cluster."
  type        = string
  default     = null
}

variable "cluster_region" {
  description = "The region where the Astronomer cluster will be created."
  type        = string
  default     = "uaenorth"
}

variable "cluster_vpc_subnet_range" {
  description = "The VPC subnet range for the Astronomer cluster."
  type        = string
  default     = null
}

variable "cluster_type" {
  description = "The type of the Astronomer cluster (e.g., DEDICATED)."
  type        = string
  default     = "DEDICATED"
}

variable "cluster_id" {
  description = "The ID of the Astronomer cluster to link the deployment to."
  type        = string
  default     = null
}

# ----------------------------
# Hibernation and Scaling
# ----------------------------
variable "hibernation_schedules" {
  description = "List of hibernation schedules for the deployment."
  type = list(object({
    description       = string
    hibernate_at_cron = string
    wake_at_cron      = string
    is_enabled        = bool
  }))
  default = []
}

variable "hibernation_override" {
  description = "Manual hibernation override settings."
  type = object({
    is_hibernating = bool
    override_until = optional(string)
  })
  default = null
}

# ----------------------------
# Alerts and Monitoring
# ----------------------------
variable "enable_alerts" {
  description = "Whether to enable Astronomer alerts for this deployment."
  type        = bool
  default     = false
}

variable "alert_dag_ids" {
  description = "List of DAG IDs to monitor for Dag Success/Failure/Duration/Timeliness alerts. Use ['*'] for all DAGs."
  type        = list(string)
  default     = ["*"]
}

variable "alert_dag_duration_minutes" {
  description = "Duration in minutes after which a DAG run alerts (for DAG_DURATION type)."
  type        = number
  default     = 120
}

variable "alert_task_duration_minutes" {
  description = "Duration in minutes after which a task run alerts (for TASK_DURATION type)."
  type        = number
  default     = 60
}

variable "alert_dag_timeliness_verification_time" {
  description = "Time of day (HH:MM) to verify DAG completion (for DAG_TIMELINESS type)."
  type        = string
  default     = "00:00"
}

variable "alert_dag_timeliness_lookback_minutes" {
  description = "Lookback period in minutes for DAG timeliness verification (for DAG_TIMELINESS type)."
  type        = number
  default     = 1440 # 24 hours
}
