#!/usr/bin/env bash
# start minikube; usage: scripts/start-minikube.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
need minikube
need docker
scripts/check-prereqs.sh
need python3
python3 - <<'PYCODE'
import os,shutil
from pathlib import Path
m=int(Path('/proc/meminfo').read_text().split('MemTotal:')[1].split()[0])//1024
assert m>=int(os.getenv('MINIKUBE_MEMORY','6144'))+2048,'Insufficient VM RAM'
available=int(Path('/proc/meminfo').read_text().split('MemAvailable:')[1].split()[0])//1024
assert available>=int(os.getenv('MINIKUBE_MEMORY','6144'))+512,'Insufficient currently available RAM; stop heavy tools first'
assert (os.cpu_count() or 0)>=int(os.getenv('MINIKUBE_CPUS','3')),'Insufficient CPUs'
assert shutil.disk_usage('.').free>=15*2**30,'Need 15 GiB free disk'
PYCODE
confirm infrastructure
minikube start --driver=docker --memory="${MINIKUBE_MEMORY:-6144}" --cpus="${MINIKUBE_CPUS:-3}" --kubernetes-version=v1.33.4 --wait-timeout=300s
kubectl wait --for=condition=Ready nodes --all --timeout=180s
