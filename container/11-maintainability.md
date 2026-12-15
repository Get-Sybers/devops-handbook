# Maintainability

A container that builds today and is never touched again is a liability within
weeks. Maintainability is the discipline of keeping workloads current, slim,
and verifiable across their entire lifetime — not just at first build.

## Base image freshness

An application container pins its base image by tag **and** digest. The tag
declares intent (`python:3.12-slim`); the digest proves identity. Dependabot,
Renovate, or a scheduled workflow raises both on a cadence. A base image
update triggers a full rebuild and gate — the image is not current until the
gate passes on the new base.

System containers (LXC/Incus) pin their templates to a named release and
rebuild from the upstream image list on the same cadence. Lightweight VMs
update their base OS image through the platform's native update mechanism.

## Vulnerability scanning

Scanning runs at three points: on every build (CI gate), on a weekly schedule
against published images, and on pull from the registry (admission control in
orchestration). The scanner uses the current vulnerability database, never a
cached copy. CRITICAL and HIGH findings with available fixes block the gate.
Unfixed findings are tracked but do not block — they represent upstream debt,
not local negligence.

## Layer bloat

Every layer in an OCI image justifies its presence at build time. Over time,
accumulated dependencies, cached package lists, and leftover build artifacts
inflate the image. The check is mechanical: compare the layer count and total
size against the last known-good build. A multi-stage build separates build
dependencies from the runtime stage. The runtime stage starts from a minimal
or distroless base and contains only the process binary and its runtime
dependencies — nothing else.

For system containers, the equivalent is the installed package list. A
configuration-managed system container declares every package; undeclared
packages are drift.

## Dockerfile lint discipline

`hadolint` runs on every commit, locally and in CI, against the same rule set.
No rules are disabled without a documented reason in `.hadolint.yaml`. The
lint catches pinning violations, unnecessary privilege, missing health checks,
and shell anti-patterns before they reach the image.

## Rebuild schedules

A published image is rebuilt on a schedule (weekly is the baseline) even when
no code changes. The rebuild picks up base image patches, updated system
packages, and refreshed vulnerability databases. The gate runs after every
scheduled rebuild; a failing rebuild is a signal, not a nuisance.

Pod manifests are reapplied or reconciled by a GitOps controller. Drift
between the declared manifest and the running state is detected and corrected
automatically.

## Signing and attestation currency

Signing keys and certificates have a rotation schedule. A key rotation
re-signs every image the key covers. Consumers verify signatures against the
current key set before pulling. Expired or revoked signatures block
deployment.

Provenance attestations (build environment, source commit, builder identity)
accompany every image. An attestation from a stale build is not a substitute
for a current one — the rebuild produces a fresh attestation.

## SBOM currency

An SBOM (Software Bill of Materials) is generated on every build, not carried
forward from a previous one. The SBOM reflects the actual contents of the
image at that build — the packages, the versions, the licences. A stale SBOM
misrepresents the image. SBOMs are published as OCI artifacts alongside the
image and updated on every rebuild.

## "It builds" is not "it is current"

An image that builds is not necessarily current. Currency means:

- The base image is the latest patched release
- The vulnerability scan is clean against today's database
- The SBOM reflects today's contents
- The signature is from a current, unrevoked key
- The lint passes against the current rule set
- The scheduled rebuild ran this week and passed

A container workload is maintained when all six conditions hold continuously,
not when they held once at first build.
