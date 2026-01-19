# Virtual Network: vnet-devops

Creates `vnet-devops` in RG `rg-devops` with address space `10.217.0.0/21`.

## Files
- `backend.tf` – remote state backend
- `provider.tf` – AzureRM provider config
- `main.tf` – VNet module
- `outputs.tf` – outputs

## Usage
```bash
# From this directory
 tofu init
 tofu plan | cat
 tofu apply -auto-approve | cat
# Destroy
 tofu destroy -auto-approve | cat
```

## Notes
- Location: `UAE North`
- DDoS protection is ENABLED using global plan `global-ddos-protection-plan` in RG `global-shared` (subscription `f5e641ef-308f-4c55-b069-1a5b10733fc6`).
- This stack uses an aliased provider `azurerm.global` to read the plan from the global subscription.
- After changing backend or providers, run `tofu init -reconfigure`.
