# Kubernetes Best Practices

Opinionated rules for workloads running on Kubernetes. Every pattern uses
native Kubernetes resources before reaching for an extension.

## 1. Manifests are the source of truth

All resources are YAML manifests in version control. `kubectl apply -f` or
Kustomize overlays deploy them. Imperative commands (`kubectl run`,
`kubectl create`) are for exploration and debugging, never for production
state. A resource that exists in the cluster but not in a manifest is
undocumented infrastructure.

Kustomize overlays handle environment-specific differences (dev, staging,
production) without duplicating base manifests. Helm charts package releases
with configurable values. Both are native — choose by the use case, not by
preference.

## 2. Resource requests and limits

Every container declares CPU and memory requests and limits.

- **Requests** guarantee scheduling. A pod without requests is at the mercy
  of the scheduler and starves under contention.
- **Limits** set a hard ceiling. A container that exceeds its memory limit is
  killed. A container that exceeds its CPU limit is throttled.
- Set requests close to actual usage. Set limits as the ceiling the workload
  must never exceed. Wide gaps between requests and limits waste cluster
  capacity or invite OOM kills.

## 3. Health probes

Every production workload defines three probes:

- **Readiness:** the pod is ready to accept traffic. Kubernetes removes a pod
  from Service endpoints when readiness fails.
- **Liveness:** the pod is still functioning. Kubernetes restarts the pod when
  liveness fails. Set a higher failure threshold than readiness — a restart is
  more disruptive than removing from rotation.
- **Startup:** the pod has finished initialising. Guards slow-starting
  applications so liveness probes do not kill them during startup.

Probe endpoints are lightweight. A probe that queries a database or calls an
external service is a dependency chain, not a health check.

## 4. Pod disruption budgets

Every Deployment and StatefulSet with more than one replica has a
PodDisruptionBudget. The budget declares the minimum available replicas
during voluntary disruptions (node drains, cluster upgrades, scaling events).
Without a budget, a drain can take down every replica simultaneously.

## 5. Namespace isolation

Every workload runs in a dedicated namespace. The `default` namespace is
empty in production.

- **Resource quotas** cap total CPU, memory, storage, and object count per
  namespace.
- **Limit ranges** set per-container defaults and ceilings. A missing
  resource request gets sensible defaults from the limit range, not zero.
- **Network policies** restrict pod-to-pod traffic by namespace and label.
  Default-deny per namespace forces explicit allow rules.
- **RBAC** scopes access per namespace. Developers get `edit` in their
  namespaces, not `cluster-admin`.

## 6. RBAC

The native access model. Every workload pod runs under a dedicated
ServiceAccount with the minimum required permissions.

- Roles and RoleBindings scope to a namespace. ClusterRoles and
  ClusterRoleBindings scope to the cluster.
- No pod uses the `default` ServiceAccount. The default account receives no
  RBAC bindings beyond what the cluster grants it.
- Service account tokens are projected, not auto-mounted. Disable auto-mount
  when the pod does not need the API.
- Human access uses identity provider integration (OIDC, LDAP) through the
  API server's authentication mechanisms. No shared credentials.

## 7. Network policies

The native firewall. Every namespace has a default-deny ingress and egress
policy. Traffic is allowed by explicit NetworkPolicy rules that select pods
by label.

- Ingress policies allow traffic from specific namespaces and pods to
  specific ports.
- Egress policies restrict outbound traffic. A pod that needs only a database
  can reach only that database.
- DNS egress (port 53 to the cluster DNS) is allowed explicitly — a
  default-deny egress policy blocks DNS resolution unless permitted.

## 8. Secrets management

Kubernetes Secrets are base64-encoded, not encrypted, by default.

- Enable etcd encryption at rest. Without it, anyone with etcd access reads
  every secret in plaintext.
- Mount secrets as volumes or inject as environment variables. Volumes are
  preferred — they update without a pod restart and limit exposure.
- Rotate secrets through external mechanisms. A Secret object is the
  delivery mechanism, not the lifecycle manager.
- For sensitive workloads, an external secrets operator (e.g., external-secrets)
  syncs secrets from a vault into Kubernetes Secrets. The vault is the source
  of truth; the Secret object is a cache.

## 9. Labels and annotations

Labels are architecture. They drive selection, policy, scheduling, and
observability. Apply them consistently across all manifests.

Minimum label set for every resource:

| Label | Purpose |
|---|---|
| `app.kubernetes.io/name` | The application name |
| `app.kubernetes.io/component` | The component within the application |
| `app.kubernetes.io/part-of` | The higher-level application this belongs to |
| `app.kubernetes.io/managed-by` | The tool managing this resource (kubectl, helm, kustomize) |
| `app.kubernetes.io/version` | The application version |

Annotations carry non-identifying metadata: build URLs, commit SHAs,
configuration hints for controllers and ingress.

## 10. Declarative updates

Rolling updates are the default strategy for Deployments. Configure
`maxUnavailable` and `maxSurge` to control the rollout pace.

- **Blue-green and canary** deployments use multiple Deployments with Service
  selector switching or traffic splitting, not deployment strategies. This
  keeps rollback instant — point the selector back.
- **Rollback** uses `kubectl rollout undo` or reapplying the previous
  manifest from version control. The manifest in git is the source of truth,
  not the cluster's rollout history.
- **StatefulSets** use `RollingUpdate` with `partition` for staged rollouts.
  Each replica is updated in reverse ordinal order and verified before
  proceeding.
