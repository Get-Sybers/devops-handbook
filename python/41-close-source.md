# Python Close Sources

Third-party tools and references that use native means. Each tool listed here
works with the native Python ecosystem — it enforces native standards, uses
native protocols, or extends a native capability without replacing it.

## Linting and formatting

- [ruff](https://docs.astral.sh/ruff/) — linter and formatter written in Rust.
  Enforces PEP 8, pyflakes, isort, and over 800 rules from the native Python
  linting ecosystem. Replaces flake8, isort, pyupgrade, and black with one
  tool at native speed. Configuration lives in `pyproject.toml`.
- [ruff rule index](https://docs.astral.sh/ruff/rules/) — the complete rule
  catalogue, grouped by origin (pyflakes, pycodestyle, bugbear, etc.).

## Type checking

- [mypy](https://mypy.readthedocs.io/) — static type checker that uses native
  `typing` annotations. The reference implementation of PEP 484.
- [pyright](https://github.com/microsoft/pyright) — type checker and language
  server. Uses the same native annotations as mypy. Preferred when the editor
  is VS Code.

## Testing

- [pytest](https://docs.pytest.org/) — test framework that extends the native
  `unittest` protocol. Less boilerplate, fixtures, parametrisation. Runs
  `unittest.TestCase` tests unmodified.
- [pytest-cov](https://pytest-cov.readthedocs.io/) — coverage plugin for
  pytest. Uses the native `coverage.py` engine.

## Dependency management

- [uv](https://docs.astral.sh/uv/) — fast Python package installer and
  resolver. Uses native `venv` and `pip` protocols. Replaces the speed, not
  the interface.
- [pip-tools](https://pip-tools.readthedocs.io/) — `pip-compile` generates a
  pinned `requirements.txt` from `pyproject.toml` constraints. Uses the native
  pip resolver.

## Build backends

- [hatchling](https://hatch.pypa.io/latest/) — build backend for
  `pyproject.toml` projects. Convention over configuration. PEP 517 compliant.
- [flit-core](https://flit.pypa.io/) — minimal build backend. Pure Python
  packages that need nothing beyond metadata.

## Security

- [bandit](https://bandit.readthedocs.io/) — security-focused static analysis.
  Catches common Python security issues (SQL injection, hardcoded passwords,
  insecure deserialization) using native AST parsing.
- [safety](https://safetycli.com/) — checks installed packages against known
  vulnerability databases.
