# Cluster Configuration Variables
variable "cluster_name" {
  type        = string
  description = "Name of the ACK cluster"
}

variable "cluster_spec" {
  type        = string
  description = "The cluster specification. Options: ack.standard, ack.pro.small"
}

variable "ack_version" {
  type        = string
  description = "Kubernetes version (e.g., 1.28.3-aliyun.1)"
}

variable "timezone" {
  type        = string
  description = "Cluster timezone (e.g., Asia/Shanghai)"
  default     = "Asia/Shanghai"
}

variable "deletion_protection" {
  type        = bool
  description = "Whether to enable deletion protection"
  default     = true
}

variable "proxy_mode" {
  type        = string
  description = "Proxy mode for kube-proxy. Options: iptables, ipvs"
  default     = "ipvs"
}

variable "slb_internet_enabled" {
  type        = bool
  description = "Whether to create an internet-facing SLB"
  default     = true
}

variable "security_group_id" {
  type        = string
  description = "Security group ID for the cluster"
}

variable "control_plane_log_ttl" {
  type        = string
  description = "Control plane log retention period in days"
  default     = "30"
}

# Auto Upgrade Configuration
variable "auto_upgrade_enabled" {
  type        = bool
  description = "Whether to enable automatic cluster upgrades"
  default     = true
}

variable "auto_upgrade_channel" {
  type        = string
  description = "Auto upgrade channel. Options: stable, rapid, patch"
  default     = "stable"
}

# Maintenance Window Configuration
variable "maintenance_enabled" {
  type        = bool
  description = "Whether to enable maintenance window"
  default     = true
}

variable "maintenance_duration" {
  type        = string
  description = "Maintenance window duration (e.g., 3h, 4h)"
  default     = "3h"
}

variable "maintenance_weekly_period" {
  type        = string
  description = "Maintenance weekly period. Options: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday"
  default     = "Monday"
}

variable "maintenance_time" {
  type        = string
  description = "Maintenance start time in UTC (e.g., 03:00:00Z)"
}

# Audit Log Configuration
variable "audit_log_enabled" {
  type        = bool
  description = "Whether to enable audit logging"
  default     = true
}

# Network Configuration
variable "service_cidr" {
  type        = string
  description = "Service CIDR for the cluster (e.g., 172.16.0.0/16)"
}

variable "vswitch_ids" {
  type        = list(string)
  description = "VSwitch IDs for the cluster control plane"
}

variable "pod_vswitch_ids" {
  type        = list(string)
  description = "VSwitch IDs for pods (Terway network plugin)"
}

# Cluster Addons Configuration
variable "cluster_addons" {
  type = list(object({
    name   = string
    config = string
  }))
  description = "List of cluster addons with name and config"
}

# Node Pools Configuration
variable "node_pools" {
  type = list(object({
    name                          = string
    vswitch_ids                   = list(string)
    instance_types                = list(string)
    system_disk_category          = string
    system_disk_size              = number
    system_disk_performance_level = optional(string, "null")
    image_type                    = optional(string, "AliyunLinux3")
    runtime_name                  = optional(string, "containerd")
    instance_charge_type          = optional(string, "PostPaid")
    period                        = optional(number, 1)
    period_unit                   = optional(string, "Month")
    auto_renew                    = optional(bool, false)
    auto_renew_period             = optional(number, 1)
    password                      = optional(string, null)
    key_name                      = optional(string, null)
    min_size                      = optional(number, null)
    max_size                      = optional(number, null)
    desired_size                  = optional(number, null)
    enable_autoscaling            = optional(bool, null)
    data_disks = optional(list(object({
      category  = string
      size      = number
      encrypted = optional(bool, false)
    })), [])
  }))
  description = "List of node pools to create. Each node pool can have different configurations."
  default     = []
}
