# Kubernetes

## Overview

Standards and best practices for Kubernetes workloads — covering manifest
structure, resource design, access control, networking, storage, and
operational patterns for clusters and the workloads that run on them.

## Table of Contents

- [Topic Philosophy](02-topic-philosophy.md)
- [Key Principles](#key-principles)
- [Main Native Sources](#main-native-sources)
- [Useful Close Sources](#useful-close-sources)

## Philosophy

Declare the desired state of a system; a reconciliation loop drives the actual
state toward it continuously and autonomously. The pod is the atomic unit,
labels and selectors decouple resources, and the API server is the single
point of truth.

## Key Principles

1. **Declare, do not script.** Write a manifest that states what should exist.
   The control plane converges the cluster toward it.
2. **The pod is the boundary.** Tightly-coupled containers share a pod.
   Everything else communicates through services and network policies.
3. **Labels and selectors over hard references.** Resources find each other
   by label. A change to a label set changes what is selected — no manifests
   are rewritten.
4. **Namespace everything.** Namespaces scope resources, access, and quotas.
   A workload's blast radius is bounded by its namespace.
5. **Extend through the API.** Custom resources and controllers use the same
   patterns the built-in resources use. No side-channel state.

## Main Native Sources

- [Kubernetes documentation](https://kubernetes.io/docs/) — the authoritative
  reference for concepts, tasks, and API
- [Kubernetes API reference](https://kubernetes.io/docs/reference/kubernetes-api/) —
  every built-in resource and its fields
- [kubectl reference](https://kubernetes.io/docs/reference/kubectl/) — the
  native CLI
- [Kubernetes blog](https://kubernetes.io/blog/) — release notes, feature
  announcements, and design rationale
- [Kubernetes Enhancement Proposals (KEPs)](https://github.com/kubernetes/enhancements) —
  the design process for new features

## Useful Close Sources

- [Helm documentation](https://helm.sh/docs/) — native templating and
  package management for Kubernetes manifests
- [Kustomize documentation](https://kubectl.docs.kubernetes.io/references/kustomize/) —
  native overlay-based manifest customisation (built into kubectl)
- [OPA Gatekeeper](https://open-policy-agent.github.io/gatekeeper/) — policy
  enforcement using native admission control webhooks
