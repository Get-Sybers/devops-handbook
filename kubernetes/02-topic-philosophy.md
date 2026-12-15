# Kubernetes Philosophy

## Core philosophy

Declare the desired state of a system; a reconciliation loop drives the actual
state toward it continuously and autonomously.

## How it manifests

- **Desired state over imperative action.** A manifest declares what should
  exist — a pod, a service, a volume claim. The control plane's controllers
  compare desired state with actual state and act to close the gap. An operator
  does not script steps; an operator writes a declaration and lets the system
  converge.
- **The pod is the atomic unit.** One or more tightly-coupled containers share
  a network namespace, storage volumes, and a lifecycle. The pod is what
  Kubernetes schedules, scales, and replaces — not the individual container.
- **Labels, selectors, and loose coupling.** Resources find each other through
  labels and selectors, not hard-wired references. A service selects pods by
  label; a network policy selects namespaces by label. This decouples the
  parts so each can change independently.
- **Eventual consistency.** The system converges, it does not snap. A
  controller processes its work queue, retries on failure, and trusts that
  repeated reconciliation resolves transient disagreement. Operators design
  for convergence, not for a world where every action succeeds on the first
  attempt.
- **Extension through the API.** Custom resources and controllers extend the
  platform using the same patterns the built-in resources use. The API server
  is the single point of truth; every actor — built-in controller, custom
  operator, CLI, dashboard — reads and writes through it.
- **Namespace isolation.** Namespaces scope resources, access control, and
  resource quotas. A workload's blast radius is bounded by its namespace.

## Alignment with library design philosophies

**Stay native** means using the Kubernetes API and its built-in resources
before reaching for a third-party operator or abstraction. `kubectl` is the
native CLI. YAML manifests are the native specification format. RBAC, network
policies, and resource quotas are the native controls. A custom resource or
operator is justified when no built-in resource covers the need — not as a
convenience wrapper around one that does. Helm charts and Kustomize overlays
are native templating mechanisms; bespoke generators that produce manifests
outside these are a last resort.
