variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the cluster."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID for the cluster."
}

variable "api_subnet_id" {
  type        = string
  description = "Private subnet OCID for the Kubernetes API endpoint."
}

variable "nodes_subnet_id" {
  type        = string
  description = "Private subnet OCID for worker nodes."
}

variable "lb_subnet_id" {
  type        = string
  description = "Public subnet OCID for service load balancers."
}

variable "kubernetes_version" {
  type        = string
  default     = "v1.32.1"
  description = "Kubernetes version for cluster and node pool."
}

variable "node_pool_size" {
  type        = number
  default     = 2
  description = "Number of worker nodes."

  validation {
    condition     = var.node_pool_size >= 1 && var.node_pool_size <= 10
    error_message = "node_pool_size must be between 1 and 10."
  }
}

variable "node_shape" {
  type        = string
  default     = "VM.Standard.A1.Flex"
  description = "Compute shape for worker nodes (Arm, Always Free eligible)."
}

variable "node_ocpus" {
  type        = number
  default     = 2
  description = "OCPUs per worker node."
}

variable "node_memory_gb" {
  type        = number
  default     = 12
  description = "Memory in GB per worker node."
}

variable "image_ocid" {
  type        = string
  description = "OCID of the OKE node image. Pass via variable; never commit."
}
