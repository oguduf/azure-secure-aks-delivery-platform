#!/usr/bin/env bash
set -euo pipefail
kubectl rollout status deployment/sample-app -n sample-app --timeout=5m
kubectl get pods -n sample-app
kubectl get events -n sample-app --sort-by=.lastTimestamp
