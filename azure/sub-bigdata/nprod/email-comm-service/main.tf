locals {
  tags = {
    Purpose     = "bigdata-nonprod-email"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    ModifiedBy  = "Terraform"
    BIA         = "Low"
  }
}

data "azurerm_resource_group" "email" {
  name = "rg-bg-nprod"
}

data "azurerm_log_analytics_workspace" "law_bg_nprod" {
  name = "law-bg-nprod"
  resource_group_name = data.azurerm_resource_group.email.name
}

module "email_comm_service" {
  source = "../../../../module/azure/email-comm-service"

  communication_service_name = "ecom-bg-nprod"
  resource_group_name        = data.azurerm_resource_group.email.name
  location                   = data.azurerm_resource_group.email.location
  data_location              = "UAE"
  create_resource_group      = false

  create_email_service             = true
  email_service_name               = "ecom-bg-nprod"
  email_domain_name                = "alefeducation.com"
  email_domain_management          = "CustomerManaged"
  user_engagement_tracking_enabled = true

  sender_usernames = {
    donotreply = {
      display_name = "DoNotReply"
    }
    "dataplatform.automation.nprd" = {
      display_name = "DataPlatform Automation NPRD"
    }
  }

  enable_diagnostics             = true
  diagnostic_log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_bg_nprod.id

  tags = local.tags
}
