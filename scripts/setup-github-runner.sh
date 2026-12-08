#!/usr/bin/env bash
# setup github runner; usage: scripts/setup-github-runner.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
cat <<'TEXT'
Use Repository Settings > Actions > Runners > New self-hosted runner.
Select Linux and this VM architecture, download the exact runner URL displayed,
verify its displayed SHA-256, then extract into a separate directory outside this repo.
Run ./config.sh interactively with the short-lived registration token and labels portal-trusted.
Do not place tokens in scripts or Git. Register a dedicated non-root account.
Restrict the runner group to trusted repositories/main workflows; never run pull requests here.
TEXT
