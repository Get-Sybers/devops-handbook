# Shell Close Sources

Third-party tools and references that use native shell means. These are not
part of the shell itself, but they enforce or extend native best practices
without introducing non-native patterns.

## Linting

- [ShellCheck](https://www.shellcheck.net/)
  ([source](https://github.com/koalaman/shellcheck))
  — static analysis for shell scripts. Catches quoting errors, undefined
  variables, unreachable code, portability issues, and common mistakes.
  Understands both POSIX sh and Bash. The `.shellcheckrc` file configures it;
  `enable=all` turns on every optional check.

- [ShellCheck Wiki](https://www.shellcheck.net/wiki/)
  — documents every ShellCheck rule (SCxxxx) with examples of the error and
  the correct form. The reference for understanding and resolving findings.

## Formatting

- [shfmt](https://github.com/mvdan/sh)
  — shell formatter and parser. Reads formatting configuration from
  `.editorconfig` (`[[shell]]` section): indent style, indent size, shell
  variant, `binary_next_line`, `switch_case_indent`, `simplify`. Identifies
  shell scripts by extension and shebang (`shfmt -f` lists them). No
  command-line flags needed when `.editorconfig` is present.

## Testing

- [bats-core](https://github.com/bats-core/bats-core)
  — Bash Automated Testing System. The native test framework for Bash. Each
  `@test` block is a test case; `setup` and `teardown` functions run before
  and after each test. `run` captures a command's output and exit status.

- [bats-support](https://github.com/bats-core/bats-support)
  — support library for bats-core. Provides utility functions for test setup.

- [bats-assert](https://github.com/bats-core/bats-assert)
  — assertion library for bats-core. Provides `assert_success`,
  `assert_failure`, `assert_output`, and `assert_line` for readable test
  assertions.

## Pre-commit integration

- [pre-commit-shfmt](https://github.com/scop/pre-commit-shfmt)
  — pre-commit hook for shfmt. Runs the formatter as a commit hook with no
  additional configuration beyond `.editorconfig`.

- [shellcheck-py](https://github.com/shellcheck-py/shellcheck-py)
  — Python wrapper for ShellCheck, used as a pre-commit hook. Installs the
  correct ShellCheck binary for the platform.
