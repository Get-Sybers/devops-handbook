# Swift standards

These rules govern every Swift package in the ecosystem. A package either produces one or more
commands or is an importable library; a package states which by the products it declares, and the
rules below apply to both.

One sentence governs the rest: **types and behaviour live in code, every static declaration lives
as data, and anything used in more than one place has one home and is imported.**

## 1. Package identity and URLs

- The organisation name is lowercase and hyphenated wherever a name may take it.
- Every package lives at one canonical URL: lowercase, hyphenated, one package per repository
  with `Package.swift` at the root. SwiftPM takes a package's identity from the last component
  of that URL, so the repository name is the package name.
- Products, targets and modules are `UpperCamelCase` and never repeat the organisation name.
- A package meant to be imported carries semantic-version tags so consumers can pin it. No
  consumer depends on a branch.

## 2. One workspace, no sibling path dependencies

Co-developed packages are tied together by a single committed `.xcworkspace`, and that is the only
thing that links one local package to another. A committed manifest never names a sibling with
`.package(path: "../…")`; a path dependency is reserved for a package inside the same repository.
A local override during development uses `swift package edit <name> --path <dir>`, which never
touches the manifest. A dependency on a fork is pinned with `revision:` and carries a one-line
reason. Every package also builds and tests standalone (`swift build && swift test` passes on a
clean clone) — the workspace is an editing convenience, never a build requirement.

## 3. Layout

- **Commands are thin.** A command is one `executableTarget` whose single file holds the `@main`
  type; it wires the command together and maps exit codes — nothing else.
- **Logic is packaged by concern.** Implementation lives in library targets under
  `Sources/<Target>/`, one concern per target, each named for that concern and small enough to
  hold in one thought. Dependencies between targets form no cycles. One primary type per file,
  the file named for the type; extensions that add a concern live in `Type+Concern.swift`.
- **The public surface is deliberate.** Declarations are `internal` by default and stay that way.
  `package` shares a declaration between targets of one package. A declaration becomes `public`
  only when another package must import it; once public it carries a `///` documentation comment
  and is kept stable under semver. `open` appears only where subclassing is designed for.

## 4. Swift version and dependencies

One `// swift-tools-version:` line across the ecosystem, one Swift language mode (Swift 6), and
one `platforms:` floor. One requirement per shared dependency, written `from:` a released
version; `Package.resolved` is committed. `swift package resolve` leaves the tree clean in every
package, and no manifest declares a dependency no target uses. No `unsafeFlags`. Versions move
only through the upgrade mechanism (§14).

## 5. Static declarations are data, not code

Reference data — tables, mappings, enumerations, schemas, inventories, fixtures — is authored as a
declarative file and decoded into a typed value at load. A **type** is code; a **value that is
reference data** is data, and it never appears as a large literal in a `.swift` source file.

- Use JSON for anything generated or shared across tools or languages; use a property list where
  Apple tooling reads the same file. Both decode through `Codable` with no dependency. YAML is not
  used: Foundation does not decode it.
- Data read by more than one toolchain lives at one canonical path and is loaded at runtime; data
  read only by Swift is declared in the target's `resources:` and reached through `Bundle.module`,
  or embedded with `.embedInCode` where a command must stay a single file. Bundled data is
  read-only (§10).
- Data is validated at load by decoding into strict types: no optional field that is in fact
  required, a closed set is an `enum` with raw values, and an invariant the shape cannot express
  is checked in `init(from:)`. A decoding failure is a load error, never a default.
- When a table must exist at compile time, generate it from the data file with a SwiftPM command
  plugin, commit the artifact, and gate its freshness with a drift check (§14). The data file is
  the source of truth; the artifact is reproducible from it.

Code still binds names to behaviour — a registry that maps a name to a closure is code, because a
closure cannot be serialised — but its **data** (the names, the order) comes from the declaration.

## 6. Naming

Names follow the Swift API Design Guidelines: clarity at the point of use comes first. A call
reads as a phrase and never stutters its type or module (`store.check()`, never
`store.getStoreStatus()`). Types and protocols are `UpperCamelCase`; everything else is
`lowerCamelCase`; an acronym is cased as one word (`url`, `URLSession`). There are no `get`
prefixes; a name states the verb of the work:

