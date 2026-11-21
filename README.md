# containerd Course:

Hands-on examples for the **containerd** course at **https://rackmint.com/learn/containerd/**.

The course covers containerd, the industry-standard container runtime behind most Kubernetes clusters:
how Kubernetes moved from Docker to containerd, what cgroups, runc, and shims do underneath, which CLI tool
to reach for (`ctr`, `nerdctl`, `crictl`), and how to migrate from containerd 1.x to 2.x. This repository
contains the commands and scripts from the guides so you can run them instead of copying snippets from the
page. Read the guide first; use this repo to follow along.

## What's inside

| Folder | Course guide | What you'll run |
|--------|--------------|-----------------|
| [`01-docker-to-containerd-history`](01-docker-to-containerd-history) | From Docker to containerd: A Short History of Kubernetes Runtimes | Commands to see which runtime you're on (conceptual guide) |
| [`02-runtime-internals`](02-runtime-internals) | Runtime Internals: cgroups, runc, and Where containerd Fits | cgroups, a bare `runc` container, limits and the shim |
| [`03-cli-tools`](03-cli-tools) | containerd's CLI Tools: ctr, nerdctl, and crictl | The same task in all three tools, a `crictl` Pod demo |
| [`04-migration`](04-migration) | Migrating from containerd 1.x | Version, deprecation, config, and CRI-socket checks |
| [`scripts`](scripts) | (all) | Lab install, Multipass VM, cleanup |

## Prerequisites

containerd runs on **Linux**, and these examples need root. Use a **disposable VM or machine**, not a
production host: the installer adds containerd to `/usr/local` and enables a systemd service.

- **On Linux:** `curl`, `tar`, `systemd`, and root access.
- **On macOS/Windows:** install [Multipass](https://multipass.run) and use the VM helper below.
- Guide 04's cluster checks (`check-runtime-versions.sh`, `find-cri-socket-users.sh`) also need
  `kubectl` pointed at a cluster (`jq` for the latter). Everything else needs no Kubernetes cluster.

## Quick start

```bash
git clone https://github.com/rackmint/containerd-course.git
cd containerd-course
```

**Linux machine or VM:**

```bash
sudo ./scripts/install-tools.sh     # containerd, runc, CNI, BuildKit, nerdctl, crictl
sudo nerdctl run --rm hello-world   # sanity check
```

**macOS/Windows with Multipass:**

```bash
./scripts/multipass-lab.sh          # creates an Ubuntu VM, mounts this repo, installs the tools
multipass shell containerd-lab
cd containerd-course
```

Then follow the guides in order using each folder's README.

## Good to know

- **Latest versions.** `install-tools.sh` installs the latest nerdctl bundle (which includes containerd and
  runc) and crictl. Pin with `NERDCTL_VERSION=v2.x.y` / `CRICTL_VERSION=v1.x.y`.
- **containerd namespaces.** `ctr` and `nerdctl` use `default`; Kubernetes and `crictl` use `k8s.io`. This is
  why the tools can disagree about what's there. See [`03-cli-tools`](03-cli-tools).
- **Debugging tools, not workload managers.** `ctr` and `crictl` are for inspection. A container you start
  with `crictl` on a real node is unknown to the kubelet, which will delete it.
- **Migration guide.** The deprecation service (`ctr deprecations list`) only reports features that have been
  used since containerd last started, so a clean result on a freshly rebuilt node proves little.
- **Check your versions.** Tool output and defaults change between releases; the
  [containerd docs](https://containerd.io/) are authoritative.

## Cleaning up

```bash
sudo ./scripts/cleanup.sh                 # remove demo containers, pods, bundle, and cgroup
multipass delete --purge containerd-lab   # if you used the VM
```

## Repository layout

```text
.
├── 01-docker-to-containerd-history/
├── 02-runtime-internals/    cgroups-explore.sh, runc-demo.sh, limits-demo.sh
├── 03-cli-tools/            compare-tools.sh, crictl/ (configs + demo)
├── 04-migration/            check-*.sh, convert-schema1-image.sh, UPGRADE-CHECKLIST.md
└── scripts/
```

## Feedback

Found a mistake or something that doesn't work? Open an issue or pull request, or send feedback
through the course at https://rackmint.com/learn/containerd/.

## License

[MIT](LICENSE)
