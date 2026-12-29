# Ansible Native Sources

First-party references from the Ansible project and its upstream maintainers.
These are the authoritative sources for the standards this specialisation
enforces.

## Core runtime

- [Ansible documentation](https://docs.ansible.com/) — the user guide, module
  index, playbook guide, and `ansible-doc` for per-module argument specs. The
  starting point for any question about built-in behaviour.
- [ansible-core source](https://github.com/ansible/ansible) — the runtime,
  `ansible-playbook`, `ansible-vault`, `ansible-galaxy`, `ansible-doc`,
  `ansible-config`, `ansible-inventory`, and `ansible-test`.

## Linting and static analysis

- [ansible-lint](https://ansible.readthedocs.io/projects/lint/) — rule-based
  static analysis. The `production` profile is the standard's minimum bar. The
  rule reference documents every check and its rationale.
- [yamllint](https://yamllint.readthedocs.io/) — YAML style enforcement. The
  lint profile depends on it for indentation, truthy spelling, and trailing
  whitespace rules.

## Testing

- [Molecule](https://ansible.readthedocs.io/projects/molecule/) — the native
  role and collection testing framework. Drives converge, idempotence, verify,
  and negative scenarios in Docker containers. It is installed from
  [its repository](https://github.com/ansible/molecule) at a full commit.
- [ansible-test](https://docs.ansible.com/ansible/latest/dev_guide/testing.html)
  — collection sanity, unit, and integration tests. The sanity suite checks
  metadata, documentation strings, and Python imports.
- [tox-ansible](https://github.com/ansible/tox-ansible) — generates and drives
  the test matrix across ansible-core and Python versions. Used by the
  [CI workflow](guides/03-ansible-ci-workflow.md).
- [pytest-ansible](https://github.com/ansible/pytest-ansible) — pytest plugin
  for Ansible module unit testing.

## Scaffolding and building

- [ansible-creator](https://ansible.readthedocs.io/projects/creator/) —
  scaffolds new collections and roles with the native layout. The starting
  point for any new content.
- [ansible-builder](https://ansible.readthedocs.io/projects/builder/) — builds
  execution environments from a declarative `execution-environment.yml`. The
  native replacement for installing packages on the control node.
- [ansible-navigator](https://ansible.readthedocs.io/projects/navigator/) —
  runs and inspects playbooks, inventories, and configs inside execution
  environments.

## Distribution

- [ansible-collections](https://github.com/ansible-collections) — the GitHub
  organisation that holds the community collections. Imports come from these
  repositories, each at a full commit.
- [Installing collections](https://docs.ansible.com/ansible/latest/collections_guide/collections_installing.html)
  — how `ansible-galaxy` installs a collection from a Git repository.
- [Ansible Galaxy](https://galaxy.ansible.com/) — the native public registry
  for collections and roles. Nothing is imported from it.
- [galaxy_ng](https://github.com/ansible/galaxy_ng) — a self-hosted collection
  registry.
- [ansible-galaxy CLI](https://docs.ansible.com/ansible/latest/cli/ansible-galaxy.html)
  — installs and manages collections and roles.

## Changelog and release

- [antsibull-changelog](https://github.com/ansible-community/antsibull-changelog)
  — generates changelogs from fragments. The native mechanism for tracking
  changes in a collection.
- [antsibull-docs](https://github.com/ansible-community/antsibull-docs) —
  generates collection documentation from docstrings.

## Editor integration

- [vscode-ansible](https://github.com/ansible/vscode-ansible) — VS Code
  extension providing linting on save, creator integration, navigator
  integration, and content navigation.