| Verb | Means |
|---|---|
| `read` | read the contents of a file or stream |
| `load` | load a module, library, table, or rule |
| `check` | check a state or status |
| `list` | return a plural collection that takes work to gather |
| `run` | execute a command or job |
| `classify` / `detect` / `is…` | classify by content |

A value that is cheap and free of side effects is a property named as a noun (`store.entries`); a
Boolean reads as an assertion (`isEmpty`, `hasSuffix`). A mutating method and its non-mutating
twin are paired (`sort()` / `sorted()`), and a factory begins with `make`. Argument labels are
chosen so the call site reads as grammar, and a label that repeats the type is omitted.
`private` and `internal` helpers follow the same verbs. A target that mirrors a foreign API purely
for interoperability may keep that API's names where fidelity requires it; that is the only
exception.

## 7. No duplication

Code used by more than one package lives in one library package and is imported. Copying shared
code between packages is a defect, not a shortcut. Behaviour that differs between callers is a
parameter of the shared type, not a reason to fork it. Shared reference data has one owning
package and is imported or loaded from one path — never copied into a second repository.

## 8. Protocols, value types, and the standard library

- Parse arguments from `CommandLine.arguments`; add `swift-argument-parser` only where a rich
  multi-command operator experience earns it.
- Encode and decode with `Codable` and the Foundation codecs. Nothing hand-rolls what the
  standard library or Foundation already provides.
- Accept protocols, return concrete types; keep protocols small and defined where they are
  consumed. Prefer `some P` to `any P`, and write `any` explicitly where an existential is meant.
  A protocol with one conformer exists only as a test seam.
- Model with `struct` and `enum`. A `final class` is for identity or shared ownership, an `actor`
  for shared mutable state. Inheritance is not a code-reuse tool.

## 9. Platform and optional dependencies

Reach an optional dependency through `#if canImport(…)` or a package trait that is off by default,
so the default build pulls in nothing optional, and ship a stub that compiles and throws a clear
error when the backend is absent. Raise capability with `@available` and `if #available`, not by
raising the platform floor. C sources, system libraries and `Unsafe…` pointers live in their own
target so no unsafe type crosses a public signature. A dependency that needs a binary target or a
system library lives in its own package so it never forces that requirement onto the rest. Loading
a standalone dynamic library is a macOS-only backend; every other Apple platform accepts
third-party dynamic code only inside a framework bundle.

## 10. Bundles and binary frameworks

Xcode places bundle content, and nothing hand-assembles a bundle that Xcode can build. Where a
bundle is assembled outside Xcode it follows Apple's placement table exactly, because misplaced
content surfaces late, as a signing or notarisation failure.

- **A bundle is read-only.** Nothing writes inside a bundle at run time — not through
  `Bundle.module`, not through `Bundle.main`. Writable state lives outside the bundle, under the
  user's Library directory.
- **Code and resources stay apart.** A Mach-O image is code and sits in a code location (on macOS:
  `Contents/MacOS/`, `Contents/Helpers/`, `Contents/Frameworks/`, `Contents/PlugIns/`,
  `Contents/XPCServices/`). Everything else is a resource, scripts included, because a script has
  nowhere to hold a signature. A code location holds a flat list: no grouping directories, and no
  directory name with a dot that is not itself a bundle.
- **Frameworks are embedded once.** On iOS and tvOS a framework lives in the top-level app; an app
  extension links against it and never embeds its own copy.
- **`Info.plist` is generated.** Bundle metadata comes from build settings
  (`PRODUCT_BUNDLE_IDENTIFIER`, the `INFOPLIST_KEY_…` settings) through the target's Info pane. A
  hand-written file is supplied through `INFOPLIST_FILE` only where the workflow requires it, and
  it is never a member of the target. Entitlements and privacy manifests are property lists
  managed through Xcode's editors. User-facing strings in the information property list are
  localised.
- **A binary dependency is an XCFramework.** It is built with Build Libraries for Distribution set
  to Yes, Skip Install set to No and Architectures left at its default; archived once per platform
  by `-destination`, never by `-arch` or `-sdk`; assembled with `xcodebuild -create-xcframework`;
  signed with `codesign --timestamp`; and consumed as a `.binaryTarget`. Device and Simulator
  slices are never merged with `lipo`. A static library keeps its `.a` extension and enters with
  `-library`, never disguised as a `.framework`.
