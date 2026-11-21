# 02 · Runtime Internals: cgroups, runc, and Where containerd Fits

Run these on a Linux machine or the lab VM (see the top-level README). All need `sudo`.

```bash
sudo ./02-runtime-internals/cgroups-explore.sh   # a cgroup is a directory; limit memory, move a process
sudo ./02-runtime-internals/runc-demo.sh         # rootfs + config.json -> a running container, no daemon
sudo ./02-runtime-internals/limits-demo.sh       # limits applied by containerd/runc, and the shim process
```

| Script | Layer from the guide |
|--------|---------------------|
| `cgroups-explore.sh` | cgroups: kernel resource control, v1 vs v2, one cgroup per process per hierarchy |
| `runc-demo.sh` | runc: OCI runtime spec, `rootfs` and `config.json`, `runc spec`, `runc run` |
| `limits-demo.sh` | containerd + shim: resource limits applied through cgroups, process tree |

Follow the whole path yourself:

```bash
sudo nerdctl run -d --name web nginx:1.25
ps -eo pid,ppid,cmd --forest | grep -E 'containerd|shim|nginx' | grep -v grep
sudo nerdctl rm -f web
```

Inspect an existing `config.json` after `runc-demo.sh`: `jq . 02-runtime-internals/bundle/config.json`.
The shape (capabilities, mounts, namespaces) mirrors a Pod spec, one layer closer to the kernel.

Cleanup: `sudo ./scripts/cleanup.sh`
