module "network" {
  source = "../../modules/network"

  compartment_ocid = var.compartment_ocid
  freeform_tags = {
    project = "oci-oke-microservices-platform"
    track   = "flagship"
  }
}

module "oke" {
  source = "../../modules/oke"

  compartment_ocid = var.compartment_ocid
  vcn_id           = module.network.vcn_id
  api_subnet_id    = module.network.api_subnet_id
  nodes_subnet_id  = module.network.nodes_subnet_id
  lb_subnet_id     = module.network.lb_subnet_id
  node_pool_size   = var.node_pool_size
  image_ocid       = var.node_image_ocid
}

module "registry" {
  source = "../../modules/registry"

  compartment_ocid = var.compartment_ocid
}

module "vault" {
  source = "../../modules/vault"

  compartment_ocid = var.compartment_ocid
  secret_value     = var.platform_secret
}

module "gateway" {
  source = "../../modules/gateway"

  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.lb_subnet_id
}

module "observability" {
  source = "../../modules/observability"

  compartment_ocid = var.compartment_ocid
  node_pool_id     = module.oke.node_pool_id
  alarm_topic_id   = var.alarm_topic_ocid
}
