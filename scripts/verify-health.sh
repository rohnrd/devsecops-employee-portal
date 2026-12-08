#!/usr/bin/env bash
# verify health; usage: scripts/verify-health.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need curl
base=${BASE_URL:-http://127.0.0.1:8080}
for attempt in $(seq 1 30); do
 if curl -fsS --max-time 5 "$base/actuator/health/readiness" | python3 -c 'import json,sys; assert json.load(sys.stdin)["status"]=="UP"'; then echo 'Readiness verified'; exit 0; fi
 sleep 2
done
exit 1
