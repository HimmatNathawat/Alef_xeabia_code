// Flags to enable/disable individual built-in custom rules. Defaults preserve current behavior.
variable "enable_block_known_malicious_ips" {
  type    = bool
  default = true
}

variable "enable_block_yemen" {
  type    = bool
  default = true
}

variable "enable_block_axios" {
  type    = bool
  default = true
}

variable "enable_block_python_agent" {
  type    = bool
  default = true
}

variable "python_agent_operator" {
  description = "Operator for BlockPythonAgent rule match condition (e.g., Contains, RegEx, Equal)"
  type        = string
  default     = "Contains"
}

variable "python_agent_match_values" {
  description = "Match values for BlockPythonAgent rule (list of strings)"
  type        = list(string)
  default     = ["python-requests/2.32.0"]
}

variable "enable_allow_oversized_requests" {
  type    = bool
  default = true
}

variable "enable_allow_math_xml" {
  type    = bool
  default = true
}

variable "allow_math_xml_match_conditions" {
  description = "Custom match conditions for AllowMathXML rule. If empty, uses default RequestUri condition. Each condition should have: match_variable, operator, match_values, optional selector, negation_condition, optional transforms"
  type = list(object({
    match_variable     = string
    operator           = string
    match_values       = list(string)
    selector           = optional(string)
    negation_condition = bool
    transforms         = optional(list(string), [])
  }))
  default = []
}

variable "allow_oversized_requests_match_conditions" {
  description = "Custom match conditions for AllowOversizedRequests rule. If empty, uses default RequestUri condition. Each condition should have: match_variable, operator, match_values, optional selector, negation_condition, optional transforms"
  type = list(object({
    match_variable     = string
    operator           = string
    match_values       = list(string)
    selector           = optional(string)
    negation_condition = bool
    transforms         = optional(list(string), [])
  }))
  default = []
}

variable "enable_allow_pusher" {
  type    = bool
  default = true
}

variable "allow_pusher_match_conditions" {
  description = "Custom match conditions for AllowPusher rule. If empty, uses default RequestHeader user-agent condition. Each condition should have: match_variable, operator, match_values, optional selector, negation_condition, optional transforms"
  type = list(object({
    match_variable     = string
    operator           = string
    match_values       = list(string)
    selector           = optional(string)
    negation_condition = bool
    transforms         = optional(list(string), [])
  }))
  default = []
}

variable "enable_rate_limit_nat_gateways" {
  type    = bool
  default = true
}

variable "rate_limit_nat_gateways_action" {
  description = "Action for RateLimitNATGateways rule (Allow, Block, or Log)"
  type        = string
  default     = "Allow"
}

variable "enable_allow_nat_gateways" {
  type    = bool
  default = true
}

variable "enable_rate_limit_unknown_ips" {
  type    = bool
  default = true
}

variable "rate_limit_unknown_ips_action" {
  description = "Action for RateLimitUnknownIPs rule (Allow, Block, or Log)"
  type        = string
  default     = "Block"
}

variable "rate_limit_unknown_ips_match_values" {
  description = "Match values for RateLimitUnknownIPs rule. If empty, uses negation of nat_gateway_ips"
  type        = list(string)
  default     = []
}

variable "rate_limit_unknown_ips_negation_condition" {
  description = "Negation condition for RateLimitUnknownIPs rule. If match_values is empty, this is ignored and negation is true"
  type        = bool
  default     = null
}

variable "enable_geo_match_uae" {
  type    = bool
  default = true
}

variable "geo_match_uae_action" {
  description = "Action for GeoMatchUAE rule (Allow, Block, or Log)"
  type        = string
  default     = "Allow"
}

// Priority values for built-in custom rules. Defaults preserve current behavior.
variable "priority_block_known_malicious_ips" {
  description = "Priority for BlockKnownMaliciousIPs rule"
  type        = number
  default     = 1
}

variable "priority_block_yemen" {
  description = "Priority for BlockYemen rule"
  type        = number
  default     = 2
}

variable "priority_block_axios" {
  description = "Priority for BlockAxios rule"
  type        = number
  default     = 3
}

variable "priority_block_python_agent" {
  description = "Priority for BlockPythonAgent rule"
  type        = number
  default     = 4
}

variable "priority_allow_oversized_requests" {
  description = "Priority for AllowOversizedRequests rule"
  type        = number
  default     = 5
}

variable "priority_allow_math_xml" {
  description = "Priority for AllowMathXML rule"
  type        = number
  default     = 6
}

variable "priority_allow_pusher" {
  description = "Priority for AllowPusher rule"
  type        = number
  default     = 7
}

variable "priority_rate_limit_nat_gateways" {
  description = "Priority for RateLimitNATGateways rule"
  type        = number
  default     = 8
}

variable "priority_allow_nat_gateways" {
  description = "Priority for AllowNATGateways rule"
  type        = number
  default     = 9
}

variable "priority_rate_limit_unknown_ips" {
  description = "Priority for RateLimitUnknownIPs rule"
  type        = number
  default     = 10
}

variable "priority_geo_match_uae" {
  description = "Priority for GeoMatchUAE rule"
  type        = number
  default     = 11
}

