# Maintainability

Kubernetes workloads stay maintainable when every resource remains declarative,
every divergence is detected, and every moving part has a scheduled review.
The reconciliation loop keeps desired and actual state in agreement — but only
for what is declared. Anything left implicit drifts silently.

## API version deprecation

The Kubernetes API deprecation policy removes beta APIs two releases after a
stable replacement lands. A manifest that references a removed `apiVersion`
stops applying cleanly on the next cluster upgrade.

- Run `kubectl convert` or `pluto` against every manifest before a cluster
  upgrade. Surface removed or deprecated API versions as a CI check.
- Pin manifests to stable (`v1`, `apps/v1`) API versions. Use beta only when
  no stable equivalent exists, and track the KEP for its graduation.
- Subscribe to the upstream changelog. The deprecation guide names the release
  that removes each version.

## Manifest drift

A `kubectl apply` that succeeds does not guarantee the live object matches the
manifest. Controllers, admission webhooks, and manual edits mutate live state
after apply.

- Use `kubectl diff` or a GitOps agent (Argo CD, Flux) to detect drift. A
  resource that differs from its committed manifest is a defect.
- Never edit live objects with `kubectl edit` or `kubectl patch` outside a
  declared process. Every change goes through the manifest, the review, and
  the apply.
- Store all manifests in version control. The repository is the source of
  truth, not the cluster.

## RBAC scope creep

Roles and cluster roles accumulate permissions over time. A binding granted
for a one-off task stays bound long after the task ends.

- Scope roles to the narrowest verb and resource set the workload needs. Use
  namespace-scoped `Role` over `ClusterRole` wherever possible.
- Audit bindings on a fixed cadence. Remove any binding whose subject no
  longer exists or whose breadth exceeds the workload's current need.
- Avoid wildcard verbs (`*`) and wildcard resources (`*`). Each permission
  names what it grants.

## Stale network policies

A network policy that selects pods by label stops matching when labels change.
A namespace without any network policy defaults to allow-all.

- Every namespace carries a default-deny ingress and egress policy. Allowed
  traffic is declared explicitly.
- Review policies when labels, namespaces, or service selectors change. A
  renamed label silently opens the network.
- Test policies in a staging environment. `kubectl describe networkpolicy`
  confirms the selected pods.

## Resource limit tuning

Requests and limits set at deployment time go stale as workload profiles
change. Under-requested pods get evicted; over-requested pods waste capacity.

- Review actual usage (metrics-server, Prometheus) against declared requests
  and limits quarterly. Adjust to match observed P95 consumption plus
  headroom.
- Set requests and limits on every container. A pod without requests is
  scheduled as best-effort and evicted first under pressure.
- Use `LimitRange` and `ResourceQuota` per namespace as guardrails against
  unbounded resource claims.

## Certificate rotation

TLS certificates for the API server, kubelet, etcd, and webhook endpoints
expire on a fixed schedule. An expired certificate halts cluster communication
with no warning besides a log entry.

- Use `kubeadm certs check-expiration` or the equivalent managed-service
  dashboard to track expiry dates.
- Automate rotation. `kubeadm certs renew` handles control-plane certificates.
  cert-manager handles workload certificates. Manual renewal is a missed
  renewal.
- Monitor certificate expiry as a cluster health metric. Alert at 30 days
  before expiry, not the day of.

## etcd backup cadence

etcd holds every resource in the cluster. A corrupted or lost etcd is a lost
cluster.

- Snapshot etcd on a fixed schedule (at least daily for production). Store
  snapshots outside the cluster, encrypted at rest.
- Test restoration from a snapshot on a fixed cadence (at least quarterly). A
  backup that has never been restored is not a backup.
- For managed Kubernetes, confirm the provider's backup cadence and retention
  policy. Know the restoration procedure before it is needed.

## Node pool upgrades

Kubernetes supports a skew of one minor version between the control plane and
the kubelet. A node pool left behind by two minor versions is unsupported.

- Upgrade node pools within one release cycle of the control plane. The
  control plane upgrades first; node pools follow.
- Use rolling upgrades with pod disruption budgets. Drain, cordon, and replace
  — never upgrade in place.
- Test workload compatibility on a canary node pool before rolling the change
  across production.

## CRD lifecycle

Custom Resource Definitions evolve with the operators that own them. A CRD
version removed by an operator upgrade orphans every custom resource that uses
it.

- Track CRD versions the same way as API versions. The operator's release
  notes name which CRD versions are deprecated or removed.
- Apply CRD updates before upgrading the operator. A running operator that
  expects a schema the API server does not have fails on reconciliation.
- Remove orphaned CRDs and their instances when the operator that owns them is
  decommissioned.

## Kustomize overlay synchronisation

A kustomize overlay that patches a field the base has renamed or removed
applies silently with no effect, or fails with an opaque merge error.

- Pin the base to a versioned reference (a tag, a commit, a release). An
  overlay that tracks `main` breaks without warning when the base changes.
- Run `kustomize build` in CI for every overlay. A build that fails or
  produces an unexpected diff is a broken overlay.
- Review overlays when the base changes. A strategic-merge patch against a
  field that no longer exists is dead configuration.
