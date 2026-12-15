# CLI

## Overview

Standards and best practices for command-line tools — covering interface
design, argument parsing, output modes, error handling, configuration,
and distribution. Language-agnostic: the principles apply whether the
tool is written in Go, Python, Rust, or shell.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

A command-line tool is a contract with its caller: predictable input,
predictable output, composable with every other tool on the system.
The native interface is stdin/stdout/stderr and exit codes. Everything
the tool does is discoverable from `--help`. Human-readable by default,
machine-readable by flag.

## Key Principles

1. **One tool, one job.** A command does one thing well. Subcommands
   group related operations; they do not bundle unrelated concerns.
2. **Stdout is data, stderr is diagnostics.** Results go to stdout so
   pipes work. Progress, warnings, and errors go to stderr so they
   do not corrupt the data stream.
3. **Exit codes are the API.** Zero means success. Non-zero means
   failure. Distinct codes distinguish categories of failure when
   callers need to branch.
4. **Help is built in.** `--help` on every command and subcommand.
   Every flag documented. No flag without a help string.
5. **Structured output is opt-in.** Default output is human-readable.
   `--json` or `--output json` switches to a stable, documented schema
   for scripts and automation.

## Main Native Sources

- [POSIX Utility Conventions](https://pubs.opengroup.org/onlinepubs/9799919799/) — the
  baseline for argument syntax, exit codes, and standard streams
- [GNU Coding Standards — Command-Line Interfaces](https://www.gnu.org/prep/standards/html_node/Command_002dLine-Interfaces.html) —
  long options, `--help`, `--version`
- [git](https://git-scm.com/docs) — the reference implementation of a large, well-designed
  CLI with subcommands, porcelain/plumbing separation, and config layering
- [coreutils](https://www.gnu.org/software/coreutils/manual/) — the canonical small-tool
  examples of composability

## Useful Close Sources

- [Command Line Interface Guidelines](https://clig.dev/) — a community guide grounded
  entirely in native conventions (POSIX, GNU, terminal capabilities)
- [12 Factor CLI Apps](https://medium.com/@jdxcode/12-factor-cli-apps-dd3c227a0e46) —
  principles for well-behaved CLI tools using native configuration and output patterns
- [NO_COLOR convention](https://no-color.org/) — the standard for respecting terminal
  colour preferences
