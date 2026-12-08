#!/usr/bin/env bash
# restore database; usage: scripts/restore-database.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
cluster
file=${1:?Usage: restore-database.sh BACKUP_DUMP}
[[ -s "$file" ]] || exit 2
confirm restore-test
# Always restore to a unique isolated database, never employeedb.
db="restore_test_$(date +%s)"
kubectl -n portal exec postgresql-0 -- sh -ec 'PGPASSWORD="$POSTGRES_PASSWORD" createdb -U "$POSTGRES_USER" "$1"' sh "$db"
kubectl -n portal exec -i postgresql-0 -- sh -ec 'PGPASSWORD="$POSTGRES_PASSWORD" pg_restore --exit-on-error -U "$POSTGRES_USER" -d "$1"' sh "$db" < "$file"
kubectl -n portal exec postgresql-0 -- sh -ec 'PGPASSWORD="$POSTGRES_PASSWORD" psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$1" -c "SELECT count(*) FROM employees"' sh "$db"
echo "Restore verified in isolated database $db; retained for inspection."
