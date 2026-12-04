# Librarian audit findings

Audited all nine specialisations against the foundation requirements and AGENTS.md prose rules.

## Foundation file check

| Specialisation | topic-philosophy.md | README.md | index.md | specialist.md | Template layer |
|---|---|---|---|---|---|
| ansible | ✓ | ✓ | ✓ | ✓ | `002-ansible`, `102-github-ansible` |
| cli | ✓ | ✓ | ✓ | ✓ | none |
| container | ✓ | ✓ | ✓ | ✓ | `004-container`, `104-github-container` |
| go | ✓ | ✓ | ✓ | ✓ | `001-go`, `101-github-go` |
| kubernetes | ✓ | ✓ | ✓ | ✓ | none |
| python | ✓ | ✓ | ✓ | ✓ | none |
| shell | ✓ | ✓ | ✓ | ✓ | `003-shell`, `103-github-shell` |
| swift | ✓ | ✓ | ✓ | ✓ | none |
| ui | ✓ | ✓ | ✓ | ✓ | none |

All nine specialisations have all four foundation files.

## README structure check

All nine READMEs contain the required sections: Overview, Table of Contents, Philosophy, Key Principles, Main Native Sources, Useful Close Sources.

## Index link check

Every index follows the same five-link template (README, topic-philosophy, best-practices, native-source, close-source). Of these, only `README.md` and `topic-philosophy.md` exist in every specialisation. The remaining three (`best-practices.md`, `native-source.md`, `close-source.md`) are planned files — the head-specialist gate permits these to be written after foundation approval.

Kubernetes has an additional link to `cluster-administration.md`, which exists.

## Orphan files (exist on disk but not referenced in index.md)

| Specialisation | Orphan file | Assessment |
|---|---|---|
| ansible | `ansible-standards.md` (44KB) | The main standards doc. The index should link this, likely as best-practices or its own entry. |
| ansible | `00-ansible-dev-ecosystem.md` | Ecosystem series doc. The index should link or the README Table of Contents should reference. |
| ansible | `01-ansible-collection-builder.md` | Same. |
| ansible | `02-ansible-content-standards.md` | Same. |
| ansible | `03-ansible-ci-workflow.md` | Same. |
| ansible | `04-ansible-release-workflow.md` | Same. |
| ansible | `redhat-training-notes.md` | Digested training notes. The index should link or reference. |
| go | `go-standards.md` (7.4KB) | The main standards doc. The index should link this. |
| swift | `swift-standards.md` (14.6KB) | The main standards doc. The index should link this. |
| swift | `app-intents.md` (29KB) | Apple-specific content — not referenced. |
| swift | `apple-acceleration.md` (10KB) | Apple-specific content — not referenced. |
| swift | `apple-practices.md` (13KB) | Apple-specific content — not referenced. |
| swift | `native-practices.md` (25KB) | General Swift practices — not referenced. |
| cli | `qx-cli/` (directory) | Project-specific content flagged for pattern extraction then removal. |

**Ansible, Go, and Swift all have standards docs that the index does not reference.** This is the most significant finding. The index should include them.

**Swift has four large orphan docs** (77KB total) that predate the specialisation setup. The swift-specialist needs to evaluate these against its established philosophy.

## Cross-specialisation duplication

No content duplication detected across specialisations. The OpenShift notes were correctly moved from ansible to kubernetes.

## Prose conformance (AGENTS.md)

Spot-checked across all READMEs and indexes. No plan/status/intention language detected. All prose is present-tense and factual. No org-specific references detected in foundation files (specialisation agents generalised these during setup).

## Recommendations

1. **Ansible, Go, Swift specialists:** Update `index.md` to reference existing standards docs and additional content files.
2. **Swift specialist:** Evaluate the four orphan Apple-specific docs against established philosophy.
3. **CLI specialist:** Extract patterns from `qx-cli/`, write `best-practices.md`, then remove the project-specific files.
4. **All specialists:** Write the three planned content files (`best-practices.md`, `native-source.md`, `close-source.md`) when ready.
