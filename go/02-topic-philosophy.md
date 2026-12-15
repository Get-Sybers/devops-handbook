# Go Philosophy

## Core philosophy

Simplicity is the ultimate sophistication — Go achieves power through reduction, not accumulation.

## How it manifests

Go's designers removed features rather than adding them. No inheritance, no generics for a decade, no exceptions, no implicit conversions. What remains is deliberate:

- **Composition over inheritance.** Behaviour is assembled from small interfaces and struct embedding, never from class hierarchies. A type does one thing well and is composed with others.
- **Errors are values.** An error is a return value the caller decides on, not an exception thrown across boundaries. `%w` wraps for context; `errors.Is` and `errors.As` branch on cause. A recoverable condition is a sentinel, not a log line.
- **Explicit over clever.** Code reads top to bottom. Control flow is visible. A function that can fail says so in its signature. Magic (reflection, code generation, build-tag tricks) is a last resort, not a convenience.
- **One way to format.** `gofmt` ends all style debate. The language enforces unused imports and variables at compile time. Convention is not optional.
- **The standard library is large and intentional.** HTTP servers, JSON codecs, cryptography, testing — the standard library covers most needs. A dependency is a decision, not a default.
- **Concurrency is a first-class primitive.** Goroutines and channels are the native concurrency model. Shared-memory synchronisation exists but channels express intent more clearly.

## Alignment with library design philosophies

### Stay native

Go and stay-native are natural allies. The language's standard library is unusually comprehensive — `net/http`, `encoding/json`, `testing`, `flag`, `crypto`, `io`, `os` — and the community convention is to use it before reaching for anything else. The module system (`go.mod`) is native dependency management. `go vet`, `go test`, `gofmt` are native quality tools. A Go project that follows its own conventions is already following stay-native.

Where this specialises the principle: in Go, "native" extends beyond the standard library to the language's own opinions. `gofmt`'s formatting, the unused-import error, the explicit error return — these are not conventions you opt into, they are constraints the language enforces. The stay-native principle here means trusting those constraints rather than working around them.
