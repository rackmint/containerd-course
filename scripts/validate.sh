#!/usr/bin/env bash
# Maintainer check: shell syntax and JSON validity.
set -euo pipefail
cd "$(dirname "$0")/.."
for f in scripts/*.sh 0*/*.sh; do bash -n "$f"; done
for f in $(find . -name '*.json' -o -name '*.conflist'); do python3 -m json.tool "$f" >/dev/null; done
echo "OK"
