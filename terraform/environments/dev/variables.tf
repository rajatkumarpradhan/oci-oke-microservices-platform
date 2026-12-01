variable "region" {
  type        = string
  default     = "ap-hyderabad-1"
  description = "OCI region for the provider."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns every resource in this stack. Pass via TF_VAR_compartment_ocid; never commit."
}

variable "node_image_ocid" {
  type        = string
  description = "OCID of the OKE worker node image. Pass via TF_VAR_node_image_ocid; never commit."
}

variable "platform_secret" {
  type        = string
  sensitive   = true
  description = "Platform credential payload for the vault. Sensitive; pass via environment, never commit."
}

variable "alarm_topic_ocid" {
  type        = string
  description = "ONS topic OCID for platform alarms (e.g. from oci-budget-guardrails). Pass via TF_VAR_alarm_topic_ocid; never commit."
}

variable "node_pool_size" {
  type        = number
  default     = 2
  description = "Worker node count."
}
