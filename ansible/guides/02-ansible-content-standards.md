# Content Standards

A collection is not "done" until it is lint-clean and sanity-clean. You own the two gates that enforce that.
## Pillar A — Lint in CI via tox
Create a `tox.ini` at the repo root:
```ini
[tox]
env_list = lint
[testenv:lint]
deps =
    prek
    # add other linters as needed
commands =
    prek run --show-diff-on-failure --all-files
```
Run it locally with `tox -e lint`, then wire the same command into the CI config so lint runs on every push. The CI workflow file itself is covered in [CI Workflow](03-ansible-ci-workflow.md); your job is that the `lint` env exists and passes.
## Pillar B — Sanity tests via tox-ansible
`tox-ansible` drives `ansible-test sanity`. Set it up with an empty config and list the generated matrix:
```bash
touch tox-ansible.ini
tox list --ansible --conf tox-ansible.ini
```
That prints dynamically generated environments per ansible-core version and Python version, for example `sanity-py3.11-2.14`, `sanity-py3.11-devel`, `unit-py3.11-2.14`, `integration-py3.11-2.14`. Run one:
```bash
tox -e sanity-py3.11-2.14 --ansible --conf tox-ansible.ini
```
Or several, comma-separated:
```bash
tox -e sanity-py3.11-2.14,sanity-py3.11-devel --ansible --conf tox-ansible.ini
```
