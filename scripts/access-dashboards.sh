#!/usr/bin/env bash
# access dashboards; usage: scripts/access-dashboards.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cat <<'TEXT'
Run each in a separate terminal; all bind loopback:
kubectl -n portal port-forward svc/employee-portal 8080:8080 --address 127.0.0.1
kubectl -n argocd port-forward svc/argocd-server 8443:80 --address 127.0.0.1
kubectl -n vault port-forward svc/vault 8200:8200 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-alertmanager 9093:9093 --address 127.0.0.1
Swagger: http://127.0.0.1:8080/swagger-ui/index.html
SonarQube Compose quality profile: http://127.0.0.1:9000
TEXT
