#!/usr/bin/env bash
# Guide: "Migrating from containerd 1.x" - scan a containerd config for settings removed or
# deprecated in 2.0. A static check; check-deprecations.sh is the authoritative runtime view.
# Usage: ./04-migration/check-config.sh [/etc/containerd/config.toml]
set -uo pipefail
CONFIG="${1:-/etc/containerd/config.toml}"
[[ -r "$CONFIG" ]] || { echo "Cannot read $CONFIG" >&2; exit 1; }

hits=0
check() { # pattern, explanation
  if grep -nE "$1" "$CONFIG" >/dev/null; then
    echo "FOUND: $2"; grep -nE "$1" "$CONFIG" | sed 's/^/    /'; hits=$((hits+1))
  fi
}

check 'io\.containerd\.runtime\.v1\.linux|io\.containerd\.runc\.v1' "oldest shim implementations removed in 2.0 (use io.containerd.runc.v2)"
check 'aufs'                                                         "aufs snapshotter removed (use overlayfs)"
check 'registry\.mirrors|registry\.configs'                          "legacy CRI registry mirror/config options deprecated (use hosts.toml)"
check 'v1alpha2'                                                     "CRI v1alpha2 support removed (use CRI v1)"

[[ $hits -eq 0 ]] && echo "No removed or deprecated settings found in $CONFIG" || echo; echo "$hits finding(s)."
