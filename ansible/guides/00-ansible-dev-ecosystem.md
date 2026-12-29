# Ansible Developer Ecosystem

## The Ansible toolchain

- `ansible-creator` — scaffolds collections and content. Covered in [Building Collections](01-ansible-collection-builder.md).
- `ansible-galaxy` — imports collections and roles from GitHub into `.ansible/`. Covered in [Importing Content](05-ansible-importing-content.md).
- `ansible-lint` — static linting of content. Used in [Building Collections](01-ansible-collection-builder.md) and [Content Standards](02-ansible-content-standards.md).
- `ansible-navigator` — runs and inspects playbooks. Covered in [Building Collections](01-ansible-collection-builder.md).
- `ansible-builder` — builds execution environments.
- `ansible-runner` — programmatic playbook execution.
- `antsibull-docs` — collection documentation.
- `antsibull-nox` — collection testing.
- `tox-ansible` + `tox` — generate and drive the sanity/unit/integration test matrix. Used in [Content Standards](02-ansible-content-standards.md) and the [CI Workflow](03-ansible-ci-workflow.md).
- `molecule` — role testing.
- `vscode-ansible` — editor integration for the whole loop.
