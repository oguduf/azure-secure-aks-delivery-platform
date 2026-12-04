# Operations and recovery

The commands in this document require an authorized live environment. Replace all placeholders; never run apply or destroy without an approved change.

## Infrastructure and state

For initialization failures, check backend account/container/key, service-connection federation, Blob Data Contributor permissions, DNS and private-agent connectivity. Use `terraform init` only after verifying target backend settings. For lock conflicts, identify the active operation and lock holder first; do not break a valid lease. After confirming no operation is running, recover via the documented backend procedure and exact lock ID. Retain state versions and test restore in an isolated environment.

Review a saved plan and its target environment before the environment approval. If apply fails, inspect the error, state and cloud activity before retrying; do not blindly rerun a stale plan. Fix RBAC scope, provider version, quota or network issue, then generate a fresh plan and repeat approval. State and plan files can contain secrets.

## Private endpoint, DNS and ACR

From an authorized connected host use `Resolve-DnsName <storage>.blob.core.windows.net`, `Resolve-DnsName <vault>.vault.azure.net` and `Test-NetConnection <name> -Port 443`. The names should resolve through linked private zones to endpoint addresses. Inspect endpoint approval, zone groups, VNet links, forwarding, NSG and route paths. Azure DevOps hosted agents cannot be assumed to reach private services. For ACR pull failures, inspect the kubelet identity's `AcrPull` assignment, image name/digest, node egress and registry firewall.

## AKS deployment and rollback

Use `kubectl get pods -n sample-app`, `kubectl describe pod <pod> -n sample-app`, `kubectl get events -n sample-app`, `kubectl logs <pod> -n sample-app --previous`, and `kubectl rollout status deployment/sample-app -n sample-app`. ImagePullBackOff points to image, registry, identity or network; CrashLoopBackOff to application logs or configuration; Pending to scheduler events, quota, capacity or PVCs; readiness failures to probe paths, port or dependencies. Confirm an approved release and use `kubectl rollout undo deployment/sample-app -n sample-app` only under the rollback procedure; validate restored health and record the incident.

Example Log Analytics query (requires configured data collection):

```kusto
ContainerLogV2
| where TimeGenerated > ago(1h)
| where PodNamespace == "sample-app"
| summarize count() by LogLevel, bin(TimeGenerated, 5m)
```

## Cleanup

The destroy pipeline is disabled. An authorized operator may generate a destroy plan with `scripts/cleanup-plan.sh <environment>` only after backend initialization. Secure and review the plan, obtain approvals including production controls, and verify state backup and retention before any separately authorized destruction. Purge-protected resources and retained state can outlive infrastructure deletion.
