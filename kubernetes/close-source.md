# Kubernetes Close Sources

Third-party tools and references that extend Kubernetes using native
mechanisms. Each tool integrates through the Kubernetes API, custom resources,
or native extension points — no proprietary runtimes or vendor lock-in.

## Package management and templating

- [Helm](https://helm.sh/docs/) — the native package manager for Kubernetes.
  Charts package manifests with configurable values. Helm uses the Kubernetes
  API directly and stores release state as Secrets in the cluster. Use Helm
  for distributing reusable applications; use Kustomize (built into kubectl)
  for overlay-based customisation of manifests you own.

## Policy and admission control

- [Gatekeeper (OPA)](https://open-policy-agent.github.io/gatekeeper/) —
  policy enforcement through native Kubernetes admission webhooks.
  Constraints are declared as custom resources; policies are written in Rego.
  Enforces resource limits, naming conventions, label requirements, and
  security baselines at admission time.
- [Kyverno](https://kyverno.io/docs/) — Kubernetes-native policy engine.
  Policies are YAML manifests (no separate policy language). Validates,
  mutates, and generates resources through admission webhooks.

## Certificate management

- [cert-manager](https://cert-manager.io/docs/) — automates TLS certificate
  lifecycle through native Kubernetes custom resources (Certificate,
  Issuer, ClusterIssuer). Integrates with Let's Encrypt, Vault, and
  internal CAs. Certificates are stored as Kubernetes Secrets.

## Secrets management

- [External Secrets Operator](https://external-secrets.io/latest/) — syncs
  secrets from external vaults (AWS Secrets Manager, HashiCorp Vault, Azure
  Key Vault, GCP Secret Manager) into native Kubernetes Secrets.
  ExternalSecret and SecretStore are custom resources. The vault is the
  source of truth; the Kubernetes Secret is a synchronised cache.

## GitOps

- [Argo CD](https://argo-cd.readthedocs.io/) — declarative GitOps delivery.
  Watches a Git repository and reconciles the cluster state to match the
  manifests. Uses native Kubernetes resources and the API server. Application
  and AppProject are custom resources.
- [Flux](https://fluxcd.io/docs/) — GitOps toolkit for Kubernetes. Modular
  controllers (source, kustomize, helm, notification) reconcile cluster
  state from Git or Helm repositories. All configuration is native custom
  resources.

## Observability

- [Prometheus](https://prometheus.io/docs/) — metrics collection and
  alerting. The Prometheus Operator manages Prometheus instances, service
  monitors, and alerting rules as custom resources. Integrates with the
  Kubernetes API for service discovery.
- [Grafana](https://grafana.com/docs/grafana/latest/) — visualisation and
  dashboarding. Consumes Prometheus metrics natively.

## Vulnerability scanning

- [Trivy Operator](https://aquasecurity.github.io/trivy-operator/) —
  continuous vulnerability scanning inside the cluster. Scans running
  workloads and stores results as custom resources (VulnerabilityReport,
  ConfigAuditReport). Integrates with admission policies to block
  vulnerable images.
