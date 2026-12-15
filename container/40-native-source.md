# Container native sources

Official documentation from the technology vendors and governing bodies for each
container paradigm.

## OCI and application containers

- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/) —
  the complete instruction set for building OCI images
- [Docker Build documentation](https://docs.docker.com/build/) —
  BuildKit, multi-stage builds, buildx, bake, build secrets
- [Podman documentation](https://docs.podman.io/) —
  daemonless, rootless OCI container engine; drop-in replacement for Docker CLI
- [containerd documentation](https://containerd.io/docs/) —
  the container runtime that Docker and Kubernetes use underneath
- [OCI Image Specification](https://github.com/opencontainers/image-spec) —
  the standard that defines image format, layers, manifests, and indexes
- [OCI Runtime Specification](https://github.com/opencontainers/runtime-spec) —
  the standard that defines how a container is configured, executed, and managed
- [OCI Distribution Specification](https://github.com/opencontainers/distribution-spec) —
  the standard registry API for pushing and pulling images and artifacts

## System containers

- [LXC documentation](https://linuxcontainers.org/lxc/) —
  the original Linux container runtime; configuration, networking, security
- [Incus documentation](https://linuxcontainers.org/incus/) —
  system container and VM manager (community fork of LXD); profiles, clustering, storage

## Pods

- [Kubernetes Pod documentation](https://kubernetes.io/docs/concepts/workloads/pods/) —
  the pod abstraction, lifecycle, shared namespaces, init containers, sidecar containers
- [Podman Pod documentation](https://docs.podman.io/en/latest/markdown/podman-pod.1.html) —
  local pod management without Kubernetes; pod create, start, stop, inspect

## Lightweight VMs

- [Apple Containers documentation](https://developer.apple.com/documentation/Containerization) —
  lightweight Linux VMs on Apple silicon with container ergonomics
- [Kata Containers documentation](https://katacontainers.io/docs/) —
  OCI-compatible runtime that runs containers inside lightweight VMs for hardware isolation
