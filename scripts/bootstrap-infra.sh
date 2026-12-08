#!/usr/bin/env bash
# bootstrap infra; usage: scripts/bootstrap-infra.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
scripts/check-prereqs.sh
scripts/start-minikube.sh
scripts/plan-infra.sh
scripts/apply-infra.sh
echo 'Platform provisioned. Initialize/unseal Vault before application deployment.'
