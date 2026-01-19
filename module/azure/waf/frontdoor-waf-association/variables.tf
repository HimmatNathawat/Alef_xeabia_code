variable "security_policy_name" {
  description = "Name of the security policy"
  type        = string
}

variable "cdn_frontdoor_profile_id" {
  description = "The ID of the CDN Front Door Profile to associate the WAF policy with"
  type        = string
}

variable "waf_policy_id" {
  description = "The ID of the WAF policy to associate with the Front Door profile"
  type        = string
}

variable "associations" {
  description = "List of associations between WAF policy and custom domains. Each association can have multiple domains and patterns."
  type = list(object({
    custom_domain_ids = list(string)
    patterns_to_match = list(string)
  }))
  default = []
}

variable "prevent_destroy" {
  description = "Prevent destruction of the security policy resource"
  type        = bool
  default     = false
}
