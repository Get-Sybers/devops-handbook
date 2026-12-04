# Xcode Philosophy

## Core philosophy

Xcode is the declared model of how a source tree becomes a signed Apple-platform product: the
project states the intent, build settings resolve it, and the IDE and `xcodebuild` are two
readers of the same build system.

## How it manifests

- **The project is a model; the build system executes it.** A project declares targets (a
  product and the build phases that make it), build configurations (Debug, Release) and file
  membership. A workspace groups projects and packages. A scheme maps the actions (build, run,
  test, profile, analyse, archive) to targets and a configuration. The build system derives a
  task graph from the declared inputs and outputs and runs independent tasks in parallel. A
  script phase declares what it reads and writes, or it runs on every build. A dependency left
  undeclared is a build that works by accident of ordering, and a clean build that differs from
  an incremental one exposes it.
- **Build settings resolve in layers.** Every behaviour of a build is a named build setting. A
  value resolves through system defaults, the project's `.xcconfig`, the project's own settings,
  the target's `.xcconfig` and the target's own settings, and a value passed to `xcodebuild`
  beats all of them. A setting held in a higher layer hides the same setting in a lower one, so
  an override in the Build Settings editor silently defeats the `.xcconfig` at the same level.
- **Two readers, one build system.** The IDE and `xcodebuild` drive the same build system, and
  `xcrun` runs the tools of the active developer directory. The IDE adds editing, previews,
  debugging and Instruments; the command line adds repeatability. A step that exists only in
  the IDE, such as a click in a pane, a scheme Xcode creates implicitly, or state in
  `xcuserdata`, cannot be reviewed, gated or reproduced. Each Xcode release ships one Swift
  toolchain and one set of SDKs, so the committed files and a pinned Xcode are the whole input.
- **The model is text, and the folder is the truth.** Xcode owns the project configuration file,
  a property list (`.pbxproj`) or Apple's open JSON format (`.xcproj`), and every file added to
  a group is a change to it. A buildable folder records a path, not the files inside it, so
  membership follows the file system and the project file stays small. The rest of the model is
  text a person reads: `.xcconfig`, `.xctestplan`, `.entitlements` and the information property
  list. Each takes the format its reader, Xcode, defines.
- **Packages carry the code; the project carries the product.** Swift Package Manager is Xcode's
  module and dependency mechanism. A local package is a module graph with its own manifest,
  resources and tests; a remote dependency resolves to an exact version recorded in
  `Package.resolved`, which is committed. A package manifest models code, resources and
  dependencies. The application target, its signing, its entitlements and its extensions are
  project concerns, so code reaches the app through package products and the project adds only
  what a package cannot model.
- **Signing is part of the build.** A product is signed, and the signature governs where it runs
  and how it is distributed: development devices, TestFlight, the App Store, or on macOS
  Developer ID with notarisation. The identity, team, provisioning profile, entitlements,
  hardened runtime and App Sandbox are build settings and property lists in the model, so the
  signing configuration is diffed, reviewed and built like any other setting. Certificates,
  private keys and API keys live in the Keychain or the CI secret store, never in the repository
  or in a build setting.
- **Evidence is a file.** A preview gives fast feedback and is not a test. A test run is a
  scheme's test action, organised by `.xctestplan`, and produces a result bundle (`.xcresult`)
  that `xcresulttool` reads. Derived data and build products are caches, never sources.

## Alignment with library design philosophies

**Stay native** is Xcode's own position: Apple platforms are built with the Xcode project model,
`.xcconfig`, Swift Package Manager, `xcodebuild`, `xcrun` and the tools it locates, XCTest and
Swift Testing, `notarytool` and `stapler`. Native extends to Apple's open-source parts: Swift
Build, Swift Package Manager and the project file format. A layer that generates, wraps or
replaces the project model, such as a project generator, a build wrapper or another dependency
manager, adds a second source of truth and a second version to pin. It enters only where the
native tooling cannot express the requirement.

**Inverse Conway** applies to the project file. One shared project that every team edits couples
every team through one file. Targets and packages are the boundaries a build declares: a target
depends on what it lists, and the dependency graph is the architecture. Each concern is a package
target with its own tests, a context with its own owner is a package with its own manifest, and
the project stays thin enough that a change inside one context does not touch the shared project
file.
