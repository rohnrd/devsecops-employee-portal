#!/usr/bin/env bash
# Usage: scripts/verify-monitoring.sh; full profile must be running.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
need python3
python3 tests/integration/monitoring.py
