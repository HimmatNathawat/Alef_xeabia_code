# Accept Fortinet Marketplace Terms
resource "azurerm_marketplace_agreement" "fortinet" {
  publisher = var.custom_plan_publisher
  offer     = var.custom_plan_product != "" ? var.custom_plan_product : var.marketplace_offer
  plan      = var.custom_plan_name != "" ? var.custom_plan_name : var.image_sku

  lifecycle {
    prevent_destroy = true
  }
}

# External Network Interface (Public)
resource "azurerm_network_interface" "external" {
  count               = var.instance_count
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-ext-nic-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "external"
    subnet_id                     = var.external_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.external_private_ips[count.index]
    public_ip_address_id          = var.enable_external_public_ips ? azurerm_public_ip.firewall[count.index].id : null
  }

  accelerated_networking_enabled = var.accelerated_networking
  ip_forwarding_enabled          = true

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Internal Network Interface (Private)
resource "azurerm_network_interface" "internal" {

  count               = var.instance_count
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-int-nic-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.internal_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.internal_private_ips[count.index]
  }

  accelerated_networking_enabled = var.accelerated_networking
  ip_forwarding_enabled          = true

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# HA Network Interface (Heartbeat)
resource "azurerm_network_interface" "ha" {
  count               = var.instance_count
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-ha-nic-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ha"
    subnet_id                     = var.ha_subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.ha_private_ips[count.index]
  }

  accelerated_networking_enabled = var.accelerated_networking
  ip_forwarding_enabled          = true

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# HA Management Network Interface (Mandatory for Azure Portal)
resource "azurerm_network_interface" "ha_management" {
  count               = var.instance_count
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-ha-mgmt-nic-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ha-management"
    subnet_id                     = var.ha_management_subnet_id
    private_ip_address_allocation = var.ha_management_private_ips != null && length(var.ha_management_private_ips) > count.index ? "Static" : "Dynamic"
    private_ip_address            = var.ha_management_private_ips != null && length(var.ha_management_private_ips) > count.index ? var.ha_management_private_ips[count.index] : null
    public_ip_address_id          = var.enable_management_public_ips ? (count.index == 0 ? azurerm_public_ip.management_a[0].id : azurerm_public_ip.management_b[0].id) : null
  }

  accelerated_networking_enabled = var.accelerated_networking
  ip_forwarding_enabled          = true

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}



