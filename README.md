# tfmodule-alicloud-kubernetes

Terraform module for deploying and managing Alibaba Cloud Container Service for Kubernetes (ACK) with multiple node pools support.

## Features

- **Managed Kubernetes Cluster**: Deploy ACK managed clusters with configurable specifications (Standard/Professional)
- **Multiple Node Pools**: Support for multiple node pools with independent configurations
- **Flexible Billing**: Support for both PostPaid and PrePaid billing models with auto-renewal options
- **Auto-Scaling**: Built-in auto-scaling support for PostPaid node pools
- **Dual Authentication**: Support for both SSH key and password authentication
- **Network Flexibility**: Support for Terway CNI with dedicated pod VSwitches
- **Maintenance Window**: Configurable maintenance windows for cluster upgrades
- **Auto-Upgrade**: Automatic cluster version upgrades through stable, rapid, or patch channels
- **Audit Logging**: Built-in audit log support for compliance requirements
- **Security**: Deletion protection and security group integration
- **Customizable Addons**: Support for various cluster addons (monitoring, logging, ingress, etc.)
- **Data Disks**: Optional data disk configuration per node pool

## Usage

### Basic Example - Single PostPaid Node Pool with Autoscaling

```hcl
module "ack_cluster" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-kubernetes"

  # Cluster Configuration
  cluster_name    = "my-production-cluster"
  cluster_version = "1.30.1-aliyun.1"
  
  # Network Configuration
  vpc_id              = "vpc-xxxxxxxxxxxxx"
  pod_cidr            = "172.20.0.0/16"
  service_cidr        = "172.21.0.0/20"
  
  # API Server Configuration
  api_server_enabled       = true
  api_server_access_cidrs  = ["0.0.0.0/0"]
  
  # Addons
  cluster_addons = [
    {
      name   = "terway-eniip"
      config = ""
    },
    {
      name   = "csi-plugin"
      config = ""
    },
    {
      name   = "csi-provisioner"
      config = ""
    }
  ]

  # Node Pool Configuration
  node_pools = [
    {
      name                          = "default-pool"
      vswitch_ids                   = ["vsw-xxxxx1", "vsw-xxxxx2", "vsw-xxxxx3"]
      instance_types                = ["ecs.g6.large", "ecs.c6.large"]
      system_disk_category          = "cloud_essd"
      system_disk_size              = 120
      system_disk_performance_level = "PL0"
      instance_charge_type          = "PostPaid"
      key_name                      = "my-ssh-key"
      desired_size                  = 3
      min_size                      = 2
      max_size                      = 10
      enable_autoscaling            = true
      data_disks = [
        {
          category  = "cloud_essd"
          size      = 200
          encrypted = true
        }
      ]
    }
  ]

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### Example PrePaid Node Pool (Fixed Size)

```hcl
module "ack_prepaid" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-kubernetes"

  cluster_name    = "prepaid-cluster"
  cluster_version = "1.30.1-aliyun.1"
  vpc_id          = "vpc-xxxxxxxxxxxxx"
  pod_cidr        = "172.20.0.0/16"
  service_cidr    = "172.21.0.0/20"
  
  api_server_enabled      = true
  api_server_access_cidrs = ["10.0.0.0/8"]

  cluster_addons = [
    {
      name   = "terway-eniip"
      config = ""
    },
    {
      name   = "csi-plugin"
      config = ""
    },
    {
      name   = "csi-provisioner"
      config = ""
    }
  ]

  node_pools = [
    {
      name                          = "prepaid-fixed-pool"
      vswitch_ids                   = ["vsw-xxxxx1", "vsw-xxxxx2"]
      instance_types                = ["ecs.g6.2xlarge"]
      system_disk_category          = "cloud_essd"
      system_disk_size              = 120
      system_disk_performance_level = "PL1"
      image_type                    = "AliyunLinux3"
      runtime_name                  = "containerd"
      
      # PrePaid Configuration
      instance_charge_type          = "PrePaid"
      period                        = 12
      period_unit                   = "Month"
      auto_renew                    = true
      auto_renew_period             = 12
      
      # Authentication
      key_name                      = "production-key"
      
      # Fixed Node Count (REQUIRED for PrePaid)
      desired_size                  = 5
      
      # Data Disks
      data_disks = [
        {
          category  = "cloud_essd"
          size      = 500
          encrypted = true
        }
      ]
    }
  ]

  tags = {
    Environment = "production"
    ChargeType  = "prepaid"
    Project     = "core-banking"
  }
}
```

### Example PostPaid Fixed Size (No Autoscaling)

```hcl
module "ack_postpaid_fixed" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-kubernetes"

  cluster_name    = "postpaid-fixed-cluster"
  cluster_version = "1.30.1-aliyun.1"
  vpc_id          = "vpc-xxxxxxxxxxxxx"
  pod_cidr        = "172.20.0.0/16"
  service_cidr    = "172.21.0.0/20"
  
  api_server_enabled      = true
  api_server_access_cidrs = ["0.0.0.0/0"]

  cluster_addons = [
    {
      name   = "terway-eniip"
      config = ""
    },
    {
      name   = "csi-plugin"
      config = ""
    },
    {
      name   = "csi-provisioner"
      config = ""
    }
  ]

  node_pools = [
    {
      name                          = "fixed-postpaid-pool"
      vswitch_ids                   = ["vsw-xxxxx1", "vsw-xxxxx2"]
      instance_types                = ["ecs.g6.large"]
      system_disk_category          = "cloud_essd"
      system_disk_size              = 120
      system_disk_performance_level = "PL0"
      instance_charge_type          = "PostPaid"
      key_name                      = "dev-key"
      desired_size                  = 5
      min_size                      = 5  # Same as desired_size
      max_size                      = 5  # Same as desired_size
      enable_autoscaling            = false  # Explicitly disable
      data_disks                    = []
    }
  ]

}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | Name of the ACK cluster | `string` | n/a | yes |
| cluster_spec | The cluster specification. Options: ack.standard, ack.pro.small | `string` | n/a | yes |
| ack_version | Kubernetes version (e.g., 1.28.3-aliyun.1) | `string` | n/a | yes |
| timezone | Cluster timezone (e.g., Asia/Shanghai) | `string` | `"Asia/Shanghai"` | no |
| deletion_protection | Whether to enable deletion protection | `bool` | `true` | no |
| proxy_mode | Proxy mode for kube-proxy. Options: iptables, ipvs | `string` | `"ipvs"` | no |
| slb_internet_enabled | Whether to create an internet-facing SLB | `bool` | `true` | no |
| security_group_id | Security group ID for the cluster | `string` | n/a | yes |
| control_plane_log_ttl | Control plane log retention period in days | `string` | `"30"` | no |
| auto_upgrade_enabled | Whether to enable automatic cluster upgrades | `bool` | `true` | no |
| auto_upgrade_channel | Auto upgrade channel. Options: stable, rapid, patch | `string` | `"stable"` | no |
| maintenance_enabled | Whether to enable maintenance window | `bool` | `true` | no |
| maintenance_duration | Maintenance window duration (e.g., 3h, 4h) | `string` | `"3h"` | no |
| maintenance_weekly_period | Maintenance weekly period. Options: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday | `string` | `"Monday"` | no |
| maintenance_time | Maintenance start time in UTC (e.g., 03:00:00Z) | `string` | n/a | yes |
| audit_log_enabled | Whether to enable audit logging | `bool` | `true` | no |
| service_cidr | Service CIDR for the cluster (e.g., 172.16.0.0/16) | `string` | n/a | yes |
| vswitch_ids | VSwitch IDs for the cluster control plane | `list(string)` | n/a | yes |
| pod_vswitch_ids | VSwitch IDs for pods (Terway network plugin) | `list(string)` | n/a | yes |
| cluster_addons | List of cluster addons with name and config | `list(object)` | n/a | yes |
| node_pools | List of node pools to create. Each node pool can have different configurations | `list(object)` | `[]` | no |

