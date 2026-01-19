# ITOps Production Environment

This directory contains the Terraform configuration for the ITOps Production environment.

## Structure

```
sub-itops/prod/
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
- **Name**: `rg-itops-prod`
- **Location**: `UAE North`
- **Subscription**: `64957eeb-4f72-4221-b879-27e3841ec817`

### Virtual Network
- **Name**: `vnet-itops-prod`
- **Address Space**: `10.214.8.0/21`
- **Location**: `UAE North`
- **DDoS Protection**: Enabled (Global Shared Plan)
- **Log Analytics**: `law-global` workspace

### Subnets

| Subnet Name | CIDR Range | Total IPs | Usable IPs | Purpose | Delegation |
|-------------|------------|-----------|------------|---------|------------|
| `subnet-iaas` | `10.214.0.0/24` | 256 | 251 | Workload | None |
| `subnet-aks` | `10.214.1.0/24` | 256 | 251 | AKS | None |
| `subnet-lb` | `10.214.2.0/24` | 256 | 251 | Load Balancer | None |
| `subnet-mysql` | `10.214.3.0/25` | 128 | 123 | MySQL DB | Microsoft.DBforMySQL/flexibleServers |
| `subnet-postgres` | `10.214.3.128/25` | 128 | 123 | PostgreSQL DB | Microsoft.DBforPostgreSQL/flexibleServers |
| `subnet-fapp` | `10.214.4.0/25` | 128 | 123 | Function App | Microsoft.Web/serverFarms |

## Deployment Order

1. Deploy Resource Group first:
   ```bash
   cd azure/sub-itops/prod/rg
   terraform init
   terraform plan
   terraform apply
   ```

2. Deploy Virtual Network:
   ```bash
   cd azure/sub-itops/prod/vnet
   terraform init
   terraform plan
   terraform apply
   ```

3. Deploy Subnets:
   ```bash
   cd azure/sub-itops/prod/subnet
   terraform init
   terraform plan
   terraform apply
   ```

## Tags

All resources are tagged with:
- **Purpose**: `itops-prod`
- **Owner**: `operations`
- **Build**: `IAC`
- **Environment**: `Production`
- **Data**: `Non-PII`
- **CrownJewel**: `Yes`
- **BIA**: `High`
- **ModifiedBy**: `OpenTofu`
