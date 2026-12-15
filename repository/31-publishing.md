# Publishing and Release Practices

Standards for versioning, releasing, and distributing artifacts from repositories. These apply to all artifact types — binaries, libraries, container images, collections — regardless of platform.

## 1. Versioning

- Use Semantic Versioning (`MAJOR.MINOR.PATCH`) for all released artifacts.
- Use Keep a Changelog format with an `[Unreleased]` section that is populated as work is merged, not retroactively at release time. Use changelog fragments or conventional commits to build the changelog automatically.
- Tag releases with immutable version tags (`v1.2.3`). Once published, a tag must never be moved or deleted.
- Consumers should pin to a version tag or digest, never to a mutable reference like `latest` or a branch name.

## 2. Release workflow

- Releases should be created through a CI/CD pipeline triggered by a version tag, not by manual upload.
- The release pipeline should build from the tagged commit, run the full test and conformance gate, and only publish if all checks pass.
- Include release notes (generated from the changelog) with every release.
- For binaries: build for all supported OS/architecture combinations, generate checksums, and attach them as release assets.
- For libraries and packages: publish to the appropriate registry (npm, PyPI, Galaxy, Go module proxy) with the correct metadata and licensing.

## 3. Artifact signing and provenance

- Sign all released artifacts so consumers can verify authenticity. Use keyless signing (Sigstore/cosign) where possible to avoid key management overhead.
- Attach build provenance attestations to every release. Provenance should record the source commit, the builder identity, the build inputs, and the pipeline that produced the artifact.
- Verification should be straightforward for consumers — document the verification command in the README or release notes.

## 4. Software Bill of Materials (SBOM)

- Generate an SBOM for every released artifact, in a standard format (SPDX JSON or CycloneDX).
- Attach the SBOM as a release asset and, for container images, as a registry attestation alongside the image.
- The SBOM should cover both direct and transitive dependencies, including base image contents for containers.
- Use dependency and container scanning in CI to generate the SBOM automatically — do not maintain it by hand.

## 5. Container image publishing

### Build

- Use multi-stage Dockerfiles: build on a full image, run on a minimal base (distroless, scratch, or Alpine). The runtime image should contain only what the application needs.
- Build for multiple architectures (at minimum `linux/amd64` and `linux/arm64`) using `docker buildx` or equivalent. Single-architecture images limit where the artifact can be deployed.
- Pin base images by both tag and digest. Use Dependabot or Renovate to keep them current.
- Run hadolint (or equivalent) on every Dockerfile in CI. Enforce a failure threshold — no ignored rules by default.

### Publish

- Push images to a container registry scoped to the project or organisation (GHCR, GitLab Container Registry, ECR, etc.).
- Tag images consistently: `vX.Y.Z`, `X.Y`, `X` on release tags; the full commit SHA on every push; `latest` follows the default branch (not the newest release).
- Never push images from PR/MR builds to the registry. Build and load locally for validation; push only from the default branch and release tags.
- Run vulnerability scanning (Trivy, Grype) on every built image. Fail the pipeline on critical or high unfixed vulnerabilities.
- After pushing, sign the image digest with cosign and attach SBOM and provenance attestations to the registry.

### Verification

Consumers should be able to verify any published image:

```sh
# Verify provenance attestation
gh attestation verify oci://registry/org/repo@sha256:<digest> -R org/repo

# Verify cosign signature
cosign verify registry/org/repo@sha256:<digest> \
  --certificate-identity-regexp '^https://github.com/org/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Document the signing identity (which workflow or service account signs) so consumers know what to verify against.

## 6. Registry security

- Restrict who can push to the registry. Write access should be limited to CI pipelines and release automation, not individual developers.
- For self-hosted registries, restrict access to localhost or a known set of hosts. Use TLS for all registry communication.
- Disable automatic container registry creation on new projects unless your workflow requires it. Prefer explicit opt-in.
- Regularly scan and clean up old, untagged images to reduce storage and attack surface.

## 7. Dependency publishing

For teams that publish shared libraries or packages:

- Scope dependencies with bounded version constraints (e.g. `>=1.2.0,<2.0.0`) so consumers are protected from breaking changes.
- Pin exact versions in lock files and CI, but publish with range constraints so downstream consumers can resolve compatible versions.
- Include a pin-checking mechanism in CI that validates all declared dependencies resolve to exact, available versions.
- Run an upgrade script on a schedule (weekly) that bumps pins to the latest within their bounds, opens a PR, and runs the full test suite against the updated set.

## Sources

- Sigstore / cosign documentation
- NIST SP 800-53 Rev. 5 — SA (System and Service Acquisition), SR (Supply Chain Risk Management)
- GitLab Hardening Recommendations — Configuration (Container Registry)
- GitLab NIST 800-53 Compliance Guide — Supply Chain Risk Management, System Development Lifecycle
- OpenSSF SLSA Framework (Supply-chain Levels for Software Artifacts)
