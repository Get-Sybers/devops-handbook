# Repository standards

The repository section defines how source repositories are laid out, protected, built,
tested, published and maintained.

## Guides

- [Repository layout](21-layout.md) — directory and file ownership.
- [Best practices](10-best-practices.md) — repository security and operating practices.
- [CI pipelines](20-ci-pipelines.md) — local, GitHub Actions and GitLab CI gates.
- [Hardening CI](30-harden-ci.md) — controls for supply-chain and pipeline security.
- [Publishing](31-publishing.md) — versioning, signing and artifact release.

## Templates

The `template/` directory contains composable repository layers:

| Range | Purpose |
| --- | --- |
| `000-git/` | Git hygiene, editor rules, secret scanning and base documentation |
| `001-go/` | Go module layout, formatting, testing and release configuration |
| `002-ansible/` | Ansible collection layout, linting, testing and changelogs |
| `003-shell/` | Shell library layout, Bats tests and ShellCheck configuration |
| `004-container/` | Container build, linting and execution environment configuration |
| `100-github/` | GitHub repository policy and shared automation |
| `101-github-go/` | GitHub workflows for Go repositories |
| `102-github-ansible/` | GitHub workflows for Ansible collections |
| `103-github-shell/` | GitHub workflows for Shell repositories |
| `104-github-container/` | GitHub workflows for container repositories |
| `200-gitlab/` | GitLab merge-request and CI baseline |
