#!/usr/bin/env bash
# log.sh — shared logging helpers. Sourced, never executed.
# shellcheck shell=bash

log_info() {
  printf '[info] %s\n' "$*" >&2
}

log_error() {
  printf '[error] %s\n' "$*" >&2
}