- **A static library that carries resources is a static framework**: a framework target whose
  Mach-O Type is Static Library, embedded with Embed & Sign.
- **C-family headers are modular.** A framework target that contains C, Objective-C or C++ builds
  with the module verifier enabled: the umbrella header imports every public header, imports use
  angle brackets, no header uses `@import`, and no public header includes a private one.

## 11. Errors

Failure is `throws`, never an optional or a Boolean. Each package declares its errors as `Error`
enums; a case that wraps a lower failure carries it as an associated value rather than flattening
it to a string. Callers branch with `catch` patterns on the case. Use typed throws
(`throws(StoreError)`) where the set of failures is closed. A recoverable condition is a case a
caller can decline on, not a log line. `fatalError` and `preconditionFailure` mark programmer
error only, and each carries a message that says what was violated.

## 12. Safety and concurrency

- No force unwrap (`!`), no `try!`, no `as!`, and no implicitly unwrapped optional in shipped
  code. `try?` is for the case where absence is the answer, never for discarding a failure.
- Every target compiles in the Swift 6 language mode with complete data-race checking. Types that
  cross an isolation boundary are `Sendable` by construction; `@unchecked Sendable` and
  `nonisolated(unsafe)` each carry a one-line reason.
- Concurrency is structured: `async let` and task groups. An unstructured `Task { }` is held and
  cancelled by its owner; `Task.detached` is not used. Long work checks for cancellation.
- No global mutable state. Shared state belongs to an `actor`, or to a `Mutex` where the work is
  synchronous.

## 13. Testing and assertions

- Swift Testing only — **no third-party assertion or snapshot library**. Assertions are explicit
  `got`/`want` comparisons with `#expect`, and `#require` where the test cannot continue. XCTest
  is used only for what Swift Testing does not cover (UI and performance tests).
- Tests are **table-driven**: one `@Test(arguments:)` per behaviour, each case named.
- Expected output is a **golden file** under `Tests/<Target>/testdata/`, declared as
  `.copy("testdata")`, compared byte-for-byte and regenerated by setting `UPDATE_GOLDENS=1`, which
  writes back to the source tree through `#filePath` — never into the built bundle. Committed
  goldens are the spec.
- Tests are deterministic: an injected `Clock` and a seeded `RandomNumberGenerator`, never
  wall-clock, `SystemRandomNumberGenerator`, or network.
- Every public target has tests. Where a registry exists, a test asserts that registration and
  coverage agree. Integration tests live in their own test target, depend on the executable
  target, and drive the built artifact through `Process`, never a shell script. Fixtures are
  generated by the same plugin mechanism as §5.

## 14. The two scripted mechanisms

**`conform` — the gate.** One command, exit non-zero on any failure, run by CI and locally:
`swift format lint --strict`, `swift build --build-tests` with every warning an error
(`.treatAllWarnings(as: .error)` on each target), `swift test`, the generators plus a drift check,
and a structural lint (package URL, layout, no sibling path dependency, no copied shared code, no
`get` prefix, no reference-data literal that belongs in a data file).

**`upgrade` — raise to the ceiling.** One command that moves the tools version and every
dependency to the highest version its hard limits allow (`swift package update`, the resolved
maximum), confirms `swift package resolve` is clean, then runs `conform`; changes land only if
`conform` passes. The hard limits — a dependency's floor, a security minimum, an API ceiling — are
declared in one place, the requirements in `Package.swift`, and are the only thing that holds a
version back.

## 15. Repository hygiene

Each package repo carries one `LICENSE` (a single SPDX identifier, consistent wherever it is
declared), a `.gitignore` (`.build/`, `DerivedData/`, `xcuserdata/`), a `README.md`, a
`CHANGELOG.md` (Keep a Changelog), a committed `Package.resolved`, one shared `.swift-format`
configuration, and a `Makefile` with uniform targets:
`build test vet fmt fmt-check tidy generate conform upgrade`. `fmt` writes; `fmt-check` gates.

## 16. Enforcement

`conform` runs in CI on every package and on the workspace; nothing merges red. A rule `conform`
cannot yet check is a gap to close in the script, not an exemption.
