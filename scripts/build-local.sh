#!/usr/bin/env bash
# build local; usage: scripts/build-local.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need mvn
[[ -s frontend/assets/bootstrap.min.css ]] || scripts/vendor-assets.sh
mvn -B -f backend/pom.xml verify
