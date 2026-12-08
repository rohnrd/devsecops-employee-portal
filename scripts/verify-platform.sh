#!/usr/bin/env bash
# verify platform; usage: scripts/verify-platform.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
need python3
mkdir -p reports
report=reports/platform-validation.txt
# Tee only non-secret status; pipefail preserves a failed check.
{
 kubectl wait --for=condition=Ready nodes --all --timeout=60s
 for ns in argocd vault monitoring portal; do kubectl get namespace "$ns" -o name; done
 scripts/verify-vault.sh
 kubectl -n vault rollout status deploy/vault-secrets-operator-controller-manager --timeout=120s
 kubectl -n portal get secret db-credentials -o name
 kubectl -n portal rollout status statefulset/postgresql --timeout=180s
 kubectl -n portal rollout status deployment/employee-portal --timeout=180s
 [[ "$(kubectl -n portal get pvc postgresql-data -o jsonpath='{.status.phase}')" == Bound ]]
 [[ "$(kubectl -n argocd get application employee-portal -o jsonpath='{.status.sync.status}/{.status.health.status}')" == Synced/Healthy ]]
 kubectl -n portal exec deploy/employee-portal -- curl -fsS http://localhost:8080/actuator/health/readiness | python3 -c 'import json,sys;assert json.load(sys.stdin)["status"]=="UP"; print("Application and database readiness UP")'
 kubectl -n portal exec deploy/employee-portal -- sh -c 'id -u' | python3 -c 'import sys; assert sys.stdin.read().strip()=="10001";print("Container UID 10001 verified")'
 echo 'Platform readiness checks passed; dashboard/alert and recovery checks remain separate.'
} | tee "$report"
