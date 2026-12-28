# get_sybers.example

Example Ansible collection carrying the get-sybers content and CI standard.
Licence: GPL-3.0-or-later (see `LICENSE`, declared in `galaxy.yml`).

## Install

```sh
ansible-galaxy collection install --offline get_sybers.example
```

Consumers pin an exact version in their own `requirements.yml`.

## Contents

| Type   | Name                        | Purpose                     |
| ------ | --------------------------- | --------------------------- |
| filter | `get_sybers.example.greet`  | render a greeting           |
| role   | `get_sybers.example.example`| write the greeting to a file|

## Developing

```sh
make deps       # test tooling + pinned collections
prek install    # hooks (same linters as CI)
make conform    # the gate CI runs: lint, pins, sanity, molecule, changelog, build
make upgrade    # raise pins to the ceiling, then conform
```

Every change that touches plugins needs a fragment in `changelogs/fragments/`.
Releases follow standard 04: merge the changelog, publish a GitHub release
tagged `v<galaxy.yml version>`.
