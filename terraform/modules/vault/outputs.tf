output "vault_id" {
  value       = oci_kms_vault.platform.id
  description = "OCID of the KMS vault."
}

output "key_id" {
  value       = oci_kms_key.platform.id
  description = "OCID of the master encryption key."
}

output "secret_id" {
  value       = oci_vault_secret.registry_credentials.id
  description = "OCID of the stored secret."
}

output "test_surface" {
  value = {
    key_algorithm     = oci_kms_key.platform.key_shape[0].algorithm
    key_length        = oci_kms_key.platform.key_shape[0].length
    secret_encrypted  = oci_vault_secret.registry_credentials.key_id != ""
    content_base64    = oci_vault_secret.registry_credentials.secret_content[0].content_type == "BASE64"
    secret_key_link   = oci_vault_secret.registry_credentials.key_id
    key_id            = oci_kms_key.platform.id
    secret_vault_link = oci_vault_secret.registry_credentials.vault_id
    vault_id          = oci_kms_vault.platform.id
  }
  description = "Literal settings exposed for offline architecture tests."
}
