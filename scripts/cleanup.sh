#!/usr/bin/env bash
# Removes everything the lab scripts create (containers, pods, bundle, demo cgroup). Run as root.
set -uo pipefail
cd "$(dirname "$0")/.."

nerdctl rm -f limited runc-source 2>/dev/null
for p in $(crictl pods -q --name demo-sandbox 2>/dev/null); do crictl stopp "$p" >/dev/null; crictl rmp "$p" >/dev/null; done
rm -rf 02-runtime-internals/bundle
[[ -d /sys/fs/cgroup/course-demo ]] && rmdir /sys/fs/cgroup/course-demo 2>/dev/null
echo "Cleaned up."
