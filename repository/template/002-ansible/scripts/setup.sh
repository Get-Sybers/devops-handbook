#!/usr/bin/env bash
# Prepare the checkout: the test tooling in .venv, and the collections of requirements.yml in .ansible.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 -m venv "${root}/.venv"
"${root}/.venv/bin/pip" install --quiet --require-hashes -r "${root}/test-requirements.txt"
"${root}/.venv/bin/pip" install --quiet --no-deps -r "${root}/molecule-requirements.txt"

export ANSIBLE_HOME="${root}/.ansible"
"${root}/.venv/bin/ansible-galaxy" collection install --offline --force \
  -r "${root}/requirements.yml" -p "${root}/.ansible/collections"
