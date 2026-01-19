# 🖥️ VM Infrastructure Documentation

## 📋 Overview
This document provides a comprehensive overview of the Virtual Machine infrastructure deployed in the Non-Production (NPRD) environment using Infrastructure as Code (IaC) with Terraform.

## 🏗️ Infrastructure Summary
- **Total VMs**: 18 Linux Virtual Machines
- **Environment**: Non-Production (NPRD)
- **Location**: UAE North (uaenorth)
- **Resource Group**: rg-nprd
- **Subnet**: subnet-iaas
- **Deployment Method**: Terraform/OpenTofu

## 🏷️ Resource Tagging Strategy
All resources are tagged with the following standard tags:
```
Purpose: nonprod-infrastructure
Owner: operations
Build: IAC
Environment: Non-Production
Data: Non-PII
CrownJewel: Yes
ModifiedBy: OpenTofu
BIA: Medium
```

## 🖥️ Virtual Machine Specifications

### High-Performance VMs
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **prometheus-nprd** | Standard_D8s_v3 | 8 | 32GB | 256GB | Monitoring & Metrics |
| **ci-wrkr4** | Standard_D4s_v2 | 4 | 16GB | 256GB | CI/CD Worker |
| **jenkins-live** | Standard_D4s_v2 | 4 | 16GB | 256GB | Jenkins Live Server |

### CI/CD Workers
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **ci-wrkr1** | Standard_F4s_v2 | 4 | 8GB | 256GB | CI/CD Worker |
| **ci-wrkr2** | Standard_F4s_v2 | 4 | 8GB | 128GB | CI/CD Worker |
| **ci-wrkr3** | Standard_F4s_v2 | 4 | 8GB | 128GB | CI/CD Worker |
| **ci-wrkr5** | Standard_B2ms | 2 | 8GB | 128GB | CI/CD Worker |
| **ci-content-sync-worker** | Standard_B2ms | 2 | 8GB | 128GB | Content Sync Worker |
| **ci-wrkr-java8** | Standard_F4s_v2 | 4 | 8GB | 128GB | Java CI/CD Worker |

### Data & Analytics Platform
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **databricks-jenkins-node** | Standard_B2ms | 2 | 8GB | 128GB | Data Processing |
| **databricks-node-updated-python** | Standard_B2ms | 2 | 8GB | 128GB | Data Processing |
| **kafka-jumpbox-spotinst** | Standard_B2ms | 2 | 8GB | 30GB | Message Queue |

### Security & Compliance
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **Pentest-infosec** | Standard_F4s_v2 | 4 | 8GB | 128GB | Security Testing |
| **nexus-nprd-complaince** | Standard_B2ms | 2 | 8GB | 30GB | Artifact Repository |

### Monitoring & Automation
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **sensu-ansible** | Standard_B2ms | 2 | 8GB | 30GB | Configuration Management |
| **sensu-ansible-agent** | Standard_B1ms | 1 | 2GB | 30GB | Monitoring Agent |

### Bastion & Access
| VM Name | Size | vCPUs | RAM | Disk | Purpose |
|---------|------|-------|-----|------|---------|
| **natserver** | Standard_B2s | 2 | 4GB | 64GB | Bastion Host (Public IP) |
| **nextcloud-poc-vm** | Standard_B2ms | 2 | 8GB | 128GB | Nextcloud POC |

## 🖼️ Operating System Configuration
- **Base Image**: Ubuntu CIS Hardened (Img-Ubuntu_CIShardened v0.0.1)
- **Image Source**: Azure Compute Gallery (ImgGallery)
- **Security Compliance**: CIS Benchmark Level 1 & 2
- **Update Policy**: Automatic by Platform
- **Patch Assessment**: Automatic by Platform

## 🔐 Security Features

### Endpoint Detection & Response (EDR)
- **SentinelOne Agent**: Deployed on all VMs
- **Installation Method**: Azure VM Extension (CustomScript)
- **Configuration**: Automated via Key Vault secrets
- **Coverage**: 100% of VMs

### Network Security
- **Public IPs**: Bastion host (natserver) only
- **Network Security Groups**: Applied per VM
- **Subnet**: subnet-iaas (Private)
- **VNet**: vnet-nprd
- **Bastion Access**: natserver VM for secure access to private VMs

### Identity & Access Management
- **Authentication**: Key Vault integrated
- **Admin Credentials**: Stored in Azure Key Vault
- **Secret Name**: vm-admin-password
- **Key Vault**: kv-nprd

### Compliance & Hardening
- **CIS Hardened Images**: All VMs use CIS-compliant Ubuntu
- **Security Scanning**: SentinelOne continuous monitoring
- **Vulnerability Management**: Automated patching enabled

## 💾 Backup & Recovery

### Backup Configuration
- **Backup Vault**: backup-vault-nprd
- **Backup Policy**: vm-backup-policy-nprd
- **Schedule**: Daily at 23:00 UTC
- **Coverage**: All 18 VMs

### Retention Policy
- **Daily Backups**: 7 days
- **Weekly Backups**: 4 weeks
- **Monthly Backups**: 12 months
- **Yearly Backups**: 1 year

### Recovery Options
- **Point-in-Time Recovery**: Available
- **Cross-Region Restore**: Supported
- **Individual File Recovery**: Supported

## 📊 Monitoring & Diagnostics

### Log Analytics
- **Workspace**: law-global
- **Resource Group**: rg-monitoring
- **Subscription**: Connectivity subscription
- **Data Collection**: All VM metrics and logs

### Diagnostic Settings
- **Boot Diagnostics**: Enabled for all VMs
- **Performance Counters**: All metrics collected
- **Log Categories**: System, Security, Application
- **Retention**: 90 days (configurable)

### Monitoring Tools
- **Prometheus**: prometheus-nprd VM
- **Sensu**: sensu-ansible and sensu-ansible-agent VMs
- **Azure Monitor**: Native Azure monitoring

## 🌐 Network Architecture

### Virtual Network
- **VNet Name**: vnet-nprd
- **Address Space**: Private IP range
- **Subnet**: subnet-iaas
- **DNS**: Azure-provided DNS

