# Require Multiple Tags Policy Module
# This module creates a custom policy definition and assignment for requiring multiple specific tags

# Custom Policy Definition for Multiple Required Tags
resource "azurerm_policy_definition" "required_multiple_tags" {
  name                = var.policy_definition_name
  management_group_id = var.management_group_id
  mode                = "All"
  
  display_name = var.policy_display_name
  description  = var.policy_description
  
  policy_type = "Custom"
  
  metadata = jsonencode({
    "version" = "1.0.0"
    "category" = "Tags"
  })
  
  parameters = jsonencode({
    "purposeTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Purpose Tag Name"
        "description" = "Name of the Purpose tag"
      }
      "defaultValue" = var.purpose_tag_name
    },
    "ownerTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Owner Tag Name"
        "description" = "Name of the Owner tag"
      }
      "defaultValue" = var.owner_tag_name
    },
    "buildTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Build Tag Name"
        "description" = "Name of the Build tag"
      }
      "defaultValue" = var.build_tag_name
    },
    "environmentTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Environment Tag Name"
        "description" = "Name of the Environment tag"
      }
      "defaultValue" = var.environment_tag_name
    },
    "dataTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Data Tag Name"
        "description" = "Name of the Data tag"
      }
      "defaultValue" = var.data_tag_name
    },
    "crownJewelTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "CrownJewel Tag Name"
        "description" = "Name of the CrownJewel tag"
      }
      "defaultValue" = var.crown_jewel_tag_name
    },
    "biaTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "BIA Tag Name"
        "description" = "Name of the BIA tag"
      }
      "defaultValue" = var.bia_tag_name
    },
    "createdTag" = {
      "type" = "String"
      "metadata" = {
        "displayName" = "Created Tag Name"
        "description" = "Name of the Created tag"
      }
      "defaultValue" = var.created_tag_name
    }
  })
  
  policy_rule = jsonencode({
    "if" = {
      "not" = {
        "allOf" = [
          {
            "field" = "[concat('tags[', parameters('purposeTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('ownerTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('buildTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('environmentTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('dataTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('crownJewelTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('biaTag'), ']')]",
            "exists" = true
          },
          {
            "field" = "[concat('tags[', parameters('createdTag'), ']')]",
            "exists" = true
          }
        ]
      }
    },
    "then" = {
      "effect" = "deny"
    }
  })

  lifecycle {
    prevent_destroy = true
  }
}

# Management Group Policy Assignment
resource "azurerm_management_group_policy_assignment" "required_multiple_tags" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = azurerm_policy_definition.required_multiple_tags.id
  display_name         = var.assignment_display_name
  description          = var.assignment_description
  not_scopes           = var.not_scopes
  
  # Resource selector to exclude specific resource types
  dynamic "resource_selectors" {
    for_each = length(var.excluded_resource_types) > 0 ? [1] : []
    content {
      name = "excludeResourceTypes"
      selectors {
        kind   = "resourceType"
        not_in = var.excluded_resource_types
      }
    }
  }
  
  parameters = jsonencode({
    "purposeTag" = {
      "value" = var.purpose_tag_name
    },
    "ownerTag" = {
      "value" = var.owner_tag_name
    },
    "buildTag" = {
      "value" = var.build_tag_name
    },
    "environmentTag" = {
      "value" = var.environment_tag_name
    },
    "dataTag" = {
      "value" = var.data_tag_name
    },
    "crownJewelTag" = {
      "value" = var.crown_jewel_tag_name
    },
    "biaTag" = {
      "value" = var.bia_tag_name
    },
    "createdTag" = {
      "value" = var.created_tag_name
    }
  })

  lifecycle {
    prevent_destroy = true
  }
}
