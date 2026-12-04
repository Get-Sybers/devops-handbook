# Maintainability

Maintainability in Python is the discipline of keeping a project reproducible,
verifiable, and readable as it ages. Every practice here flows from "explicit
is better than implicit": nothing is left to chance, to memory, or to "it
works on my machine."

## Single source of configuration

`pyproject.toml` is the one manifest. Project metadata, build backend,
dependencies, optional dependencies, tool configuration (ruff, mypy, pytest)
all live there. No `setup.py`, no `setup.cfg`, no tool-specific dotfiles when
the tool reads `pyproject.toml`. One file to review, one file to update, one
file that defines the project.

## Dependency pinning

Application projects pin every dependency to an exact version in a lock file.
The lock file is committed. `pyproject.toml` declares the compatible range;
the lock file records the resolved result. The upgrade cycle raises pins,
regenerates the lock, and runs the gate — changes land only if conform passes.
Library projects declare ranges and do not pin, because their consumers pin.

## Virtual environment hygiene

Every project runs in a `venv`. The virtual environment is never committed,
never shared, and never reused across projects. Activation is explicit. A
stale environment is deleted and recreated, not patched. CI creates a fresh
environment on every run. The `.gitignore` excludes `.venv/`, `venv/`, and
`__pycache__/`.

## Type annotation coverage

Every public function, method, and class has type annotations. `mypy` runs in
strict mode in the gate. New code is fully annotated before merge. Legacy code
gains annotations as it is touched — no file is left partially annotated
indefinitely. `typing` is the native module; `from __future__ import
annotations` enables postponed evaluation. Third-party stubs (`types-*`
packages) fill gaps for untyped libraries.

## Lint and format discipline

`ruff check` and `ruff format` run as pre-commit hooks and in CI. The
configuration lives in `pyproject.toml`. Rules are not suppressed without a
reason in a comment. The rule set is strict: pyflakes, pycodestyle, isort,
bugbear, and additional sets the project opts into. Format is not negotiable —
it is enforced by the tool, not by review.

## Import structure

Imports are absolute. Relative imports are reserved for intra-package
references where the alternative is a long qualified path. Import order is
enforced by ruff's isort rules: standard library, third-party, local — each
group separated by a blank line. Circular imports are a structural defect, not
a problem to solve with lazy imports.

## Test isolation

Each test runs independently. No shared mutable state between tests. Fixtures
set up and tear down their own context. Tests do not depend on execution
order. `pytest` runs with `-x` (fail fast) in development and without it in
CI. Test files mirror the source layout: `tests/test_<module>.py` for each
module. Fixtures live in `conftest.py` at the appropriate scope.

## The conform/upgrade cycle

`make conform` runs the full gate: ruff lint, ruff format check, mypy, pytest,
and a dependency consistency check. It is the same gate locally and in CI. A
project that passes conform is in a known-good state.

`make upgrade` raises every dependency to the highest version the constraints
allow, regenerates the lock file, and runs conform. Nothing lands unless
conform passes after the raise. This keeps dependencies current without manual
intervention and catches breakage at the moment it enters.

## Avoiding drift

The project is reproducible when these hold: the lock file is committed, the
Python version is declared (`requires-python` in `pyproject.toml`), the
virtual environment is disposable, and the gate runs the same tools at the
same versions locally and in CI. Drift enters when any of these is weakened —
an unpinned tool, a manually installed package, a CI-only check that does not
run locally. The conform gate is the single definition of correctness.
