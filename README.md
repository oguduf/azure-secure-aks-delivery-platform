# Azure Terraform Pipeline Delivery

A code-only Azure infrastructure and application delivery reference. Shared Terraform modules define private AKS, network segmentation, private Storage and Key Vault endpoints, DNS and monitoring. Azure DevOps examples show validation and a saved-plan approval flow; GitHub Actions provides static checks. No Azure infrastructure has been provisioned or pipelines executed for this project.

## Architecture

```mermaid
flowchart LR
  D[Developer / pull request] --> CI[Static validation and Checkov]
  CI --> P[Terraform saved plan]
  P --> A[Environment approval]
  A --> TF[Apply saved plan on private agent]
  TF --> V[Azure VNet]
  V --> AKS[Private AKS]
  AKS --> PE[Private Endpoints]
  PE --> S[Storage / Key Vault]
  DNS[Private DNS] --> PE
  AKS --> LAW[Log Analytics]
  REG[ACR] --> AKS
```

Separate dev, test and prod roots share modules and use distinct Blob state keys. Examples use `10.10.0.0/16`, `10.20.0.0/16`, and `10.30.0.0/16`; node and endpoint subnets are separate. Service and pod CIDRs use separate ranges and must also be checked against all connected networks. The cluster uses Azure CNI Overlay with Cilium, Entra integration, Azure RBAC, managed identities, autoscaling, OIDC and workload identity features. Public access is disabled for workload Storage and Key Vault. ACR uses the Premium tier with public access disabled and a private endpoint with a linked private DNS zone. This increases cost and requires connected build and deployment agents.

## Repository layout

`infrastructure/bootstrap` prepares the state backend; `infrastructure/modules` contains reusable resource modules and `infrastructure/environments` composes them. `application` is a small FastAPI service. `kubernetes` contains a base and dev/test/prod overlays. `.azuredevops` contains reference pipelines, `.github/workflows` contains static CI, `scripts` contains local and operational commands, and `docs` explains operations.

## State and identity

Bootstrap is separate from workload environments. Both state and workload Storage accounts require an existing customer-managed Key Vault key and a user-assigned managed identity. Grant the identity the necessary key wrap and unwrap permissions before applying. The key vault, identity and their networking must exist before bootstrap, avoiding a dependency on the state account being created. The Blob backend uses Entra authentication and native blob leases for locking; a separate lock database is unnecessary. Initial bootstrap state is local and sensitive: secure it, configure the backend, then migrate state through a reviewed change. State accounts use versioning and soft delete; protect them with least-privilege `Storage Blob Data Contributor`, private networking where required, retention and recovery tests. Never force-unlock an active operation; verify the lock owner and use the exact lock ID under an approved incident procedure. Bootstrap creates a state Blob private endpoint and a private DNS zone linked to a supplied existing VNet. The subnet, VNet, Log Analytics workspace, Key Vault key, managed identity, and connected runner must exist first. Ensure the runner can resolve the private zone and has Storage Blob Data Contributor before container creation. Coordinate with existing DNS zones to avoid conflicting links.

Use federated Azure DevOps service connections, scoped RBAC and private self-hosted agents with DNS/network access to the backend and private AKS API. The AKS control-plane managed identity receives Network Contributor on its subnet; the kubelet identity gets `AcrPull` on the registry. Application workload identity requires a separate service account, federated credential and appropriately scoped role; none are created automatically.

## Delivery flow

```mermaid
flowchart LR
  PR[PR branch policy] --> V[format / validate / Checkov]
  M[Protected main] --> P[Generate saved Terraform plan]
  P --> R[Review sensitive plan artifact]
  R --> G[Azure DevOps environment approval]
  G --> A[Apply exact saved plan]
  IMG[Build and scan image] --> REL[Approved immutable image digest]
  REL --> K[Private AKS deployment / rollout check]
```

Azure Repos PR validation is configured through branch policies. Production approvals and branch checks must be configured on Azure DevOps environments and service connections outside the YAML. Plans and `terraform show` can include sensitive data; restrict artifact readers and retention. The plan and apply must use the same commit, provider lock file, Terraform version and state; Terraform rejects a stale saved plan. Install Terraform 1.9.8, Azure CLI, kubectl, kubelogin, cosign and Trivy on the chosen agents. Configure protected pipeline variables `approvedSignerIdentity` and `approvedSignerIssuer` to the exact trusted signing identity and OIDC issuer; limit who can edit them. The deployment verifies the image signature against those values before applying manifests. Supply variables and backend values through a reviewed pipeline setup and use no long-lived client secrets.

ACR quarantine is an Azure preview feature: establish a reviewed scan-and-release process or images will remain unavailable. The application CI builds and scans an image locally in its job. **ACR push and immutable image metadata publication are not implemented.** The deployment pipeline expects an externally approved image digest. Destruction is deliberately disabled in the supplied pipeline. PR-specific cloud plan previews are not wired; the reference Terraform CI provides static checks. These gaps require implementation and live verification before use.

## Kubernetes and operations

Overlays set replicas and HPA minimums; the PDB keeps one pod available. The app uses a non-root container, probes, resource limits and a read-only filesystem. NetworkPolicy restricts ingress to labeled peers and permits DNS; actual kube-system DNS labels and service flows must be verified in the target AKS cluster. There is no public ingress in this reference. Private AKS access requires a connected agent and private DNS resolution. Check image pull authorization, pod events and readiness before rollback. See [operations](docs/operations.md).

## Local validation on Windows

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-dev.txt
terraform fmt -check -recursive infrastructure
.\scripts\validate-local.ps1
```

The script initializes providers with the backend disabled, validates all three roots, runs a mocked networking test and Python tests, and renders the overlays. Provider downloads require network access; Azure credentials are not required. Checkov, Kubernetes schema validation, secret scanning and Docker builds require separately installed tools. See [validation report](docs/validation-report.md) for checks actually performed on this copy. Docker image build and all cloud operations require their own environment.

## Security, cost and limitations

Terraform validation is not a deployment test or a security certification. Checkov and Trivy may identify issues that require remediation; no checks are suppressed here. Bootstrap disables public access; a connected agent and private DNS are prerequisites. Storage uses GZRS and ACR has a zone-redundant secondary region, which increase costs and must be available in the selected regions. AKS host encryption requires subscription support, and the system VM size must support a 30 GiB ephemeral OS disk. Provide an existing disk encryption set and authorize the cluster identity before deployment. Key Vault purge protection can prevent immediate cleanup. TLS, state encryption, private DNS, network egress for AKS, monitoring alerts, backup, environment separation, quota, zone and regional availability, policy and image provenance need organization-specific review. Major cost drivers are node pools, ACR, Log Analytics ingestion, private endpoints, storage and traffic. Use right-sized nonproduction pools, autoscaling and log retention budgets.

The repository is a reference and is **not deployment-ready** until the missing publishing, PR plan and destroy controls are implemented, Checkov findings resolved, live connectivity and permissions tested, and environment-specific values reviewed. Do not run cloud-mutating pipelines merely to validate this code.

Checkov uses three resource-scoped exception types for legacy logging and discontinued Docker Content Trust. See [security baseline](security/security-baseline.md) for controls, limitations and review requirements. They are exceptions, not passing checks; the full scanner remains enabled.
