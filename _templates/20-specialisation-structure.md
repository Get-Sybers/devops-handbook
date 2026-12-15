# Canonical specialisation structure

This document defines the structure every specialisation in the library must follow. The librarian enforces it; the head-specialist uses it when establishing new specialisations through the gate.

## Required files

Every specialisation directory at the repo root contains these files. The first four are the **foundation** — they are established through the head-specialist gate before any content work begins.

| File | Purpose | Gate step |
|---|---|---|
| `00-readme.md` | The specialisation's entry point. Overview, philosophy summary, key principles, native sources, close sources. | Step 1 |
| `01-index.md` | Directory listing. Links to every content file in the specialisation. | Step 2 |
| `02-topic-philosophy.md` | The technology's own nature and core philosophy. Derived from the technology itself, not from existing content. | Step 3 |
| `90-$topic-specialist.md` | The specialist agent definition. Owns the specialisation's content and enforces its philosophy. | Written alongside step 2 |

After foundation approval, the specialist writes:

| File | Purpose |
|---|---|
| `10-best-practices.md` | Opinionated close-source standards — the specialisation's rules. |
| `40-native-source.md` | Expanded native/first-party references and documentation. |
| `41-close-source.md` | Curated third-party material that uses native means only. |

Additional files (ecosystem guides and reference material) are permitted when the specialisation warrants them. Every content file is linked from `01-index.md`.

## File naming conventions

- All file names are lowercase-kebab-case with a `.md` extension.
- Every Markdown file starts with a two-digit prefix and a hyphen.
- `00`–`09` hold orientation and philosophy; `10`–`19` hold everyday practice and maintainability.
- `20`–`29` hold standards, structure, build and release workflows.
- `30`–`39` hold administrative, security and other elevated-privilege procedures.
- `40`–`49` hold source references.
- `90`–`99` hold specialist and caretaker instructions.
- The specialist agent is `90-$topic-specialist.md` (e.g., `90-go-specialist.md`).
- No spaces in file names.

## `00-readme.md` section order

The overview (`00-readme.md`) follows this exact structure:

```markdown
# $specialisation

## Overview
## Table of Contents
## Philosophy
## Key Principles
## Main Native Sources
## Useful Close Sources
```

- **Overview:** one paragraph describing what the specialisation covers and why.
- **Table of Contents:** links to `02-topic-philosophy.md` and anchor links to sections below.
- **Philosophy:** a summary of `02-topic-philosophy.md`, not a duplicate.
- **Key Principles:** 3–5 numbered items. The most important things.
- **Main Native Sources:** first-party only. Developer docs, official references, upstream repos. No community blogs, no third-party tools.
- **Useful Close Sources:** third-party material that references native means only. No "use library X instead of the stdlib."

## `01-index.md` structure

The index links to every content file in the specialisation:

```markdown
## $specialisation index

- [Topic Overview](00-readme.md)
- [Topic Philosophy](02-topic-philosophy.md)
- [Best Practices](10-best-practices.md)
- [Native Sources](40-native-source.md)
- [Close Sources](41-close-source.md)
```

Additional content files are appended below the core entries. Every `.md` file in the directory (except the specialist agent) appears in the index. A file not in the index is an orphan — the specialist either links it or removes it.

## `02-topic-philosophy.md` structure

```markdown
# $specialisation Philosophy

## Core philosophy
One sentence that captures the nature and purpose of this technology.

## How it manifests
What this philosophy means in practice — the patterns, constraints, and
preferences that follow from it.

## Alignment with library design philosophies
How this specialisation's nature aligns with the library's principles
(e.g., stay-native). Where the technology's own philosophy reinforces or
specialises a library principle, state it.
```

## Specialist agent structure

The specialist agent file (`90-$topic-specialist.md`) carries YAML frontmatter and a body:

```yaml
---
name: $topic-specialist
description: Owner of the $topic specialisation. Use when writing, reviewing, or enforcing $topic standards and best practices.
tools: Read, Grep, Glob, Edit, Write, Bash, WebFetch, WebSearch
model: inherit
---
```

The body contains:
- **Scope** — what the specialisation owns and what it does not.
- **Design philosophies applied** — each library principle and how it manifests in this technology. Stay-native is mandatory.
- **What "conform" means** — the specific gate for this specialisation.
- **What "upgrade" means** — how versions and dependencies move forward.
- **Native resources** — the official docs this specialist defers to.
- **Key rules** — the most important standards, distilled.

## Content rules

### Native source vs close source

- **Native source:** produced by the technology's vendor or governing body. For Go: golang.org. For Ansible: docs.ansible.com. For Kubernetes: kubernetes.io. No third-party tools, no community interpretations.
- **Close source:** produced outside the vendor but referencing only native means. hadolint is a close source for containers because it enforces native Dockerfile best practices. A "top 10 Docker tools" blog is not.

### Cross-references

- When a template layer exists in `repository/template/` (e.g., `001-go/`, `002-ansible/`), the README or specialist agent references it.
- When content relates to another specialisation, link to it rather than duplicating. Example: container CI references `repository/20-ci-pipelines.md`, not a local copy.
- Cross-references use relative paths from the repo root.

### No orphans

Every `.md` file in a specialisation directory (except `90-$topic-specialist.md`) is linked from `01-index.md`. The librarian flags orphan files; the specialist either links them or removes them.

### No binaries

PDFs, images, and other binary assets are digested into markdown and deleted. External references are linked, not stored.

### No org-specific content

Standards and best practices are generalised. Organisation names, internal namespaces, team-specific references are removed or replaced with generic equivalents.

### Prose rules

All prose follows `claude/AGENTS.md`: present tense, fact only, no plan/status/intention/history. British spelling. Every agent is responsible for identifying and flagging nonconforming prose.
