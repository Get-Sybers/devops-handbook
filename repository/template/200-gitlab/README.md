# Project

This repository uses a local conformance gate and GitLab CI.

## Development

```sh
make tidy
make conform
```

`make conform` is the only gate for pull-request validation. Fix formatting and
conformance failures locally before merging.

## Merge requests

Merge requests require the conformance job to pass, resolved discussions and at least
one approval. Remove approvals when new commits are pushed.

## Secrets and protected environments

Store secrets in GitLab CI/CD variables marked masked and protected, or in an external
secret store. A secret never enters source, command output or pipeline logs.

Deployment variables and runners belong to protected environments. Production
deployments require an authorised approver and a runner dedicated to deployment.
