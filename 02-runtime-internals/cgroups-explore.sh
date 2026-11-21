#!/usr/bin/env bash
# Guide: "Runtime Internals" - cgroups: a cgroup is a directory; a process joins by writing its PID.
# Needs root and cgroup v2 (the default on modern distributions).
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

ROOT=/sys/fs/cgroup
DEMO="$ROOT/course-demo"

echo "== Which cgroup version? (cgroup2fs = v2)"
stat -fc %T "$ROOT"

echo; echo "== Controllers available (CPU, memory, I/O, ...)"
cat "$ROOT/cgroup.controllers"

echo; echo "== Create a cgroup: it's just a directory"
mkdir -p "$DEMO"
echo "+memory" > "$ROOT/cgroup.subtree_control" 2>/dev/null || true   # delegate memory controller to children
ls "$DEMO" | head -12

echo; echo "== Limit memory to 50 MB, then put a process in it"
echo 52428800 > "$DEMO/memory.max"
sleep 300 &
PID=$!
echo "$PID" > "$DEMO/cgroup.procs"
echo "memory.max      = $(cat "$DEMO/memory.max")"
echo "/proc/$PID/cgroup = $(cat /proc/$PID/cgroup)"

echo; echo "== A process is in exactly one cgroup per hierarchy; moving it removes it from the old one"
echo "$PID" > "$ROOT/cgroup.procs"
echo "after moving back: $(cat /proc/$PID/cgroup)"

kill "$PID" 2>/dev/null || true
wait "$PID" 2>/dev/null || true
rmdir "$DEMO"
echo; echo "Cleaned up. cgroups limit resources only: no filesystem, image, or namespace isolation."
