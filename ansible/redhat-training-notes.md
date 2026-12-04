# Red Hat Ansible Training — Digested Principles

Notes distilled from Red Hat training courses RH294, DO274, DO467, and AU374.
These are generalised principles and patterns, not course reproductions.

## Source courses

| Course | Title | Focus |
|--------|-------|-------|
| RH294  | RHEL Automation with Ansible | Core Ansible: playbooks, roles, variables, facts, task control, templates, troubleshooting, RHEL administration tasks |
| DO274  | Introduction to Event-Driven Ansible | EDA: rulebooks, event sources (webhooks, journal, URL check), EDA Controller, GitOps and NetOps use cases |
| DO467  | Managing Enterprise Automation with AAP | Platform at scale: Controller install and config, user/team RBAC, inventories and credentials, projects and job templates, workflow orchestration, advanced inventories, Git webhooks, API-driven jobs, backup/restore, analytics, automation mesh |
| AU374  | Developing Advanced Automation with AAP | Advanced development: content navigator, collections and execution environments, Controller resources, Ansible config, dynamic inventories, task execution control, filters/plugins/lookups, rolling updates, writing collections and custom EEs |

## 1. Automation architecture

Ansible's architecture separates the control plane (where playbooks run) from
the managed fleet (where changes land). At enterprise scale this becomes a
three-tier model: a central Controller (or AWX) for scheduling, RBAC and audit;
execution environments (containerised runtimes with pinned dependencies) that
make runs reproducible; and automation mesh nodes that distribute execution
closer to managed hosts across network boundaries.

The key principle: treat the automation platform itself as infrastructure —
version-controlled, tested, and promoted through environments the same way
application code is.

## 2. Content organisation

Automation content follows a hierarchy: individual tasks compose into roles,
roles compose into playbooks, and reusable roles and plugins are packaged as
collections. The boundaries matter:

- A **role** encapsulates one concern (a service, a configuration domain). It
  acts; it does not decide which hosts it runs on.
- A **playbook** decides: it maps roles to hosts, sets the execution order, and
  handles the top-level flow control.
- A **collection** is the unit of distribution: namespaced, versioned, published
  to Galaxy or a private hub, and pinned by consumers.

Content should be managed in Git with the same rigour as application code:
branching, pull requests, reviews, and CI.

## 3. Execution environments

Execution environments (EEs) replace the old practice of installing Python
packages on the control node. An EE is a container image built by
`ansible-builder` from a declarative spec (`execution-environment.yml` +
`bindep.txt` + `requirements.txt` + `requirements.yml`). Benefits:

- Reproducibility: the same image runs locally, in CI, and in Controller.
- Isolation: different projects can depend on different collection or Python
  versions without conflict.
- Security: base images are scanned, rebuilt on schedule, and signed.

Build custom EEs from a minimal base (not the entitled Red Hat images, unless
subscribed). Validate them before promoting to production.

## 4. Inventory and credential management

Inventories are the bridge between automation and infrastructure. At scale,
static files give way to dynamic inventory plugins that query the source of
truth (a CMDB, a cloud provider API, a service mesh). Principles:

- Inventories describe the **as-is** state; variables and group membership
  drive what automation does to move toward the **to-be** state.
- Credentials (SSH keys, API tokens, vault passwords) are stored in the
  platform's credential store or an external secrets manager — never in the
  inventory or in source control.
- Machine credentials, cloud credentials, and vault credentials are distinct
  types with distinct scopes. Least-privilege applies: a job template gets only
  the credentials its playbook needs.

Smart inventories and host filters let you slice a large inventory for
different job templates without duplicating host definitions.

## 5. Workflow and job design

Controller workflows chain job templates into directed acyclic graphs with
success, failure, and always paths. Design principles:

- Each job template does one thing and is independently testable.
- Workflows handle orchestration: ordering, fan-out, convergence, and
  error handling across job boundaries.
- Surveys (runtime prompts) let operators parameterise a job template without
  editing the playbook or inventory.
- Approval nodes gate human-in-the-loop steps (production deploys, destructive
  changes) without breaking the automation chain.
- Notifications (email, webhook, chat) on job/workflow completion close the
  feedback loop.

Schedule recurring jobs (compliance scans, patch checks, certificate renewals)
through the platform's scheduler rather than external cron.

## 6. Event-driven automation (EDA)

EDA inverts the traditional pull model: instead of scheduling playbook runs, an
event source emits events that a rulebook evaluates against conditions and
triggers actions (run a playbook, run a module, print a debug message).

The architecture has three parts: **sources** (webhook listeners, journald,
URL-check plugins, Kafka consumers), **rules** (condition → action mappings in
YAML rulebooks), and an **EDA Controller** that manages rulebook activations,
credentials, and projects.

Use cases where EDA fits: auto-remediation of monitoring alerts, GitOps
(webhook on push triggers a deployment playbook), network event response, and
ticket-driven automation. The principle is to push the decision as close to the
event as possible, reducing mean time to respond.

## 7. Task execution and performance

For large fleets, execution speed matters. Key levers:

- **Forks** (`forks` in ansible.cfg): how many hosts run in parallel. Default 5
  is low for large inventories.
- **Fact caching**: gather facts once, cache them (JSON file, Redis, memcached),
  skip gathering on subsequent runs.
- **Free strategy**: let fast hosts proceed without waiting for slow ones
  (versus the default linear strategy where all hosts complete a task before
  the next begins).
- **Mitogen** or **SSH pipelining**: reduce the per-task SSH overhead.
- **Rolling updates** (`serial`): update a fraction of hosts at a time, with
  health checks between batches, so a bad deploy is caught before it reaches
  the whole fleet.
- **Delegation**: run a task on a different host (e.g. remove a node from a
  load balancer before patching it).

## 8. Testing and validation

Red Hat's approach to testing automation content mirrors software testing:

- **Linting** (ansible-lint with the production profile) catches style,
  security, and correctness issues before execution.
- **Sanity tests** (ansible-test) verify the metadata, documentation strings,
  and Python imports of collection content.
- **Unit tests** (pytest) test filter plugins, module utils, and other Python
  code in isolation.
- **Integration tests** (ansible-test integration) run the content against real
  or containerised targets.
- **Molecule** tests roles: converge, verify (assert expected state),
  idempotence (second run reports zero changes), and negative scenarios (verify
  that bad input fails gracefully).

All of these should run in CI on every pull request, gated before merge.

## 9. Security posture

- Vault-encrypt any variable that contains a secret. Use separate vault IDs
  for different scopes (dev, staging, prod).
- Never log secrets: use `no_log: true` on tasks that handle credentials.
- Privilege escalation (`become`) is set at the play or task level, never
  globally. Escalate only where needed.
- Signed and attested execution environments, container images, and collection
  artifacts form the supply chain.
- Scan images with Trivy or Grype; generate SBOMs with Syft; sign with Cosign.

## 10. Free-tier equivalents

Red Hat's subscription products have cost-free upstream equivalents for every
component. The automation standards should work on either stack:

| Subscription product | Free equivalent |
|---|---|
| Automation Controller | AWX (needs Kubernetes) or CI-driven runs |
| Private Automation Hub | `galaxy_ng` / `pulp_ansible` self-hosted |
| `redhat.rhel_system_roles` | `fedora.linux_system_roles` on Galaxy |
| Entitled EE images | Self-built with `ansible-builder` on CentOS Stream / Fedora |
| Red Hat Insights | OpenSCAP (`scap-security-guide`) for compliance scanning |
