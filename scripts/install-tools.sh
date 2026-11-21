#!/usr/bin/env bash
# Installs a complete lab on a Linux machine (run as root: sudo ./scripts/install-tools.sh):
#   containerd + runc + CNI plugins + BuildKit + nerdctl  (from the official nerdctl-full bundle)
#   crictl                                                  (from kubernetes-sigs/cri-tools)
# and writes /etc/crictl.yaml pointing crictl at containerd's socket.
#
# Override versions with NERDCTL_VERSION=v2.x.y and CRICTL_VERSION=v1.x.y.
# Use a throwaway VM: this installs into /usr/local and enables a containerd systemd service.
set -euo pipefail
cd "$(dirname "$0")/.."

[[ "$(uname -s)" == "Linux" ]] || { echo "Linux only (see scripts/multipass-lab.sh)" >&2; exit 1; }
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

case "$(uname -m)" in
  x86_64)        ARCH=amd64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

latest() { curl -fsSL "https://api.github.com/repos/$1/releases/latest" | grep -m1 '"tag_name"' | cut -d'"' -f4; }
NERDCTL_TAG="${NERDCTL_VERSION:-$(latest containerd/nerdctl)}"
CRICTL_TAG="${CRICTL_VERSION:-$(latest kubernetes-sigs/cri-tools)}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# Small helpers used by the lab scripts
if command -v apt-get >/dev/null; then
  apt-get update -qq && apt-get install -y -qq jq curl iptables >/dev/null
fi

echo "==> nerdctl-full ${NERDCTL_TAG} (containerd, runc, CNI, BuildKit, nerdctl)"
curl -fsSL -o "$TMP/nerdctl-full.tgz" \
  "https://github.com/containerd/nerdctl/releases/download/${NERDCTL_TAG}/nerdctl-full-${NERDCTL_TAG#v}-linux-${ARCH}.tar.gz"
tar -C /usr/local -xzf "$TMP/nerdctl-full.tgz"

echo "==> crictl ${CRICTL_TAG}"
curl -fsSL -o "$TMP/crictl.tgz" \
  "https://github.com/kubernetes-sigs/cri-tools/releases/download/${CRICTL_TAG}/crictl-${CRICTL_TAG}-linux-${ARCH}.tar.gz"
tar -C /usr/local/bin -xzf "$TMP/crictl.tgz"

cat > /etc/crictl.yaml <<'YAML'
# Without this file crictl probes a list of default sockets. Be explicit.
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
YAML

# CRI looks for CNI plugins in /opt/cni/bin; the bundle installs them under /usr/local/libexec/cni
mkdir -p /opt/cni /etc/cni/net.d
[[ -e /opt/cni/bin ]] || ln -s /usr/local/libexec/cni /opt/cni/bin
cp 03-cli-tools/crictl/10-lab-bridge.conflist /etc/cni/net.d/10-lab-bridge.conflist

systemctl daemon-reload
systemctl enable --now containerd
systemctl enable --now buildkit 2>/dev/null || true

echo
containerd --version
runc --version | head -1
nerdctl --version
crictl --version
echo "Ready. Try: sudo nerdctl run --rm hello-world"
