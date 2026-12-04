// Bake definition — https://docs.docker.com/build/bake/
//
// This file drives the container pipeline: targets, platforms, build args and
// cache. docker/metadata-action supplies tags, labels and annotations through
// the "docker-metadata-action" target; CI overrides *.platform for pull
// requests (single platform, loaded locally) and sets push/attestations.
//
// Local use:
//   docker buildx bake                      # build "default" for the host
//   docker buildx bake --set '*.platform=linux/arm64'
//   docker buildx bake --print              # show the resolved definition

target "docker-metadata-action" {}

// The application image. Must be a target (not a group): CI reads the digest
// from the bake metadata keyed by this name.
target "default" {
  inherits   = ["docker-metadata-action"]
  context    = "."
  dockerfile = "Dockerfile"
  platforms  = ["linux/amd64", "linux/arm64"]
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
  args = {
    BUILDKIT_CONTEXT_KEEP_GIT_DIR = "0"
  }
}

// Ansible execution environment built from execution-environment.yml.
// Enable in the caller workflow with:
//   with:
//     ee-file: execution-environment.yml
//     bake-target: ee
// CI runs `ansible-builder create` first, which writes context/Containerfile.
target "ee" {
  inherits   = ["docker-metadata-action"]
  context    = "context"
  dockerfile = "Containerfile"
  // Python/dnf-heavy images are slow under emulation; add linux/arm64 when a
  // native arm64 runner is wired in (ubuntu-24.04-arm) or the time is acceptable.
  platforms  = ["linux/amd64"]
  cache-from = ["type=gha,scope=ee"]
  cache-to   = ["type=gha,mode=max,scope=ee"]
}
