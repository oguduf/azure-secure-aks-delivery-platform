#!/usr/bin/env bash
set -euo pipefail
terraform fmt -check -recursive infrastructure
for env in dev test prod; do
  terraform -chdir="infrastructure/environments/$env" init -backend=false -input=false
  terraform -chdir="infrastructure/environments/$env" validate
done
terraform -chdir=infrastructure/modules/networking init -backend=false -input=false
terraform -chdir=infrastructure/modules/networking test
python -m pytest -q
for env in dev test prod; do kubectl kustomize "kubernetes/overlays/$env" > /dev/null; done
echo 'PASS: Terraform, tests, Kustomize. See README for additional tool checks.'
