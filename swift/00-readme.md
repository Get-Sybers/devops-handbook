# Swift

## Overview

Standards and best practices for Swift packages and applications — covering
module layout, type design, concurrency, testing, and the native toolchain.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Swift is safe, fast, and expressive: the type system prevents entire categories
of error at compile time, performance is a design constraint not an
afterthought, and the language reads close to intent.

## Key Principles

1. **The type system is the first reviewer.** Optionals, value types, strict
   concurrency — if it compiles, an entire class of bug is already ruled out.
2. **Value semantics by default.** Structs and enums first. Classes only when
   reference identity is genuinely needed.
3. **Protocol-oriented composition.** Shared behaviour through protocols and
   extensions, not class hierarchies.
4. **Standard library first.** `Codable`, `URLSession`, `async`/`await`,
   Foundation — before any dependency.
5. **Clarity at the call site.** Names read as English at the point of use,
   following the API Design Guidelines.

## Main Native Sources

- [The Swift Programming Language](https://docs.swift.org/swift-book/) —
  the language reference
- [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/) —
  the naming standard
- [Swift Package Manager documentation](https://www.swift.org/documentation/package-manager/) —
  native dependency and build management
- [Swift Testing](https://developer.apple.com/documentation/testing) —
  the native test framework
- [swift-format](https://github.com/swiftlang/swift-format) — the native
  code formatter

## Useful Close Sources

- [Swift Evolution proposals](https://github.com/swiftlang/swift-evolution) —
  the rationale behind language features, useful for understanding why
  native patterns exist
