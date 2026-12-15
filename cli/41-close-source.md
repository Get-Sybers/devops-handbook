# CLI Close Sources

Curated third-party references for CLI design that use native means. Each
source reinforces or extends the native conventions rather than replacing them.

## Design guides

- [Command Line Interface Guidelines](https://clig.dev/) — a comprehensive,
  community-maintained guide to CLI design principles. Covers help text,
  output, errors, signals, and configuration using native patterns.
- [12 Factor CLI Apps](https://medium.com/@jdxcode/12-factor-cli-apps-dd3c227a0e46) —
  principles for well-behaved CLI tools: prefer flags over env vars for
  required values, provide man pages, respect `NO_COLOR`.

## Output and interoperability

- [NO_COLOR](https://no-color.org/) — the convention for disabling colour
  output. A CLI respects `NO_COLOR` when set, regardless of TTY detection.
- [The Art of Unix Programming — Textuality](http://www.catb.org/esr/writings/taoup/html/ch05s01.html) —
  text as the universal interface; structured text output that composes
  through pipes.

## Testing

- [bats-core](https://github.com/bats-core/bats-core) — Bash Automated
  Testing System. The native test framework for shell-based CLI tools.
- Golden-file testing — compare CLI output byte-for-byte against committed
  expected output. An update flag rewrites the goldens. The goldens are the
  spec.
