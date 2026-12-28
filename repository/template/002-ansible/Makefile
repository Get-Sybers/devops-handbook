# ansible-standards §13: `conform` is the gate, `upgrade` raises to the ceiling.
# CI runs the same tools with the same config files; a green `make conform`
# locally is a green pull request. Tool versions: .pre-commit-config.yaml and
# test-requirements.txt. Collection pins: requirements.yml.

SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := conform
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

# One sanity env to run locally; CI runs the whole tox-ansible matrix.
SANITY_ENV ?= sanity-py3.13-2.21

.PHONY: help
help: ## show targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

.PHONY: deps
deps: ## install test tooling and pinned collections
	python3 -m pip install --quiet --require-hashes -r test-requirements.txt
	ansible-galaxy collection install --offline -r requirements.yml

.PHONY: lint
lint: ## every pre-commit hook (yamllint, ansible-lint production profile, pins, ...)
	prek run --all-files --show-diff-on-failure

.PHONY: pins
pins: ## galaxy.yml <-> requirements.yml exact pins, git refs resolve
	python3 scripts/check_pins.py --resolve-git

.PHONY: sanity
sanity: ## ansible-test sanity for one env (SANITY_ENV)
	tox --ansible -e $(SANITY_ENV) --conf tox-ansible.ini

.PHONY: unit
unit: ## pytest unit tests for one env
	tox --ansible -e $(subst sanity,unit,$(SANITY_ENV)) --conf tox-ansible.ini

.PHONY: molecule
molecule: ## every scenario under extensions/molecule (podman)
	molecule test --all

.PHONY: changelog
changelog: ## lint changelog fragments
	antsibull-changelog lint

.PHONY: build
build: ## build the artifact exactly as release does
	ansible-galaxy collection build --force --output-path dist/

.PHONY: conform
conform: lint pins sanity molecule changelog build ## the gate (what CI runs)
	@echo "conform: OK"

.PHONY: upgrade
upgrade: ## raise requirements.yml pins to the highest release inside galaxy.yml bounds, then conform
	python3 scripts/upgrade_pins.py
	$(MAKE) conform
