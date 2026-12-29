# Ansible Close Sources

Third-party material that uses native Ansible means. Each entry earns its place
by reinforcing the native toolchain rather than replacing it.

## CI and workflow

- [ansible-content-actions](https://github.com/ansible/ansible-content-actions)
  — reusable GitHub Actions workflows that run native ansible-lint, ansible-test
  sanity/unit/integration, molecule, and changelog generation. The
  [CI workflow](guides/03-ansible-ci-workflow.md) calls these.

- [pre-commit](https://pre-commit.com/) — runs ansible-lint, yamllint, and
  gitleaks as git hooks. The local complement to CI — same native tools, same
  pins, triggered before push.

## Security tooling

- [gitleaks](https://github.com/gitleaks/gitleaks) — scans the repository and
  its history for committed secrets. Runs in both pre-commit hooks and CI.
  Complements `ansible-vault` (native) by catching secrets that escape the
  vault.

- [cosign](https://github.com/sigstore/cosign) — signs container images and
  attestations using OCI-native mechanisms. Used to sign execution environments
  built with the native `ansible-builder`.

- [trivy](https://github.com/aquasecurity/trivy) — vulnerability scanner for
  container images. Gates execution environment images before promotion.

- [syft](https://github.com/anchore/syft) — generates SBOMs from container
  images in native SPDX and CycloneDX formats. Paired with cosign for
  attestation.
