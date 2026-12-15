# Container best practices

## Choosing the paradigm

| Workload | Paradigm | Reason |
|---|---|---|
| A single-process service deployed as an immutable artifact | Application container (Docker, Podman) | OCI standard, widest tooling support, CI/CD native |
| A full OS environment for development, testing, or legacy services | System container (LXC, Incus) | Multiple processes, persistent state, lower overhead than a VM |
| Tightly-coupled processes sharing network and storage | Pod (Kubernetes, Podman) | Co-scheduled, co-located, shared localhost and volumes |
| A workload requiring hardware-grade isolation with container ergonomics | Lightweight VM (Apple Containers, Kata Containers) | VM boundary, container workflow, no shared kernel |

Choose the paradigm before choosing the tool. The wrong paradigm with the right tool is worse than the right paradigm with any tool.

## Application containers (OCI)

### Image construction

- **Multi-stage builds always.** Separate the build environment from the runtime stage. The build stage installs compilers, SDKs, and build dependencies. The runtime stage copies only the built artifact.
- **Minimal base images.** Start from a distroless, scratch, or Alpine base. Every package in the runtime stage justifies its presence.
- **Pin base images by digest.** A tag is mutable — `ubuntu:24.04` changes underneath you. Pin the digest alongside the tag: `ubuntu:24.04@sha256:<digest>`. Dependabot raises the digest.
- **One process per container.** The container runs one executable. If a sidecar is needed, it is a separate image in a pod, not a second process.
- **Non-root by default.** Set `USER` in the Dockerfile. Do not defer this to orchestration. The process runs as a non-root user with no capabilities beyond what it needs.
- **No secrets in the image.** Build arguments that carry secrets use `--mount=type=secret`. Environment variables and mounted volumes deliver secrets at runtime. Nothing sensitive is baked into a layer.
- **Reproducible builds.** Pin every package version. Avoid `apt-get upgrade` or `dnf update` — pin the base image digest instead. The same Dockerfile and build context produce the same layers.

### Registry and distribution

- **OCI-compliant registries.** Push to registries that implement the OCI Distribution Specification. No proprietary artifact stores when a standard registry suffices.
- **Tag conventions.** `vX.Y.Z` for releases. `X.Y` and `X` for major/minor tracking. `sha-<commit>` for every push. `latest` follows the default branch and is never pinned by a consumer.
- **Sign every image.** `cosign sign` on the image digest after push. The signing identity is the CI workflow, verified by certificate.
- **Attest provenance.** SLSA provenance attestation attached to the image. Consumers verify the image was built from the expected source and workflow.
- **Generate an SBOM.** `syft` produces an SPDX or CycloneDX SBOM from the final image. Attached as an OCI artifact alongside the image.
- **Scan before publish.** `trivy` gates the pipeline on CRITICAL and HIGH vulnerabilities with available fixes. Unfixed vulnerabilities are tracked, not gated.

### Dockerfile conventions

- **Order layers by change frequency.** Static layers (base image, system packages) first. Application dependencies next. Application code last. This maximises cache hits.
- **Combine related `RUN` instructions.** Reduce layer count. Clean up caches in the same layer that creates them (`apt-get clean && rm -rf /var/lib/apt/lists/*`).
- **Use `COPY`, not `ADD`.** `ADD` has implicit behaviours (URL fetching, tar extraction) that obscure what enters the image. `COPY` is explicit.
- **Set `HEALTHCHECK`.** The container reports its own readiness. Orchestrators use this; standalone containers benefit from it.

## System containers (LXC / Incus)

- **Declarative configuration.** Define the container in a configuration file or Incus profile. Version-control the config alongside the workload it serves.
- **Upstream templates.** Use official distribution images from the LXC or Incus image server. No custom base images unless the upstream template genuinely cannot serve.
- **Resource limits.** Set CPU, memory, and storage limits in the config. A system container without limits is a VM without guardrails.
- **Network isolation.** Use bridged or macvlan networking with explicit firewall rules. Do not expose the host network to a system container by default.
- **Snapshot before change.** System containers are mutable. Snapshot before configuration changes so rollback is instant.
- **No OCI patterns forced.** A system container is not an application container. It runs init, runs multiple services, and persists state. Apply application-container patterns (immutability, single process) only where they fit.

## Pods

- **Co-locate what must share.** Containers in a pod share `localhost` and can share volumes. Place containers in the same pod only when they must communicate over localhost or share files on disk.
- **One main container, sidecars support it.** The pod has a primary workload container. Sidecars handle logging, proxying, or configuration injection. The sidecar lifecycle follows the main container.
- **Declare resource requests and limits.** Every container in the pod declares CPU and memory requests (scheduling) and limits (enforcement).
- **Pod manifests are YAML.** Write the manifest directly. Do not generate it from an abstraction unless the abstraction solves a genuine complexity problem (Helm for parameterised deploys, Kustomize for environment overlays).

## Lightweight VMs (Apple Containers, Kata Containers)

- **Use for isolation, not convenience.** A lightweight VM adds overhead. Use it when the workload requires a hardware-grade boundary — untrusted code execution, multi-tenant isolation, or compliance requirements that demand a separate kernel.
- **Native tooling.** Use Apple's container CLI and framework on Apple silicon. Use Kata Containers with containerd or CRI-O on Linux. No Docker shims when the native runtime is purpose-built.
- **Treat as ephemeral.** Even though a lightweight VM can persist, treat it as replaceable. State lives outside. Configuration is declarative and version-controlled.
- **Image reuse.** Where the runtime supports OCI images (Kata Containers does), reuse the same images built for application containers. Build once, run in either runtime.
