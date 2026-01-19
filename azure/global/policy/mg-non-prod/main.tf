# Policy Configuration for mg-non-prod
# All policies are now managed at the root tenant level (mg-alef/rgms_alefeducation)
# This file is kept for reference but contains no active policy assignments

# Data source for management group
data "azurerm_management_group" "nonprod" {
  name = "mg-tech-nonprod"
}

# Note: All policies have been moved to mg-alef (rgms_alefeducation) root tenant
# to avoid duplicate policy assignments and ensure centralized policy management