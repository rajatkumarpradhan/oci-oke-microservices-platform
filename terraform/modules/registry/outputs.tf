output "repository_id" {
  value       = oci_artifacts_container_repository.services.id
  description = "OCID of the container repository."
}

output "test_surface" {
  value = {
    private_repo = !oci_artifacts_container_repository.services.is_public
    immutable    = oci_artifacts_container_repository.services.is_immutable
  }
  description = "Literal settings exposed for offline architecture tests."
}
