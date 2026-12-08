#!/usr/bin/env bash
# plan infra; usage: scripts/plan-infra.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
cluster
need terraform
mkdir -p .local
chmod 700 .local
terraform -chdir=infra/terraform init -input=false
terraform -chdir=infra/terraform validate
umask 077
terraform -chdir=infra/terraform plan -var="profile=${PROFILE:-lightweight}" -out=../../.local/platform.tfplan
terraform -chdir=infra/terraform show ../../.local/platform.tfplan
