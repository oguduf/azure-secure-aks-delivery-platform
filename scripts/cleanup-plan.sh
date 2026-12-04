#!/usr/bin/env bash
set -euo pipefail
# This only creates a destroy plan; it never applies it.
: "${1:?Pass dev, test, or prod}"
case "$1" in dev|test|prod) ;; *) echo 'Invalid environment' >&2; exit 2;; esac
echo "This requires an initialized, authenticated backend and may expose sensitive plan data."
terraform -chdir="infrastructure/environments/$1" plan -destroy -out=destroy.tfplan
