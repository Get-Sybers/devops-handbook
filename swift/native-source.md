# Swift native sources

First-party references for the Swift specialisation. These are the authoritative sources
produced by the Swift project and Apple.

## Language and standard library

- [The Swift Programming Language](https://docs.swift.org/swift-book/) — the language reference
  and tutorial. The definitive guide to syntax, types, and language features.
- [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/) —
  the naming standard. Every public API follows these.
- [Swift Evolution proposals](https://github.com/swiftlang/swift-evolution) — the rationale
  behind language features. Read when deciding whether to adopt a new feature.
- [Swift Migration Guide](https://github.com/swiftlang/swift-migration-guide) — the official
  guide for adopting Swift 6 strict concurrency and data-race safety.

## Toolchain

- [Swift Package Manager](https://www.swift.org/documentation/package-manager/) — native
  dependency and build management. `Package.swift` is the manifest.
- [swift-format](https://github.com/swiftlang/swift-format) — the native code formatter.
  Configured by `.swift-format`. Lint with `--strict`, format in place, gate on `git diff`.
  The tool's major.minor version must match the building toolchain.
- [Swift Testing](https://developer.apple.com/documentation/testing) — the native test
  framework. `@Test`, `#expect`, `#require`, `@Suite(.serialized)`, `.timeLimit`.
  Runs in parallel by default.
- [swift-subprocess](https://github.com/swiftlang/swift-subprocess) — the modern child-process
  API replacing `Foundation.Process`. Requires Swift 6.2+. Provides structured teardown
  (SIGTERM → grace → SIGKILL) and bounded buffers.
- [DocC](https://github.com/swiftlang/swift-docc) — native documentation compiler.
  Generates from `///` comments and tutorial articles.

## Apple frameworks

- [Accelerate](https://developer.apple.com/documentation/accelerate) — hardware-accelerated
  vector maths, signal processing, and image operations. Includes vDSP (large vector
  arithmetic), BLAS/LAPACK (dense linear algebra), BNNS (CPU neural networks), vImage
  (image processing), and simd (small vectors and matrices).
- [Core ML](https://developer.apple.com/documentation/coreml) — on-device machine learning.
  Uses the Neural Engine where available. `MLComputeUnits.all` lets the OS choose hardware.
- [App Intents](https://developer.apple.com/documentation/appintents) — framework for
  exposing app functionality to Shortcuts, Spotlight, and Siri.
- [Containerization](https://github.com/apple/containerization) — Apple's lightweight
  Linux VM framework for running containers on Apple silicon.

## CI and infrastructure

- [GitHub Actions runner images](https://github.com/actions/runner-images) — documents
  installed Xcode versions, OS versions, and available tools per runner label.
- [Apple's shared GitHub workflows](https://github.com/swiftlang/github-workflows) —
  reusable workflows for format checking and documentation builds, used by Apple's own
  Swift repositories.

## Key practices from Apple's own repositories

These patterns are observed in Apple's public Swift repositories (swift-format, swift-testing,
swift-subprocess, containerization, container):

- Gate formatting with swift-format: format in place, lint `--strict`, fail on `git diff`.
- Pin the toolchain with `DEVELOPER_DIR` in CI.
- One shared `swiftSettings` array in `Package.swift` for consistent compiler flags.
- `Synchronization.Mutex` over `NSLock` for simple critical sections (Swift 6.0+).
- Explicit child-process environment and bounded buffers.
- `@Suite(.serialized)` and `.timeLimit` for process tests.
- `os.Logger` over swift-log for Apple platform apps (swift-log is an API package, not a backend).
- Doc comments: a summary sentence and no more.
