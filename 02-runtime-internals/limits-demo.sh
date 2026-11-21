#!/usr/bin/env bash
# Guide: "Runtime Internals" - see the cgroup limits containerd/runc applied to a container,
# and the shim process that keeps it supervised independently of the containerd daemon.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

nerdctl rm -f limited >/dev/null 2>&1 || true
nerdctl run -d --name limited --memory 64m --cpus 0.5 docker.io/library/busybox:latest sleep 600 >/dev/null

PID="$(nerdctl inspect --format '{{.State.Pid}}' limited)"
CG="$(cut -d: -f3 /proc/$PID/cgroup)"
echo "Container process PID on the host: $PID"
echo "Its cgroup:                         $CG"
echo "memory.max = $(cat /sys/fs/cgroup$CG/memory.max)   (64 MB = 67108864)"
echo "cpu.max    = $(cat /sys/fs/cgroup$CG/cpu.max)   (quota period; 0.5 CPU = 50000 100000)"

echo; echo "== Process tree: containerd and the shim are separate processes"
ps -eo pid,ppid,cmd --forest | grep -E 'containerd|shim|sleep 600' | grep -v grep
echo
echo "The shim (containerd-shim-runc-v2) is the container's parent, not the containerd daemon,"
echo "so restarting containerd doesn't kill running containers."

nerdctl rm -f limited >/dev/null
