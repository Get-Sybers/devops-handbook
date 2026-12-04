# get-sybers/.github

Organisation-wide CI/CD: the reusable workflows every repository calls, the
starter workflow templates shown under *Actions → New workflow*, and the
composite action that reads linter versions from a repository's
`.pre-commit-config.yaml`. The standard behind it is
*05 — Linting, conformance and the merge gate* in the Ansible Standards set.

Licence: see `LICENSE`.

## Reusable workflows (`.github/workflows/`)

| Workflow | Called by | Does |
| --- | --- | --- |
| `reusable-lint.yml` | every `ci.yml` | prek hooks on all files, offline link check, gitleaks over history, must-have files, PR title |
| `reusable-go.yml` | Go `ci.yml` | `make conform`, golangci-lint annotations, govulncheck, standalone build on x64 and arm64 |
| `reusable-shell.yml` | shell `ci.yml` | `make conform` with pinned shellcheck/shfmt and bats |
| `reusable-ansible.yml` | collection `ci.yml` | ansible-lint action, pin check, ansible-content-actions changelog/build-import/sanity/unit/integration, molecule matrix |
| `reusable-container.yml` | image `ci.yml` | hadolint, buildx bake, trivy (+SARIF), syft SBOM, cosign sign/attest, GitHub attestations, push to GHCR |
| `reusable-links.yml` | `links.yml` (nightly) | lychee online; opens/updates one "Link checker report" issue |
| `reusable-update.yml` | `update.yml` (weekly) | `prek update`, `go get -u`, `upgrade_pins.py`; one pull request |
| `reusable-release-go.yml` | Go `release.yml` | GoReleaser + attested release assets |

Third-party actions are pinned to commit SHAs **here, once**; Dependabot on
this repository bumps them for every caller. Callers reference these
workflows with `@main` on purpose (see `.pinact.yaml` / `.github/zizmor.yml`).

## Workflow templates (`workflow-templates/`)

`ci-go`, `ci-shell`, `ci-ansible`, `ci-container`, `links`, `update`,
`release-go`, `release-ansible`, `scorecard`. Each has a `.properties.json`;
`filePatterns` makes the right template surface first (e.g. `go.mod`,
`galaxy.yml`, `Dockerfile`). `$default-branch` is substituted by GitHub.

## Composite action (`.github/actions/lint-versions`)

Outputs the `rev:` of golangci-lint, ansible-lint, shellcheck, shfmt, gitleaks,
actionlint, zizmor, yamllint, the hadolint image tag and the pinact version
from the calling repository's `.pre-commit-config.yaml`, so CI and the local
hooks always run the same versions.

## Changing this repository

Every change here reaches every repository. `CODEOWNERS` routes it to
`@get-sybers/owners`; the `CI` workflow lints the reusable workflows, runs
actionlint/pinact over the templates (with `$default-branch` substituted) and
self-tests the composite action. Keep the `all_green` job name stable — it is
the status check every ruleset requires.
