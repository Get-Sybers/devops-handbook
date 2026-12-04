# CLI Native Sources

First-party and standards-body references for CLI design. These are the
authoritative sources; reach for them before any third-party guide.

## Standards

- [POSIX Utility Conventions](https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap12.html) —
  the baseline for argument syntax, option letters, and operand handling
- [GNU Argument Syntax Conventions](https://www.gnu.org/software/libc/manual/html_node/Argument-Syntax.html) —
  the long-option (`--name`) extension to POSIX that most modern CLIs follow

## Language-native argument parsing

Each language has a native argument parser. Use it before reaching for a
framework.

| Language | Native parser | Notes |
|---|---|---|
| Go | `flag` (stdlib) | Flat flags only; add a framework when a multi-command tree earns it |
| Python | `argparse` (stdlib) | Subcommands, types, mutual exclusion built in |
| Shell | `getopts` (POSIX builtin) | Short options; long options need a manual loop or `getopt(1)` |
| Swift | `ArgumentParser` (Swift Argument Parser) | Declarative, type-safe, generates help |
| Rust | `clap` (de facto standard) | Derive macros, completions, man-page generation |

## Output conventions

- [ECMA-48 / ANSI escape codes](https://www.ecma-international.org/publications-and-standards/standards/ecma-48/) —
  the standard for terminal colours and formatting; use only on a TTY
- [ISO 8601](https://www.iso.org/iso-8601-date-and-time-format.html) —
  the time format for CLI output: `2026-10-04T09:14:02Z`
- [IEC 80000-13](https://www.iso.org/standard/31898.html) — binary prefixes
  (KiB, MiB, GiB) for sizes displayed to humans

## Exit codes

- [POSIX exit status](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html#tag_19_08_02) —
  0 for success, 1 for general errors, 2 for usage errors, 126/127 for
  execution failures
- [sysexits.h](https://man.freebsd.org/cgi/man.cgi?query=sysexits) — the BSD
  convention for finer-grained exit codes (64–78)
