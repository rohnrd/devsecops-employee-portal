#!/usr/bin/env bash
# deploy gitops; usage: scripts/deploy-gitops.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
need helm
need python3
python3 - <<'PYCODE'
import re
from pathlib import Path
s=Path('gitops/application-values.yaml').read_text()
assert re.search(r'sha256:[a-f0-9]{64}',s),'Set an approved image digest in GitOps values first'
PYCODE
helm template employee-portal helm/portal-chart -f gitops/application-values.yaml >/dev/null
kubectl apply -f gitops/argo-application.yaml
for n in $(seq 1 90); do
 state=$(kubectl -n argocd get application employee-portal -o jsonpath='{.status.sync.status}/{.status.health.status}')
 [[ "$state" == Synced/Healthy ]] && break
 [[ "$n" != 90 ]] || { echo 'Argo CD readiness timed out'; exit 1; }
 sleep 5
done
kubectl -n portal rollout status statefulset/postgresql --timeout=240s
kubectl -n portal rollout status deployment/employee-portal --timeout=240s
kubectl -n portal get secret db-credentials -o name
