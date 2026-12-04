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


## Customer-managed key follow-up

Checkov 3.4.14: 76 passed, 18 failed, 0 skipped; the two storage customer-managed key findings passed. Terraform validate passed for dev and bootstrap. Existing keys and identity permissions are external prerequisites; no deployment was performed. The remaining 18 findings still fail the CI gate.

## Security remediation follow-up

Local Checkov 3.4.14: 136 checks passed, 5 failed, 0 skipped. The security gate is still expected to fail. The five findings are two queue legacy logging rules (CKV_AZURE_33), a legacy Log Analytics Storage Insights rule (CKV2_AZURE_21), registry quarantine (CKV_AZURE_166), and legacy Docker Content Trust (CKV_AZURE_164). Azure Monitor diagnostics for Blob and Queue read/write/delete are configured, but Checkov checks different legacy resource types and does not recognize those diagnostics. Registry quarantine needs a reviewed release mechanism for scanned images. New registries cannot enable Docker Content Trust; a supported signing and enforcement workflow is still needed. No checks are suppressed.

Bootstrap requires an existing connected VNet, subnet, workspace, user-assigned identity, and accessible Key Vault key. AKS requires a supported disk encryption set and host encryption. These changes and zone/geo redundancy may increase cost and require regional support. No Azure deployment or operational test has been performed.

## Final local Checkov scan

Checkov 3.4.14 returned exit code 0: 137 passed, 0 failed, 8 skipped resource instances (three scoped rule types). The skip instances repeat for three workload environment module evaluations. The proposed exceptions and compensating controls are described in security/security-baseline.md; they require owner review, and no live deployment or image-signature validation has occurred.
