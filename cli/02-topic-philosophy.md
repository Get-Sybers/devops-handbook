# CLI Philosophy

## Core philosophy

A command-line tool is a contract with its caller: predictable input, predictable output, composable with every other tool on the system.

## How it manifests

- **Composability.** A tool does one thing. It reads from standard input, writes results to
  standard output, and writes diagnostics to standard error. It exits zero on success and
  non-zero on failure. This is the interface — anything a pipe, a script, or a scheduler
  needs to use the tool is already there.
- **Discoverability.** Help is built in. `--help` explains every flag, every subcommand, and
  the expected arguments. A man page or long-form doc covers the rest. A user who has never
  seen the tool can discover its full surface without leaving the terminal.
- **Predictable conventions.** Flags use the platform's native convention (POSIX short/long on
  Unix, verb-noun on PowerShell). `--version` prints the version. `--quiet` suppresses
  non-essential output. `-` means standard input. A flag that defaults to off is not negated.
  The user's muscle memory transfers from every other well-behaved tool.
- **Human and machine readable.** Default output is for a human at a terminal. A `--json` or
  `--output` flag switches to structured output for scripts. The structured format is stable
  across versions and documented as a schema.
- **Minimal surprise.** A dry-run or preview mode exists for destructive operations. No
  action is taken without the arguments that name it. Colour and formatting respect the
  terminal's capabilities and the `NO_COLOR` convention.

## Alignment with library design philosophies

**Stay native** reinforces composability: the native interface of a CLI is stdin/stdout/stderr
and exit codes — the Unix contract. A tool that invents its own IPC, its own daemon protocol,
or its own configuration language when the platform provides one (environment variables,
XDG directories, platform keychains) is reaching for a third-party solution to a solved
problem. Use the platform's conventions first; extend only when the platform has no answer.
