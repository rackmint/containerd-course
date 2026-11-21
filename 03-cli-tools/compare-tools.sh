#!/usr/bin/env bash
# Guide: "containerd's CLI Tools" - the same job in ctr, nerdctl and crictl, and why the views differ.
# containerd namespaces: ctr/nerdctl use "default"; Kubernetes/CRI uses "k8s.io".
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "ctr: minimal, debugging-only (default namespace)"
ctr images pull docker.io/library/redis:7 >/dev/null
ctr images list -q | grep redis

section "nerdctl: Docker-like. Same namespace, so it sees the same image"
nerdctl images | grep -E 'REPOSITORY|redis'

section "crictl: Kubernetes' view (k8s.io namespace). It does NOT see the image pulled above"
crictl images | grep -E 'IMAGE|redis' || echo "(no redis image: different containerd namespace)"

section "Pull via crictl, then look from containerd's side"
crictl pull docker.io/library/redis:7 >/dev/null
ctr -n k8s.io images list -q | grep redis
nerdctl --namespace k8s.io images | grep -E 'REPOSITORY|redis'

section "Pods exist only in crictl"
crictl pods
echo "(neither ctr nor nerdctl has a Pod concept)"
