#!/usr/bin/env bash
# lab up; usage: scripts/lab-up.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
cluster_profile=${PROFILE:-lightweight}
# Stages are explicit; resuming reruns checks rather than trusting stale success markers.
start=${START_STAGE:-1}
[[ "$start" =~ ^[1-7]$ ]] || { echo 'START_STAGE must be 1..7'; exit 2; }
if (( start <= 1 )); then
 scripts/doctor.sh
 need docker
 docker info >/dev/null
 scripts/start-minikube.sh
fi
if (( start <= 2 )); then
 PROFILE=lightweight scripts/plan-infra.sh
 # No automatic application of an unreviewed plan.
 echo 'Review plan. Set APPROVE=infrastructure and START_STAGE=3 to continue.'
 exit 3
fi
if (( start <= 3 )); then
 scripts/apply-infra.sh
 echo 'Initialize Vault (if new), unseal, configure auth using chapter 6. Resume START_STAGE=4.'
 exit 3
fi
if (( start <= 4 )); then
 scripts/verify-vault.sh
 if [[ "$cluster_profile" == full ]]; then
  kubectl -n monitoring get secret grafana-admin -o name >/dev/null || { echo 'Run approved make monitor-config once'; exit 3; }
  PROFILE=full scripts/plan-infra.sh
  echo 'Review full monitoring plan, apply with APPROVE=infrastructure make apply, then resume START_STAGE=5.'
  exit 3
 fi
fi
if (( start <= 5 )); then
 need docker
 need python3
 # Registry access and existence check, no publication.
 image=$(python3 - <<'PYCODE'
from pathlib import Path
import re
s=Path('gitops/application-values.yaml').read_text()
r=re.search(r'repository: (\S+)',s)[1]
d=re.search(r'sha256:[a-f0-9]{64}',s)
assert d,'Approved digest missing'
print(r+'@'+d[0])
PYCODE
)
 docker manifest inspect "$image" >/dev/null
 git ls-remote origin refs/heads/main >/dev/null
 scripts/deploy-gitops.sh
fi
if (( start <= 6 )); then
 scripts/verify-platform.sh
 if [[ "$cluster_profile" == full ]]; then scripts/verify-monitoring.sh | tee reports/monitoring-validation.txt; fi
fi
scripts/access-dashboards.sh
printf 'Actual lab readiness checks recorded in reports/platform-validation.txt. Monitoring, scanners, persistence and rollback require separate validation.\n'
