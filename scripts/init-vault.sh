#!/usr/bin/env bash
# init vault; usage: scripts/init-vault.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
confirm vault-init
umask 077
mkdir -p .local
chmod 700 .local
[[ ! -e .local/vault-init.json ]] || { echo 'Initialization file exists; refusing overwrite'; exit 3; }
# Status exits 2 when sealed. Inspect JSON rather than treating that as uninitialized.
status=$(kubectl -n vault exec vault-0 -- vault status -format=json || [[ $? == 2 ]])
if python3 -c 'import json,sys;sys.exit(0 if json.load(sys.stdin)["initialized"] else 1)' <<< "$status"; then echo 'Already initialized'; exit 0; fi
kubectl -n vault exec vault-0 -- vault operator init -key-shares=5 -key-threshold=3 -format=json > .local/vault-init.json
chmod 600 .local/vault-init.json
echo 'Initialization output saved privately. Move keys to separate secure offline storage.'
