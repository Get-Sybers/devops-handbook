# Kubernetes Native Sources

First-party documentation and references from the Kubernetes project. These
are the authoritative sources for how the platform works.

## Core documentation

- [Kubernetes Documentation](https://kubernetes.io/docs/) — the primary
  reference for concepts, tasks, and tutorials. Start here for any topic.
- [Kubernetes API Reference](https://kubernetes.io/docs/reference/kubernetes-api/) —
  the full API specification for every built-in resource kind, field, and
  version. The source of truth for manifest structure.
- [kubectl Reference](https://kubernetes.io/docs/reference/kubectl/) —
  command reference and cheat sheet for the native CLI.

## Configuration and policy

- [Managing Resources](https://kubernetes.io/docs/concepts/cluster-administration/manage-deployment/) —
  declarative management, labels, selectors, and resource organisation.
- [Resource Management for Pods](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/) —
  requests, limits, QoS classes, and how the scheduler uses them.
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/) —
  the native firewall: ingress/egress rules, pod and namespace selectors.
- [RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/) —
  roles, bindings, service accounts, and the built-in access model.
- [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/) —
  Privileged, Baseline, and Restricted profiles for pod security admission.

## Workload patterns

- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) —
  rolling updates, rollback, scaling, and the ReplicaSet lifecycle.
- [StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/) —
  stable network identity, persistent storage, and ordered deployment.
- [Jobs and CronJobs](https://kubernetes.io/docs/concepts/workloads/controllers/job/) —
  batch and scheduled workloads with completion tracking.
- [ConfigMaps and Secrets](https://kubernetes.io/docs/concepts/configuration/configmap/) —
  externalised configuration and secret delivery.

## Cluster administration

- [Cluster Administration Overview](https://kubernetes.io/docs/concepts/cluster-administration/) —
  node management, logging, monitoring, and resource quotas.
- [Kustomize](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/) —
  overlay-based manifest customisation, built into kubectl.

## Ecosystem governance

- [Kubernetes Enhancement Proposals (KEPs)](https://github.com/kubernetes/enhancements) —
  the design process for new features. Read KEPs to understand the rationale
  behind API changes and deprecations.
- [API Deprecation Policy](https://kubernetes.io/docs/reference/using-api/deprecation-policy/) —
  how and when API versions are removed. Essential for upgrade planning.
