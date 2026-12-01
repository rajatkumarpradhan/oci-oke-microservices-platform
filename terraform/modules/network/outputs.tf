output "vcn_id" {
  value       = oci_core_vcn.platform.id
  description = "OCID of the platform VCN."
}

output "nodes_subnet_id" {
  value       = oci_core_subnet.nodes.id
  description = "OCID of the private nodes subnet."
}

output "api_subnet_id" {
  value       = oci_core_subnet.api.id
  description = "OCID of the private cluster-API subnet."
}

output "lb_subnet_id" {
  value       = oci_core_subnet.lb.id
  description = "OCID of the public load-balancer subnet."
}

output "nodes_nsg_id" {
  value       = oci_core_network_security_group.nodes.id
  description = "OCID of the nodes NSG."
}

output "test_surface" {
  value = {
    nodes_private       = oci_core_subnet.nodes.prohibit_public_ip_on_vnic
    api_private         = oci_core_subnet.api.prohibit_public_ip_on_vnic
    lb_public           = !oci_core_subnet.lb.prohibit_public_ip_on_vnic
    kubelet_ingress_min = oci_core_network_security_group_security_rule.nodes_api.tcp_options[0].destination_port_range[0].min
    nat_blocked         = oci_core_nat_gateway.egress.block_traffic
  }
  description = "Literal settings exposed for offline architecture tests."
}
