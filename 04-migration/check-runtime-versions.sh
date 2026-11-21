#!/usr/bin/env bash
# Guide: "Migrating from containerd 1.x" - which nodes are still on containerd 1.x?
# containerd 1.7's extended support ends September 2026, and Kubernetes 1.35 is the last release
# that supports containerd 1.x. Needs kubectl access to the cluster.
set -euo pipefail

echo "NODE                                     RUNTIME                          KUBELET"
kubectl get nodes -o custom-columns=NODE:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion,KUBELET:.status.nodeInfo.kubeletVersion --no-headers |
while read -r node runtime kubelet; do
  flag=""
  [[ "$runtime" == containerd://1.* ]] && flag="  <-- containerd 1.x: upgrade needed"
  [[ "$runtime" != containerd://* ]] && flag="  <-- not containerd"
  printf '%-40s %-32s %s%s\n' "$node" "$runtime" "$kubelet" "$flag"
done
