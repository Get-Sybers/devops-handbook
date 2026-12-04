# Swift best practices

Distilled from the Swift standards. These are the opinionated rules that govern every Swift package.

## Module and package structure

- One concern per library target. Name the target for the concern it owns.
- Commands are thin: one `@main` type that wires and exits. Logic lives in library targets.
- Declarations are `internal` by default. `package` shares between targets. `public` only where
  another package imports it, and carries a `///` comment. `open` only where subclassing is designed.
- One primary type per file, named for the type. Extensions live in `Type+Concern.swift`.

## Static data

- Reference data (tables, mappings, schemas, enumerations) is a file decoded at load, never a
  literal in source.
- JSON for anything shared across tools. Property lists where Apple tooling reads the same file.
  YAML is not used — Foundation does not decode it.
- Data is validated by decoding into strict types: no optional that is required, closed sets are
  enums with raw values, invariants checked in `init(from:)`.
- Generated artifacts are committed and drift-checked. The data file is the source of truth.

## Naming

- Follow the Swift API Design Guidelines. Clarity at the call site comes first.
- No `get` prefix. Use `read`, `load`, `check`, `list`, `run`, `classify`.
- Properties are nouns (`entries`). Booleans read as assertions (`isEmpty`).
- Mutating/non-mutating pairs (`sort()` / `sorted()`). Factories begin with `make`.

## Types and protocols

- Model with `struct` and `enum`. `final class` for identity. `actor` for shared mutable state.
- Accept protocols, return concrete types. Keep protocols small and define them where consumed.
- Prefer `some P` to `any P`. Write `any` explicitly where an existential is meant.
- A protocol with one conformer exists only as a test seam.

## Safety and concurrency

- No `!`, no `try!`, no `as!`, no implicitly unwrapped optionals in shipped code.
- Swift 6 language mode with complete data-race checking.
- Concurrency is structured: `async let` and task groups. `Task.detached` is not used.
- No global mutable state. Use `actor` or `Mutex`.

## Errors

- Failure is `throws`, never optional or Boolean.
- Errors are `Error` enums with associated values, not flattened to strings.
- Typed throws where the failure set is closed.
- `fatalError` for programmer error only, with a message.

## Testing

- Swift Testing only. `#expect` and `#require`. No third-party assertion libraries.
- Table-driven with `@Test(arguments:)`. Named cases.
- Golden files under `Tests/<Target>/testdata/`, compared byte-for-byte,
  regenerated with `UPDATE_GOLDENS=1`.
- Deterministic: injected `Clock`, seeded random generator. No wall-clock or network.
- Integration tests drive the built artifact through `Process`, not shell scripts.

## Dependencies

- Standard library and Foundation first. A dependency enters only when native tooling
  genuinely cannot do the job.
- `Codable` for serialisation. `URLSession` for networking. `swift-format` for formatting.
  Swift Package Manager for builds.
- No `unsafeFlags` in the manifest.
- `Package.resolved` is committed.

## No duplication

- Code used by more than one package lives in one library package and is imported.
- Copying is a defect. Shared reference data has one owning package.
