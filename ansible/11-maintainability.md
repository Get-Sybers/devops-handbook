# Maintainability

Ansible content rots in specific, predictable ways. This guide names them and
prescribes the countermeasures. Everything here follows from the core
philosophy: declarative intent made idempotent. Content that drifts from
that principle is the first thing that becomes unmaintainable.

## Dependency management

Every collection dependency is pinned in `requirements.yml` to its
`https://github.com` repository at the full commit of a release. Each pin is
bounded in `galaxy.yml` with `>=x.y.z,<next-major`. The `check_pins.py` script
enforces the relationship: a dependency without a pin, a pin outside its bound,
or an unbounded wildcard is a gate failure.

A pin is a full commit SHA with its release as a comment, never a tag or a
branch name: a tag can be moved, a commit cannot. The pin is the verification of
the content. `check_pins.py --resolve-git` proves that the release is that commit
by calling `git ls-remote`.

Imported content lives in `.ansible/` at the repository root. It is a gitignored
cache that `requirements.yml` rebuilds, so it is never edited or committed.

## Pin freshness

Pins go stale. The `upgrade_pins.py` script raises each pin to the highest
release inside its declared bound. A weekly scheduled workflow opens a pull
request with the result; the normal CI gate judges it. Nothing lands without
review and a green gate.

Linter versions live in `.pre-commit-config.yaml` as `rev:` entries — one
source of truth for local hooks and CI alike. `prek update --cooldown-days 7`
raises them with a seven-day buffer after each upstream release. Dependabot
handles GitHub Actions SHAs and Python test-tooling pins on the same cadence.

## Role decomposition

A role that grows past a single concern is two roles. The signal is a task file
that handles unrelated resources, or a defaults file where variables serve
different features. Split by concern, not by size. Each role has its own
`argument_specs.yml` and its own molecule scenario.

A role never decides scope — it acts. A playbook decides which roles run. When
a role starts acquiring `when:` conditions that choose between behaviours, the
decision belongs in the playbook, not in the role.

## Variable sprawl

Every role variable is declared in `meta/argument_specs.yml` with a type, a
default, and a description. Undeclared variables are invisible to `ansible-doc`
and to anyone reading the role for the first time.

`set_fact` chains and deeply nested dictionaries are symptoms of procedural
thinking. If a task tree requires three levels of `set_fact` to compute its
inputs, the logic belongs in a filter plugin, not in the playbook.

Naming follows a strict convention: `<role>_<noun>` for role defaults,
`<collection>_<noun>` for collection-wide settings. Collisions between roles
are a defect, not a feature.

## Molecule test coverage

Every role has at least two molecule scenarios: the default (converge,
idempotence, verify) and a negative scenario that proves a misconfiguration
fails cleanly rather than silently.

The idempotence check is the most important assertion in the test suite. A
second converge that reports changed tasks means the role is not idempotent, and
non-idempotent content is not shippable.

Molecule runs under `tox-ansible`, which generates the matrix of supported
`ansible-core` and Python versions from `meta/runtime.yml`. Skipping a matrix
cell requires a documented reason in `tox-ansible.ini`.

## Changelog discipline

Every change to a plugin, module, or role adds a changelog fragment under
`changelogs/fragments/`. The CI gate rejects a pull request that changes
content without a fragment. `antsibull-changelog` generates `CHANGELOG.rst` at
release from these fragments.

The fragment names the change type (`bugfix`, `minor_changes`,
`breaking_changes`) and describes the change in one line. The description is
user-facing — it states what changed for the consumer, not what the author did.

## The conform / upgrade cycle

`make conform` is the gate: ansible-lint at the production profile with strict
mode, pin verification, a sanity test, molecule, and a changelog lint. Nothing
merges red.

`make upgrade` raises every movable pin, then runs `conform`. Changes land only
if the gate passes. This is a weekly rhythm, not an annual event. Content that
waits months between upgrades accumulates breaking changes that arrive all at
once.

## How staleness creeps in

Unmaintained Ansible content follows a consistent decay pattern:

1. **Pins freeze.** Nobody runs `upgrade`. Dependencies fall behind. Security
   patches do not arrive.
2. **Linters drift.** The pinned ansible-lint version stops matching the
   upstream rules. New rules that would catch defects never fire.
3. **Tests atrophy.** Molecule scenarios are skipped because they fail on newer
   platforms. The matrix shrinks instead of the content being fixed.
4. **Variables sprawl.** New features add new defaults without removing old
   ones. The role's interface becomes undocumented by sheer volume.
5. **Roles bloat.** Concerns merge. A role that managed one service now manages
   three, with branching conditionals replacing clean decomposition.

The countermeasure to every step is the same: run `conform` and `upgrade` on a
schedule, treat a red gate as a defect, and never skip a check to make it green.