// Additional custom rules: free-form list. Each item should be an object describing the
// rule and its nested match_conditions.
variable "additional_custom_rules" {
  description = "List of additional custom WAF rules. Each item should contain: name, priority, type, action, optional rate_limit_duration_in_minutes, optional rate_limit_threshold, and match_conditions (list of objects with match_variable, operator, match_values, optional selector, negation_condition)."
  type = list(object({
    name                           = string
    priority                       = number
    type                           = string
    action                         = string
    rate_limit_duration_in_minutes = optional(number)
    rate_limit_threshold           = optional(number)
    match_conditions = optional(list(object({
      match_variable     = string
      operator           = string
      match_values       = list(string)
      selector           = optional(string)
      negation_condition = bool
      transforms         = optional(list(string), [])
    })), [])
  }))
  default = []
}

variable "waf_policy_name" {
  description = "Name of the WAF policy"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "mode" {
  description = "WAF mode: Detection or Prevention"
  type        = string
  default     = "Prevention"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# IP Address Lists
variable "malicious_ips_list" {
  description = "List of known malicious IP addresses to block"
  type        = list(string)
  default     = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "154.12.229.4/32",
    "5.182.210.92/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32",
    "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32", "184.170.242.202/32",
    "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "194.48.168.12/32",
    "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32",
    "178.18.241.255/32", "176.204.245.27/32", "37.60.255.49/32", "92.119.179.93/32",
    "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32",
    "3.77.113.202/32", "185.239.208.231/32", "217.164.97.101/32", "194.163.170.19/32",
    "109.199.101.43/32", "51.15.213.8/32", "46.246.3.236/32", "92.99.101.9/32",
    "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "94.59.177.101/32",
    "75.119.135.137/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32",
    "87.200.233.57/32", "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32",
    "194.233.69.38/32", "20.92.162.191/32", "194.163.187.240/32", "52.59.154.235/32",
    "45.151.253.210/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32",
    "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32", "35.158.186.71/32",
    "91.151.90.22/32"
  ]
}

variable "nat_gateway_ips" {
  description = "Production NAT gateway IP addresses"
  type        = list(string)
  default = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "3.172.18.198/32", "37.60.255.46/32", "154.12.229.4/32", "5.182.210.92/32",
    "103.121.39.54/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32", "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32",
    "3.172.9.52/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "163.172.158.5/32", "194.48.168.12/32",
    "51.15.228.12/32", "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32", "178.18.241.255/32", "176.204.245.27/32",
    "37.60.255.49/32", "92.119.179.93/32", "104.250.183.3/32", "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32", "3.77.113.202/32", "185.239.208.231/32", "149.50.211.39/32",
    "217.164.97.101/32", "194.163.170.19/32", "47.128.253.14/32", "109.199.101.43/32", "51.15.213.8/32", "144.126.148.236/32", "46.246.3.236/32",
    "92.99.101.9/32", "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "216.244.74.202/32", "172.111.175.4/32", "94.59.177.101/32",
    "75.119.135.137/32", "172.105.77.78/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32", "122.161.49.254/32", "87.200.233.57/32",
    "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32", "194.233.69.38/32", "165.22.54.16/32", "20.92.162.191/32", "194.163.187.240/32",
    "52.59.154.235/32", "45.151.253.210/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32",
    "35.158.186.71/32", "91.151.90.22/32", "192.168.13.14/32", "18.159.242.76/32", "20.46.153.234/31", "54.78.116.199/32",
    "172.33.63.77/32", "18.185.212.225/32", "172.34.67.163/32", "52.31.162.198/32", "172.33.79.113/32", "3.17.83.1/32",
    "34.247.119.190/32", "3.129.99.201/32", "13.213.87.227/32", "40.123.225.196/32", "172.34.62.192/32", "172.33.94.166/32",
    "40.123.224.158/32", "52.29.135.210/32", "18.216.113.95/32", "18.156.153.62/32", "13.213.96.69/32", "35.158.62.141/32", "18.197.219.227/32", "18.197.164.82/32",
    "18.191.1.196/32", "40.119.173.181/32", "172.34.87.93/32", "192.168.12.53/32",
    "3.127.99.151/32", "3.67.143.87/32", "172.32.50.238/32", "54.171.17.247/32",
    "3.29.78.197/32", "18.159.236.155/32", "54.255.10.91/32", "34.246.114.73/32"
  ]
}

variable "unknown_ips_rate_limit" {
  description = "Rate limit threshold for unknown IPs"
  type        = number
  default     = 5000
}

variable "allowed_pusher_key" {
  description = "Allowed Pusher webhook key"
  type        = string
  default     = ""
}

variable "waf_mode" {
  description = "WAF policy mode"
  type        = string
  default     = "Prevention"
}

variable "custom_rules_override" {
  description = "Override custom rules"
  type        = any
  default     = null
}

variable "managed_rules_override" {
  description = "Override managed rules"
  type        = any
  default     = null
}

variable "managed_rules" {
  description = "List of managed rules with optional overrides. If provided, replaces default managed rules. Each item should contain: type, version, action, and optional overrides (list of objects with rule_group_name and optional rules)."
  type = list(object({
    type    = string
    version = string
    action  = string
    overrides = optional(list(object({
      rule_group_name = string
      rules = optional(list(object({
        rule_id = string
        action  = string
        enabled = optional(bool, true)
      })), [])
    })), [])
  }))
  default = []
}
