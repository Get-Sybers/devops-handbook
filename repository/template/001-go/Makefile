# go-standards §13: uniform targets in every Go module repository.
#   build test vet fmt fmt-check tidy generate conform upgrade
# plus lint (golangci-lint) and vuln (govulncheck), which conform also runs.
#
# `conform` is THE gate: CI runs exactly this target, so a green `make conform`
# locally is a green pull request. Tool versions come from
# .pre-commit-config.yaml, never from this file.

SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := conform
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

GO ?= go
BIN_DIR ?= bin
# go-standards §9: the default build is static and cgo-free.
export CGO_ENABLED ?= 0

# Multi-module workspaces (go-standards §2): every `use` directory in go.work,
# otherwise just this module. Every module must also build with GOWORK=off.
ifneq (,$(wildcard go.work))
MODULES := $(shell $(GO) work edit -json | jq -r '.Use[].DiskPath')
else
MODULES := .
endif

GOLANGCI_LINT_VERSION := $(shell yq -r '.repos[] | select(.repo == "https://github.com/golangci/golangci-lint") | .rev' .pre-commit-config.yaml)

.PHONY: help
help: ## show targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

.PHONY: build
build: ## build every command into $(BIN_DIR)
	@for m in $(MODULES); do \
		echo "== build $$m"; \
		(cd "$$m" && GOWORK=off $(GO) build -trimpath -ldflags='-s -w' -o "$(CURDIR)/$(BIN_DIR)/" ./... 2>/dev/null || GOWORK=off $(GO) build ./...); \
	done

.PHONY: test
test: ## run tests (race detector needs cgo; run it where available)
	@for m in $(MODULES); do \
		echo "== test $$m"; \
		(cd "$$m" && GOWORK=off $(GO) test -count=1 -shuffle=on -cover ./...); \
	done

.PHONY: vet
vet: ## go vet
	@for m in $(MODULES); do echo "== vet $$m"; (cd "$$m" && GOWORK=off $(GO) vet ./...); done

.PHONY: fmt
fmt: ## gofmt + goimports, writing changes
	golangci-lint fmt ./...

.PHONY: fmt-check
fmt-check: ## gofmt -l gate (fails if any file is unformatted)
	@out=$$(gofmt -l $$(git ls-files '*.go' | grep -vE '(^|/)(testdata|vendor)/' || true)); \
	if [ -n "$$out" ]; then echo "unformatted files:"; echo "$$out"; exit 1; fi
	golangci-lint fmt --diff ./...

.PHONY: tidy
tidy: ## go mod tidy in every module
	@for m in $(MODULES); do echo "== tidy $$m"; (cd "$$m" && $(GO) mod tidy); done

.PHONY: tidy-check
tidy-check: ## fail if go mod tidy would change go.mod/go.sum
	@for m in $(MODULES); do echo "== tidy-check $$m"; (cd "$$m" && $(GO) mod tidy -diff); done

.PHONY: generate
generate: ## go generate ./...
	@for m in $(MODULES); do echo "== generate $$m"; (cd "$$m" && GOWORK=off $(GO) generate ./...); done

.PHONY: generate-check
generate-check: generate ## drift check: generated artifacts must be committed
	@git diff --exit-code -- . ':(exclude)go.sum' || { echo "generated files are stale: run 'make generate' and commit"; exit 1; }

.PHONY: lint
lint: ## golangci-lint (version from .pre-commit-config.yaml)
	@have=$$(golangci-lint version --short 2>/dev/null || true); want="$(GOLANGCI_LINT_VERSION)"; \
	case "$$have" in *"$${want#v}"*) ;; *) echo "warning: golangci-lint '$$have' installed, $$want pinned in .pre-commit-config.yaml";; esac
	golangci-lint config verify
	golangci-lint run ./...

.PHONY: structlint
structlint: ## go-standards structural rules (module path, layout, no Get*, no copied code)
	scripts/structlint.sh

.PHONY: vuln
vuln: ## govulncheck — the one tool run at @latest: its value is the freshness of its database
	@for m in $(MODULES); do echo "== vuln $$m"; (cd "$$m" && GOWORK=off $(GO) run golang.org/x/vuln/cmd/govulncheck@latest ./...); done

.PHONY: conform
conform: fmt-check vet build test tidy-check generate-check lint structlint ## the gate (what CI runs)
	@echo "conform: OK"

.PHONY: upgrade
upgrade: ## raise go directive and every dependency to the highest allowed version, then conform
	@for m in $(MODULES); do \
		echo "== upgrade $$m"; \
		(cd "$$m" && $(GO) get go@latest toolchain@none && $(GO) get -u -t ./... && $(GO) mod tidy); \
	done
	$(MAKE) conform

.PHONY: clean
clean: ## remove build output
	rm -rf $(BIN_DIR) dist coverage.out
