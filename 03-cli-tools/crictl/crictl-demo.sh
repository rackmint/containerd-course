#!/usr/bin/env bash
# Guide: "containerd's CLI Tools" - crictl is Pod-aware: sandbox (Pod) first, then containers in it.
# Needs the CNI config installed by scripts/install-tools.sh. Optional lab; see the README.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }
cd "$(dirname "$0")"

POD="$(crictl runp pod-config.json)"
trap 'crictl stopp "$POD" >/dev/null 2>&1; crictl rmp "$POD" >/dev/null 2>&1' EXIT

crictl pull docker.io/library/nginx:1.25 >/dev/null
CTR="$(crictl create "$POD" container-config.json pod-config.json)"
crictl start "$CTR" >/dev/null
sleep 2

echo "== crictl pods";  crictl pods
echo; echo "== crictl ps";  crictl ps
echo; echo "== crictl logs"; crictl logs "$CTR" | head -5 || true
echo; echo "== crictl exec"; crictl exec "$CTR" nginx -v
echo
echo "This Pod is unknown to Kubernetes. On a real node, the kubelet would delete it as drift."
echo "Cleaning up..."
