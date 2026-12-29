# Importing Content

This guide covers importing collections and roles from GitHub into `.ansible/` at the repository
root. The rules are in [Importing Ansible content](../20-ansible-standards.md#17-importing-ansible-content).

## Declare each import

`requirements.yml` names each repository by its `https://github.com` URL, at the full commit of a
release:

```yaml
---
collections:
  - name: https://github.com/ansible-collections/ansible.utils.git
    type: git
    version: 1f3e1bdfe2ba8904d397222dd6f90911d6f2402b # v6.1.1
```

- The commit is the verification. The comment records the release that it is.
- A collection in a folder of its repository adds the path to the URL:
  `https://github.com/<owner>/<repository>.git#/ansible_collections/<namespace>/<name>`.
- What a collection depends on is listed as well. The install runs with `--offline`, asks no Galaxy
  server, and names what is missing.
- A standalone role goes under `roles:` with `src`, `scm: git` and `version`. It is installed with
  `ansible-galaxy role install -r requirements.yml` and lands in `.ansible/roles`.

## Keep everything in the checkout

`ansible.cfg` at the repository root:

```ini
[defaults]
home = .ansible
collections_path = .ansible/collections
```

`.gitignore`:

```gitignore
/.ansible/
/.venv/
```

`home` moves everything that Ansible keeps for itself: the download staging, the Galaxy cache and
the connection sockets. The imports stay in `.ansible/collections` between runs, so a playbook
resolves them from disk.

## Import from the setup script

One script prepares a checkout. It installs the pinned Ansible into a virtual environment, then
imports the pinned content:

```bash
#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 -m venv "$root/.venv"
"$root/.venv/bin/pip" install --quiet --require-hashes -r "$root/requirements.txt"

export ANSIBLE_HOME="$root/.ansible"
"$root/.venv/bin/ansible-galaxy" collection install --offline --force \
  -r "$root/requirements.yml" -p "$root/.ansible/collections"
```

- `ANSIBLE_HOME` holds where the root `ansible.cfg` is not read, such as when the caller sets
  `ANSIBLE_CONFIG`. `sudo` resets the environment, so a privileged run passes it on:
  `sudo env ANSIBLE_HOME="$ANSIBLE_HOME" …`.
- `--force` replaces what an earlier import left, so each collection is at its pin after every run.
- The script carries no version of its own. It reads `requirements.txt` and `requirements.yml`.

## Use what is imported

A playbook names imported content by its fully-qualified collection name:

```yaml
---
- name: Import a playbook of a collection
  ansible.builtin.import_playbook: <namespace>.<collection>.<playbook>

- name: Apply imported roles
  hosts: all
  tasks:
    - name: Import a role that is always the same
      ansible.builtin.import_role:
        name: <namespace>.<collection>.<role>

    - name: Include a role that is chosen at runtime
      ansible.builtin.include_role:
        name: "<namespace>.<collection>.{{ selected_role }}"
```

`import_role` and `import_playbook` are static and are the default. `include_role` is for a target
that is known only at runtime.
