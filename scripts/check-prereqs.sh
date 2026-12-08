#!/usr/bin/env bash
# check prereqs; usage: scripts/check-prereqs.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need python3
python3 - <<'PYCODE'
import os,platform,shutil,json
from pathlib import Path
mem=None
if Path('/proc/meminfo').exists(): mem=int(Path('/proc/meminfo').read_text().split('MemTotal:')[1].split()[0])//1024
print(json.dumps(dict(os=platform.platform(),architecture=platform.machine(),cpu=os.cpu_count(),memoryMiB=mem,diskFreeGiB=round(shutil.disk_usage('.').free/2**30,1)),indent=2))
if shutil.disk_usage('.').free<15*2**30: print('INSUFFICIENT DISK for full platform: require at least 15 GiB free')
PYCODE
for tool in java mvn docker kubectl minikube helm terraform curl git python3; do
 if command -v "$tool" >/dev/null; then echo "$tool: executable found (not proof of runtime readiness)"; else echo "$tool: MISSING"; fi
done
