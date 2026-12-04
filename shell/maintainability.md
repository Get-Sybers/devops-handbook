# Maintainability

Shell scripts age badly. The language has no type system, no module system,
and no guardrails beyond what the author bolts on. Maintainability is not a
style preference — it is the difference between a script that runs for years
and one that breaks the first time someone else touches it.

## Know when to stop writing shell

A script that needs associative arrays, recursive data structures, error
objects, or more than two levels of function call depth has outgrown shell.
The threshold is simple: if a pipeline and a few conditionals cannot express
the logic, the work belongs in a proper language. Shell is glue — it
orchestrates programs, it does not replace them. Rewriting a 300-line script
in Python or Go is cheaper than maintaining it in Bash.

## Keep the gate running

`shfmt` and `shellcheck` are the two non-negotiable tools. They run on every
commit (pre-commit hooks) and on every pull request (CI). `shfmt` reads its
configuration from `.editorconfig`, so formatting is consistent without
arguments or wrapper scripts. `shellcheck` runs with `enable=all`; every
optional check is on. Disabling a check requires an inline comment with a
reason: `# shellcheck disable=SC2059 # format string is intentionally variable`.
The gate catches drift before it reaches a reviewer.

## Decompose into functions

An executable in `bin/` is thin: it parses arguments, calls functions from
`lib/`, and exits. The functions in `lib/` are sourced, not executed, and
each file holds one concern. A function that grows past 30 lines is a sign
that the logic wants decomposition or a different language. Functions are
tested in isolation with bats; executables are tested end-to-end.

## Guard sourced helpers

A sourced file (`source lib/log.sh` or `. lib/log.sh`) runs in the caller's
namespace. Every variable it sets is global unless declared `local`. Every
sourced helper therefore:

- Declares every variable `local` inside its functions.
- Never modifies the caller's positional parameters.
- Never calls `exit` — it returns a status code and lets the caller decide.
- Lives in `lib/` and is sourced by relative path from the script's own
  directory, not from the working directory.

## Declare your dependencies

A shell script that calls `jq`, `yq`, `curl`, or any tool outside POSIX
coreutils has an implicit dependency. Implicit dependencies break silently
on a machine that lacks them. Every non-POSIX tool a script uses is:

- Checked at the top of the script with a guard (`command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }`).
- Listed in the project's README under requirements.
- Justified — if a POSIX utility can do the job, the external tool is
  removed.

## Stay portable

Target POSIX `sh` when the script has no reason to need Bash. When Bash is
needed, declare it in the shebang (`#!/usr/bin/env bash`) and use its
features deliberately: arrays, `[[ ]]`, process substitution. Never rely on
Bash features by accident — `shellcheck` with `shell=sh` catches bashisms in
scripts that claim to be POSIX. Portability drift is silent: a script that
runs on the author's machine and fails on CI is a script that was never
portable.

## Write for the reader six months later

Shell has no IDE support worth relying on. The reader is on their own. That
means:

- Variables have descriptive names. `input_file`, not `f`. `exit_code`, not
  `rc`.
- Every non-obvious pipeline has a one-line comment above it explaining what
  it produces, not how it works.
- Magic numbers and repeated strings are variables at the top of the file.
- `set -euo pipefail` is on line two, after the shebang. The reader knows
  the error contract before reading anything else.

## Test coverage

Every function in `lib/` has a bats test. Every exit path in `bin/` has an
end-to-end test. Tests live in `test/` with a `test_helper.bash` that loads
bats-support and bats-assert. Tests run in `make conform` and in CI. A
function without a test is a function that will break without warning.
