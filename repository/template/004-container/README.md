# example image

Container image published to `ghcr.io/get-sybers/<repo>`.
Licence: see `LICENSE`.

## Build locally

```sh
docker buildx bake                          # host platform
docker buildx bake --set '*.platform=linux/arm64'
hadolint Dockerfile                         # or: prek run --all-files
```

## Verify a published image

```sh
gh attestation verify oci://ghcr.io/get-sybers/<repo>@sha256:<digest> -R get-sybers/<repo>
cosign verify ghcr.io/get-sybers/<repo>@sha256:<digest> \
  --certificate-identity-regexp '^https://github.com/get-sybers/\.github/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Tags: `vX.Y.Z`, `X.Y`, `X` (releases), `main` and `latest` (default branch),
`sha-<commit>` (every build), `pr-<n>` (pull requests, never pushed).
