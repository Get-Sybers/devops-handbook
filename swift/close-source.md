# Swift close sources

Third-party material that references native means only. Each entry uses or extends
Swift's own tooling — none replaces the standard library or native frameworks.

## Linting and formatting

- [SwiftLint](https://github.com/realm/SwiftLint) — style and convention linter. Useful
  for rules swift-format does not cover (naming patterns, complexity thresholds, force-cast
  detection). Runs alongside swift-format, not instead of it.

## Testing

- [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) — snapshot
  testing library. Noted for reference; the specialisation prefers golden-file comparison
  with native `#expect` over third-party snapshot libraries. Use only where visual or
  complex-structure comparison justifies the dependency.

## Build and CI

- [Fastlane](https://github.com/fastlane/fastlane) — build and release automation for
  Apple platforms. Wraps native `xcodebuild` and App Store Connect. Useful for complex
  multi-target release workflows; unnecessary for single-package CI where `swift build`
  and `swift test` suffice.
- [Mint](https://github.com/yonaskolb/Mint) — Swift command-line tool package manager.
  Installs and pins tools like swift-format by version. Useful in CI for consistent
  tool versions across environments.

## Documentation

- [Swift Evolution dashboard](https://www.swift.org/swift-evolution/) — web view of all
  proposals and their status. Useful for tracking which features are available in which
  Swift version.

## Accelerate and performance

- Accelerate library usage follows Apple's own guidance: unit stride for vectorised code,
  reuse buffers, simd for small vectors, vDSP/BLAS for large ones, BLAS single-threaded
  when the app manages its own concurrency, Core ML for machine learning with Neural
  Engine access, BNNSGraph for strict CPU latency requirements.
- FP16 is hardware-supported on Apple silicon (`FEAT_FP16`) and significantly faster for
  supported workloads, but changes numerical results and falls outside golden-file testing.
