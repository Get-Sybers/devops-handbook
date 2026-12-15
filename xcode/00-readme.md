# Xcode

## Overview

Standards and best practices for Xcode: the project model (projects, workspaces, targets and
schemes), build settings and `.xcconfig` files, Swift Package Manager inside an Xcode project,
the command-line toolchain (`xcodebuild`, `xcrun`), signing and notarisation, previews and tests.
It covers the project that turns Swift packages into a signed product. Swift as a language and
the package manifest belong to `swift/`; interface design belongs to `ui/`.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Xcode is the declared model of how a source tree becomes a signed Apple-platform product. The
project states the intent, build settings resolve it through layers, and the IDE and `xcodebuild`
read the same build system. The committed files and a pinned Xcode are the whole input; a step
that exists only in the IDE is not part of the build.

## Key Principles

1. **The committed files are the whole input.** The project, shared schemes, `.xcconfig` files,
   `Package.resolved` and a pinned Xcode build the same product in the IDE and in `xcodebuild`.
2. **Each setting has one owning layer.** A higher layer hides a lower one. A setting is defined
   once, in the `.xcconfig` meant to own it, and the Build Settings editor holds no override of it.
3. **Packages carry the code; the project carries the product.** Logic, resources and tests live
   in package targets, one concern each. The project adds the application target, signing,
   entitlements and extensions.
4. **Signing is configured in the model; its secrets stay outside it.** Identity, team,
   entitlements and hardened runtime are build settings and property lists under review.
   Certificates, private keys and API keys live in the Keychain or the CI secret store.
5. **Native tooling first.** `xcodebuild`, `xcrun`, Swift Package Manager, `notarytool`, XCTest
   and Swift Testing before any generator, wrapper or alternative dependency manager.

## Main Native Sources

- [Xcode documentation](https://developer.apple.com/documentation/xcode) — the reference for the
  IDE, the project model and the toolchain
- [Build system](https://developer.apple.com/documentation/xcode/build-system) — targets, build
  settings, schemes, build phases and scripts
- [Build settings reference](https://developer.apple.com/documentation/xcode/build-settings-reference) —
  every build setting with its name, type and default
- [Configuring the build settings of a target](https://developer.apple.com/documentation/xcode/configuring-the-build-settings-of-a-target) —
  the layers and their precedence
- [Adding a build configuration file to your project](https://developer.apple.com/documentation/xcode/adding-a-build-configuration-file-to-your-project) —
  `.xcconfig` syntax, `$(inherited)`, conditions and `#include`
- [Swift packages](https://developer.apple.com/documentation/xcode/swift-packages) — adding,
  resolving and organising packages in an Xcode project
- [Building Swift packages or apps that use them in continuous integration workflows](https://developer.apple.com/documentation/xcode/building-swift-packages-or-apps-that-use-them-in-continuous-integration-workflows) —
  `Package.resolved` and `-disableAutomaticPackageResolution` in CI
- [Xcode command-line tool reference](https://developer.apple.com/documentation/xcode/xcode-command-line-tool-reference) —
  `xcodebuild`, `xcodeproj`, `xcresulttool`, `simctl`, `devicectl` and the other tools that ship
  with the app
- [Updating your Xcode project configuration file format](https://developer.apple.com/documentation/xcode/updating-your-xcode-project-configuration-file-format) —
  the property-list and JSON project file formats; the JSON format is open source as
  [xcode-project-format](https://github.com/apple/xcode-project-format)
- [Testing](https://developer.apple.com/documentation/xcode/testing) — tests, `.xctestplan`
  files, coverage and test results
- [Distribution](https://developer.apple.com/documentation/xcode/distribution) — code signing,
  provisioning, archives and release, with the guide to
  [notarising macOS software](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)
- [Xcode release notes](https://developer.apple.com/documentation/xcode-release-notes) — the
  changes, fixes and known issues of each Xcode release
- [Swift Build](https://github.com/swiftlang/swift-build) — the open-source build system that
  Xcode uses
- [Swift Package Manager](https://www.swift.org/documentation/package-manager/) — the package
  manifest and the `swift package` command

## Useful Close Sources

- [Xcode Build Configuration Files](https://nshipster.com/xcconfig/) (NSHipster) — a walkthrough
  of `.xcconfig` files that externalises build settings from the Build Settings editor, using
  Xcode's own mechanisms only
- [Swift Package Index](https://swiftpackageindex.com/) — builds each package with the native
  toolchain and publishes the Swift versions and Apple platforms it supports, the evidence a
  dependency needs before it enters a project
- [GitHub Actions runner images](https://github.com/actions/runner-images) — the Xcode versions
  and tools installed on each hosted macOS runner, which `DEVELOPER_DIR` selects between
