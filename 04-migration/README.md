# 04 · Migrating from containerd 1.x

containerd 1.7's extended support ends in September 2026 and Kubernetes 1.35 is the last release that
supports containerd 1.x, so this migration is no longer optional.

| Script | Where to run | What it tells you |
|--------|--------------|------------------|
| `check-runtime-versions.sh` | anywhere with `kubectl` | Which nodes are on containerd 1.x |
| `check-deprecations.sh` | on each node (root) | Deprecated features that were **actually used** (`ctr deprecations list`) |
| `check-config.sh` | on a node | Removed/deprecated settings in `config.toml` (aufs, old shims, legacy registry config, v1alpha2) |
| `find-cri-socket-users.sh` | anywhere with `kubectl`, `jq` | Pods mounting the runtime socket or running privileged |
| `convert-schema1-image.sh` | any host with nerdctl | Pull + push an old schema 1 image to convert it |

Use [`UPGRADE-CHECKLIST.md`](UPGRADE-CHECKLIST.md) to track the sequence.

## Practising on the lab VM

The lab installs a recent containerd. To see the deprecation service on a 1.x runtime, install
containerd 1.7.x from your distribution on a spare VM (for example `sudo apt install containerd` on
Ubuntu 24.04, which ships 1.7), then run `sudo ./04-migration/check-deprecations.sh`.
The service is a 1.x feature (backported to 1.6 and 1.7).

For anything not covered here, the authoritative sources are the full 2.0 change table and release notes
at [containerd.io](https://containerd.io/) and the project's GitHub repository.
