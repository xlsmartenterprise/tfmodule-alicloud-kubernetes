# Activate ACK service
data "alicloud_ack_service" "open" {
  enable = "On"
  type   = "propayasgo"
}

# Create ACK Cluster
resource "alicloud_cs_managed_kubernetes" "cluster" {
  name                  = var.cluster_name
  cluster_spec          = var.cluster_spec
  version               = var.ack_version
  ip_stack              = "ipv4"
  timezone              = var.timezone
  deletion_protection   = var.deletion_protection
  proxy_mode            = var.proxy_mode
  slb_internet_enabled  = var.slb_internet_enabled
  new_nat_gateway       = false
  security_group_id     = var.security_group_id
  control_plane_log_ttl = var.control_plane_log_ttl

  operation_policy {
    cluster_auto_upgrade {
      channel = var.auto_upgrade_channel
      enabled = var.auto_upgrade_enabled
    }
  }

  maintenance_window {
    duration         = var.maintenance_duration
    weekly_period    = var.maintenance_weekly_period
    enable           = var.maintenance_enabled
    maintenance_time = var.maintenance_time
  }

  audit_log_config {
    enabled = var.audit_log_enabled
  }

  service_cidr    = var.service_cidr
  vswitch_ids     = var.vswitch_ids
  pod_vswitch_ids = var.pod_vswitch_ids

  # Dynamically add addons
  dynamic "addons" {
    for_each = var.cluster_addons
    content {
      name   = addons.value.name
      config = addons.value.config != "" ? addons.value.config : null
    }
  }
}

# Create Multiple Node Pools
resource "alicloud_cs_kubernetes_node_pool" "node_pools" {
  for_each = { for pool in var.node_pools : pool.name => pool }

  cluster_id                    = alicloud_cs_managed_kubernetes.cluster.id
  node_pool_name                = each.value.name
  vswitch_ids                   = each.value.vswitch_ids
  instance_types                = each.value.instance_types
  system_disk_category          = each.value.system_disk_category
  system_disk_size              = each.value.system_disk_size
  system_disk_performance_level = each.value.system_disk_performance_level
  desired_size                  = each.value.desired_size
  image_type                    = each.value.image_type
  runtime_name                  = each.value.runtime_name
  instance_charge_type          = each.value.instance_charge_type
  password                      = each.value.key_name == null ? each.value.password : null
  key_name                      = each.value.key_name
  period                        = each.value.instance_charge_type == "PrePaid" ? each.value.period : null
  period_unit                   = each.value.instance_charge_type == "PrePaid" ? each.value.period_unit : null
  auto_renew                    = each.value.instance_charge_type == "PrePaid" ? each.value.auto_renew : null
  auto_renew_period             = each.value.instance_charge_type == "PrePaid" ? each.value.auto_renew_period : null

  # Optional data disks
  dynamic "data_disks" {
    for_each = each.value.data_disks
    content {
      category  = data_disks.value.category
      size      = data_disks.value.size
      encrypted = data_disks.value.encrypted
    }
  }

  # Scaling configuration
  # For PrePaid: min_size = max_size = desired_size (if provided), enable = false
  # For PostPaid: use provided min/max, enable based on enable_autoscaling flag
  scaling_config {
    min_size = each.value.instance_charge_type == "PrePaid" ? (
      each.value.desired_size != null ? each.value.desired_size : 0
      ) : (
      each.value.min_size != null ? each.value.min_size : 0
    )

    max_size = each.value.instance_charge_type == "PrePaid" ? (
      each.value.desired_size != null ? each.value.desired_size : 0
      ) : (
      each.value.max_size != null ? each.value.max_size : 1000
    )

    enable = each.value.instance_charge_type == "PrePaid" ? false : (
      each.value.enable_autoscaling != null ? each.value.enable_autoscaling : true
    )
  }

  depends_on = [alicloud_cs_managed_kubernetes.cluster]
}
