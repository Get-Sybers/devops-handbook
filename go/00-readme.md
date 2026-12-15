# Go

## Overview

Standards and best practices for Go modules — commands, libraries, and
workspaces. Go's strength is deliberate simplicity: a small language with strong
opinions, a comprehensive standard library, and native tooling that enforces
consistency. This specialisation codifies how to work with that grain, not
against it.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Simplicity is the ultimate sophistication. Go achieves power through reduction —
no inheritance, explicit error handling, enforced formatting, a standard library
that covers most needs. Code reads top to bottom, does one thing per function,
and says what it means in its signature. A dependency is a decision, not a
default.

## Key Principles

1. **Standard library first.** `testing` over assertion libraries. `encoding/json`
   over hand-rolled codecs. `flag` over CLI frameworks unless a rich
   multi-command experience earns one. `net/http` before reaching for a router.
2. **Composition, not inheritance.** Small interfaces defined where consumed.
   Struct embedding for reuse. No type hierarchies.
3. **Errors are values.** Wrap with `%w`, branch with `errors.Is`/`errors.As`.
   A recoverable condition is a sentinel the caller can act on, not a log line.
4. **Explicit over clever.** No reflection or code generation where a plain
   function suffices. No build-tag tricks when a parameter will do.
5. **One concern per package.** `internal/<pkg>/` holds implementation.
   `cmd/<name>/main.go` wires and exits. The public surface leaves `internal/`
   only when another module must import it.

## Main Native Sources

- [Go module reference](https://go.dev/ref/mod) — the authoritative source for
  go.mod, workspaces, and versioning
- [Effective Go](https://go.dev/doc/effective_go) — the style baseline from the
  Go authors
- [Go standard library](https://pkg.go.dev/std) — the first place to look
  before adding a dependency
- [Go specification](https://go.dev/ref/spec) — the language itself
- [Go blog](https://go.dev/blog/) — design decisions and rationale from the
  core team
- [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) — the
  community supplement to Effective Go, maintained by the Go team

## Useful Close Sources

- [Go Proverbs](https://go-proverbs.github.io/) — Rob Pike's distillation of
  Go's design values; every proverb references native means
- [Style Decisions](https://google.github.io/styleguide/go/decisions) and
  [Best Practices](https://google.github.io/styleguide/go/best-practices) from
  the Google Go Style Guide — opinionated guidance grounded in the standard
  library and native tooling
