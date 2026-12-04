# Local validation report

Actual local checks:

- `terraform fmt -check -recursive infrastructure`: passed.
- `terraform init -backend=false -input=false` and `terraform validate` for dev, test and prod: passed with AzureRM 4.81.0.
- `terraform test` for networking with mocked AzureRM provider: 1 passed.
- `python -m pytest -q -p no:cacheprovider`: 7 passed; one dependency deprecation warning.
- YAML parsing: passed. Kustomize rendering: dev, test and prod passed.
- Skipped: Checkov, Trivy, Docker build, Kubernetes schema validation, secret scanner, Azure DevOps execution and live Azure checks. These were not verified.

No Azure resources were provisioned. Terraform validation does not establish deployment readiness or verify tenant permissions, Azure quotas, private networking or service connections.