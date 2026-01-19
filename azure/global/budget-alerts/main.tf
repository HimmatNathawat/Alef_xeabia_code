locals {
  start_date      = "2025-11-01"
  contact_emails  = ["devops@alefeducation.com"]
  notifications = [
    {
      enabled        = true
      threshold      = 85
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 110
      operator       = "GreaterThan"
      threshold_type = "Forecasted"
    }
  ]

  # Route alert emails per subscription
  subscription_to_email = {
    cx            = ["itoperations@alefeducation.com"]
    it_operations = ["itoperations@alefeducation.com"]
    _default      = ["devops@alefeducation.com"]
  }

  subscriptions = {
    nprd = {
      budget_name     = "budget-alert-nprd"
      subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
      budget_amount   = 12638
    }
    bi = {
      budget_name     = "budget-alert-bi"
      subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4"
      budget_amount   = 9
    }
    cx = {
      budget_name     = "budget-alert-cx"
      subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689"
      budget_amount   = 2106
    }
    devops = {
      budget_name     = "budget-alert-devops"
      subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
      budget_amount   = 5853
    }
    dr = {
      budget_name     = "budget-alert-dr"
      subscription_id = "6f7be716-6349-4013-b5db-1915624a561a"
      budget_amount   = 825
    }
    gcc = {
      budget_name     = "budget-alert-gcc"
      subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
      budget_amount   = 7142
    }
    ibdaa = {
      budget_name     = "budget-alert-ibdaa"
      subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
      budget_amount   = 5538
    }
    ibdaa_nonprod = {
      budget_name     = "budget-alert-ibdaa-nonprod"
      subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494"
      budget_amount   = 903
    }
    ina = {
      budget_name     = "budget-alert-ina"
      subscription_id = "f6a75c5b-d9c7-474f-9e83-a8c61d180862"
      budget_amount   = 6643
    }
    it_operations = {
      budget_name     = "budget-alert-it-operations"
      subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f"
      budget_amount   = 10462
    }
    marketplace = {
      budget_name     = "budget-alert-marketplace"
      subscription_id = "c67da205-db31-403a-b393-86c84483f6a5"
      budget_amount   = 4
    }
    moe = {
      budget_name     = "budget-alert-moe"
      subscription_id = "21768c19-ac14-4fd1-861a-577a3204287a"
      budget_amount   = 32222
    }
    octopus_nlp = {
      budget_name     = "budget-alert-octopus-nlp"
      subscription_id = "5ab2eed3-4a2a-4497-bd5c-d7eb903874f6"
      budget_amount   = 1497
    }
    poc = {
      budget_name     = "budget-alert-poc"
      subscription_id = "5f76f344-ddad-4557-9bb3-0a2a729fcdb0"
      budget_amount   = 655
    }
    qa = {
      budget_name     = "budget-alert-qa"
      subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
      budget_amount   = 36605
    }
    shared = {
      budget_name     = "budget-alert-shared"
      subscription_id = "35b824e4-f61b-4258-8367-8f929e6a1ca4"
      budget_amount   = 34643
    }
  }
}

# Nprd Subscription Budget
module "budget_nprd" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_nprd
  }

  budget_name     = local.subscriptions.nprd.budget_name
  subscription_id = local.subscriptions.nprd.subscription_id
  budget_amount   = local.subscriptions.nprd.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "nprd", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# BI Subscription Budget
module "budget_bi" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_bi
  }

  budget_name     = local.subscriptions.bi.budget_name
  subscription_id = local.subscriptions.bi.subscription_id
  budget_amount   = local.subscriptions.bi.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "bi", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# CX Subscription Budget
module "budget_cx" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_cx
  }

  budget_name     = local.subscriptions.cx.budget_name
  subscription_id = local.subscriptions.cx.subscription_id
  budget_amount   = local.subscriptions.cx.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "cx", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# DevOps Subscription Budget
