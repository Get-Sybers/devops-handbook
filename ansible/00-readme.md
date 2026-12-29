# Ansible

## Overview

Standards and best practices for Ansible collections, roles, and playbooks —
covering layout, naming, variables, testing, CI/CD, and the developer
toolchain.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Ansible is declarative intent made idempotent: a playbook describes the desired
state of a system, and running it any number of times converges to that state
without side effects. The role acts; the playbook decides.

## Key Principles

1. **Idempotence.** A second run reports zero changed. Molecule enforces this.
2. **The role acts; the playbook decides.** Roles perform actions, playbooks
   choose which run. Neither crosses the boundary.
3. **Native modules over shell.** Use `command` or `shell` only when no
   built-in module exists.
4. **Fully-qualified collection names.** Every module, filter, and lookup is
   referenced by `namespace.collection.name`.
5. **One pin file, one version.** Dependencies are pinned in
   `requirements.yml`, each at a full commit. Versions move through the upgrade
   mechanism.
6. **Import from GitHub, into the checkout.** All Ansible content comes from its
   `https://github.com` repository through Ansible's own import, never a manual
   `git clone`. It lands in the gitignored `.ansible/` at the repository root.

## Main Native Sources

- [Ansible documentation](https://docs.ansible.com/) — modules, playbook
  guides, and the collection index
- [ansible-lint documentation](https://ansible.readthedocs.io/projects/lint/)
  — the native linter's rules and profiles
- [Molecule documentation](https://ansible.readthedocs.io/projects/molecule/)
  — the native role and collection testing framework
- [ansible-builder documentation](https://ansible.readthedocs.io/projects/builder/)
  — execution environment builder
- [ansible-creator documentation](https://ansible.readthedocs.io/projects/creator/)
  — collection and role scaffolding

## Useful Close Sources

- [ansible-content-actions](https://github.com/ansible/ansible-content-actions)
  — reusable CI workflows that run native lint, sanity, and molecule
