# Python Native Sources

First-party references from the Python Software Foundation and the core
development team. These are the authoritative sources for Python language,
standard library, and packaging.

## Language and standard library

- [Python documentation](https://docs.python.org/3/) — the complete language
  and standard library reference. The first place to look before any search.
- [Python tutorial](https://docs.python.org/3/tutorial/) — the official
  introduction to the language and its idioms.
- [Python standard library](https://docs.python.org/3/library/) — module-by-module
  reference for every built-in package.
- [Python glossary](https://docs.python.org/3/glossary.html) — precise
  definitions of Python-specific terms (iterator, generator, descriptor, etc.).

## Style and conventions

- [PEP 8](https://peps.python.org/pep-0008/) — the style guide for Python
  code. The baseline every linter enforces.
- [PEP 20](https://peps.python.org/pep-0020/) — the Zen of Python. The
  philosophy that governs the language.
- [PEP 257](https://peps.python.org/pep-0257/) — docstring conventions.

## Type annotations

- [typing module](https://docs.python.org/3/library/typing.html) — the native
  type annotation system.
- [PEP 484](https://peps.python.org/pep-0484/) — type hints specification.
- [PEP 604](https://peps.python.org/pep-0604/) — `X | Y` union syntax
  (Python 3.10+).
- [PEP 695](https://peps.python.org/pep-0695/) — `type` statement syntax
  (Python 3.12+).

## Packaging

- [Python Packaging User Guide](https://packaging.python.org/) — the
  authoritative guide to the native packaging ecosystem.
- [PEP 517](https://peps.python.org/pep-0517/) — build system interface.
- [PEP 518](https://peps.python.org/pep-0518/) — specifying build
  requirements in `pyproject.toml`.
- [PEP 621](https://peps.python.org/pep-0621/) — storing project metadata in
  `pyproject.toml`.
- [PEP 660](https://peps.python.org/pep-0660/) — editable installs for
  PEP 517 backends.

## Testing

- [unittest](https://docs.python.org/3/library/unittest.html) — the standard
  library test framework. The native baseline.
- [doctest](https://docs.python.org/3/library/doctest.html) — tests embedded
  in docstrings. Useful for documenting expected behaviour.

## Data and I/O

- [pathlib](https://docs.python.org/3/library/pathlib.html) — object-oriented
  filesystem paths. The native way to handle paths.
- [json](https://docs.python.org/3/library/json.html) — JSON encoder and
  decoder.
- [dataclasses](https://docs.python.org/3/library/dataclasses.html) — data
  holders without boilerplate.
- [argparse](https://docs.python.org/3/library/argparse.html) — command-line
  argument parsing.

## Virtual environments

- [venv](https://docs.python.org/3/library/venv.html) — the native virtual
  environment module.
- [pip documentation](https://pip.pypa.io/en/stable/) — the native package
  installer.
