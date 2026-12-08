#!/usr/bin/env bash
# test gitops drift; usage: scripts/test-gitops-drift.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
confirm drift-test
need python3
desired=$(python3 -c 'from pathlib import Path;import re;print(re.search(r"replicaCount: (\d+)",Path("gitops/application-values.yaml").read_text())[1])')
[[ "$desired" -ge 1 && "$desired" -le 3 ]] || exit 2
kubectl -n portal scale deployment employee-portal --replicas=0
for n in $(seq 1 60); do
 actual=$(kubectl -n portal get deploy employee-portal -o jsonpath='{.spec.replicas}')
 if [[ "$actual" == "$desired" ]]; then kubectl -n portal rollout status deployment/employee-portal --timeout=180s; echo 'Drift restored and deployment ready'; exit 0; fi
 sleep 5
done
echo 'Drift was not restored' >&2
exit 1
