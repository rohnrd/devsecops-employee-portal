#!/usr/bin/env bash
# generate local config; usage: scripts/generate-local-config.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need python3
[[ ! -e .env ]] || { echo '.env exists; preserving credentials'; exit 0; }
umask 077
python3 - <<'PYCODE'
import secrets
from pathlib import Path
Path('.env').write_text('DB_NAME=employeedb\nDB_USER=portal\nDB_PASSWORD='+secrets.token_hex(24)+'\nSONAR_DB_PASSWORD='+secrets.token_hex(24)+'\nSPRING_PROFILES_ACTIVE=demo\n')
PYCODE
echo 'Generated .env with mode 600. Keep it outside Git.'
