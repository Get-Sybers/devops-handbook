# Container close sources

Third-party tools and references that use native means. Each tool listed
operates on native container formats (OCI images, Dockerfiles, container
registries) rather than introducing its own abstractions.

## Linting

- [hadolint](https://github.com/hadolint/hadolint) —
  Dockerfile linter. Parses the Dockerfile AST and applies best-practice rules
  (pinned base images, combined RUN instructions, no `apt-get upgrade`).
  Integrates shellcheck for `RUN` instruction shell analysis. Configurable via
  `.hadolint.yaml`.

## Security scanning

- [trivy](https://github.com/aquasecurity/trivy) —
  vulnerability scanner for OCI image layers, filesystems, and git repositories.
  Reads native image manifests; supports CRITICAL/HIGH gating in CI. Outputs
  SARIF for code-scanning integration.
- [grype](https://github.com/anchore/grype) —
  vulnerability scanner for container images and filesystems. Reads OCI images
  natively. An alternative to trivy with a different vulnerability database.

## Signing and attestation

- [cosign](https://github.com/sigstore/cosign) —
  OCI artifact signing and verification. Signs image digests and attaches
  signatures as OCI artifacts in the same registry. Supports keyless signing
  via Sigstore's Fulcio CA and Rekor transparency log. Attests SBOMs,
  provenance, and custom predicates.

## SBOM generation

- [syft](https://github.com/anchore/syft) —
  generates software bills of materials from container images, filesystems, and
  archives. Outputs SPDX and CycloneDX formats. Reads OCI image layers
  natively to catalogue installed packages, language dependencies, and files.

## Build orchestration

- [docker-bake](https://docs.docker.com/build/bake/) —
  declarative build orchestration using HCL or JSON. Defines multi-target,
  multi-platform builds in a `docker-bake.hcl` file. Integrates with
  `docker/metadata-action` for tag and label injection in CI.
