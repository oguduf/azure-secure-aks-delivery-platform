#!/usr/bin/env bash
set -euo pipefail
kubectl get pods -n sample-app -o wide
kubectl describe pods -n sample-app
kubectl get events -n sample-app --sort-by=.lastTimestamp
kubectl logs deployment/sample-app -n sample-app --tail=100
