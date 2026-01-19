variable "aks_cluster_dependency" {
  type    = any
  default = {}
}

variable "enable_soda" {
  type        = bool
  default     = false
  description = "do you want to isntall soda"
}

variable "soda_helm_release_name" {
  type        = string
  description = "name for the soda helm release"
}

variable "soda_helm_repository" {
  type        = string
  default     = "https://helm.soda.io/soda-agent/"
  description = "url to the helm link repo"
}

variable "soda_namespace" {
  type        = string
  default     = "soda"
  description = "namespace for the soda helm release"
}

variable "soda_chart_name" {
  type        = string
  default     = "soda-agent"
  description = "name for the soda helm chart"
}

variable "soda_values_file" {
  type        = string
  default     = ""
  description = "path to the values file for the soda helm chart"
}

variable "soda_api_key_id_secret_name" {
  type        = string
  default     = "soda-api-key-id"
  description = "name of the secret in Key Vault for the soda API key ID"
}

variable "soda_api_key_secret_secret_name" {
  type        = string
  default     = "soda-api-key-secret"
  description = "name of the secret in Key Vault for the soda API key secret"
}