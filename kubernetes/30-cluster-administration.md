# Cluster Administration

Principles for operating and hardening a production Kubernetes cluster.
Patterns are stated for upstream Kubernetes; vendor-specific extensions are
noted where they diverge.

## 1. Declarative configuration

All resources are YAML manifests managed in version control. Kustomize
overlays handle environment-specific differences (dev/staging/prod) without
duplicating base manifests. Imperative changes are for debugging, never for
production state.

Platform services (monitoring, logging, ingress, storage) are managed as
declarative resources or operators that reconcile desired state continuously.

## 2. Authentication and access control

- Configure identity providers (LDAP, OIDC) through the cluster's auth
  mechanism. Remove or disable any default admin account in production.
- Apply RBAC at the namespace level using Roles and RoleBindings.
  Cluster-wide permissions use ClusterRoles and ClusterRoleBindings.
- Follow least privilege: developers get `edit` in their namespaces, not
  `cluster-admin`. Platform teams get scoped ClusterRoles for their domain.
- Pods use dedicated ServiceAccounts with their own RBAC bindings, not the
  `default` ServiceAccount.

## 3. Network security

- **TLS termination** at the Ingress Controller. Internal service-to-service
  traffic uses mutual TLS (via service mesh or native mechanisms).
- **Network policies** restrict pod-to-pod traffic by namespace and label
  selector. Default-deny policies per namespace force explicit allow rules.
- **Non-HTTP services** (databases, message brokers) are exposed through
  LoadBalancer Services or secondary network interfaces, not ingress.
- Egress traffic is restricted with egress network policies or routed through
  an egress proxy for audit.

## 4. Application reliability

- **Health probes** are mandatory for production workloads: readiness (ready
  to accept traffic), liveness (still functioning), startup (slow-starting
  applications).
- **Resource requests and limits** on every container. Requests guarantee
  scheduling; limits set a hard ceiling. Without these, a noisy neighbour
  starves the node.
- **Horizontal Pod Autoscaler (HPA)** scales replicas based on CPU, memory,
  or custom metrics. Set sensible min/max bounds.
- **Pod disruption budgets** declare the minimum available replicas during
  voluntary disruptions (node drains, upgrades).
- **Anti-affinity rules** spread replicas across nodes and zones for
  high availability.

## 5. Storage patterns

- Use **PersistentVolumeClaims** with appropriate StorageClasses. Match the
  access mode (RWO, RWX) to the workload.
- **StatefulSets** for workloads that need stable network identity and
  persistent storage per replica (databases, message brokers).
- Externalise configuration into **ConfigMaps** and secrets into **Secrets**.
  Mount as volumes or inject as environment variables. Never bake
  configuration into the container image.
- **Secrets** are encrypted at rest (etcd encryption) and accessed through
  projected volumes or an external secrets operator.

## 6. Developer self-service

- **Resource quotas** cap total CPU, memory, storage, and object count per
  namespace, preventing runaway consumption.
- **Limit ranges** set per-container defaults and ceilings so a missing
  resource request still gets sensible defaults.
- **Namespace templates** standardise what every new namespace gets: default
  network policies, limit ranges, RBAC bindings, and labels.

## 7. Pod security

Kubernetes PodSecurity admission (Restricted, Baseline, Privileged) enforces
security context defaults at the namespace level. The Restricted profile
blocks privileged containers, host networking, and running as root.

Grant broader security contexts only to ServiceAccounts that need them, never
to users directly. Run vulnerability scanning on images before they reach the
cluster. Reject images that fail policy.

## 8. Cluster lifecycle

- **Upgrades** follow the platform's native upgrade mechanism. Test in a
  non-production cluster first.
- **Deprecated API detection:** before upgrading, scan for deprecated
  Kubernetes API usage to avoid breaking workloads on the new version.
- **Operator updates:** follow the operator's documented compatibility and
  approval model.
- **Node maintenance:** cordon and drain nodes before maintenance. Use
  Kubernetes CronJobs for scheduled maintenance tasks.
- **Backup:** back up etcd and persistent data regularly. Test restores.

