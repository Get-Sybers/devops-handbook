# Swift Philosophy

## Core philosophy

Swift is safe, fast, and expressive: the type system prevents entire categories
of error at compile time, performance is a design constraint not an
afterthought, and the language reads close to intent.

## How it manifests

- **Safety through the type system.** Optionals, value types, ownership, and
  strict concurrency eliminate null dereferences, data races, and
  use-after-free at compile time. Code that compiles is code that has already
  passed a class of review a dynamic language defers to runtime.
- **Value semantics by default.** Structs and enums are the primary modelling
  tools. Classes are reached for only when reference identity or inheritance is
  genuinely needed. Copy-on-write gives value semantics at reference-type
  performance.
- **Protocol-oriented design.** Shared behaviour is defined by protocols and
  delivered through extensions, not class hierarchies. Composition over
  inheritance.
- **Concurrency is structured.** `async`/`await`, actors, and sendable
  checking replace manual thread management. The compiler enforces data
  isolation.
- **Clarity at the call site.** API names read as English phrases at the
  point of use. Argument labels carry grammatical weight. The API Design
  Guidelines are the naming standard.

## Alignment with library design philosophies

**Stay native** means the standard library, Foundation, and the platform
frameworks before any third-party dependency. `Codable` for serialisation,
`URLSession` for networking, Swift Testing for tests, `swift-format` for
formatting, Swift Package Manager for dependency management. A dependency
enters only when the standard library genuinely cannot do the job and the
dependency has no transitive cost the project cannot afford.
