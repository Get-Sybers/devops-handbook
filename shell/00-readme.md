# Shell

## Overview

Standards and best practices for shell scripts — covering project layout,
error handling, portability, testing, and linting.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Shell is glue: it connects programs, not replaces them. A shell script
orchestrates existing tools with the simplest possible control flow and fails
loudly when anything goes wrong.

## Key Principles

1. **Fail fast.** `set -euo pipefail` in every script. Every exit status
   matters.
2. **Glue, not application.** When the logic outgrows pipelines and
   conditionals, rewrite in a proper language.
3. **Quote everything.** `"$variable"`, not `$variable`. No exceptions.
4. **Testable structure.** Functions in `lib/`, executables in `bin/`, tests
   in `test/` with bats.
5. **shellcheck with everything enabled.** `enable=all` in `.shellcheckrc`.
   Exceptions are inline with a reason.

## Main Native Sources

- [POSIX Shell Command Language](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html) —
  the portable baseline
- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/) — the
  extended shell when POSIX is insufficient
- [GNU Coreutils](https://www.gnu.org/software/coreutils/manual/) — the
  standard text and file utilities

## Useful Close Sources

- [shellcheck](https://www.shellcheck.net/) — static analysis that catches
  quoting errors, undefined variables, and portability issues
- [shfmt](https://github.com/mvdan/sh) — formatter that reads its
  configuration from `.editorconfig`
- [bats-core](https://github.com/bats-core/bats-core) — Bash Automated
  Testing System for function and end-to-end tests
