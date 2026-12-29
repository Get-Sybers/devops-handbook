# Agent and contributor guide

Read this before changing anything. These rules bind every contributor and every AI agent.

## Shared responsibility

Every agent — caretaker, specialist, or otherwise — is responsible for identifying nonconforming prose in any file it encounters during its work. Nonconforming means anything that violates the rules below: plan/status language, organisation-specific references, stale tick boxes, comments that restate code, or any other breach of the standards in this document.

When an agent finds nonconforming content:
- If the content is in a file the agent owns, the agent fixes it immediately.
- If the content is in a file another agent owns, the agent flags it to the responsible agent (the specialisation's specialist, or the librarian for repo-wide files) for rectification. It does not silently pass over it.

## Rules

1. **Branches are deleted when merged.** The author of a merged branch deletes it.
2. **Comments in code are minimal and concise.** A comment gives a reason the code cannot. No
   banner comments, no comment that restates the code, no block longer than three lines.
   A structural lint rejects a longer block.
3. **Docs state fact only.** A document describes what the repository does now, in the present
   tense. No plan, status, intention or history. The lint rejects plan and status wording
   and tick boxes in `README.md`, `AGENTS.md` and `docs/`.
4. **Changes are tracked in `CHANGELOG.md` and nowhere else.** Every change adds a line under
   `## [Unreleased]`. No tracking marker in code, no progress note in a document.
5. **A file's format follows its reader.** Choose it by this table.

   | If your file is… | Reach for |
   | --- | --- |
   | An API payload or response | JSON |
   | A container orchestration manifest | YAML |
   | A package manifest | JSON |
   | A CI/CD pipeline definition | YAML |
   | An app config humans edit regularly | YAML (with a schema) |
   | A file generated and consumed only by code | JSON |
   | Columnar analytics data processed only by an engine | Raw columns, with a JSON manifest |
   | Relational data with internal references, edited row-by-row | A relational store, its model built in code |
   | Inter-service data interchange | JSON |

6. **No session links.** A pull request, commit or comment never carries a link to, or the ID of,
   an AI session.

## Before a commit

```sh
make tidy conform
```

The gate is described in the conformance doc: the format lint, the build, the tests, the
generator's drift check and the structural lint. The pre-commit hooks run the format lint and the
structural lint; the rest runs on the author's machine, before a pull request leaves draft.
Compilation belongs to one place: the release workflow runs `make tidy full` on the target
platform, on a tag and on demand. Pull-request CI compiles nothing — it checks the formatting
and the changelog. The standards that the repository follows are in `docs/standards`.

## Where things live

| Path | Holds |
| --- | --- |
| Package manifest, `src/` or `Sources/`, `tests/` or `Tests/` | the project: one library target or module for each concern |
| `tests/<target>/testdata/` | the expected outputs of a test target (golden files) and its fixtures |
| `Makefile` | the gate `conform`, the fuller `full`, `tidy` and `upgrade` |
| `scripts/` | generators and build helpers |
| `docs/` | the output schema, the architecture, the gate, and the standards; `docs/standards/` holds language and CI standards |
| `.claude/agents/` | the agents of Claude Code: domain-specific experts and workflow agents |
| `.claude/personas/` | a folder for each expert, which the expert reads before it answers: `field.md`, what its field holds; `transactions.md`, how a transaction is held and used there; `in-this-engine.md`, its review of the codebase at the commit it names; `review.md`, the questions it asks of a design; and `sources.md`, what it read, skimmed or only knows of |
| `design/` | design philosophy, UI kits, and approved assets; the gate and the hooks skip it |

## Code

- The language formatter configures formatting; `make fmt` formats the project. A target holds
  one concern.
- A file holds one top-level type and has its name; a file of extensions is
  `Type+Concern.ext`.
- A declaration is internal unless another target of the project uses it. Only what the app
  imports is public, and it carries a doc comment.
- JSON is decoded with the language's native codec; a data file goes through a typed loader.
- A static table is a data file, a resource of its target, validated at load, never a literal
  in code.
- Tests use the language's native test framework, are table-driven, and compare with golden
  files; an update flag rewrites them.
- British spelling in prose and comments.
- The interface follows the design philosophy doc. Read it before a change to a screen; where
  no principle covers a case, its idea decides. Its wording changes only when the owner changes
  it.
