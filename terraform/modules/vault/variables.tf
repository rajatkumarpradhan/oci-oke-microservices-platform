variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the vault."
}

variable "vault_type" {
  type        = string
  default     = "VIRTUAL_PRIVATE"
  description = "Vault type; VIRTUAL_PRIVATE isolates keys (billed), DEFAULT is shared."

  validation {
    condition     = contains(["DEFAULT", "VIRTUAL_PRIVATE"], var.vault_type)
    error_message = "vault_type must be DEFAULT or VIRTUAL_PRIVATE."
  }
}

variable "secret_value" {
  type        = string
  sensitive   = true
  description = "Platform credential payload to store. Sensitive; pass via environment, never commit."
}

variable "secret_name" {
  type        = string
  default     = "platform-registry-credentials"
  description = "Name of the stored secret."
}
