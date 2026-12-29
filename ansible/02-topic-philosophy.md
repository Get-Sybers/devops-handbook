# Ansible Philosophy

## Core philosophy

Ansible is declarative intent made idempotent: a playbook describes the desired
state of a system, and running it any number of times converges to that state
without side effects.

## How it manifests

- **Idempotence is non-negotiable.** Every task must produce the same result
  whether it runs once or a hundred times. A second run reports zero changed.
  Molecule tests enforce this with a converge-idempotence-verify cycle.
- **The role acts; the playbook decides.** A role is a reusable unit of
  behaviour that performs actions. A playbook is the orchestrator that decides
  which roles run, against which hosts, in what order. Roles never decide
  scope; playbooks never implement logic.
- **Native modules over shell.** Ansible provides modules for almost every
  system task. Using `command` or `shell` when a native module exists is a
  defect — it bypasses idempotence reporting, error handling, and check mode.
- **Declarative variables, not procedural control.** Configuration enters
  through the variable precedence hierarchy, group and host vars, and vault.
  Complex conditionals, loops that mutate state, and `set_fact` chains are
  symptoms of procedural thinking that belongs in a module, not a playbook.
- **Fully-qualified collection names everywhere.** Every module, filter, and
  lookup is referenced by its full collection name. Short names are ambiguous
  and break when collections overlap.
- **Content is imported, not copied.** `requirements.yml` declares each
  collection by its `https://github.com` repository, `ansible-galaxy` installs
  it, and a playbook imports or includes it by name. A manual `git clone`, a
  submodule, or a vendored copy bypasses that mechanism.

## Alignment with library design philosophies

**Stay native** means reaching for Ansible's built-in modules, filters, and
lookups before writing custom plugins or shelling out. It means using
`ansible-lint` with its production profile rather than a custom linting stack.
It means `ansible-vault` for secrets rather than a third-party secrets manager
integration, unless the native vault genuinely cannot meet the requirement. It
means `ansible-creator` for scaffolding, `molecule` for testing, and
`tox-ansible` for the test matrix — the sanctioned toolchain, not substitutes.
