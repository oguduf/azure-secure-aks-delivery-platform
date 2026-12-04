$ErrorActionPreference = "Stop"
terraform fmt -check -recursive infrastructure
if ($LASTEXITCODE) { exit $LASTEXITCODE }
foreach ($envName in @("dev", "test", "prod")) {
  terraform "-chdir=infrastructure/environments/$envName" init -backend=false -input=false
  if ($LASTEXITCODE) { exit $LASTEXITCODE }
  terraform "-chdir=infrastructure/environments/$envName" validate
  if ($LASTEXITCODE) { exit $LASTEXITCODE }
}
terraform -chdir=infrastructure/modules/networking init -backend=false -input=false
terraform -chdir=infrastructure/modules/networking test
if ($LASTEXITCODE) { exit $LASTEXITCODE }
python -m pytest -q
if ($LASTEXITCODE) { exit $LASTEXITCODE }
foreach ($envName in @("dev", "test", "prod")) {
  kubectl kustomize "kubernetes/overlays/$envName" | Out-Null
  if ($LASTEXITCODE) { exit $LASTEXITCODE }
}
Write-Host "PASS: Terraform, tests, Kustomize. Checkov, Docker, schema and secret scanning require separate tools; see README."
