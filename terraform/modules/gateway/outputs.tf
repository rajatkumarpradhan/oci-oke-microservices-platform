output "gateway_id" {
  value       = oci_apigateway_gateway.platform.id
  description = "OCID of the API gateway."
}

output "deployment_id" {
  value       = oci_apigateway_deployment.api.id
  description = "OCID of the API deployment."
}

output "hostname" {
  value       = oci_apigateway_gateway.platform.hostname
  description = "Gateway hostname."
}

output "test_surface" {
  value = {
    endpoint_type = oci_apigateway_gateway.platform.endpoint_type
    route_count   = length(oci_apigateway_deployment.api.specification[0].routes)
    rate_limit    = oci_apigateway_deployment.api.specification[0].request_policies[0].rate_limiting[0].rate_in_requests_per_second
    rate_key      = oci_apigateway_deployment.api.specification[0].request_policies[0].rate_limiting[0].rate_key
    deployment_gw = oci_apigateway_deployment.api.gateway_id
    gateway_id    = oci_apigateway_gateway.platform.id
  }
  description = "Literal settings exposed for offline architecture tests."
}
