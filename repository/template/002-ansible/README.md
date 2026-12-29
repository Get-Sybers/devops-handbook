# get_sybers.example

Example Ansible collection carrying the get-sybers content and CI standard.
Licence: GPL-3.0-or-later (see `LICENSE`, declared in `galaxy.yml`).

## Install

Consumers name this repository in their own `requirements.yml`, at the full commit of a release:

```yaml
collections:
  - name: https://github.com/get-sybers/ansible-collection-example.git
    type: git
    version: <full commit> # 0.1.0
```

```sh
ansible-galaxy collection install --offline --force -r requirements.yml -p .ansible/collections
```

The collection lands in the gitignored `.ansible/` at the root of the consumer's repository.

## Contents

| Type   | Name                        | Purpose                     |
| ------ | --------------------------- | --------------------------- |
| filter | `get_sybers.example.greet`  | render a greeting           |
| role   | `get_sybers.example.example`| write the greeting to a file|

## Developing

```sh
make deps       # scripts/setup.sh: test tooling in .venv/, pinned collections in .ansible/
prek install    # hooks (same linters as CI)
make conform    # the gate CI runs: lint, pins, sanity, molecule, changelog, build
make upgrade    # raise pins to the ceiling, then conform
```

The Molecule scenarios run in Docker containers. Molecule comes from its GitHub repository at the full
commit in `molecule-requirements.txt`.

Every change that touches plugins needs a fragment in `changelogs/fragments/`.
Releases follow standard 04: merge the changelog, publish a GitHub release
tagged `v<galaxy.yml version>`.
