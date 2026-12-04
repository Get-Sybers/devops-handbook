#!/usr/bin/env bash
# Loaded by every .bats file. BATS_LIB_PATH is set by CI (bats-action) and by
# developers who installed bats-support/bats-assert (see README).
export BATS_LIB_PATH="${BATS_LIB_PATH:-/usr/lib/bats}"
bats_load_library bats-support
bats_load_library bats-assert

# shellcheck disable=SC2154 # BATS_TEST_DIRNAME is set by bats
REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
export REPO_ROOT
export PATH="${REPO_ROOT}/bin:${PATH}"
