#!/usr/bin/env bash
# run local; usage: scripts/run-local.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need docker
[[ -s .env ]] || scripts/generate-local-config.sh
[[ -s frontend/assets/bootstrap.min.css ]] || scripts/vendor-assets.sh
docker compose up --build --detach --wait --wait-timeout 240
scripts/verify-health.sh
