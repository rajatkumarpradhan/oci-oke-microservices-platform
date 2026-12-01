# Architecture tests. The OCI provider is MOCKED: no tenancy, no credentials,
# no live resources. Plan runs verify literal settings via module test
# surfaces; an apply run against the mock verifies cross-resource wiring.

mock_provider "oci" {
  override_data {
    target = module.network.data.oci_core_services.all
    values = {
      services = [{
        id         = "ocid1.service.oc1..mock"
        cidr_block = "all-hyd-services-in-oracle-services-network"
        name       = "All Hyderabad Services In Oracle Services Network"
      }]
    }
  }
}

variables {
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  node_image_ocid  = "ocid1.image.oc1..tftest"
  platform_secret  = "test-secret-not-real"
  alarm_topic_ocid = "ocid1.onstopic.oc1..tftest"
  node_pool_size   = 2
}

run "private_cluster_and_nodes" {
  command = plan

  assert {
    condition     = module.oke.test_surface.private_endpoint == true
    error_message = "cluster API endpoint must be private"
  }

  assert {
    condition     = module.network.test_surface.nodes_private && module.network.test_surface.api_private
    error_message = "node and API subnets must prohibit public IPs"
  }

  assert {
    condition     = module.network.test_surface.lb_public == true
    error_message = "load balancer subnet must be public (ingress point)"
  }

  assert {
    condition     = module.oke.test_surface.enhanced == true
    error_message = "cluster must be an enhanced cluster"
  }
}

run "node_pool_bounded_and_arm" {
  command = plan

  assert {
    condition     = module.oke.test_surface.node_pool_size == 2
    error_message = "node pool must default to 2 workers"
  }

  assert {
    condition     = module.oke.test_surface.node_shape == "VM.Standard.A1.Flex"
    error_message = "workers must use the Arm flex shape (cost control)"
  }

  assert {
    condition     = module.oke.test_surface.node_ocpus <= 4 && module.oke.test_surface.node_memory_gb <= 24
    error_message = "worker size must stay within free-tier-friendly bounds"
  }

  assert {
    condition     = module.oke.test_surface.boot_volume_gb >= 50
    error_message = "boot volume must be at least 50 GB"
  }
}

run "kubelet_ingress_scoped" {
  command = plan

  assert {
    condition     = module.network.test_surface.kubelet_ingress_min == 10250
    error_message = "NSG must allow cluster API to kubelet on 10250 only"
  }

  assert {
    condition     = module.network.test_surface.nat_blocked == false
    error_message = "NAT gateway must pass traffic"
  }
}

run "registry_private_and_immutable" {
  command = plan

  assert {
    condition     = module.registry.test_surface.private_repo == true
    error_message = "OCIR repository must be private"
  }

  assert {
    condition     = module.registry.test_surface.immutable == true
    error_message = "image tags must be immutable"
  }
}

run "vault_encrypts_secret" {
  command = plan

  assert {
    condition     = module.vault.test_surface.key_algorithm == "AES" && module.vault.test_surface.key_length == 32
    error_message = "master key must be AES-256"
  }

  assert {
    condition     = module.vault.test_surface.content_base64 == true
    error_message = "secret content must be base64 encoded"
  }
}

run "gateway_rate_limited" {
  command = plan

  assert {
    condition     = module.gateway.test_surface.endpoint_type == "PUBLIC"
    error_message = "gateway must be the public ingress point"
  }

  assert {
    condition     = module.gateway.test_surface.rate_limit == 100
    error_message = "gateway must rate limit at 100 req/s per client by default"
  }

  assert {
    condition     = module.gateway.test_surface.rate_key == "CLIENT_IP"
    error_message = "rate limit key must be the client IP"
  }

  assert {
    condition     = module.gateway.test_surface.route_count == 2
    error_message = "deployment must expose the health route and the services route"
  }
}

run "alarm_on_node_cpu" {
  command = plan

  assert {
    condition     = module.observability.test_surface.alarm_enabled == true
    error_message = "node CPU alarm must be enabled"
  }

  assert {
    condition     = module.observability.test_surface.query_has_cpu == true
    error_message = "alarm query must target CpuUtilization"
  }

  assert {
    condition     = module.observability.test_surface.severity == "CRITICAL"
    error_message = "node CPU alarm must be CRITICAL severity"
  }
}

run "wiring_apply" {
  command = apply

  assert {
    condition     = module.oke.test_surface.node_pool_cluster == module.oke.test_surface.cluster_id
    error_message = "node pool must attach to the platform cluster"
  }

  assert {
    condition     = module.gateway.test_surface.deployment_gw == module.gateway.test_surface.gateway_id
    error_message = "deployment must attach to the platform gateway"
  }

  assert {
    condition     = module.vault.test_surface.secret_key_link == module.vault.test_surface.key_id
    error_message = "secret must be encrypted with the platform master key"
  }

  assert {
    condition     = module.vault.test_surface.secret_vault_link == module.vault.test_surface.vault_id
    error_message = "secret must live in the platform vault"
  }

  assert {
    condition     = contains(module.observability.test_surface.destinations, "ocid1.onstopic.oc1..tftest")
    error_message = "alarm must notify the configured topic"
  }
}
