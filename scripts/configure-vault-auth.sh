#!/usr/bin/env bash
# configure vault auth; usage: scripts/configure-vault-auth.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
confirm vault-config
scripts/verify-vault.sh
# Root token is entered interactively, stored only in Vault pod token helper; revoke after bootstrap.
kubectl -n vault exec -it vault-0 -- vault login -no-print
kubectl -n vault exec vault-0 -- sh -ec 'vault secrets list -format=json | grep -q secret/ || vault secrets enable -path=secret kv-v2'
kubectl -n vault exec vault-0 -- sh -ec 'vault auth list -format=json | grep -q kubernetes/ || vault auth enable kubernetes'
kubectl -n vault exec vault-0 -- sh -ec 'vault write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc:443" kubernetes_ca_cert=@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt'
kubectl -n vault exec -i vault-0 -- vault policy write portal-policy - < vault/portal-policy.hcl
kubectl -n vault exec vault-0 -- vault write auth/kubernetes/role/portal-role bound_service_account_names=portal-sa bound_service_account_namespaces=portal audience=vault policies=portal-policy ttl=1h
need python3
# New installations only: retain existing credentials on repeat runs.
if ! kubectl -n vault exec vault-0 -- vault kv get -format=json secret/db-credentials >/dev/null 2>&1; then
 python3 -c 'import secrets,json;print(json.dumps({"username":"portal","password":secrets.token_hex(24)}))' | kubectl -n vault exec -i vault-0 -- vault kv put secret/db-credentials -
fi
kubectl -n vault exec vault-0 -- sh -c 'rm -f /home/vault/.vault-token'
echo 'Revoke the bootstrap root token securely after confirming VSO synchronization.'
