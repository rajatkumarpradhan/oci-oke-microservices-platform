output "cluster_id" {
  value       = module.oke.cluster_id
  description = "OCID of the OKE cluster."
}

output "gateway_hostname" {
  value       = module.gateway.hostname
  description = "Public API gateway hostname."
}

output "vault_id" {
  value       = module.vault.vault_id
  description = "OCID of the KMS vault."
}

output "alarm_id" {
  value       = module.observability.alarm_id
  description = "OCID of the node CPU alarm."
}
