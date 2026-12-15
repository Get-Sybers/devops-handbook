# Container

## Overview

Standards and best practices for container workloads across four paradigms:
application containers (Docker, Podman), system containers (LXC), pods
(Kubernetes, Podman), and lightweight VMs (Apple Containers). Covers image
specification, build patterns, security, publishing, and choosing the right
paradigm for the workload.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

A container isolates a workload from its host — reproducibly, declaratively,
and with the smallest surface that serves the purpose. The form of isolation
follows from the workload, not from habit.

## Key Principles

1. **Match the paradigm to the workload.** An application container for a
   single-process service. A system container for a full OS environment. A pod
   for tightly-coupled processes sharing a network. A lightweight VM for
   hardware-grade isolation with container ergonomics.
2. **Declarative specification.** The container is defined in a version-controlled
   file — Dockerfile, Containerfile, LXC config, or pod manifest. The spec is
   the source of truth.
3. **Smallest possible surface.** Every package, layer, and component justifies
   its presence. Multi-stage builds for OCI images; minimal templates for
   system containers.
4. **State lives outside.** Containers are ephemeral. Persistent data lives in
   volumes, databases, or object stores.
5. **Sign and verify.** Published images carry signatures and provenance
   attestations. Consumers verify before pulling.

## Main Native Sources

- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/) —
  OCI image specification
- [Podman documentation](https://docs.podman.io/) — daemonless OCI-compliant
  container engine and pod management
- [OCI Image Specification](https://github.com/opencontainers/image-spec) —
  the standard that application container images conform to
- [LXC documentation](https://linuxcontainers.org/lxc/) — system container
  runtime and configuration
- [Incus documentation](https://linuxcontainers.org/incus/) — system container
  and VM manager (LXD successor)
- [Apple Containers](https://developer.apple.com/documentation/Containerization) —
  lightweight Linux VMs on Apple silicon
- [Kubernetes Pod documentation](https://kubernetes.io/docs/concepts/workloads/pods/) —
  the pod abstraction

## Useful Close Sources

- [hadolint](https://github.com/hadolint/hadolint) — Dockerfile linter applying
  native best practices
- [cosign](https://github.com/sigstore/cosign) — OCI artifact signing and
  verification
- [syft](https://github.com/anchore/syft) — SBOM generation in native SPDX
  and CycloneDX formats
- [trivy](https://github.com/aquasecurity/trivy) — vulnerability scanner for
  OCI image layers
