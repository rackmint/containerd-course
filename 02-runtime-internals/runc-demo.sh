#!/usr/bin/env bash
# Guide: "Runtime Internals" - runc: a rootfs + a config.json is all it needs to start a container.
# Needs root, nerdctl (to get a root filesystem from an image), runc, and jq.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }
cd "$(dirname "$0")"

IMAGE="${IMAGE:-docker.io/library/busybox:latest}"
rm -rf bundle && mkdir -p bundle/rootfs && cd bundle

echo "== 1. Root filesystem: export an image's filesystem layers"
nerdctl rm -f runc-source >/dev/null 2>&1 || true
nerdctl create --name runc-source "$IMAGE" >/dev/null
nerdctl export runc-source | tar -C rootfs -xf -
nerdctl rm runc-source >/dev/null
ls rootfs | head

echo; echo "== 2. config.json: generated with 'runc spec'"
runc spec
# Make it non-interactive and give it something to print
jq '.process.terminal = false
    | .process.args = ["sh","-c","echo hello from runc; echo hostname: $(hostname); echo cgroup: $(cat /proc/self/cgroup)"]' \
   config.json > config.tmp && mv config.tmp config.json
jq '{args: .process.args, namespaces: [.linux.namespaces[].type], capabilities: .process.capabilities.bounding}' config.json

echo; echo "== 3. Run it: runc creates the namespaces, applies cgroups, starts the process"
runc run course-demo-container
echo; echo "runc has no concept of images, a daemon, or Kubernetes. It runs one container from this bundle."
