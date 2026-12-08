#!/usr/bin/env bash
# backup database; usage: scripts/backup-database.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
umask 077
mkdir -p database/backup
file="database/backup/employeedb-$(date -u +%Y%m%dT%H%M%SZ).dump"
kubectl -n portal exec postgresql-0 -- sh -ec 'PGPASSWORD="$POSTGRES_PASSWORD" pg_dump -U "$POSTGRES_USER" -d employeedb -Fc' > "$file"
[[ -s "$file" ]]
echo "Backup saved: $file"
