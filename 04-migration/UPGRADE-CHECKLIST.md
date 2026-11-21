# containerd 1.x to 2.x upgrade checklist

Follows the sequence in the guide. Tick each item per cluster.

- [ ] Run `./04-migration/check-runtime-versions.sh` to see which nodes are on containerd 1.x
- [ ] Move to the latest 1.7.x patch release first, so the deprecation service is accurate
- [ ] Run production traffic long enough for real usage patterns to appear
      (the deprecation state resets whenever containerd restarts or a node is rebuilt)
- [ ] On every node: `sudo ./04-migration/check-deprecations.sh`
- [ ] Scan configs: `sudo ./04-migration/check-config.sh`
- [ ] Find tools on the CRI socket: `./04-migration/find-cri-socket-users.sh`
- [ ] Remediate findings
  - [ ] Schema 1 images: `./04-migration/convert-schema1-image.sh <image>`
  - [ ] Tooling still calling CRI v1alpha2: update or replace
  - [ ] Deprecated registry syntax: move to `hosts.toml`
  - [ ] aufs snapshotter or old shims: switch to overlayfs / `io.containerd.runc.v2`
- [ ] Re-run the deprecation check and confirm it comes back clean
- [ ] Upgrade a test cluster or a subset of nodes to 2.x, then roll out broadly
- [ ] Remember: Kubernetes 1.35 is the last release that supports containerd 1.x

Managed Kubernetes? Check whether your provider surfaces these warnings in node conditions or its console.
