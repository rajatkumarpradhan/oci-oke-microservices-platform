output "cluster_id" {
  value       = oci_containerengine_cluster.platform.id
  description = "OCID of the OKE cluster."
}

output "node_pool_id" {
  value       = oci_containerengine_node_pool.workers.id
  description = "OCID of the worker node pool."
}

output "cluster_endpoints" {
  value       = oci_containerengine_cluster.platform.endpoints
  description = "Cluster endpoint map (private only)."
}

output "test_surface" {
  value = {
    private_endpoint   = !oci_containerengine_cluster.platform.endpoint_config[0].is_public_ip_enabled
    enhanced           = oci_containerengine_cluster.platform.type == "ENHANCED_CLUSTER"
    dashboard_disabled = !oci_containerengine_cluster.platform.options[0].add_ons[0].is_kubernetes_dashboard_enabled
    node_pool_size     = oci_containerengine_node_pool.workers.node_config_details[0].size
    node_shape         = oci_containerengine_node_pool.workers.node_shape
    boot_volume_gb     = oci_containerengine_node_pool.workers.node_source_details[0].boot_volume_size_in_gbs
    node_ocpus         = oci_containerengine_node_pool.workers.node_shape_config[0].ocpus
    node_memory_gb     = oci_containerengine_node_pool.workers.node_shape_config[0].memory_in_gbs
    nodes_in_private   = one([for pc in one([for d in oci_containerengine_node_pool.workers.node_config_details : d]).placement_configs : pc.subnet_id])
    cluster_id         = oci_containerengine_cluster.platform.id
    node_pool_cluster  = oci_containerengine_node_pool.workers.cluster_id
  }
  description = "Literal settings exposed for offline architecture tests."
}
