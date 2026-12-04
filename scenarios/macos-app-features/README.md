# Scenario: macOS App Features

Implementing a feature request for a Swift-native macOS application. The
feature requires development at the front end (UI) and back end (engine).
Three specialisations converge on this workflow: Repository, Swift, and UI.

## 1. Feature request

A feature begins with a clear statement of what the person gains. Before any
code, the request establishes:

- **What the person sees and does.** A description of the interaction from the
  person's perspective, not from the code's. This is the UI specialist's
  entry point.
- **What the engine provides.** The data, computation, or transformation the
  feature requires behind the screen. This is the Swift specialist's entry
  point.
- **Scope boundary.** What the feature does and what it does not. A feature
  without a boundary grows until it is unshippable.

The design philosophy doc (`design/UI-PHILOSOPHY.md`) is read before any
screen work begins. Where the feature touches an existing screen, the
principles in that doc govern the change. Where no principle covers a case,
the philosophy's idea decides.

## 2. Branch and setup

The repository specialist governs this phase.

- **Branch from `main`.** One feature branch, named by the feature, using
  Conventional Commit conventions for all messages on it.
- **`prek install`** once per clone. From then on, every commit runs the
  pre-commit hooks: format lint, structural lint, secrets scan, and
  Conventional Commit message validation.
- **No direct commits to `main`.** All work reaches `main` through a reviewed,
  signed, squash-merged pull request.

## 3. Backend implementation

The Swift specialist governs this phase. The engine work lands before the UI
work, because the screen consumes the engine's interface — not the reverse.

### Target structure

A new capability either extends an existing library target or warrants a new
one. The decision follows one rule: **one concern per target.**

- If the feature adds behaviour to an existing concern, the new types go into
  that target. They are `internal` by default.
- If the feature introduces a new concern, a new library target is declared in
  `Package.swift` with the standard settings (Swift 6 language mode, strict
  concurrency, warnings as errors). The target is named for the concern it
  owns.
- Commands remain thin: `@main` wires and exits. No logic in the application
  target.

### Data and types

- Static reference data (tables, mappings, schemas) is a data file decoded at
  load, never a literal in source. JSON for anything shared; property lists
  where Apple tooling reads the same file.
- Types use value semantics by default. `struct` and `enum` are the primary
  modelling tools. `final class` for reference identity. `actor` for shared
  mutable state.
- Errors are `Error` enums with associated values, using typed throws where the
  failure set is closed.

### Access control

- Every declaration is `internal` unless another target in the package needs
  it, when it is `package`.
- Only what the application target imports is `public`, and it carries a `///`
  doc comment.
- The fewer symbols that cross a boundary, the smaller the contract the UI
  depends on.

### Concurrency

- Structured concurrency: `async`/`await`, `async let`, task groups, actors.
- No `Task.detached`. No global mutable state.
- `Sendable` conformance on every type that crosses an isolation boundary. The
  compiler rejects what does not conform.

### Testing the backend

- Swift Testing only. `#expect` and `#require`. No third-party assertion
  libraries.
- Table-driven tests with `@Test(arguments:)`. Named cases.
- Golden files under `Tests/<Target>/testdata/`, compared byte-for-byte,
  regenerated with `UPDATE_GOLDENS=1 make test`.
- Deterministic: injected `Clock`, seeded random generator. No wall-clock or
  network.
- Integration tests drive the built artifact through `Process`.

## 4. Frontend implementation

The UI specialist governs this phase. The screen consumes the engine's
`package`-scoped interface. No engine logic lives in the UI target.

### Design philosophy

Every UI change follows the design philosophy doc. The principles, in order
of evaluation:

1. **Clarity over decoration.** A control communicates what it does before how
   it looks. Labels are precise and describe the outcome of the action.
2. **Consistency.** The same action behaves the same way everywhere. Spacing,
   typography, colour, and interaction patterns repeat across screens.
3. **Accessibility is structural.** Semantic markup, keyboard navigation,
   sufficient contrast, and screen-reader support are built in from the first
   commit. VoiceOver is tested, not assumed.
