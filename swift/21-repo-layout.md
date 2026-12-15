# Repository layout for a Swift macOS application

A reference layout for a macOS application built as a Swift package. Every
directory and file has a reason; nothing is here by convention alone.

## The tree

```
<app-name>/
├── Package.swift                      # the package manifest
├── Package.resolved                   # committed dependency pins
├── .swift-format                      # formatting configuration
├── Makefile                           # conform, full, tidy, upgrade, fmt
│
├── Sources/
│   ├── <ConcernA>/                    # library target: one concern
│   │   ├── ConcernA.swift             # primary type, named for the target
│   │   ├── SomeType.swift             # one file per type
│   │   ├── SomeType+Rendering.swift   # extension adding a concern
│   │   └── Resources/                 # data files declared in the manifest
│   │       └── reference-table.json
│   ├── <ConcernB>/                    # another library target
│   ├── <StructuralLint>/              # the structural lint tool
│   │   └── StructuralLint.swift       # @main: checks layout, naming, data rules
│   ├── <AppUI>/                       # the UI target (SwiftUI views)
│   │   └── ...
│   └── <AppMain>/                     # the application entry point
│       └── AppMain.swift              # @main: wires the app, nothing else
│
├── Tests/
│   ├── <ConcernA>Tests/
│   │   ├── ConcernATests.swift        # @Test(arguments:), #expect, #require
│   │   └── testdata/
│   │       ├── case-name.goldens.json # golden file: the committed spec
│   │       └── fixture.json           # test fixture
│   ├── <ConcernB>Tests/
│   └── <AppUI>Tests/
│       └── testdata/                  # UI snapshot goldens
│
├── MacApp/
│   ├── <AppName>.xcodeproj            # Xcode project: builds from the SPM package
│   ├── <AppName>/
│   │   └── <AppName>App.swift         # the single file of the app target
│   └── Info.plist                     # document types the app opens
│
├── scripts/
│   ├── generate-table.swift           # data-file generator (drift-checked)
│   └── generate-assets.swift          # asset generator
│
├── docs/
│   ├── architecture.md                # how the targets relate
│   ├── conformance.md                 # the gate: what conform checks and why
│   ├── standards/                     # language and CI standards
│   └── <feature-spec>.md             # functional specifications
│
├── design/
│   ├── UI-PHILOSOPHY.md               # the principles every screen follows
│   ├── ui-kits/
│   │   ├── <kit-name>/               # the approved UI kit: named assets
│   │   └── in-place/                 # what the app draws, exported from code
│   └── contact-sheets/               # side-by-side of kit and in-place
│
├── .claude/
│   ├── agents/
│   │   ├── workspace-ui.md            # the UI agent: builds screens against the engine
│   │   └── <domain-expert>.md         # domain-specific expert agents
│   └── personas/
│       └── <expert-name>/
│           ├── field.md               # what this field holds
│           ├── transactions.md        # how transactions work in the field
│           ├── in-this-engine.md      # the expert's review of the codebase
│           ├── review.md              # the questions it asks of a design
│           └── sources.md             # what it read and what it knows of
│
├── .editorconfig                      # from 000-git: indentation, newlines, shfmt
├── .gitattributes                     # from 000-git: LF normalisation, binary marks
├── .gitignore                         # from 000-git + Swift: .build/, DerivedData/
├── .gitleaks.toml                     # from 000-git: secret scanning rules
├── .lycheeignore                      # from 000-git: link check exclusions
├── .markdownlint-cli2.yaml            # from 000-git: markdown style
├── .pre-commit-config.yaml            # from 000-git: hooks (format, lint, secrets)
├── .shellcheckrc                      # from 000-git: shell lint for scripts/
├── .yamllint                          # from 000-git: YAML style
├── lychee.toml                        # from 000-git: link check configuration
├── CHANGELOG.md                       # from 000-git: Keep a Changelog
├── LICENSE                            # one SPDX identifier
├── README.md                          # what the app does, how to build
├── SECURITY.md                        # from 000-git: security policy
│
├── .github/                           # from 100-github
│   ├── CODEOWNERS                     # who approves what
│   ├── dependabot.yml                 # weekly updates for SPM, actions
│   ├── pull_request_template.md       # the PR checklist
│   ├── rulesets/
│   │   ├── main.json                  # the merge rule
│   │   └── tags.json                  # immutable version tags
│   ├── workflows/
│   │   ├── ci.yml                     # PR gate: lint + format, changelog
│   │   ├── links.yml                  # nightly: external link check
│   │   ├── scorecard.yml              # weekly: OpenSSF Scorecard
│   │   └── update.yml                 # weekly: pin refresh
│   └── zizmor.yml                     # workflow security policy
└── .pinact.yaml                       # from 100-github: action SHA pinning
```

