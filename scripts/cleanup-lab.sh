#!/usr/bin/env bash
# cleanup lab; usage: scripts/cleanup-lab.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
mode=${1:-stop}
case "$mode" in
 stop) scripts/stop-lab.sh ;;
 destroy) confirm destroy-data; need minikube; minikube delete ;;
 *) echo 'Usage: cleanup-lab.sh [stop|destroy]'; exit 2 ;;
esac
