#!/usr/bin/env bash
# Guide: "Migrating from containerd 1.x" - ask containerd's deprecation service what has actually
# been used on THIS node. Run on each node, on the 1.x runtime you are about to move off.
# It only reports features really exercised since the daemon last started, so let real workloads
# run for a while first; a clean report means a clean upgrade.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

containerd --version
echo
echo "== ctr deprecations list"
ctr deprecations list
echo
echo "== JSON (for feeding into other tooling)"
ctr deprecations list --format json
