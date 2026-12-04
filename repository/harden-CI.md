# Hardening CI/CD

Guidance for securing continuous integration and delivery pipelines, regardless of platform. Principles are drawn from NIST 800-53 controls (CM, SI, SA, SC) and industry hardening frameworks.

## 1. Layered security

Apply multiple overlapping controls at every stage of the pipeline. No single mechanism — a secret scanner, a branch rule, a signed image — is sufficient alone. If one control fails or is bypassed, another must catch the gap.

## 2. Attack surface reduction

Disable every CI/CD feature, runner capability, and integration that the project does not actively use. An enabled but unused service is an unmonitored attack vector. Review enabled features periodically and disable anything no longer needed.

## 3. Secret management

- Never store secrets in repository files, environment variables baked into images, or pipeline logs.
- Use the platform's native secret store (GitHub Actions secrets, GitLab CI/CD variables marked protected and masked, Vault, etc.) and scope each secret to the narrowest context possible — a single environment, branch, or job.
- Rotate secrets on a defined schedule and immediately on suspected compromise.
- Run secret-scanning tools (gitleaks, GitLab secret detection, GitHub secret scanning with push protection) on every commit and across full history in CI.
- For Infrastructure-as-Code pipelines that hold deployment credentials, isolate those credentials behind protected environments with manual approval gates.

## 4. Runner and executor security

- Prefer ephemeral runners (containers, VMs destroyed after each job) over persistent shared runners. A persistent runner that ran an untrusted workload can be compromised for the next job.
- For self-hosted runners, isolate them on dedicated hosts or in dedicated network segments. Do not co-locate runners with production workloads.
- Pin runner images to known digests and rebuild them on a schedule to pick up OS patches.
- Restrict which repositories or groups can use a runner. Never expose a privileged runner to untrusted code (forks, public contributions).
- Disable Docker socket mounting and privileged mode unless the job genuinely requires it (container builds). Prefer rootless or sandboxed builders (BuildKit, Kaniko, Podman).

## 5. Pipeline isolation and least privilege

- Each pipeline job should run with the minimum permissions needed for its task. Use scoped tokens (read-only for lint jobs, write for deploy jobs) rather than a single broad credential.
- Separate build, test, and deploy into distinct stages with distinct credentials. A lint job should never hold deployment keys.
- Restrict who can trigger pipelines on protected branches. Require approval before running CI on external contributions (fork PRs, merge requests from non-members).
- Use protected branches and protected environments to gate deployments. Deployment to production should require an explicit approval step — never automatic on merge.

## 6. Pipeline-as-code integrity

- Pipeline definitions (workflow files, `.gitlab-ci.yml`) should be version-controlled and subject to the same review process as application code.
- Pin all third-party actions, orbs, templates, and reusable workflows to immutable references (commit SHAs, digests). Never reference `@latest` or a mutable branch tag for third-party code that runs in your pipeline.
- Validate pipeline definitions with linters (actionlint, zizmor) and security scanners as part of the commit hook and CI gate.
- Treat pipeline configuration changes as security-sensitive — route them to code owners or a security team for review.

## 7. Artifact signing and attestation

- Sign build artifacts (binaries, container images, SBOMs) using keyless signing (Sigstore/cosign) or managed keys. Verification should be possible without access to the signing infrastructure.
- Generate and publish Software Bills of Materials (SBOMs) for every released artifact, in a standard format (SPDX, CycloneDX).
- Attach build provenance attestations to artifacts so consumers can verify what source, builder, and pipeline produced them.
- For container images: sign the image digest (not the tag), generate SBOM and provenance attestations, and push them to the registry alongside the image.

## 8. Audit logging

- Log every pipeline execution, including who triggered it, what commit it ran against, what secrets it accessed, and what it deployed.
- Stream CI/CD audit events to a centralised log store or SIEM. Do not rely solely on the platform's built-in retention — it is often short-lived.
- Retain CI/CD logs for a period that meets your compliance requirements (NIST 800-53 AU-11 recommends aligning with your records schedule; FedRAMP requires 1 year minimum).
- Monitor for anomalous pipeline behaviour: unexpected triggers, jobs accessing secrets they shouldn't, deployments outside normal hours.

## 9. Network and communication security

- Encrypt all network traffic between CI components (runners, registries, artifact stores, deployment targets) with TLS 1.2 or higher.
- Restrict outbound network access from runners to only the hosts the pipeline needs (package registries, deployment targets). Block all other egress.
- For services that runners communicate with (databases, registries, internal APIs), use firewall rules scoped to specific runner IP ranges or network segments.
- Enforce DNS rebinding protection on any service that accepts requests from runners.

## 10. Dependency and supply chain controls in CI

- Run dependency scanning (SCA), container scanning, and static analysis (SAST) in every CI pipeline, not just on release branches.
- Fail the pipeline on critical or high-severity vulnerabilities in dependencies. Define a policy for how quickly vulnerabilities at each severity must be remediated.
- Use a dependency proxy or mirror to cache approved packages. This reduces reliance on external registries during builds and provides a point of control for blocking known-bad versions.
- Pin dependency versions and validate checksums. Use lock files and verify their integrity in CI.

## Sources

- NIST SP 800-53 Rev. 5 — Security and Privacy Controls (SA, CM, SI, SC, AU families)
- GitLab Hardening Recommendations — CI/CD, Configuration, Application, General Concepts
- OpenSSF Supply Chain Security Best Practices
