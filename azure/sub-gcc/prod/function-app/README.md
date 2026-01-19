# gcc Function Apps

This directory contains Terraform configuration for Azure Function Apps in the gcc environment.

## Function Apps Created

The following function apps have been created based on the migration requirements (marked with "Y" in the migrate column):

### Node.js Function Apps
1. **alef-schools-assignments-s3-file-converter** (Node.js 18.x)
2. **alef-demo-assignments-s3-file-converter** (Node.js 18.x)
3. **alef-schools-assignments-orphan-files-cleanup** (Node.js 18.x)
4. **alef-demo-assignments-orphan-files-cleanup** (Node.js 18.x)

### Python Function Apps
1. **anatt-demo-file-transfer-function** (Python 3.11)
2. **demo-file-transfer-function** (Python 3.11)
3. **schools-file-transfer-function** (Python 3.11)
4. **anatt-schools-file-transfer-function** (Python 3.11)

## Architecture

- **Shared Service Plan**: All function apps use a shared Linux App Service Plan (`asp-gcc-functionapp`)
- **Storage Account**: All function apps use the shared storage account (`gccsafunctionapp`)
- **VNet Integration**: All function apps are integrated with the gcc VNet for outbound traffic
- **Private Endpoints**: All function apps have private endpoints for secure access
- **Application Insights**: All function apps have Application Insights enabled for monitoring
- **Managed Identity**: All function apps use System Assigned managed identity

## Configuration

### Service Plan
- **OS Type**: Linux
- **SKU**: P0v3 (Premium Plan)
- **Resource Group**: rg-gcc

### Network Configuration
- **Outbound Subnet**: subnet-fapp (for VNet integration)
- **Inbound Subnet**: subnet-iaas (for private endpoints)
- **DNS Zone**: privatelink.azurewebsites.net

### Security
- **HTTPS Only**: Enabled
- **Public Network Access**: Disabled
- **Private Endpoints**: Enabled for all function apps
- **VNet Route All**: Enabled

## Deployment

To deploy these function apps:

1. Ensure you have the required providers configured
2. Set the required variables for DNS and Log Analytics subscription IDs
3. Run `terraform init` to initialize the backend
4. Run `terraform plan` to review the changes
5. Run `terraform apply` to deploy the resources

## Outputs

The configuration provides comprehensive outputs for:
- Function app details (ID, name, principal ID)
- Private endpoint details
- Application Insights details
- Service plan information

## Notes

- All function apps follow the naming convention: `func-gcc-{original-function-name}`
- Application Insights instances follow the naming convention: `ai-gcc-{function-name}`
- Private endpoints follow the naming convention: `pe-gcc-{function-name}`
- All resources are tagged consistently for gcc environment
