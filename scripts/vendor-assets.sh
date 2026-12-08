#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v curl >/dev/null
mkdir -p frontend/assets
file=$(mktemp)
trap 'rm -f "$file"' EXIT
curl --fail --location --max-time 60 https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css -o "$file"
actual=$(openssl dgst -sha384 -binary "$file" | openssl base64 -A)
expected='sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB'
[[ "$actual" == "$expected" ]] || { echo 'Bootstrap checksum mismatch' >&2; exit 1; }
cp "$file" frontend/assets/bootstrap.min.css
