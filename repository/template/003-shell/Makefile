# Uniform targets for a shell repository: fmt fmt-check lint test conform.
# `conform` is THE gate: CI runs exactly this target. Tool versions come from
# .pre-commit-config.yaml; shfmt options come from .editorconfig; shellcheck
# options come from .shellcheckrc.

SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := conform
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

# Every tracked file shfmt recognises as a shell script (extension or shebang).
SCRIPTS := $(shell shfmt -f . 2>/dev/null | grep -vE '(^|/)(testdata|vendor|\.git)/' || true)
# bats files are formatted by shfmt (bats dialect, see .editorconfig) but not shellchecked.
SCRIPTS_SC := $(filter-out %.bats,$(SCRIPTS))

.PHONY: help
help: ## show targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

.PHONY: list
list: ## print the scripts the gate covers
	@printf '%s\n' $(SCRIPTS)

.PHONY: fmt
fmt: ## shfmt, writing changes (options from .editorconfig)
	@[ -n "$(SCRIPTS)" ] && shfmt -w $(SCRIPTS) || true

.PHONY: fmt-check
fmt-check: ## shfmt diff gate
	@[ -z "$(SCRIPTS)" ] || shfmt -d $(SCRIPTS)

.PHONY: lint
lint: ## shellcheck (options from .shellcheckrc)
	@[ -z "$(SCRIPTS_SC)" ] || shellcheck $(SCRIPTS_SC)

.PHONY: test
test: ## bats tests under test/
	@if ls test/*.bats >/dev/null 2>&1; then bats --recursive --print-output-on-failure test; else echo "no bats tests"; fi

.PHONY: conform
conform: fmt-check lint test ## the gate (what CI runs)
	@echo "conform: OK"
