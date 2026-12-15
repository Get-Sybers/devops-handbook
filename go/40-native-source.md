# Go native sources

First-party references from the Go project. These are the authoritative sources
the Go specialist defers to.

## Language and specification

- [The Go Programming Language Specification](https://go.dev/ref/spec) — the
  language definition. The final word on syntax, types, and semantics.
- [Effective Go](https://go.dev/doc/effective_go) — the style baseline. How to
  write clear, idiomatic Go.
- [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) — the
  community supplement to Effective Go. Covers common review feedback.

## Module system

- [Go Modules Reference](https://go.dev/ref/mod) — the authoritative source
  for `go.mod`, workspaces, versioning, and the module proxy.
- [Managing dependencies](https://go.dev/doc/modules/managing-dependencies) —
  adding, upgrading, and removing dependencies.

## Standard library

- [Standard library reference](https://pkg.go.dev/std) — every package in the
  standard library. Reach for it before any third-party dependency.
- [`encoding/json`](https://pkg.go.dev/encoding/json) — the native JSON codec.
- [`testing`](https://pkg.go.dev/testing) — the native test framework.
- [`errors`](https://pkg.go.dev/errors) — wrapping, `Is`, `As`.

## Native tooling

- [`go vet`](https://pkg.go.dev/cmd/vet) — static analysis. Runs all analysers
  including shadow detection.
- [`gofmt`](https://pkg.go.dev/cmd/gofmt) — the canonical formatter. No
  configuration, no debate.
- [`go test`](https://pkg.go.dev/cmd/go#hdr-Test_packages) — the test runner.
  `-count=1` disables caching, `-shuffle=on` randomises order, `-race` enables
  the race detector.
- [`go generate`](https://pkg.go.dev/cmd/go#hdr-Generate_Go_files_by_processing_source) —
  code generation from directives in source files.
- [`go mod tidy`](https://pkg.go.dev/cmd/go#hdr-Add_missing_and_remove_unused_modules) —
  cleans go.mod and go.sum.
- [`govulncheck`](https://pkg.go.dev/golang.org/x/vuln/cmd/govulncheck) —
  vulnerability scanning against the Go vulnerability database.

## Project layout

- [Organizing a Go module](https://go.dev/doc/modules/layout) — the official
  module layout guidance. `cmd/`, `internal/`, `testdata/`.
