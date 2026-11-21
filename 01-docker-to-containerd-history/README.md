# 01 · From Docker to containerd: A Short History of Kubernetes Runtimes

This guide is conceptual, so there is nothing to build. These commands show the history in practice.

## What runtime is my cluster using?

```bash
kubectl get nodes -o wide        # see the CONTAINER-RUNTIME column, e.g. containerd://1.7.x or 2.x
kubectl get nodes -o custom-columns=NODE:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion
```

## On a node (or in the lab VM)

```bash
containerd --version
ctr version                       # client and server versions
crictl info | jq '.config.containerd.defaultRuntimeName'   # runtime handler containerd uses
sudo ls /run/containerd/containerd.sock                     # the socket the kubelet talks CRI to
which docker || echo "no docker on this node"               # Docker is not what runs your containers
```

## Prove images didn't change

Docker built images to the OCI image spec, so the same image runs under containerd:

```bash
sudo nerdctl run --rm docker.io/library/hello-world
```

Next: [`02-runtime-internals`](../02-runtime-internals) takes the stack apart.
