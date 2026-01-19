# **VM Infrastructure Documentation**

## **Overview**
This document provides a detailed overview of the Virtual Machine infrastructure deployed in the ** GCC Production ** environment using **Terraform/OpenTofu**.

## **Infrastructure Summary**
- **Total VMs**: 1 Linux Virtual Machines  
- **Environment**: GCC Production 
- **Location**: UAE North (uaenorth)  
- **Resource Group**: rg-gcc 
- **Subnet**: subnet-iaas  
- **Deployment Method**: Terraform / OpenTofu  

## **Resource Tagging Strategy**
All resources are tagged with the following tags:


---

# **Virtual Machine Specifications**

## **High-Performance VMs**

| **VM Name** | **Size** | **vCPUs** | **RAM** | **Disk** | **Purpose** |
|-------------|----------|-----------|---------|----------|--------------|
|  **prometheus-schools** | Standard_D4as_v5 | 4         | 16GB    | 128GB    | Monitoring & Metrics    |

---

# **Operating System Configuration**
- **Base Image**: Ubuntu CIS Hardened (Img-Ubuntu_CIShardened v0.0.2)  
- **Image Source**: Azure Compute Gallery (ImgGallery)  
- **Compliance**: CIS Benchmark Level 1 & 2  
- **Updates**: Automatic  
- **Patch Assessment**: Automated by Platform  

---

# **Security Features**

## **Endpoint Detection & Response (EDR)**
- **SentinelOne agent installed** via Azure VM Extension  
- **Automated configuration** via Key Vault  
- **Coverage**: 100% of VMs  

## **Network Security**
- **Public IP** only on **natserver**  
- **NSGs** applied to each VM  
- **Subnet**: subnet-iaas  
- **VNet**: vnet-gcc
- **Bastion access** through natserver  

## **Identity & Access Management**
- **Admin credentials** stored in Key Vault  
- **Key Vault**: kv-gcc 
- **Secret Name**: vm-admin-password  

## **Compliance / Hardening**
- CIS Hardened OS  
- SentinelOne monitoring  
- Automated patching  

---

# **Backup & Recovery**

## **Backup Configuration**
- **Backup Vault**: kv-gcc 
- **Backup Policy**: vm-backup-policy-gcc 
- **Schedule**: Daily at 23:00 UTC  
- **Coverage**: All VMs  

## **Retention**
- **Daily**: 7 days  
- **Weekly**: 4 weeks  
- **Monthly**: 12 months  
- **Yearly**: 1 year  

## **Recovery Options**
- Point-in-time restore  
- File-level recovery  
- Cross-region restore  

---

# **Monitoring & Diagnostics**

## **Log Analytics**
- **Workspace**: law-global  
- **Resource Group**: rg-monitoring  
- **Subscription**: Connectivity subscription  
- **Logs + Metrics**: All VMs  

## **Diagnostic Settings**
- Boot diagnostics enabled  
- Performance counters enabled  
- Logs: System, Security, Application  
- Retention: 90 days  

## **Monitoring Tools**
- prometheus-schools
- Sensu Agents  
- Azure Monitor  

---

# **Network Architecture**
- **VNet**: vnet-gcc
- **Subnet**: subnet-iaas  
- **DNS**: Azure-provided DNS  


