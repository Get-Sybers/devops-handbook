# syntax=docker/dockerfile:1
# Multi-stage, cross-compiled Go image.
#
# The build stage always runs on the BUILD platform and compiles for
# TARGETOS/TARGETARCH, so the arm64 image is produced without QEMU emulating
# the compiler. Only the (tiny) runtime stage is platform-specific.
#
# Pin base images by tag here and add `@sha256:<digest>` after the first
# build (`docker buildx imagetools inspect <image:tag>`); Dependabot's docker
# ecosystem then keeps both the tag and the digest current.

FROM --platform=$BUILDPLATFORM docker.io/library/golang:1.27.2-bookworm AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src

# Module download is cached separately from the source so a code change does
# not re-download dependencies.
COPY go.mod go.sum* ./
RUN --mount=type=cache,target=/go/pkg/mod \
    go mod download

COPY . .
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
    go build -trimpath -ldflags='-s -w' -o /out/app ./cmd/example

# Runtime: static, non-root, no shell, no package manager.
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/app /app
USER 65532:65532
ENTRYPOINT ["/app"]
