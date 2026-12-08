#!/usr/bin/env bash
# unseal vault; usage: scripts/unseal-vault.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
# Interactive Vault prompt prevents keys from appearing in process arguments/history.
for n in 1 2 3; do kubectl -n vault exec -it vault-0 -- vault operator unseal; done
scripts/verify-vault.sh
