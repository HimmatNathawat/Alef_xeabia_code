# Wildcard Certificate for *.nprd.alefed.com


This directory contains the Terraform configuration for deploying a wildcard SSL/TLS certificate for `*.nprd.alefed.com` using Azure Key Vault Acmebot with either AWS Route53 or Azure DNS for domain validation.

## Implementation Details

- **Domain**: `*.nprd.alefed.com`
- **Certificate Type**: Wildcard SSL/TLS certificate
- **DNS Provider Options**:
  - AWS Route53 (default configuration)
  - Azure DNS (alternative configuration)
- **Certificate Storage**: Azure Key Vault (`kv-global-alef` in connectivity subscription)
- **Resource Group**: `rg-devops` in devops subscription
- **Implementation**: Uses the `acmebot-certificate` module from `module/azure/acmebot-certificate`

## DNS Provider Options

### AWS Route53 (Default)

- Uses AWS credentials stored in Key Vault
- Requires Route53 hosted zone for the domain
- AWS credentials need permissions to create DNS records

### Azure DNS (Alternative)

- Uses Azure DNS zones in Azure
- Can use managed identity or service principal for authentication
- Requires DNS Zone Contributor role for the Acmebot identity
- Commented example provided in `main.tf`

## Prerequisites

Before deploying:

1. Update the connectivity subscription ID in `providers.tf`
2. For Route53 (default):
   - Ensure the following secrets exist in `kv-global-alef` key vault:
     - `aws-access-key`: AWS access key with Route53 permissions
     - `aws-secret-key`: AWS secret key
     - `aws-region`: AWS region (e.g., us-east-1)
   - Ensure the Route53 hosted zone for `nprd.alefed.com` exists in AWS
3. For Azure DNS (alternative):
   - Ensure an Azure DNS zone exists for `nprd.alefed.com`
   - Update the DNS zone resource group in the Azure DNS example in `main.tf`
   - Uncomment the Azure DNS module and comment out the Route53 module

## Deployment

```bash
terraform init
terraform plan
terraform apply
1. Update the connectivity subscription ID in `providers.tf`
2. Ensure the following secrets exist in `kv-global-alef` key vault:
   - `aws-access-key`: AWS access key with Route53 permissions
   - `aws-secret-key`: AWS secret key
   - `aws-region`: AWS region (e.g., us-east-1)
3. Ensure the Route53 hosted zone for `nprd.alefed.com` exists in AWS

## Deployment

```bash
terraform init
terraform plan
terraform apply
