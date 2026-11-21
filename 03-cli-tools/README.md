# 03 · containerd's CLI Tools: ctr, nerdctl, and crictl

| Tool | Talks to | Use it for |
|------|----------|-----------|
| `ctr` | containerd directly | Debugging containerd itself |
| `nerdctl` | containerd directly | Everyday container work (Docker-like) |
| `crictl` | any CRI runtime | Seeing what Kubernetes sees (Pod-aware) |

Run on a Linux machine or the lab VM (top-level README), as root.

```bash
sudo ./03-cli-tools/compare-tools.sh            # one job, three tools, and why their views differ
sudo ./03-cli-tools/crictl/crictl-demo.sh       # Pod sandbox + container with crictl (optional lab)
```

## ctr

```bash
sudo ctr images pull docker.io/library/redis:7
sudo ctr run docker.io/library/redis:7 my-redis
sudo ctr containers list
```

## nerdctl

```bash
sudo nerdctl run -d --name web -p 8080:80 nginx:1.25
sudo nerdctl ps
sudo nerdctl logs web
echo 'FROM busybox' > /tmp/Dockerfile && sudo nerdctl build -t myapp:latest /tmp   # needs buildkit
sudo nerdctl rm -f web
```

## crictl

```bash
sudo crictl images
sudo crictl ps
sudo crictl pods
sudo crictl exec -it <CONTAINER_ID> sh
sudo crictl logs <CONTAINER_ID>
```

### Which endpoint does crictl use?

`scripts/install-tools.sh` writes `/etc/crictl.yaml` with containerd's socket. Without it, crictl probes
a list of default sockets. To be explicit per command or per shell:

```bash
sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock ps
export CONTAINER_RUNTIME_ENDPOINT=unix:///run/containerd/containerd.sock
```

## Namespaces: why the tools disagree

containerd has its own namespaces. `ctr` and `nerdctl` default to `default`; Kubernetes and `crictl` use
`k8s.io`. Look across with `sudo ctr -n k8s.io containers list` or `sudo nerdctl --namespace k8s.io ps`.
`compare-tools.sh` demonstrates this.

> `crictl-demo.sh` needs a working CNI config for the Pod sandbox (installed by `install-tools.sh`).
> It is an optional lab; if sandbox creation fails, check `/etc/cni/net.d` and `/opt/cni/bin`.
