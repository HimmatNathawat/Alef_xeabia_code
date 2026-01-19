# Subnets for vnet-devops

Creates subnets in `vnet-devops` (RG `rg-devops`):
- `subnet-iaas` – 10.217.0.0/24
- `subnet-aks` – 10.217.1.0/24
- `subnet-loadbalancer` – 10.217.2.0/24
- `subnet-db` – 10.217.3.0/24

## Files
- `backend.tf` – remote state backend
- `provider.tf` – AzureRM provider config
- `main.tf` – subnet modules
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
- Looks up existing VNet `vnet-devops` via data source
