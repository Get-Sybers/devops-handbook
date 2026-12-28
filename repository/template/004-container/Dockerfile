# Multi-stage, cross-compiled Go image.
#
# The build stage always runs on the BUILD platform and compiles for
# TARGETOS/TARGETARCH, so the arm64 image is produced without QEMU emulating
# the compiler. Only the (tiny) runtime stage is platform-specific.
#
# Every image is named with its digest, because a tag can be given to another
# one. Dependabot raises both.

FROM --platform=$BUILDPLATFORM docker.io/library/golang:1.27.2-bookworm@sha256:5cf287a799e6b94384bad13d16b14904c531f51ba65792237e122ce42b392f61 AS build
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
FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
COPY --from=build /out/app /app
USER 65532:65532
ENTRYPOINT ["/app"]
