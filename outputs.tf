# Cluster Outputs
output "cluster_id" {
  description = "The ID of the ACK cluster"
  value       = alicloud_cs_managed_kubernetes.cluster.id
}

output "cluster_name" {
  description = "The name of the ACK cluster"
  value       = alicloud_cs_managed_kubernetes.cluster.name
}

output "cluster_version" {
  description = "The Kubernetes version of the cluster"
  value       = alicloud_cs_managed_kubernetes.cluster.version
}

output "cluster_security_group_id" {
  description = "The security group ID of the cluster"
  value       = alicloud_cs_managed_kubernetes.cluster.security_group_id
}

# Node Pool Outputs
output "node_pool_ids" {
  description = "Map of node pool names to their IDs"
  value       = { for k, v in alicloud_cs_kubernetes_node_pool.node_pools : k => v.id }
}

output "node_pool_names" {
  description = "List of all node pool names"
  value       = [for pool in alicloud_cs_kubernetes_node_pool.node_pools : pool.node_pool_name]
}

output "node_pool_details" {
  description = "Detailed information about all node pools"
  value = {
    for k, v in alicloud_cs_kubernetes_node_pool.node_pools : k => {
      id            = v.id
      name          = v.node_pool_name
      instance_types = v.instance_types
      min_size      = v.scaling_config[0].min_size
      max_size      = v.scaling_config[0].max_size
    }
  }
}