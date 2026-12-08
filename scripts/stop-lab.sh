#!/usr/bin/env bash
# stop lab; usage: scripts/stop-lab.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need minikube
minikube stop
# PVC data is retained; Vault will need unsealing on restart.
