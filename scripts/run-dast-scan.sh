#!/usr/bin/env bash
# run dast scan; usage: scripts/run-dast-scan.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need docker
mode=${1:-baseline}
[[ "$mode" == baseline || "$mode" == api ]] || { echo 'Usage: run-dast-scan.sh [baseline|api]'; exit 2; }
[[ "$mode" != api ]] || confirm active-scan
mkdir -p reports/zap
# Fixed Compose service target prevents arbitrary external scans.
docker compose exec -T portal curl -fsS http://portal:8080/actuator/health >/dev/null
if [[ "$mode" == baseline ]]; then scanner=zap-baseline.py; target=http://portal:8080; else scanner=zap-api-scan.py; target=http://portal:8080/v3/api-docs; fi
args=()
[[ "$mode" != api ]] || args=(-f openapi)
docker run --rm --network devsecops-city_private -v "$PWD/reports/zap:/zap/wrk:rw" -v "$PWD/security/owasp-zap-config.conf:/zap/config.conf:ro" ghcr.io/zaproxy/zaproxy:2.16.1 "$scanner" -t "$target" "${args[@]}" -c /zap/config.conf -r report.html -J report.json -T 5
