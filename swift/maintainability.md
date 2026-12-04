# Maintainability

Keeping a Swift package maintainable means keeping the type system working
for you, not against you. Every practice below reduces the surface a future
change must touch.

## Target boundaries

Each SPM target holds one concern. A target's name states that concern and
nothing else. Dependencies between targets form a directed acyclic graph —
cycles are a build error, so the compiler enforces the architecture. When a
target grows a second responsibility, split it before the coupling does.

A target depends only on what it imports. Unused imports are dead weight; the
conform gate flags them. Keeping the graph shallow means a change in one
target rebuilds the smallest possible set.

## Access control

Every declaration is `internal` unless another target in the package needs it,
when it is `package`. Only what the application imports is `public`, and it
carries a `///` doc comment. This is not convention — it is the maintenance
boundary. A symbol that is not `public` can be renamed, moved, or deleted
without breaking a consumer. The fewer public symbols, the smaller the
contract.

Default to the narrowest access level. Widen only when a caller outside the
target proves the need.

## Strict concurrency and Sendable

Swift 6 language mode and strict concurrency checking are on from day one, not
retrofitted later. Every type that crosses an isolation boundary conforms to
`Sendable` — the compiler rejects what does not. Actors own mutable state;
`async`/`await` sequences work; `nonisolated` is explicit and justified.

Deferring concurrency safety creates a backlog that grows with every new type.
Enabling it late means hundreds of warnings across a codebase that was never
designed for it. Enabling it early means each new type is checked as it is
written.

## Deprecation and availability

A symbol removed without warning breaks every caller. The deprecation path is:
mark with `@available(*, deprecated, renamed:)` or `message:`, leave it
compiling for one release, then remove. Platform availability
(`@available(macOS 15, *)`) gates API use at compile time — the compiler
refuses a call site that does not check availability.

Deprecation annotations are documentation the compiler enforces. They state
what to use instead, and they produce warnings, not crashes.

## Golden file testing

Golden files are the specification: expected output committed to
`testdata/<name>.goldens.json`, compared byte-for-byte by the test, and
regenerated with `UPDATE_GOLDENS=1 make test`. Stale goldens are a drift
risk. The conform gate runs `go generate` equivalents (or the Swift
generator) and checks `git diff --exit-code` — if a golden changes without a
regeneration, the gate fails.

Review a golden diff as carefully as a code diff. The golden is the contract.

## swift-format consistency

`.swift-format` at the package root configures `swift-format`. `make fmt`
formats the package; `make fmt-check` gates it. No formatting arguments appear
in the Makefile or CI — they come from the config file and nowhere else.
Formatting is not a style debate; it is a merge-conflict prevention tool.

## The conform/upgrade cycle

`make conform` is the gate: format check, build, test, lint, drift check.
Nothing merges red. `make upgrade` raises every dependency to the highest
version the package's constraints allow, runs `conform`, and lands changes
only if the gate passes.

The upgrade runs on a schedule. A dependency left unpinned drifts silently; a
dependency pinned but never raised rots. The cycle prevents both.

## Managing the complexity budget

The type system is powerful. That power has a cost: a protocol with six
associated types, a generic function with four `where` clauses, or an enum
with fifteen cases all compile, but none of them are maintainable.

Rules of thumb:
- A protocol has one or two requirements. A protocol with more is likely a
  class in disguise.
- A generic constraint is justified by a caller that uses it. A constraint
  that exists "for future flexibility" is premature abstraction.
- An enum is exhaustive. A `default` case in a switch on your own enum hides
  new cases from the compiler — use it only for enums you do not own.
- A type's public surface fits on one screen. If it does not, it holds more
  than one concern.

Complexity that the compiler checks (generics, protocols, associated types) is
safer than complexity it cannot (stringly-typed dictionaries, Any casts), but
safe complexity is still complexity. The budget is finite.
