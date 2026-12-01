resource "oci_containerengine_cluster" "platform" {
  compartment_id     = var.compartment_ocid
  vcn_id             = var.vcn_id
  name               = "microservices-platform"
  kubernetes_version = var.kubernetes_version
  type               = "ENHANCED_CLUSTER"

  endpoint_config {
    is_public_ip_enabled = false
    subnet_id            = var.api_subnet_id
  }

  options {
    service_lb_subnet_ids = [var.lb_subnet_id]

    add_ons {
      is_kubernetes_dashboard_enabled = false
      is_tiller_enabled               = false
    }

    kubernetes_network_config {
      pods_cidr     = "10.244.0.0/16"
      services_cidr = "10.96.0.0/16"
    }
  }
}

resource "oci_containerengine_node_pool" "workers" {
  compartment_id     = var.compartment_ocid
  cluster_id         = oci_containerengine_cluster.platform.id
  name               = "platform-workers"
  kubernetes_version = var.kubernetes_version
  node_shape         = var.node_shape

  node_shape_config {
    ocpus         = var.node_ocpus
    memory_in_gbs = var.node_memory_gb
  }

  node_config_details {
    size = var.node_pool_size

    placement_configs {
      availability_domain = "AD-1"
      subnet_id           = var.nodes_subnet_id
    }
  }

  node_source_details {
    source_type             = "IMAGE"
    image_id                = var.image_ocid
    boot_volume_size_in_gbs = 60
  }

  ssh_public_key = ""
}
