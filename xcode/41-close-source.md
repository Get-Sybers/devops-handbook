# Xcode close sources

Third-party material in this section uses Xcode, `xcodebuild`, Swift Package Manager or Apple's
native APIs rather than replacing the project model or toolchain.

## Project configuration

- [NSHipster's Xcode Build Configuration Files](https://nshipster.com/xcconfig/) — a practical
  explanation of `.xcconfig` files and build-setting inheritance.
- [Swift Package Index](https://swiftpackageindex.com/) — reports build and Swift-version
  compatibility for dependencies that enter an Xcode project.

## Build and release tooling

- [Fastlane](https://docs.fastlane.tools/) — automation that invokes native Apple and App Store
  tools. Use it only where a scripted release needs orchestration beyond `make full`.
- [GitHub Actions runner images](https://github.com/actions/runner-images) — hosted macOS
  images, installed Xcode releases and `DEVELOPER_DIR` mappings for CI.
- [Apple's shared GitHub workflows](https://github.com/swiftlang/github-workflows) — reusable
  workflows maintained in Apple's Swift repositories.

## Useful constraints

- A close-source tool does not become the project model. Xcode project files and shared schemes
  remain the source of truth.
- A wrapper must not hide `xcodebuild`, signing, test output or package resolution.
- Dependency and tool versions remain pinned and drift-checkable.
