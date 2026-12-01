resource "oci_core_vcn" "platform" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = [var.vcn_cidr]
  display_name   = "oke-platform-vcn"
  dns_label      = "okeplatform"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_internet_gateway" "public" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "platform-igw"
  enabled        = true
}

resource "oci_core_nat_gateway" "egress" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "platform-nat"
  block_traffic  = false
}

data "oci_core_services" "all" {
}

resource "oci_core_service_gateway" "services" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "platform-sgw"

  services {
    service_id = one([for s in data.oci_core_services.all.services : s.id if s.name == "All Hyderabad Services In Oracle Services Network"])
  }
}

resource "oci_core_route_table" "private" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "private-egress"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.egress.id
  }

  route_rules {
    destination       = one([for s in data.oci_core_services.all.services : s.cidr_block if s.name == "All Hyderabad Services In Oracle Services Network"])
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.services.id
  }
}

resource "oci_core_route_table" "public" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "public-ingress"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.public.id
  }
}

resource "oci_core_subnet" "nodes" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.platform.id
  cidr_block                 = var.nodes_cidr
  display_name               = "oke-nodes-private"
  dns_label                  = "nodes"
  prohibit_public_ip_on_vnic = true
  prohibit_internet_ingress  = true
  route_table_id             = oci_core_route_table.private.id
  freeform_tags              = var.freeform_tags
}

resource "oci_core_subnet" "api" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.platform.id
  cidr_block                 = var.api_cidr
  display_name               = "oke-api-private"
  dns_label                  = "clusterapi"
  prohibit_public_ip_on_vnic = true
  prohibit_internet_ingress  = true
  route_table_id             = oci_core_route_table.private.id
  freeform_tags              = var.freeform_tags
}

resource "oci_core_subnet" "lb" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.platform.id
  cidr_block                 = var.lb_cidr
  display_name               = "oke-lb-public"
  dns_label                  = "lb"
  prohibit_public_ip_on_vnic = false
  route_table_id             = oci_core_route_table.public.id
  freeform_tags              = var.freeform_tags
}

resource "oci_core_network_security_group" "nodes" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.platform.id
  display_name   = "oke-nodes-nsg"
  freeform_tags  = var.freeform_tags
}

resource "oci_core_network_security_group_security_rule" "nodes_self" {
  network_security_group_id = oci_core_network_security_group.nodes.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = var.nodes_cidr
  source_type               = "CIDR_BLOCK"
  description               = "Node-to-node traffic inside the private subnet"
}

resource "oci_core_network_security_group_security_rule" "nodes_api" {
  network_security_group_id = oci_core_network_security_group.nodes.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = var.api_cidr
  source_type               = "CIDR_BLOCK"
  description               = "Cluster API to kubelet"

  tcp_options {
    destination_port_range {
      min = 10250
      max = 10250
    }
  }
}
