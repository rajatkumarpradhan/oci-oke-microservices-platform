variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the network resources."
}

variable "vcn_cidr" {
  type        = string
  default     = "10.20.0.0/16"
  description = "VCN CIDR block."
}

variable "nodes_cidr" {
  type        = string
  default     = "10.20.10.0/24"
  description = "Private subnet CIDR for OKE worker nodes."
}

variable "lb_cidr" {
  type        = string
  default     = "10.20.20.0/24"
  description = "Public subnet CIDR for load balancers."
}

variable "api_cidr" {
  type        = string
  default     = "10.20.30.0/24"
  description = "Private subnet CIDR for the cluster API endpoint."
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
