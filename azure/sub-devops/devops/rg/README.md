# Resource Group: rg-devops

Provisions the Azure Resource Group `rg-devops` in subscription `89bafb76-08f8-44ca-9cee-423428abddd5`.

## Files
- `backend.tf` – remote state backend
- `provider.tf` – AzureRM provider config
- `main.tf` – resource group module invocation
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
- The module auto-adds a `Created` tag
