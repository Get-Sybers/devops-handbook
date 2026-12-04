# Shell Philosophy

## Core philosophy

Shell is glue: it connects programs, not replaces them. A shell script
orchestrates existing tools with the simplest possible control flow and fails
loudly when anything goes wrong.

## How it manifests

- **Glue, not application.** A shell script calls programs that do the work.
  When the logic outgrows what a pipeline and a few conditionals can express,
  it belongs in a proper language, not a longer script.
- **Fail fast and loud.** `set -euo pipefail` is the default. Every command's
  exit status matters. Silencing errors with `|| true` or `2>/dev/null`
  requires a documented reason.
- **No magic, no cleverness.** Shell is the worst place to be clever. Explicit
  quoting, explicit variable expansion, explicit paths. Readable over concise.
- **Portable where possible.** Target POSIX `sh` when the script has no reason
  to need Bash. When Bash is needed, declare it in the shebang and use its
  features deliberately, not accidentally.
- **Testable.** Scripts are structured with sourced functions in `lib/` and
  thin executables in `bin/`. Functions are tested with bats; executables are
  tested end-to-end.

## Alignment with library design philosophies

**Stay native** means the coreutils, the shell built-ins, and the standard
POSIX utilities before any installed tool. `grep`, `sed`, `awk`, `find`,
`sort`, `cut`, `tr` — these are the native toolkit. `jq` is acceptable for
JSON because no POSIX equivalent exists, but it is the exception, not the
pattern. Formatting is `shfmt` (which reads its flags from `.editorconfig`),
linting is `shellcheck` with `enable=all`. No wrappers, no frameworks.
