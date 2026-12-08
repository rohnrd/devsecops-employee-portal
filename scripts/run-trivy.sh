#!/usr/bin/env bash
# run trivy; usage: scripts/run-trivy.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need trivy
need helm
image=${1:?Usage: scripts/run-trivy.sh IMAGE}
mkdir -p reports
status=0
# Runtime image policy remains strict; this render is solely for configuration scanning.
helm template employee-portal helm/portal-chart --namespace portal --set image.requireDigest=false > reports/portal-rendered.yaml
trivy config --timeout 5m --format json --output reports/trivy-config.json --exit-code 1 --severity HIGH,CRITICAL reports/portal-rendered.yaml || status=$?
trivy fs --timeout 10m --skip-dirs helm/portal-chart --skip-dirs .local --skip-dirs .git --skip-dirs reports --skip-dirs infra/terraform/.terraform --skip-files .env --scanners vuln,secret,misconfig --format json --output reports/trivy-filesystem.json --exit-code 1 --severity HIGH,CRITICAL . || status=$?
trivy image --timeout 10m --format json --output reports/trivy-image.json --exit-code 1 --severity HIGH,CRITICAL "$image" || status=$?
trivy image --format table --output reports/trivy-image.txt "$image"
trivy image --format cyclonedx --output reports/sbom.cdx.json "$image"

exit "$status"
