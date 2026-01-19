# Azure AD Groups Module

This module creates Azure AD groups and assigns them roles on specified resources. It's designed to be reusable across different environments and use cases.

## Features

- **Dynamic Group Creation**: Create multiple Azure AD groups with custom properties
- **Role Assignment**: Assign Azure RBAC roles to groups on specific resources
- **User Management**: Add users to groups dynamically
- **Flexible Configuration**: Use maps for easy configuration and management

## Usage

### Basic Example

```hcl
module "my_azuread_groups" {
  source = "../../../../module/azure/azuread-groups"

  # Define groups to create
  groups = {
    admins = {
      display_name     = "Project-Admins"
      description      = "Administrators for the project"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "Project-Admins"
    }
    readers = {
      display_name     = "Project-Readers"
      description      = "Readers for the project"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "Project-Readers"
    }
  }

  # Define role assignments
  role_assignments = {
    admin_role = {
      scope                = azurerm_resource_group.example.id
      role_definition_name = "Contributor"
      group_key            = "admins"
    }
    reader_role = {
      scope                = azurerm_resource_group.example.id
      role_definition_name = "Reader"
      group_key            = "readers"
    }
  }

  # Define group members
  group_members = {
    admin_user_1 = {
      group_key        = "admins"
      member_object_id = "user-object-id-1"
    }
    reader_user_1 = {
      group_key        = "readers"
      member_object_id = "user-object-id-2"
    }
  }
}
```

### AKS Example

```hcl
module "aks_azuread_groups" {
  source = "../../../../module/azure/azuread-groups"

  groups = {
    aks_admins = {
      display_name     = "AKS-Admin"
      description      = "Azure AD group for AKS cluster administrators"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "AKS-Admin"
    }
    aks_cluster_readers = {
      display_name     = "AKS-Cluster-Reader"
      description      = "Azure AD group for AKS cluster readers"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "AKS-Cluster-Reader"
    }
  }

  role_assignments = {
    aks_admin_role = {
      scope                = module.aks_cluster.cluster_id
      role_definition_name = "Azure Kubernetes Service Cluster Admin Role"
      group_key            = "aks_admins"
    }
    aks_reader_role = {
      scope                = module.aks_cluster.cluster_id
      role_definition_name = "Azure Kubernetes Service Cluster User Role"
      group_key            = "aks_cluster_readers"
    }
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| groups | Map of Azure AD groups to create | `map(object)` | `{}` | no |
| role_assignments | Map of role assignments for groups | `map(object)` | `{}` | no |
| group_members | Map of users to add to groups | `map(object)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| groups | Map of created Azure AD groups with their details |
| group_object_ids | Map of group keys to their object IDs |
| role_assignments | Map of created role assignments |

## Requirements

- Azure AD Provider (`hashicorp/azuread`)
- AzureRM Provider (`hashicorp/azurerm`)

## Permissions Required

The service principal or user running Terraform needs:

- **Azure AD**: `Group.ReadWrite.All` or `Directory.ReadWrite.All`
- **Azure RBAC**: `Microsoft.Authorization/roleAssignments/write` on target resources
