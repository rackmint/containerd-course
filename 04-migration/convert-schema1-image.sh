#!/usr/bin/env bash
# Guide: "Migrating from containerd 1.x" - Docker schema 1 images are disabled by default in 2.0.
# containerd converts schema 1 images on pull, so pull once and push back to your registry.
# Usage: sudo ./04-migration/convert-schema1-image.sh registry.example.com/team/old-image:1.0
set -euo pipefail
[[ $# -eq 1 ]] || { echo "Usage: $0 <image>" >&2; exit 1; }
IMAGE="$1"

nerdctl pull "$IMAGE"
nerdctl push "$IMAGE"
echo "Pushed $IMAGE again; the registry copy is now stored in a supported format."
echo "Requires push access and that you are logged in (nerdctl login)."
