# Shell Best Practices

## Project layout

```
bin/           executables — no .sh extension, shebang declares the interpreter
lib/           sourced helper functions — .sh extension, no shebang, no executable bit
test/          bats test files — .bats extension
Makefile       the gate: conform, fmt, fmt-check
```

`bin/` scripts are thin: parse arguments, source the helpers they need from `lib/`, call
functions. `lib/` files hold the reusable logic. This separation makes functions testable
in isolation.

## Error handling

Every script begins with:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

- `set -e` — exit on the first non-zero return.
- `set -u` — treat unset variables as an error.
- `set -o pipefail` — a pipeline fails if any stage fails, not just the last.

Silencing an error (`|| true`, `2>/dev/null`) requires a one-line comment explaining why.
Trapping `ERR` or `EXIT` for cleanup is preferred over relying on the caller to tidy up.

## Quoting

Quote every variable expansion: `"$var"`, `"${array[@]}"`, `"$(command)"`.
Unquoted expansions are a defect, not a style choice. The only exception is
inside `[[ ]]` on the left-hand side, where word splitting does not occur.

## Functions

- One function, one job. Name it as a verb: `log_info`, `check_prereqs`, `run_tests`.
- Declare local variables with `local`. No function modifies global state without
  documenting it.
- Return exit codes, not strings. When a function produces output, it writes to stdout;
  the caller captures it with `$(...)`.
- Functions do not use `exit` — they use `return`. `exit` belongs in `bin/` scripts only.

## Argument parsing

Use `getopts` for simple flag parsing. For scripts with subcommands, a `case` statement
on `"${1:-}"` is sufficient. No argument-parsing libraries.

```bash
usage() {
  printf "Usage: %s [-v] [-o output] input\n" "${0##*/}" >&2
}

while getopts ":vo:" opt; do
  case "${opt}" in
    v) verbose=true ;;
    o) output="${OPTARG}" ;;
    *) usage; exit 1 ;;
  esac
done
shift $((OPTIND - 1))
```

Every script has a `usage` function. `--help` and `-h` print it and exit 0.
An unrecognised flag prints it and exits 1.

## Logging

A minimal `log.sh` helper in `lib/`:

```bash
log_info()  { printf "[INFO]  %s\n" "$*" >&2; }
log_warn()  { printf "[WARN]  %s\n" "$*" >&2; }
log_error() { printf "[ERROR] %s\n" "$*" >&2; }
log_fatal() { printf "[FATAL] %s\n" "$*" >&2; exit 1; }
```

All log output goes to stderr. Stdout is reserved for data. This keeps scripts
composable in pipelines.

## Portability

- Target POSIX `sh` when the script has no reason to need Bash. When Bash is
  required (arrays, `[[ ]]`, process substitution), declare `#!/usr/bin/env bash`
  and use Bash features deliberately.
- Avoid bashisms in POSIX scripts: `[[ ]]`, `source`, `function` keyword,
  `local` (use it in Bash, avoid in POSIX sh where it is undefined).
- Use `printf` over `echo` for predictable behaviour across shells.
- Use `command -v` to check for installed commands, not `which`.

## Testing with bats

Every function in `lib/` has a corresponding test in `test/`. Every executable
in `bin/` has an end-to-end test.

```bash
#!/usr/bin/env bats

setup() {
  source "${BATS_TEST_DIRNAME}/../lib/log.sh"
}

@test "log_info writes to stderr" {
  run log_info "test message"
  [ "$status" -eq 0 ]
  [[ "$output" == *"[INFO]  test message"* ]]
}
```

- `test_helper.bash` loads shared setup: sourcing `lib/`, setting `PATH` to
  include `bin/`, creating temporary directories.
- Tests are deterministic. No network calls, no reliance on host state.
- `bats --recursive test/` runs everything.

## The conform gate

`make conform` runs the full check:

1. `shfmt -d` — formatting matches `.editorconfig` settings.
2. `shellcheck` — all scripts clean with `enable=all` from `.shellcheckrc`.
3. `bats --recursive test/` — all tests pass.

`make fmt` applies formatting. `make fmt-check` is the read-only equivalent
(same as `shfmt -d`).

## When to stop writing shell

Shell is glue. When a script reaches any of these thresholds, rewrite it in
a proper language:

- It needs data structures beyond arrays.
- It parses structured data (JSON, YAML, XML) beyond a simple `jq` extraction.
- It manages concurrent processes or background jobs with coordination.
- It exceeds roughly 200 lines of logic (excluding comments and whitespace).
- Error handling requires more than `set -euo pipefail` and a few traps.
