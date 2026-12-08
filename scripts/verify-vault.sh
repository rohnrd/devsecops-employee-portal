#!/usr/bin/env bash
# verify vault; usage: scripts/verify-vault.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
kubectl -n vault exec vault-0 -- vault status -format=json | python3 -c 'import json,sys;s=json.load(sys.stdin);assert s["initialized"] and not s["sealed"];print("Vault initialized and unsealed")'
