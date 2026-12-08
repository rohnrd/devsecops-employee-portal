#!/usr/bin/env bash
# doctor; usage: scripts/doctor.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
scripts/check-prereqs.sh
need python3
python3 - <<'PYCODE'
import subprocess
checks=[['java','-version'],['mvn','-version'],['docker','info','--format','{{.ServerVersion}}'],['kubectl','cluster-info','--request-timeout=5s'],['git','remote','-v'],['helm','version','--short'],['terraform','version']]
for cmd in checks:
 try:
  r=subprocess.run(cmd,capture_output=True,text=True,timeout=10)
  print(' '.join(cmd)+': '+('OK' if r.returncode==0 else 'FAILED'))
  print((r.stdout+r.stderr)[:600])
 except (OSError,subprocess.TimeoutExpired) as e: print(cmd[0]+': UNAVAILABLE '+str(e))
PYCODE
if command -v kubectl >/dev/null && kubectl get namespace vault --request-timeout=5s >/dev/null 2>&1; then scripts/verify-vault.sh; fi
