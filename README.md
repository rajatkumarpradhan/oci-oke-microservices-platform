# oci-oke-microservices-platform

Cloud-native microservices platform on Oracle Cloud Infrastructure: a
VCN-native **OKE** cluster with a private API endpoint and private node pool,
an **OCIR** container repository, **KMS Vault** encryption for platform
secrets, a public **API Gateway** with rate limiting in front of cluster
services, and **Monitoring** alarms on the node pool. All expressed as tested
Terraform modules plus a unit-tested Python health-aggregator helper.

## Deployment status (read this first)

**Nothing in this repo has been applied to a live OCI tenancy.** What has
actually run, in CI and locally:

- `terraform fmt -check`, `terraform init -backend=false`, `terraform validate` against the real OCI provider schema
- `terraform test` with a **mocked** OCI provider (7 runs, offline, no cloud calls)
- Python unit tests for the health aggregator (offline, no cloud calls)

It has **not** been deployed, and no screenshots here show a live OCI console
session. The Terraform is written to be apply-ready for a real tenancy
(variables, no hard-coded OCIDs), but applying it would create real, billed
resources and needs the owner's approval and credentials first.

## Architecture

```
                 ┌──────────────┐      ┌──────────────────────────────┐
 internet ─────► │ API Gateway  │────► │ OKE cluster (private API)    │
 (rate limited)  │  (public)    │      │  private node pool (A1.Flex) │
                 └──────────────┘      │  pods pull from OCIR         │
                                       │  secrets encrypted w/ Vault  │
 Monitoring alarms (node CPU) ◄────────└──────────────────────────────┘
```

- `terraform/modules/network` - VCN, private node/LB subnets, NAT + service gateways, NSGs
- `terraform/modules/oke` - enhanced OKE cluster (private endpoint, private nodes), node pool
- `terraform/modules/registry` - OCIR container repository (immutable tags)
- `terraform/modules/vault` - KMS vault, master key, secret for platform credentials
- `terraform/modules/gateway` - public API Gateway with rate limiting and a health route
- `terraform/modules/observability` - log group + Monitoring alarm on node pool CPU
- `terraform/environments/dev` - composition root wiring all six modules
- `fn/health/aggregator.py` - dependency-free health aggregator for platform services

## What is real vs simulated

| Piece | Status |
| --- | --- |
| Terraform modules, environment, CI workflow | Real code, validated and tested offline |
| `terraform test` results | Real runs against a mocked provider |
| Python health aggregator + tests | Real code, real executed tests |
| Any live OKE cluster, gateway, vault or alarm | **Not created** - requires tenancy + approval |

## Local checks

```
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev test
python -m unittest discover -s tests -v
```

CI runs the same four commands on every push (see `.github/workflows/ci.yml`).