module "budget_devops" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_devops
  }

  budget_name     = local.subscriptions.devops.budget_name
  subscription_id = local.subscriptions.devops.subscription_id
  budget_amount   = local.subscriptions.devops.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "devops", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# DR Subscription Budget
module "budget_dr" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_dr
  }

  budget_name     = local.subscriptions.dr.budget_name
  subscription_id = local.subscriptions.dr.subscription_id
  budget_amount   = local.subscriptions.dr.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "dr", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# GCC Subscription Budget
module "budget_gcc" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_gcc
  }

  budget_name     = local.subscriptions.gcc.budget_name
  subscription_id = local.subscriptions.gcc.subscription_id
  budget_amount   = local.subscriptions.gcc.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "gcc", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# IBDAA Subscription Budget
module "budget_ibdaa" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_ibdaa
  }

  budget_name     = local.subscriptions.ibdaa.budget_name
  subscription_id = local.subscriptions.ibdaa.subscription_id
  budget_amount   = local.subscriptions.ibdaa.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "ibdaa", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# IBDAA-NONPROD Subscription Budget
module "budget_ibdaa_nonprod" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_ibdaa_nonprod
  }

  budget_name     = local.subscriptions.ibdaa_nonprod.budget_name
  subscription_id = local.subscriptions.ibdaa_nonprod.subscription_id
  budget_amount   = local.subscriptions.ibdaa_nonprod.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "ibdaa_nonprod", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# INA Subscription Budget
module "budget_ina" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_ina
  }

  budget_name     = local.subscriptions.ina.budget_name
  subscription_id = local.subscriptions.ina.subscription_id
  budget_amount   = local.subscriptions.ina.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "ina", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# IT-OPERATIONS Subscription Budget
module "budget_it_operations" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_it_operations
  }

  budget_name     = local.subscriptions.it_operations.budget_name
  subscription_id = local.subscriptions.it_operations.subscription_id
  budget_amount   = local.subscriptions.it_operations.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "it_operations", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# MARKETPLACE Subscription Budget
module "budget_marketplace" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_marketplace
  }

  budget_name     = local.subscriptions.marketplace.budget_name
  subscription_id = local.subscriptions.marketplace.subscription_id
  budget_amount   = local.subscriptions.marketplace.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "marketplace", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# MOE Subscription Budget
module "budget_moe" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_moe
  }

  budget_name     = local.subscriptions.moe.budget_name
  subscription_id = local.subscriptions.moe.subscription_id
  budget_amount   = local.subscriptions.moe.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "moe", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# Octopus-NLP Subscription Budget
module "budget_octopus_nlp" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_octopus_nlp
  }

  budget_name     = local.subscriptions.octopus_nlp.budget_name
  subscription_id = local.subscriptions.octopus_nlp.subscription_id
  budget_amount   = local.subscriptions.octopus_nlp.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "octopus_nlp", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# POC Subscription Budget
module "budget_poc" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_poc
  }

  budget_name     = local.subscriptions.poc.budget_name
  subscription_id = local.subscriptions.poc.subscription_id
  budget_amount   = local.subscriptions.poc.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "poc", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# QA Subscription Budget
module "budget_qa" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_qa
  }

  budget_name     = local.subscriptions.qa.budget_name
  subscription_id = local.subscriptions.qa.subscription_id
  budget_amount   = local.subscriptions.qa.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "qa", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}

# Shared Subscription Budget
module "budget_shared" {
  source = "../../../module/azure/budget-alerts"
  providers = {
    azurerm = azurerm.sub_shared
  }

  budget_name     = local.subscriptions.shared.budget_name
  subscription_id = local.subscriptions.shared.subscription_id
  budget_amount   = local.subscriptions.shared.budget_amount
  start_date      = local.start_date
  contact_emails  = lookup(local.subscription_to_email, "shared", local.subscription_to_email._default)
  notifications   = local.notifications
  enable_anomaly_alerts = false
}
