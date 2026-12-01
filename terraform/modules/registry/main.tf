resource "oci_artifacts_container_repository" "services" {
  compartment_id = var.compartment_ocid
  display_name   = var.repository_name
  is_public      = var.is_public
  is_immutable   = var.is_immutable

  readme {
    content = "Platform service images. Pushed by CI; pulled by the OKE node pool."
    format  = "TEXT_MARKDOWN"
  }
}
