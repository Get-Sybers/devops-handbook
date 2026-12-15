# Shell Native Sources

First-party and standards-body references for shell scripting. These are the
authoritative sources the shell specialisation defers to.

## Standards

- [POSIX Shell Command Language (IEEE Std 1003.1-2024)](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html)
  — the portable baseline. Defines the syntax, built-in utilities, and
  behaviour every conforming shell implements. The reference for POSIX `sh`
  scripts.

- [POSIX Utilities](https://pubs.opengroup.org/onlinepubs/9799919799/idx/utilities.html)
  — the standard set of commands (`grep`, `sed`, `awk`, `find`, `sort`, `cut`,
  `tr`, `printf`, `test`) that every POSIX system provides.

## Bash

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
  — the complete reference for Bash. Covers arrays, `[[ ]]`, parameter
  expansion, process substitution, and every feature beyond POSIX.

- [Bash FAQ](https://mywiki.wooledge.org/BashFAQ)
  — maintained by the community at wooledge.org. The canonical resource for
  "how do I do X in Bash" questions, written by experienced shell programmers.

- [Bash Pitfalls](https://mywiki.wooledge.org/BashPitfalls)
  — a companion to the FAQ. Catalogues common mistakes and their correct
  alternatives.

## Coreutils

- [GNU Coreutils Manual](https://www.gnu.org/software/coreutils/manual/)
  — the reference for the GNU implementation of the standard text and file
  utilities. Where the GNU behaviour extends POSIX, the manual notes it.

## Built-in references

- `help <builtin>` — Bash's own documentation for built-in commands.
- `man bash` — the Bash man page, available on every system with Bash installed.
- `man sh` — the system shell man page, which varies by platform (dash on
  Debian/Ubuntu, bash on most others).
