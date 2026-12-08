#!/usr/bin/env bash
# rollback; usage: scripts/rollback.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need python3
digest=${1:?Usage: rollback.sh sha256:DIGEST}
python3 - "$digest" <<'PYCODE'
from pathlib import Path
import re,sys
assert re.fullmatch(r'sha256:[a-f0-9]{64}',sys.argv[1]),'Invalid digest'
p=Path('gitops/application-values.yaml');s=p.read_text();p.write_text(re.sub(r'digest:.*', 'digest: "'+sys.argv[1]+'"', s))
PYCODE
git diff -- gitops/application-values.yaml
echo 'Review this known-good digest, commit, then push only with explicit authorization. Argo CD reconciles from Git.'