### Node Pool Object Structure

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Node pool name | `string` | n/a | yes |
| vswitch_ids | VSwitch IDs for the node pool | `list(string)` | n/a | yes |
| instance_types | ECS instance types for the node pool | `list(string)` | n/a | yes |
| system_disk_category | System disk category. Options: cloud_efficiency, cloud_ssd, cloud_essd | `string` | n/a | yes |
| system_disk_size | System disk size in GB | `number` | n/a | yes |
| system_disk_performance_level | ESSD performance level. Options: PL0, PL1, PL2, PL3 | `string` | `"null"` | no |
| image_type | Operating system image type | `string` | `"AliyunLinux3"` | no |
| runtime_name | Container runtime. Options: docker, containerd | `string` | `"containerd"` | no |
| instance_charge_type | Billing method. Options: PostPaid, PrePaid | `string` | `"PostPaid"` | no |
| period | Subscription period (required for PrePaid) | `number` | `1` | no |
| period_unit | Period unit. Options: Month, Year | `string` | `"Month"` | no |
| auto_renew | Enable auto-renewal for PrePaid instances | `bool` | `false` | no |
| auto_renew_period | Auto-renewal period | `number` | `1` | no |
| password | Node login password (conflicts with key_name) | `string` | `null` | no |
| key_name | SSH key pair name (conflicts with password) | `string` | `null` | no |
| min_size | Minimum number of nodes | `number` | n/a | no |
| max_size | Maximum number of nodes | `number` | n/a | no |
| desired_size | Desired number of nodes | `number` | `null` | no |
| enable_autoscaling | Enable auto-scaling (PostPaid only) | `bool` | `null` | no |
| data_disks | List of data disk configurations | `list(object)` | `[]` | no |

### Data Disk Object Structure

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| category | Disk category. Options: cloud_efficiency, cloud_ssd, cloud_essd | `string` | n/a | yes |
| size | Disk size in GB | `number` | n/a | yes |
| encrypted | Enable disk encryption | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_id | The ID of the ACK cluster |
| cluster_name | The name of the ACK cluster |
| cluster_version | The Kubernetes version of the cluster |
| cluster_security_group_id | The security group ID of the cluster |
| node_pool_ids | Map of node pool names to their IDs |
| node_pool_names | List of all node pool names |
| node_pool_details | Detailed information about all node pools including ID, name, instance types, and scaling configuration |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| alicloud | >= 1.232.0 |

## Changelog

See [CHANGELOG.md](./CHANGELOG.md) for version history and changes.