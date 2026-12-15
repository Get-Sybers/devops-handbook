# Repository layout

The repository layout gives each concern one owner and keeps generated output outside
the source tree.

## Root files

| File | Purpose |
| --- | --- |
| `README.md` | Project overview and entry points |
| `CHANGELOG.md` | Keep a Changelog record under `## [Unreleased]` |
| `LICENSE` | Project licence |
| `SECURITY.md` | Vulnerability-reporting policy |
| `Makefile` | Shared `tidy`, `conform`, `full` and `upgrade` gates |
| `.gitignore` | Secrets, local state, tool caches and build output |
| `.pre-commit-config.yaml` | Local format, lint and secret checks |
| `.gitleaks.toml` | Repository-specific secret-scanning rules |
| `docs/` | Architecture, schemas and standards |
| `scripts/` | Build helpers and generators |
| `src/` or `Sources/` | Library and application source |
| `tests/` or `Tests/` | Tests and golden fixtures |

## Platform configuration

GitHub repository policy lives under `.github/`. GitLab repository policy lives under
`.gitlab/`, with pipeline jobs in `.gitlab-ci.yml`.

Keep CI policy in one place, but keep project gates runnable locally through `Makefile`
targets. The CI pipeline calls the same gates rather than reproducing them.

## Template composition

Repository templates compose in numeric order:

1. `000-git/` supplies Git and editor hygiene.
2. A language layer adds the source layout and language gate.
3. `100-github/` or `200-gitlab/` adds platform policy.
4. A platform-language layer adds CI and release workflows.

Generated files and local IDE state do not belong in the source layout. Test fixtures
remain under `tests/<target>/testdata/`.
