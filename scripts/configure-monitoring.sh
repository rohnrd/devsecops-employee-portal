#!/usr/bin/env bash
# configure monitoring; usage: scripts/configure-monitoring.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
confirm infrastructure
kubectl get namespace monitoring -o name >/dev/null
if kubectl -n monitoring get secret grafana-admin >/dev/null 2>&1; then echo "Existing Grafana credentials preserved"; exit 0; fi
# Avoid leaking credentials through argv or stdout.
python3 - <<'PYCODE' | kubectl apply -f -
import secrets,json,base64
b=lambda s:base64.b64encode(s.encode()).decode()
print(json.dumps({'apiVersion':'v1','kind':'Secret','metadata':{'name':'grafana-admin','namespace':'monitoring'},'type':'Opaque','data':{'username':b('admin'),'password':b(secrets.token_hex(24))}}))
PYCODE
echo 'Grafana admin secret generated. Do not rerun after initial setup; use rotation runbook.'
