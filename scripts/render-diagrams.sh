#!/usr/bin/env bash
# Usage: scripts/render-diagrams.sh; install pinned Mermaid CLI separately.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v mmdc >/dev/null || { echo 'Install @mermaid-js/mermaid-cli@11.12.0 and configure Chromium'; exit 2; }
for diagram in docs/diagrams/*.mmd; do
  mmdc -i "$diagram" -o "${diagram%.mmd}.svg"
done
