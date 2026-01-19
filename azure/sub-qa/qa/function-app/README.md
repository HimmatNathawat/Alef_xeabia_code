# QA Function Apps

This directory contains Terraform configuration for Azure Function Apps in the QA environment.

## Function Apps Created

The following function apps have been created based on the migration requirements (marked with "Y" in the migrate column):

### Node.js Function Apps
1. **file-service-image-conversion** (Node.js 16.x)
2. **LogsToElasticsearch-journey-router-qa** (Node.js 16.x)
3. **alef-qa-assignments-orphan-files-cleanup** (Node.js 16.x)
4. **alef-qa-assignments-s3-file-converter** (Node.js 16.x)
5. **validateJwt** (Node.js 12.x)
6. **assignment-jwt-verification** (Node.js 12.x)
7. **validate_jwt_qa** (Node.js 18.x)
8. **validateJwt_v20** (Node.js 18.x)
9. **generate-students-qr-pdfs** (Node.js 14.x)

### Python Function Apps
1. **file-transfer-function** (Python 3.8)
2. **Journey-Router-Register-Plandek** (Python 3.8)
3. **es_cleanup** (Python 3.6)
4. **populate-school-side-nlb-with-alb-priv-ips-https** (Python 2.7)
5. **marketplace-fileshare-edge-function** (Python 3.9)
6. **fileshare-edge-function** (Python 3.8)
7. **prod-registry-cleanup-i-0d56a0b28e322b5ba** (Python 2.7)
8. **marketplace-service-transfer-function** (Python 3.8)
9. **QA-Fortinet-Firewall-InitFunction-gpn5y3v75GAd** (Python 3.8)
10. **rds_inter_region_snapshot** (Python 3.9)
11. **QA-Fortinet-Firewall-ImageFunction-dGR9SaawNurj** (Python 3.8)

## Architecture

- **Shared Service Plan**: All function apps use a shared Linux App Service Plan (`asp-qa-functionapp`)
- **Storage Account**: All function apps use the shared storage account (`qasafunctionapp`)
- **VNet Integration**: All function apps are integrated with the QA VNet for outbound traffic
- **Private Endpoints**: All function apps have private endpoints for secure access
- **Application Insights**: All function apps have Application Insights enabled for monitoring
- **Managed Identity**: All function apps use System Assigned managed identity

## Configuration

### Service Plan
- **OS Type**: Linux
- **SKU**: P0v3 (Premium Plan)
- **Resource Group**: rg-qa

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

- All function apps follow the naming convention: `func-qa-{original-function-name}`
- Application Insights instances follow the naming convention: `ai-qa-{function-name}`
- Private endpoints follow the naming convention: `pe-qa-{function-name}`
- All resources are tagged consistently for QA environment
