variable "display_name" {
  description = "Display name for the App Registration"
  type        = string
}

variable "role_assignments" {
  description = "List of role assignments for this Service Principal"
  type = map(object({
    scope              = string
    role_definition_name = string
  }))
  default = {}
}


variable "github_subjects" {
  default = [
    "repo:AlefEducation/*:*",
    "repo:AlefEducation/*:environment:*",
    "repo:AlefEducation/*:ref:refs/heads/*"
  ]
  description = "List of GitHub OIDC subject claims to allow (e.g., repo:<org>/*:*)"
  type        = list(string)
}

variable "create_az_ad_app_password" {

  default = false
  description = "Enable or disable client secret for the AZ AD application"
}

variable "key_vault_id" {
  default = ""
  description = "Key vault id to store the client secret"
}

variable "end_date_for_pswd_renewal" {
  default = ""
  type = string
  description = "end date for SP client secret credentials"
}

variable "display_name_for_app_pswd" {
  default = ""
  type = string
  description = "Display name for  SP client secret credential"
}