4. **Platform-native conventions.** Use native controls (buttons, pickers,
   sheets, navigation stacks) before building custom ones. A custom control
   is justified only when the platform provides no native equivalent.
5. **Progressive disclosure.** Show what is needed now. Defaults are safe and
   sensible. Advanced controls are reachable, not prominent.
6. **Feedback.** Every action produces a visible response. Silence after an
   action is a defect.

### Implementation

- The UI target imports the engine's `package`-scoped types. It does not
  decode data, compute results, or manage persistence — those are the
  engine's concern.
- Design tokens govern spacing, typography, and colour. No hardcoded values
  (magic numbers for padding, inline hex colours, one-off font sizes).
  Semantic colours adapt to light mode, dark mode, and high contrast
  automatically.
- State changes are immediate and visible. Destructive actions require
  confirmation that names what is lost.
- Dynamic type and reduced motion are respected. The interface adapts to the
  person's system settings.

### Testing the frontend

- Snapshot tests capture the rendered output at known states. Golden files
  are committed — a change to a golden file is a reviewed change to the
  interface.
- Test across states: idle, hover, pressed, focused, disabled. A snapshot of
  only the idle state misses regressions.
- Keyboard navigation is tested with every new flow. A flow that works only
  with a pointer is incomplete.
- VoiceOver announces controls correctly. Test with the platform's native
  screen reader, not by assumption.

## 5. Testing

Both specialists contribute to this phase. The engine and the UI are tested
independently and together.

| Layer | Framework | Method | Artefact |
|---|---|---|---|
| Engine unit tests | Swift Testing | Table-driven, `@Test(arguments:)`, golden files | `Tests/<Target>/testdata/` |
| UI snapshot tests | Swift Testing | Golden file comparison across states | `Tests/<UITarget>/testdata/` |
| Integration tests | Swift Testing + Process | Drive the built application, verify end-to-end behaviour | Test fixtures |
| Accessibility | VoiceOver + keyboard | Manual and automated contrast/label checks | CI accessibility gate |

All tests are deterministic. No wall-clock, no network, no order dependence.

## 6. Conformance

All three specialists converge on this phase. Nothing merges until the gate
passes.

### Local gate

```sh
make tidy conform
```

`make conform` runs the full gate:

1. `swift format --check` — no unformatted files.
2. `swift build` — compiles with strict concurrency and all warnings as errors.
3. `swift test` — all tests pass.
4. Structural lint — one concern per target, one type per file, no naming
   stutter.
5. Golden-file drift check — `git diff --exit-code` after regeneration. If a
   golden changes without an explicit update, the gate fails.
6. Changelog — a line exists under `## [Unreleased]` in `CHANGELOG.md`.

The developer runs `make conform` before opening a pull request. The gate
catches what the pre-commit hooks do not (the hooks run format lint and
structural lint only; the full build, tests, and drift check run here).

### CI gate

Pull-request CI runs the common lint gate (prek hooks on all files, secrets
scan, link check, PR title validation) and the technology gate (`make
conform`). Both must pass. CI reports one status check: `all_green`.

CI does not compile the application for distribution. Compilation for release
belongs to the release workflow, which runs on tag and on demand.

## 7. Review and merge

The repository specialist governs this phase.

- **Pull request.** The PR title is a Conventional Commit message (this
  becomes the squash-merge commit message). The description states what the
  person gains, what changed in the engine, and what changed in the UI.
- **Code owners.** `CODEOWNERS` routes engine files to engine reviewers, UI
  files to UI reviewers, and pipeline/pin files to owners. Each reviewer
  approves the files they own.
- **Review threads.** All threads are resolved before merge. A stale approval
  (before new commits) is dismissed — the reviewer always approves the final
  state.
- **Merge.** Squash only. The platform signs the resulting commit. Linear
  history is enforced. The `all_green` status check is required. The branch
  must be up to date with `main`.
- **After merge.** The author deletes the feature branch. The changelog entry
  under `## [Unreleased]` carries forward until the next release.
