#!/usr/bin/env bash
# test persistence; usage: scripts/test-persistence.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
confirm persistence-test
need python3
python3 tests/integration/persistence.py
