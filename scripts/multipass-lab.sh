#!/usr/bin/env bash
# Optional: containerd only runs on Linux. On macOS/Windows, create an Ubuntu VM with Multipass
# (https://multipass.run), mount this repo into it, and install the tools.
set -euo pipefail
cd "$(dirname "$0")/.."

multipass launch 24.04 --name containerd-lab --cpus 2 --memory 4G --disk 20G
multipass mount "$PWD" containerd-lab:/home/ubuntu/containerd-course
multipass exec containerd-lab -- sudo /home/ubuntu/containerd-course/scripts/install-tools.sh
echo
echo "Done. Enter the lab with:  multipass shell containerd-lab"
echo "Then:                      cd containerd-course"
echo "Remove it later with:      multipass delete --purge containerd-lab"
