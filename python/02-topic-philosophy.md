# Python Philosophy

## Core philosophy

Python is Pythonic: readability counts, explicit is better than implicit, and
there should be one — and preferably only one — obvious way to do it.

## How it manifests

- **Readability is a feature.** Code is read far more often than it is written.
  Clear names, flat structure, and minimal indirection. If it needs a comment
  to explain what it does, it should be rewritten so it does not.
- **Explicit over implicit.** Dependencies are declared, not discovered. Types
  are annotated. Configuration is loaded from named sources, not conjured from
  the environment. Magic is a last resort.
- **One obvious way.** When the standard library offers a tool, that is the
  way. When a PEP defines a pattern, that is the way. Competing approaches in
  the same codebase are a defect.
- **Batteries included.** The standard library is large and intentional.
  `pathlib` for paths, `json` for JSON, `unittest` or `pytest` for testing,
  `argparse` for arguments, `dataclasses` for data holders, `typing` for
  annotations. A third-party library enters only when the standard library
  cannot do the job.
- **Flat is better than nested.** Packages are shallow. Imports are absolute.
  Deep nesting in code or in directory structure is a signal to refactor.

## Alignment with library design philosophies

**Stay native** in Python means the standard library and the native packaging
ecosystem first: `venv` for virtual environments, `pip` for installation,
`pyproject.toml` (PEP 517/518/621) for project metadata, `ruff` for linting
and formatting (which enforces PEP 8 and pyflakes natively), and type
annotations checked by a native-protocol checker like `mypy`. Third-party
dependencies enter only when the standard library genuinely cannot do the job.
