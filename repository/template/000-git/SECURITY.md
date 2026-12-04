# Security policy

## Reporting a vulnerability

Use **Security → Report a vulnerability** on this repository (GitHub private
vulnerability reporting). Do not open a public issue for a security problem.

You will get an acknowledgement within 5 working days. Fixes ship as a patch
release with a `CHANGELOG.md` entry under *Security*.

## Supported versions

Only the latest minor release line receives security fixes.

## What the pipeline already does

- Secret scanning (`gitleaks`) on every commit locally and on every pull request.
- Dependency updates with a 7-day cooldown (Dependabot) and SHA-pinned actions.
- Vulnerability scanning of Go modules (`govulncheck`) and container images (`trivy`).
- Container images are signed (`cosign`) and carry a build-provenance attestation
  verifiable with `gh attestation verify`.
