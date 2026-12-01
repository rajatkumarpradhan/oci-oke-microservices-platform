resource "oci_apigateway_gateway" "platform" {
  compartment_id = var.compartment_ocid
  subnet_id      = var.subnet_id
  display_name   = "platform-gateway"
  endpoint_type  = var.endpoint_type
}

resource "oci_apigateway_deployment" "api" {
  compartment_id = var.compartment_ocid
  gateway_id     = oci_apigateway_gateway.platform.id
  display_name   = "platform-api"
  path_prefix    = "/api"

  specification {
    request_policies {
      rate_limiting {
        rate_in_requests_per_second = var.rate_limit_per_second
        rate_key                    = "CLIENT_IP"
      }
    }

    routes {
      path    = "/health"
      methods = ["GET"]

      backend {
        type   = "STOCK_RESPONSE_BACKEND"
        body   = "{\"status\": \"ok\"}"
        status = 200
        headers {
          name  = "Content-Type"
          value = "application/json"
        }
      }
    }

    routes {
      path    = "/services/{serviceName}"
      methods = ["GET", "POST"]

      backend {
        type = "HTTP_BACKEND"
        url  = var.backend_url
      }
    }
  }
}
