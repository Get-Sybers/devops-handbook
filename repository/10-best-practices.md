# Repository Best Practices

Standards for how repositories are configured, secured, and maintained. These apply regardless of hosting platform (GitHub, GitLab, Bitbucket, etc.) unless noted otherwise.

## 1. Access control

### Least privilege by default

- Every repository, group, and snippet should default to **private** visibility. Only make something public when there is a deliberate reason to do so.
- Assign the minimum role needed: read-only for consumers, write for contributors, admin only for maintainers. Audit role assignments periodically.
- Prefer team-based access over individual grants. Teams are auditable and survive personnel changes.

### Authentication

- Require two-factor authentication (2FA) for all users, with no exceptions. Prefer phishing-resistant methods (hardware tokens, WebAuthn/passkeys) over TOTP where the platform supports it.
- Set a short 2FA grace period (hours, not days) so new accounts cannot operate without a second factor.
- For SSH access, mandate ED25519 keys (or RSA at 2048+ bits where FIPS requires it). Forbid DSA entirely.
- Enforce account lockout after repeated failed authentication attempts (10 attempts, 10-minute lockout satisfies NIST 800-63B).
- Deactivate or block accounts that have been inactive beyond a defined threshold. Enforce this with automation or regular audits.

### Tokens and credentials

- Scope personal access tokens and service account tokens to the minimum permissions required (read-only, single repo, single API scope).
- Set expiry dates on all tokens. Never issue non-expiring tokens.
- Use service accounts (not personal accounts) for automation. Service accounts should not consume licence seats.
- Maintain a credentials inventory and review it periodically. Rotate tokens and keys on a defined schedule.

## 2. Branch protection

- Protect the default branch (`main`) with a ruleset or branch protection rule that enforces:
  - Pull/merge request required (no direct push).
  - All status checks passing before merge.
  - No force-push and no deletion.
  - Where more than one person can write: at least one approval from a code owner, dismissed when new commits are pushed. GitHub lets no author approve their own pull request, so a sole maintainer has no approver.
- Signed commits and a linear history (squash or rebase, no merge commits) are optional. The [standard ruleset](20-ci-pipelines.md#4-the-merge-rule) requires neither.
- Make release tags immutable — no updates, no deletions.
- Exempt nobody from the branch protections, the owner's account and the automation that uses it included.

## 3. Code review

- Every change to a protected branch goes through a pull/merge request, and is reviewed where somebody other than its author can review it.
- Assign code owners to sensitive paths (CI configuration, security policies, infrastructure code). Where more than one person can write, require their approval.
- Resolve all review threads before merge.
- Remove approvals when new commits are added to a merge request, so the reviewer always approves the final state.
- For external contributions (forks), require manual approval before CI runs. Never grant fork PRs access to secrets or write tokens.

## 4. Push rules and commit hygiene

- Reject unverified users from pushing.
- Prevent force-pushes and tag deletion on protected branches.
- Prevent pushing of known secret file patterns (`.pem`, `.key`, `.env`, private keys).
- Enforce commit message conventions (Conventional Commits) through hooks and CI checks.
- Verify that commit authors are known, authenticated users of the platform.

## 5. Dependency management

- Pin all dependencies to exact versions with lock files. Validate lock file integrity in CI.
- Use automated dependency update tools (Dependabot, Renovate, `prek update`) with a cooldown period (7 days) to avoid adopting compromised releases.
- Group dependency updates into logical batches (all patch updates together, major updates individually) so each update is reviewable.
- Run dependency scanning and vulnerability checks on every pull request. Fail on critical/high findings.
- Maintain a Software Bill of Materials (SBOM) for released artifacts.

## 6. Repository hygiene

- Every repository must contain at minimum: `README.md`, `LICENSE`, `CHANGELOG.md` (Keep a Changelog format), `SECURITY.md` (vulnerability reporting instructions), and a code owners file.
- Maintain a `.gitignore` that blocks secrets (`.env`, keys, vault passwords), OS artefacts, build output, and tool caches.
- Use `.gitattributes` for LF normalisation, binary file marking, and `export-ignore` on CI scaffolding.
- Run link checking (offline on PRs, online nightly) to catch broken documentation references.
- Track all changes with a changelog. Use fragments or conventional commits to generate it automatically at release time.

## 7. Integrations and external connections

- Audit all integrations (webhooks, system hooks, OAuth apps, API connections) regularly. Disable any that are unused.
- Restrict outbound hooks and integrations to a defined perimeter of trusted systems. Use TLS for all hook communication.
- For compliance-sensitive environments, document every external connection and verify that the external service meets the same compliance standard (e.g. FedRAMP authorisation for FedRAMP-scoped systems).
- Be cautious with integrations that allow an external system to trigger actions (deployments, merges) that would normally require authenticated, audited human action.

## 8. Compliance posture

### Audit events

- Configure audit logging for all security-relevant events: sign-ins (successful and failed), permission changes, repository access, admin actions, and pipeline executions.
- Stream audit events to a SIEM or long-term storage. Platform-native retention is usually too short for compliance (FedRAMP requires 1 year).
- Monitor for atypical account usage, privilege escalation, and unusual access patterns.

### Controlled documents

- Use the repository itself to manage policies, procedures, and other controlled documents as version-controlled markdown. Changes go through merge requests with approval, providing a clear audit trail of reviews and sign-offs.

### NIST 800-53 alignment

Where NIST 800-53 compliance is required, the following control families map directly to repository configuration:

| Control family | Repository controls |
| --- | --- |
| AC (Access Control) | Roles, 2FA, token scoping, branch protection, code owners |
| AU (Audit) | Audit event streaming, log retention, abuse/spam monitoring |
| CM (Configuration Management) | Merge request approvals, push rules, change tracking |
| IA (Identification and Authentication) | SSO/SAML, SSH key policies, password complexity, session timeouts |
| SA (System and Service Acquisition) | Security scanning in CI, dependency management, SBOM generation |
| SI (System and Information Integrity) | Vulnerability scanning, patch management, secret detection |
| SR (Supply Chain Risk Management) | SBOM, dependency scanning, artifact signing |

## Sources

- NIST SP 800-53 Rev. 5 — Security and Privacy Controls
- NIST SP 800-63B — Digital Identity Guidelines (Authentication)
- GitLab Hardening Recommendations — Application, Configuration, General Concepts
- GitLab NIST 800-53 Compliance Guide
