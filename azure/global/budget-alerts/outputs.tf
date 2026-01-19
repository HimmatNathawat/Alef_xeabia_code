output "budget_ids" {
  description = "Map of all budget alert IDs"
  value = {
    nprd           = module.budget_nprd.budget_id
    bi             = module.budget_bi.budget_id
    cx             = module.budget_cx.budget_id
    devops         = module.budget_devops.budget_id
    dr             = module.budget_dr.budget_id
    gcc            = module.budget_gcc.budget_id
    ibdaa          = module.budget_ibdaa.budget_id
    ibdaa_nonprod  = module.budget_ibdaa_nonprod.budget_id
    ina            = module.budget_ina.budget_id
    it_operations  = module.budget_it_operations.budget_id
    marketplace    = module.budget_marketplace.budget_id
    moe            = module.budget_moe.budget_id
    octopus_nlp    = module.budget_octopus_nlp.budget_id
    poc            = module.budget_poc.budget_id
    qa             = module.budget_qa.budget_id
    shared         = module.budget_shared.budget_id
  }
}

output "budget_summary" {
  description = "Summary of all configured budgets"
  value = {
    nprd = {
      name   = module.budget_nprd.budget_name
      amount = module.budget_nprd.budget_amount
      sub_id = module.budget_nprd.subscription_id
    }
    bi = {
      name   = module.budget_bi.budget_name
      amount = module.budget_bi.budget_amount
      sub_id = module.budget_bi.subscription_id
    }
    cx = {
      name   = module.budget_cx.budget_name
      amount = module.budget_cx.budget_amount
      sub_id = module.budget_cx.subscription_id
    }
    devops = {
      name   = module.budget_devops.budget_name
      amount = module.budget_devops.budget_amount
      sub_id = module.budget_devops.subscription_id
    }
    dr = {
      name   = module.budget_dr.budget_name
      amount = module.budget_dr.budget_amount
      sub_id = module.budget_dr.subscription_id
    }
    gcc = {
      name   = module.budget_gcc.budget_name
      amount = module.budget_gcc.budget_amount
      sub_id = module.budget_gcc.subscription_id
    }
    ibdaa = {
      name   = module.budget_ibdaa.budget_name
      amount = module.budget_ibdaa.budget_amount
      sub_id = module.budget_ibdaa.subscription_id
    }
    ibdaa_nonprod = {
      name   = module.budget_ibdaa_nonprod.budget_name
      amount = module.budget_ibdaa_nonprod.budget_amount
      sub_id = module.budget_ibdaa_nonprod.subscription_id
    }
    ina = {
      name   = module.budget_ina.budget_name
      amount = module.budget_ina.budget_amount
      sub_id = module.budget_ina.subscription_id
    }
    it_operations = {
      name   = module.budget_it_operations.budget_name
      amount = module.budget_it_operations.budget_amount
      sub_id = module.budget_it_operations.subscription_id
    }
    marketplace = {
      name   = module.budget_marketplace.budget_name
      amount = module.budget_marketplace.budget_amount
      sub_id = module.budget_marketplace.subscription_id
    }
    moe = {
      name   = module.budget_moe.budget_name
      amount = module.budget_moe.budget_amount
      sub_id = module.budget_moe.subscription_id
    }
    octopus_nlp = {
      name   = module.budget_octopus_nlp.budget_name
      amount = module.budget_octopus_nlp.budget_amount
      sub_id = module.budget_octopus_nlp.subscription_id
    }
    poc = {
      name   = module.budget_poc.budget_name
      amount = module.budget_poc.budget_amount
      sub_id = module.budget_poc.subscription_id
    }
    qa = {
      name   = module.budget_qa.budget_name
      amount = module.budget_qa.budget_amount
      sub_id = module.budget_qa.subscription_id
    }
    shared = {
      name   = module.budget_shared.budget_name
      amount = module.budget_shared.budget_amount
      sub_id = module.budget_shared.subscription_id
    }
  }
}

output "total_budget" {
  description = "Total budget across all subscriptions"
  value = sum([
    module.budget_nprd.budget_amount,
    module.budget_bi.budget_amount,
    module.budget_cx.budget_amount,
    module.budget_devops.budget_amount,
    module.budget_dr.budget_amount,
    module.budget_gcc.budget_amount,
    module.budget_ibdaa.budget_amount,
    module.budget_ibdaa_nonprod.budget_amount,
    module.budget_ina.budget_amount,
    module.budget_it_operations.budget_amount,
    module.budget_marketplace.budget_amount,
    module.budget_moe.budget_amount,
    module.budget_octopus_nlp.budget_amount,
    module.budget_poc.budget_amount,
    module.budget_qa.budget_amount,
    module.budget_shared.budget_amount,
  ])
}
