resource "oci_kms_vault" "platform" {
  compartment_id = var.compartment_ocid
  display_name   = "platform-vault"
  vault_type     = var.vault_type
}

resource "oci_kms_key" "platform" {
  compartment_id      = var.compartment_ocid
  display_name        = "platform-master-key"
  management_endpoint = oci_kms_vault.platform.management_endpoint

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  protection_mode = "SOFTWARE"
}

resource "oci_vault_secret" "registry_credentials" {
  compartment_id = var.compartment_ocid
  vault_id       = oci_kms_vault.platform.id
  key_id         = oci_kms_key.platform.id
  secret_name    = var.secret_name
  description    = "Registry credentials consumed by the platform services"

  secret_content {
    content_type = "BASE64"
    content      = base64encode(var.secret_value)
  }
}
