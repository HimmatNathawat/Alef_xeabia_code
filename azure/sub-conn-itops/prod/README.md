# ITOps Production Environment

This directory contains the Terraform configuration for the ITOps Production environment.

## Structure

```
sub-conn-itops/prod/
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
- **Address Space**: `10.213.0.0/21`
- **Location**: `UAE North`
- **DDoS Protection**: Enabled (Global Shared Plan)
- **Log Analytics**: `law-global` workspace

### Subnets

| Subnet Name | CIDR Range | IPs | Available | Purpose |
|-------------|------------|-----|-----------|---------|
| `sub-fw-ext` | `10.213.0.0/25` | 256 | 251 | Firewall (External) |
| `sub-fw-int` | `10.213.0.128/25` | 256 | 251 | Firewall (Internal) |
| `sub-app-gw` | `10.213.1.0/24` | 256 | 251 | App Gateway |
| `sub-loadbalancer` | `10.213.2.0/24` | 256 | 251 | Load Balancer |
| `sub-ha-sync` | `10.213.3.0/25` | 128 | 123 | HA Sync |
| `sub-ha-management` | `10.213.3.128/25` | 128 | 123 | HA Management |
| `sub-protected-a` | `10.213.4.0/25` | 128 | 123 | Protected A |
| `sub-availability` | `10.213.6.0/23` | 1024 | 1019 | Availability |

## Deployment Order

1. Deploy Resource Group first:
   ```bash
   cd azure/sub-conn-itops/prod/rg
   terraform init
   terraform plan
   terraform apply
   ```

2. Deploy Virtual Network:
   ```bash
   cd azure/sub-conn-itops/prod/vnet
   terraform init
   terraform plan
   terraform apply
   ```

3. Deploy Subnets:
   ```bash
   cd azure/sub-conn-itops/prod/subnet
   terraform init
   terraform plan
   terraform apply
   ```

## Tags

All resources are tagged with:
- **Purpose**: `vnet-itops-prod` / `resource-group-itops-prod` / `subnet-itops-prod`
- **Owner**: `falcons`
- **Build**: `IAC`
- **Environment**: `Production`
- **Data**: `Non-PII`
- **CrownJewel**: `Yes`
- **BIA**: `Medium`
- **ModifiedBy**: `OpenTofu`
