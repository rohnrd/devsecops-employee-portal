#!/usr/bin/env bash
# apply infra; usage: scripts/apply-infra.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
cluster
confirm infrastructure
need terraform
[[ -f .local/platform.tfplan ]] || { echo 'Run make plan first'; exit 2; }
terraform -chdir=infra/terraform apply ../../.local/platform.tfplan
