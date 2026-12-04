# Local validation report

Actual local checks:

- `terraform fmt -check -recursive infrastructure`: passed.
- `terraform init -backend=false -input=false` and `terraform validate` for dev, test and prod: passed with AzureRM 4.81.0.
- `terraform test` for networking with mocked AzureRM provider: 1 passed.
- `python -m pytest -q -p no:cacheprovider`: 7 passed; one dependency deprecation warning.
- YAML parsing: passed. Kustomize rendering: dev, test and prod passed.
- Skipped: Checkov, Trivy, Docker build, Kubernetes schema validation, secret scanner, Azure DevOps execution and live Azure checks. These were not verified.

No Azure resources were provisioned. Terraform validation does not establish deployment readiness or verify tenant permissions, Azure quotas, private networking or service connections.

## Checkov follow-up

Checkov 3.4.14 was run locally against the Terraform: 74 passed, 20 failed, 0 skipped. CI remains blocked until the remaining findings are addressed or formally reviewed. Findings include customer-managed keys, registry signing and geo-replication, diagnostics, and graph relationships across modules. Private endpoints for workload Storage and Key Vault and the node subnet NSG are defined in separate modules; inspect the configuration before interpreting graph findings. Azure Storage ZRS provides zone redundancy but the scanner requires geo-replication. New ACR registries cannot enable Docker Content Trust; implement a supported signing and verification workflow instead of enabling a retired feature. The state Storage private endpoint remains an external prerequisite. No Checkov checks are suppressed.