## What each piece does

### `Package.swift`

The single source of truth for the package. Declares every target with the
standard settings: Swift 6 language mode, strict concurrency, all warnings as
errors (`.treatAllWarnings(as: .error)`). Library targets are declared with a
helper that applies these settings uniformly. The manifest declares no
`unsafeFlags` and no sibling path dependencies.

One concern per library target. The target is named for the concern it owns.
Dependencies between targets form a directed acyclic graph — the compiler
enforces this.

### `Sources/`

Each subdirectory is a library target. One primary type per file, the file
named for the type. Extensions that add a concern to a type live in
`Type+Concern.swift`.

Access control governs the architecture:
- `internal` by default — invisible outside the target.
- `package` when another target in the same package needs it.
- `public` only where the application target imports it, and it carries a
  `///` doc comment.

The **application target** (`AppMain`) contains one file with the `@main` type.
It wires the app together and exits. No logic.

The **structural lint target** (`StructuralLint`) is an executable that checks
the layout rules the compiler cannot: one concern per target, one type per file,
no `get` prefix, no reference-data literals in source, no copied shared code.

### `Tests/`

One test target per library target. Tests use Swift Testing only (`#expect`,
`#require`, `@Test(arguments:)`). No third-party assertion libraries.

Golden files live under `testdata/` within each test target, declared as
`.copy("testdata")` in the manifest. They are compared byte-for-byte and
regenerated with `UPDATE_GOLDENS=1 make test`. Committed goldens are the spec.

All tests are deterministic: injected `Clock`, seeded `RandomNumberGenerator`,
no wall-clock, no network.

### `MacApp/`

The Xcode project that builds the macOS application from the SPM package. It
references the package product (`AppMain`) and adds only what SPM cannot
provide: the application target, `Info.plist` (document types), entitlements,
and signing configuration.

The app target contains one file: `<AppName>App.swift`. Everything else comes
from the package.

### `Makefile`

Uniform targets:

| Target | Does |
|---|---|
| `conform` | the full gate: format check, build, test, structural lint, drift check, changelog |
| `full` | conform + build the app + run samples (release workflow only) |
| `tidy` | format, resolve, clean derived data |
| `upgrade` | raise tools version and all dependencies to their ceiling, then conform |
| `fmt` | format the package (writes) |
| `fmt-check` | format check (gates) |
| `test` | swift test with coverage |
| `lint` | structural lint only |

### `scripts/`

Generators and build helpers. Each script generates an artefact from a data
file; the conform gate regenerates and drift-checks (`git diff --exit-code`).
Scripts are shell or Swift, linted by shellcheck or swift-format respectively.

### `docs/`

Present-tense fact only (AGENTS.md rule 3). No plans, no status. Architecture
describes how the targets relate. Conformance describes what the gate checks.
Standards hold the language and CI rules. Feature specifications describe what
the app does.

### `design/`

The UI philosophy doc governs every screen. Its wording changes only when the
owner changes it. UI kits are named assets; a change to a kit asset is a
reviewed modification. The gate and pre-commit hooks skip this directory.

### `.claude/agents/` and `.claude/personas/`

Agents are Claude Code agent definitions: a system prompt that scopes the
agent to its domain. Personas are expert knowledge folders: what the expert's
field holds, how transactions work there, how the expert reviews the engine,
and what sources inform its judgement.

### Base layers

The root-level dotfiles and GitHub configuration come from the library's
composable template system:

- **`000-git`** provides: `.editorconfig`, `.gitattributes`, `.gitignore`,
  `.gitleaks.toml`, `.lycheeignore`, `.markdownlint-cli2.yaml`,
  `.pre-commit-config.yaml`, `.shellcheckrc`, `.yamllint`, `lychee.toml`,
  `CHANGELOG.md`, `LICENSE.placeholder`, `README.md`, `SECURITY.md`.
- **`100-github`** provides: `.github/` (CODEOWNERS, dependabot, PR template,
  rulesets, workflows, zizmor), `.pinact.yaml`, `scripts/apply-rulesets.sh`.

The Swift-specific additions layer on top: `.swift-format`, `Package.swift`,
`Package.resolved`, the `.gitignore` additions (`.build/`, `DerivedData/`,
`xcuserdata/`), and the Swift-specific `.pre-commit-config.yaml` hooks.
