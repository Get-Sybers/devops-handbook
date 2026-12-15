# Container Philosophy

## Core philosophy

A container isolates a workload from its host — reproducibly, declaratively,
and with the smallest surface that serves the purpose. The form of isolation
(application container, system container, pod, or lightweight VM) follows from
the workload, not from habit.

## How it manifests

- **Isolation is the point.** Whether the boundary is a namespace (Docker,
  Podman, LXC), a pod (Kubernetes, Podman), or a lightweight VM (Apple
  Containers), the purpose is the same: the workload sees only what it needs
  and nothing else.
- **Declarative specification.** The container is defined in a file that is
  linted, reviewed, and version-controlled: a Dockerfile/Containerfile for
  OCI images, a configuration file for LXC, a declaration for Apple
  Containers. The spec is the source of truth.
- **Immutability where the paradigm supports it.** OCI application containers
  are immutable — a change means a new image. System containers (LXC) and
  lightweight VMs may be mutable by nature, but configuration is still
  declared, versioned, and reproducible.
- **Smallest possible surface.** Every package, layer, or installed component
  justifies its presence. The runtime carries only what the workload needs.
- **Ephemeral by default.** State lives outside the container — in a volume,
  a database, or an object store. The container itself can be stopped and
  replaced at any moment.
- **Standards over vendors.** OCI specifications govern application containers
  and registries. Where a standard exists, follow it; where it does not,
  prefer the most portable option.

## The four paradigms

| Paradigm | Examples | Nature |
|---|---|---|
| **Application container** | Docker, Podman, containerd | Immutable image, single process, OCI standard |
| **System container** | LXC, LXD/Incus | Lightweight OS, multiple processes, persistent state |
| **Pod** | Kubernetes pod, Podman pod | Group of containers sharing network and storage namespace |
| **Lightweight VM** | Apple Containers, Kata Containers | Hardware-isolated, VM-grade boundary, container ergonomics |

Each paradigm has its own native tooling and its own strengths. The specialist
does not favour one over another — it matches the paradigm to the workload.

## Alignment with library design philosophies

**Stay native** means using each paradigm's own tools: `docker`/`podman` for
OCI images, `lxc` for system containers, Apple's container tooling for
lightweight VMs, `kubectl`/`podman pod` for pods. No abstraction layer that
papers over the differences unless the workload genuinely runs on multiple
paradigms. Base images and templates come from upstream official sources.
Signing and attestation use OCI-native mechanisms where available.
