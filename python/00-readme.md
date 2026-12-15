# Python

## Overview

Standards and best practices for Python projects — covering project layout,
packaging, type annotations, testing, linting, and dependency management.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Python is Pythonic: readability counts, explicit is better than implicit, and
there should be one — and preferably only one — obvious way to do it.

## Key Principles

1. **Readability is a feature.** Code that needs a comment to explain what it
   does should be rewritten so it does not.
2. **Explicit over implicit.** Declared dependencies, type annotations, named
   configuration sources. No magic.
3. **Standard library first.** `pathlib`, `json`, `dataclasses`, `argparse`,
   `typing` — before any third-party equivalent.
4. **`pyproject.toml` is the manifest.** PEP 517/518/621 define the project.
   No `setup.py` for new projects.
5. **Type-annotated.** Every public function carries type annotations. A type
   checker runs in CI.

## Main Native Sources

- [Python documentation](https://docs.python.org/3/) — the language and
  standard library reference
- [PEP 8](https://peps.python.org/pep-0008/) — the style guide
- [PEP 621](https://peps.python.org/pep-0621/) — project metadata in
  `pyproject.toml`
- [Python Packaging User Guide](https://packaging.python.org/) — the native
  packaging ecosystem
- [typing module](https://docs.python.org/3/library/typing.html) — the native
  type annotation system

## Useful Close Sources

- [ruff](https://docs.astral.sh/ruff/) — fast linter and formatter that
  enforces PEP 8 and pyflakes rules natively
- [mypy](https://mypy.readthedocs.io/) — static type checker that uses native
  type annotations
- [pytest](https://docs.pytest.org/) — test framework that extends the native
  `unittest` with less boilerplate
