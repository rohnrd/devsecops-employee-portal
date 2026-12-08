#!/usr/bin/env bash
# collect diagnostics; usage: scripts/collect-diagnostics.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
umask 077
mkdir -p reports
kubectl get pods,pvc,deploy,statefulset -A > reports/workloads.txt
kubectl get events -A --sort-by=.lastTimestamp > reports/events.txt
# Never dump Secrets or environment variables.
echo 'Review reports for sensitive metadata before sharing.'
