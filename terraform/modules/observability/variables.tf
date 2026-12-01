variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns monitoring resources."
}

variable "node_pool_id" {
  type        = string
  description = "OCID of the OKE node pool to alarm on."
}

variable "alarm_topic_id" {
  type        = string
  description = "ONS topic OCID that receives alarm notifications."
}

variable "cpu_threshold" {
  type        = number
  default     = 85
  description = "CPU utilization percent that triggers the alarm."

  validation {
    condition     = var.cpu_threshold > 0 && var.cpu_threshold <= 100
    error_message = "cpu_threshold must be in (0, 100]."
  }
}

variable "is_enabled" {
  type        = bool
  default     = true
  description = "Whether the alarm is enabled."
}
