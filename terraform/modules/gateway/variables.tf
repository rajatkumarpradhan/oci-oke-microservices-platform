variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the gateway."
}

variable "subnet_id" {
  type        = string
  description = "Public subnet OCID for the gateway endpoint."
}

variable "endpoint_type" {
  type        = string
  default     = "PUBLIC"
  description = "Gateway endpoint type."

  validation {
    condition     = contains(["PUBLIC", "PRIVATE"], var.endpoint_type)
    error_message = "endpoint_type must be PUBLIC or PRIVATE."
  }
}

variable "rate_limit_per_second" {
  type        = number
  default     = 100
  description = "Maximum requests per second per client."

  validation {
    condition     = var.rate_limit_per_second > 0 && var.rate_limit_per_second <= 10000
    error_message = "rate_limit_per_second must be in (0, 10000]."
  }
}

variable "backend_url" {
  type        = string
  default     = "http://localhost:8080"
  description = "Backend URL for proxied routes (placeholder until services deploy)."
}