# Public IPs for External Interfaces (Conditional)
resource "azurerm_public_ip" "firewall" {
  count               = var.enable_external_public_ips ? var.instance_count : 0
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-pip-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.enable_availability_zones ? [var.availability_zones[count.index % length(var.availability_zones)]] : null

  # DDoS Protection (inherited from VNet)
  ddos_protection_mode = "VirtualNetworkInherited"

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

# Management Public IPs for FortiGate A and B
resource "azurerm_public_ip" "management_a" {
  count               = var.enable_management_public_ips ? 1 : 0
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-mgmt-a-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.enable_availability_zones ? [var.availability_zones[0]] : null

  # DDoS Protection (inherited from VNet)
  ddos_protection_mode = "VirtualNetworkInherited"

  tags = merge(var.tags, {
    Purpose = "fortigate-management"
    Instance = "A"
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

resource "azurerm_public_ip" "management_b" {
  count               = var.enable_management_public_ips ? 1 : 0
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-mgmt-b-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.enable_availability_zones ? [var.availability_zones[1]] : null

  # DDoS Protection (inherited from VNet)
  ddos_protection_mode = "VirtualNetworkInherited"

  tags = merge(var.tags, {
    Purpose = "fortigate-management"
    Instance = "B"
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Fortinet Firewall VMs
resource "azurerm_linux_virtual_machine" "firewall" {
  count               = var.instance_count
  name                = "${var.name_prefix}-${var.fortigate_name_prefix}-${count.index + 1}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username
  zone                = var.enable_availability_zones ? var.availability_zones[count.index % length(var.availability_zones)] : null

  network_interface_ids = [
    azurerm_network_interface.external[count.index].id,
    azurerm_network_interface.internal[count.index].id,
    azurerm_network_interface.ha[count.index].id,
    azurerm_network_interface.ha_management[count.index].id
  ]

  admin_password = var.admin_password
  disable_password_authentication = false

  plan {
    name      = var.custom_plan_name != "" ? var.custom_plan_name : var.image_sku
    product   = var.custom_plan_product != "" ? var.custom_plan_product : var.marketplace_offer
    publisher = var.custom_plan_publisher
  }

  source_image_reference {
    publisher = var.custom_plan_publisher
    offer     = var.custom_plan_product != "" ? var.custom_plan_product : var.marketplace_offer
    sku       = var.custom_plan_name != "" ? var.custom_plan_name : var.image_sku
    version   = var.image_version
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Boot Diagnostics Configuration (Managed Storage)
  dynamic "boot_diagnostics" {
    for_each = var.enable_boot_diagnostics ? [1] : []
    content {
      storage_account_uri = var.boot_diagnostics_storage_account != "" ? var.boot_diagnostics_storage_account : null
    }
  }

  # System Assigned Identity
  dynamic "identity" {
    for_each = var.enable_system_assigned_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }


  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"], custom_data]
  }
}

# External Load Balancer (ELB) for Active-Passive Configuration
resource "azurerm_lb" "external" {
  name                = "${var.name_prefix}-fw-elb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "external-frontend"
    public_ip_address_id          = azurerm_public_ip.elb_frontend.id
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Internal Load Balancer (ILB) for Active-Passive Configuration
resource "azurerm_lb" "internal" {
  name                = "${var.name_prefix}-fw-ilb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "internal-frontend"
    private_ip_address            = var.internal_lb_frontend_ip
    private_ip_address_allocation = "Static"
    subnet_id                     = var.internal_subnet_id
  }

  tags = var.tags
  lifecycle {
      prevent_destroy = false
      ignore_changes  = [tags["Created"]]
    }
}

# Public IP for External Load Balancer Frontend (ELB)
resource "azurerm_public_ip" "elb_frontend" {
  name                = "${var.name_prefix}-fw-elb-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.enable_availability_zones ? var.availability_zones : null

  # DDoS Protection (inherited from VNet)
  ddos_protection_mode = "VirtualNetworkInherited"

  tags = var.tags

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [tags["Created"]]
  }
}

# Backend Address Pool for External Load Balancer
resource "azurerm_lb_backend_address_pool" "external" {
  name            = "${var.name_prefix}-fw-elb-pool"
  loadbalancer_id = azurerm_lb.external.id

  lifecycle {
    prevent_destroy = true
  }
}

# Backend Address Pool for External Load Balancer for VPN Tunnel
resource "azurerm_lb_backend_address_pool" "externalVPN" {
  name            = "${var.name_prefix}-VPN"
  loadbalancer_id = azurerm_lb.external.id

  lifecycle {
    prevent_destroy = true
  }
}


# Backend Address Pool for Internal Load Balancer
resource "azurerm_lb_backend_address_pool" "internal" {
  name            = "${var.name_prefix}-fw-ilb-pool"
  loadbalancer_id = azurerm_lb.internal.id

  lifecycle {
    prevent_destroy = true
  }
}

# Health Probe for External Load Balancer
resource "azurerm_lb_probe" "external" {
  name            = "${var.name_prefix}-fw-elb-probe"
  loadbalancer_id = azurerm_lb.external.id
  port            = var.lb_health_probe_port
  protocol        = var.lb_health_probe_protocol
  interval_in_seconds = var.lb_health_probe_interval
  number_of_probes    = var.lb_health_probe_unhealthy_threshold

  lifecycle {
    prevent_destroy = true
  }
}

# Health Probe for Internal Load Balancer
resource "azurerm_lb_probe" "internal" {
  name            = "${var.name_prefix}-fw-ilb-probe"
  loadbalancer_id = azurerm_lb.internal.id
  port            = var.lb_health_probe_port
  protocol        = var.lb_health_probe_protocol
  interval_in_seconds = var.lb_health_probe_interval
  number_of_probes    = var.lb_health_probe_unhealthy_threshold

  lifecycle {
    prevent_destroy = true
  }
}

# Dynamic Load Balancer Rules for External Load Balancer
resource "azurerm_lb_rule" "external" {
  for_each = { for idx, port in var.lb_ports : port.name => port }
  
  name                           = "${var.name_prefix}-fw-elb-${each.value.name}"
  loadbalancer_id                = azurerm_lb.external.id
  frontend_ip_configuration_name = "external-frontend"
  #backend_address_pool_ids       = [azurerm_lb_backend_address_pool.external.id]
    backend_address_pool_ids = (
    each.value.name == "vpn-ike" || each.value.name == "vpn-nat-t"
    ? [azurerm_lb_backend_address_pool.externalVPN.id]
    : [azurerm_lb_backend_address_pool.external.id])
  
  probe_id                       = azurerm_lb_probe.external.id
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  protocol                       = each.value.protocol
  disable_outbound_snat          = true
  load_distribution              = each.value.name == "udp-10551" ? "SourceIP" : "Default"

  lifecycle {
    prevent_destroy = true
  }
}

# Dynamic Load Balancer Rules for Internal Load Balancer - Removed - managed outside Terraform

# Generic Internal Load Balancer Rule (catch-all for protocol "All")
resource "azurerm_lb_rule" "internal_generic" {
  count = var.create_internal_generic_rule ? 1 : 0
  
  name                           = "internal"
  loadbalancer_id                = azurerm_lb.internal.id
  frontend_ip_configuration_name = "internal-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.internal.id]
  probe_id                       = azurerm_lb_probe.internal.id
  frontend_port                  = 0
  backend_port                   = 0
  protocol                       = "All"
  disable_outbound_snat          = true
  load_distribution              = "SourceIP"
  idle_timeout_in_minutes        = 5

  lifecycle {
    prevent_destroy = true
  }
}
# Network Interface Backend Address Pool Association - External Load Balancer
resource "azurerm_network_interface_backend_address_pool_association" "externalVPN" {
  #count                   = var.instance_count  # Always add both firewalls to backend pool
  network_interface_id    = azurerm_network_interface.external[0].id
  ip_configuration_name   = "external"
  backend_address_pool_id = azurerm_lb_backend_address_pool.externalVPN.id

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "external" {
  count                   = var.instance_count  # Always add both firewalls to backend pool
  network_interface_id    = azurerm_network_interface.external[count.index].id
  ip_configuration_name   = "external"
  backend_address_pool_id = azurerm_lb_backend_address_pool.external.id

  lifecycle {
    prevent_destroy = true
  }
}

# Network Interface Backend Address Pool Association - Internal Load Balancer
resource "azurerm_network_interface_backend_address_pool_association" "internal" {
  count                   = var.instance_count  # Always add both firewalls to backend pool
  network_interface_id    = azurerm_network_interface.internal[count.index].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.internal.id

  lifecycle {
    prevent_destroy = true
  }
}

# User Defined Routes (UDR) for traffic steering through FortiGate
resource "azurerm_route_table" "external_route_table" {
  name                = "${var.name_prefix}-fw-ext-rt"
  location            = var.location
  resource_group_name = var.resource_group_name

  route {
    name                   = "default-to-fortigate"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.internal_private_ips[var.primary_firewall_index]
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

resource "azurerm_route_table" "internal_route_table" {
  name                = "${var.name_prefix}-fw-int-rt"
  location            = var.location
  resource_group_name = var.resource_group_name

  route {
    name                   = "internet-to-fortigate"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.internal_lb_frontend_ip != "" ? var.internal_lb_frontend_ip : var.internal_private_ips[var.primary_firewall_index]
  }

  route {
    name                   = "virtual_network"
    address_prefix         = "10.205.0.0/21"
    next_hop_type          = "VnetLocal"
  }

  route {
    name                   = "test-1"
    address_prefix         = "10.205.0.0/24"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.internal_lb_frontend_ip != "" ? var.internal_lb_frontend_ip : var.internal_private_ips[var.primary_firewall_index]
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Route Table Associations - Removed - managed outside Terraform


