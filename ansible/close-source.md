# Ansible Close Sources

Third-party material that uses native Ansible means. Each entry earns its place
by reinforcing the native toolchain rather than replacing it.

## Practices and patterns

- [Good Practices for Ansible (GPA)](https://redhat-cop.github.io/automation-good-practices/)
  — the Red Hat Communities of Practice field guide. Covers role interfaces,
  inventory design, the landscape/type/function/component layering, and release
  pipelines. All advice uses native Ansible constructs. The source for Part III
  of the standards.
  ([source](https://github.com/redhat-cop/automation-good-practices))

- [OASIS meta_standards](https://github.com/oasis-roles/meta_standards) — role
  standards from the OASIS metastandards project. GPA derives its role
  conventions from this. Covers argument specs, defaults patterns, and role
  interface contracts using native mechanisms.

## CI and workflow

- [ansible-content-actions](https://github.com/ansible/ansible-content-actions)
  — reusable GitHub Actions workflows that run native ansible-lint, ansible-test
  sanity/unit/integration, molecule, and changelog generation. The CI workflow
  (Standard 03) calls these.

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

## Free-tier infrastructure

- [AWX](https://github.com/ansible/awx) — the free upstream of Automation
  Controller. Provides scheduling, RBAC, and a web UI for `ansible-playbook`
  runs. Requires Kubernetes.

- [fedora.linux_system_roles](https://galaxy.ansible.com/ui/standalone/roles/?namespace=fedora)
  — the free upstream of `redhat.rhel_system_roles`. Same roles, same
  functionality, published on Galaxy and pinnable like any other dependency.

- [pulp_ansible](https://github.com/pulp/pulp_ansible) — self-hosted
  collection repository. The free equivalent of Private Automation Hub.
