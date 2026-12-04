# Go close sources

Third-party tools and references that use native Go means. Each extends or
aggregates native tooling rather than replacing it.

## Linting

- [golangci-lint](https://golangci-lint.run/) — aggregates native analysers
  (`go vet`, `gofmt`, `goimports`) and community linters into one runner.
  Configuration is `.golangci.yml`. Every linter it runs is a Go analyser or
  formatter; it replaces nothing native, only orchestrates.

## Releasing

- [GoReleaser](https://goreleaser.com/) — builds binaries per OS/arch,
  generates checksums, publishes release assets. Configuration is
  `.goreleaser.yaml`. It calls `go build` natively.

## Structural linting

- `structlint.sh` — a shell script that checks module path casing, absence of
  sibling `replace`, `cmd/` thinness, `internal/` presence, naming conventions,
  and duplicated code. It reads Go source files directly; it does not replace
  `go vet`.

## Pre-commit

- [pre-commit](https://pre-commit.com/) — hook manager that runs `gofmt`,
  `go vet`, `golangci-lint`, and other checks on staged files before a commit.
  Every hook calls a native tool; pre-commit is the runner, not the checker.

## Security

- [cosign](https://github.com/sigstore/cosign) — signs release artifacts using
  native OCI mechanisms.
- [syft](https://github.com/anchore/syft) — generates SBOMs from Go binaries
  in native SPDX and CycloneDX formats.
