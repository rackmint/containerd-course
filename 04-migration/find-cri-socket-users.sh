#!/usr/bin/env bash
# Guide: "Migrating from containerd 1.x" - CRI v1alpha2 removal: third-party agents that talk to the
# CRI socket directly (monitoring, security scanners) are the real risk. Find Pods that mount a
# container runtime socket or run privileged. Needs kubectl and jq.
set -euo pipefail

echo "== Pods mounting a container runtime socket"
kubectl get pods -A -o json | jq -r '
  .items[] | . as $p
  | .spec.volumes[]? | select(.hostPath.path? | test("containerd.sock|crio.sock|docker.sock"))
  | "\($p.metadata.namespace)/\($p.metadata.name)\t\(.hostPath.path)"' | sort -u

echo
echo "== Privileged containers"
kubectl get pods -A -o json | jq -r '
  .items[] | . as $p
  | .spec.containers[] | select(.securityContext.privileged == true)
  | "\($p.metadata.namespace)/\($p.metadata.name)\t\(.name)"' | sort -u

echo
echo "Check each of these tools' docs for CRI v1 support before upgrading."
