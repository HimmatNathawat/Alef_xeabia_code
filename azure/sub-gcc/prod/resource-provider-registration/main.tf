locals {
  resource_providers = [
    # Only providers that are NOT automatically registered by Terraform
    "Microsoft.Advisor",
    "Microsoft.AlertsManagement",
    "Microsoft.Communication",
    "Microsoft.Dashboard",
    "Microsoft.Diagnostics",
    "Microsoft.Elastic",
    "Microsoft.Help",
    "Microsoft.KubernetesConfiguration",
    "Microsoft.Quota",
    "Microsoft.ResourceHealth",
    "Microsoft.ServiceLinker",   
  ]
}

module "resource_provider_registration" {
  source = "../../../../module/azure/resource-provider-registration"

  resource_providers = local.resource_providers
}

