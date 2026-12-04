# Ansible Developer Ecosystem

## The sanctioned toolchain (ansible-dev-tools, pinned around 26.9.0)
- `ansible-dev-tools` — the umbrella suite that bundles the components below.
- `ansible-creator` — scaffolds collections and content. Owned in practice by Standard 01.
- `ansible-dev-environment` (`ade`) — installs collections editable, like a Python module. Owned by Standard 01.
- `ansible-lint` — static linting of content. Used by Standards 01 and 02.
- `ansible-navigator` — runs and inspects playbooks. Owned by Standard 01.
- `ansible-builder` — builds execution environments.
- `ansible-runner` — programmatic playbook execution.
- `antsibull-docs` — collection documentation.
- `antsibull-nox` — collection testing.
- `tox-ansible` + `tox` — generate and drive the sanity/unit/integration test matrix. Used by Standards 02 and 03.
- `molecule` — role testing.
- `vscode-ansible` — editor integration for the whole loop.
