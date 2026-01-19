# ITOps Non-Production Environment

This directory contains the Terraform configuration for the ITOps Non-Production environment.

## Structure

```
sub-itops/non-prod/
├── rg/                    # Resource Group
│   ├── main.tf
│   ├── provider.tf
│   ├── backend.tf
│   └── outputs.tf
├── vnet/                  # Virtual Network
│   ├── main.tf
│   ├── provider.tf
│   ├── backend.tf
│   └── outputs.tf
└── subnet/                # Subnets
    ├── main.tf
    ├── provider.tf
    ├── backend.tf
    └── outputs.tf
```

## Resources

### Resource Group
- **Name**: `rg-itops-nprod`
- **Location**: `UAE North`
- **Subscription**: `64957eeb-4f72-4221-b879-27e3841ec817`

### Virtual Network
- **Name**: `vnet-itops-nprod`
- **Address Space**: `10.214.8.0/21`
- **Location**: `UAE North`
- **DDoS Protection**: Enabled (Global Shared Plan)
- **Log Analytics**: `law-global` workspace

### Subnets

| Subnet Name | CIDR Range | Total IPs | Usable IPs | Purpose | Delegation |
|-------------|------------|-----------|------------|---------|------------|
| `subnet-iaas` | `10.214.8.0/24` | 256 | 251 | Workload | None |
| `subnet-aks` | `10.214.9.0/24` | 256 | 251 | AKS | None |
| `subnet-aks-ccl` | `10.214.13.0/24` | 256 | 251 | AKS CCL | None |
| `subnet-lb` | `10.214.10.0/24` | 256 | 251 | Load Balancer | None |
| `subnet-mysql` | `10.214.11.0/25` | 128 | 123 | MySQL DB | Microsoft.DBforMySQL/flexibleServers |
| `subnet-postgres` | `10.214.11.128/25` | 128 | 123 | PostgreSQL DB | Microsoft.DBforPostgreSQL/flexibleServers |
| `subnet-fapp` | `10.214.12.0/25` | 128 | 123 | Function App | Microsoft.Web/serverFarms |
| `subnet-availability` | `10.214.14.0/23` | 1024 | 1019 | Availability | None |

## Deployment Order

1. Deploy Resource Group first:
   ```bash
   cd azure/sub-itops/non-prod/rg
   terraform init
   terraform plan
   terraform apply
   ```

2. Deploy Virtual Network:
   ```bash
   cd azure/sub-itops/non-prod/vnet
   terraform init
   terraform plan
   terraform apply
   ```

3. Deploy Subnets:
   ```bash
   cd azure/sub-itops/non-prod/subnet
   terraform init
   terraform plan
   terraform apply
   ```

## Tags

All resources are tagged with:
- **Purpose**: `vnet-itops-nonprod` / `resource-group-itops-nonprod` / `subnet-itops-nonprod`
- **Owner**: `operations`
- **Build**: `IAC`
- **Environment**: `Non-Production`
- **Data**: `Non-PII`
- **CrownJewel**: `No`
- **BIA**: `Low`
- **ModifiedBy**: `OpenTofu`
