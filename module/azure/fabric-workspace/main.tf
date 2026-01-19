terraform {
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "~> 1.6"
    }
  }
}

data "fabric_capacity" "fabric_capacity" {
  display_name = var.capacity_display_name
}

resource "fabric_workspace" "workspace" {
  display_name = var.workspace_name
  description  = var.description
  capacity_id  = data.fabric_capacity.fabric_capacity.id
}

