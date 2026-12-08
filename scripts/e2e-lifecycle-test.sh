#!/usr/bin/env bash
# e2e lifecycle test; usage: scripts/e2e-lifecycle-test.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need python3
python3 tests/e2e/lifecycle.py
