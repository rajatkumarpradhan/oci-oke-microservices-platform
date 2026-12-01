variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the repository."
}

variable "repository_name" {
  type        = string
  default     = "platform/order-worker"
  description = "OCIR repository name (namespace/path)."
}

variable "is_public" {
  type        = bool
  default     = false
  description = "Whether the repository is publicly readable."
}

variable "is_immutable" {
  type        = bool
  default     = true
  description = "Whether tags are immutable once pushed."
}
