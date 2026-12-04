#!/usr/bin/env bash
# go-standards structural lint (§1 paths, §3 layout, §6 naming, §7 duplication).
# Exit non-zero on the first category that fails; print every finding first.
set -euo pipefail

org="get-sybers"
fail=0

say() { printf '%s\n' "$*" >&2; }
finding() {
  fail=1
  say "structlint: $*"
}

go_files() {
  git ls-files '*.go' | grep -vE '(^|/)(testdata|vendor|third_party)/' || true
}

modules() {
  if [[ -f go.work ]]; then
    go work edit -json | jq -r '.Use[].DiskPath'
  else
    echo .
  fi
}

# §1: module path is github.com/<org>/<repo>[/<subpath>], lowercase.
for m in $(modules); do
  path=$(cd "$m" && go list -m)
  case "$path" in
    "github.com/${org}/"*) ;;
    *) finding "module $m: path '$path' must start with github.com/${org}/" ;;
  esac
  if [[ $path != "${path,,}" ]]; then
    finding "module $m: path '$path' contains upper-case characters"
  fi
  # §2: a replace directive never names a sibling module.
  if (cd "$m" && go mod edit -json | jq -e '.Replace[]? | select(.New.Path | startswith("."))' >/dev/null); then
    finding "module $m: go.mod contains a local 'replace' (use go.work, go-standards §2)"
  fi
done

# §3: commands are thin — cmd/<name>/ holds only package main, and nothing
# outside cmd/ or a single root main.go declares package main.
while IFS= read -r f; do
  [[ -z $f ]] && continue
  if grep -qE '^package main\b' "$f"; then
    case "$f" in
      cmd/*/main.go | cmd/*/*.go | main.go | */cmd/*/*.go | */main.go) ;;
      *) finding "$f: package main outside cmd/<name>/ (go-standards §3)" ;;
    esac
  fi
done < <(go_files)

# §3: logic lives under internal/ unless deliberately public.
if ! git ls-files 'internal/*' '*/internal/*' | grep -q . && go_files | grep -qvE '^(cmd/|main\.go$|.*_test\.go$)'; then
  finding "no internal/ package found; implementation belongs in internal/<concern>/ (go-standards §3)"
fi

# §6: no Get* accessors — a name states the verb of the work.
if go_files | xargs -r grep -nE '^func (\([^)]*\) )?Get[A-Z]' 2>/dev/null; then
  finding "Get* functions found above (go-standards §6: Read/Load/Check/List/Run/Classify)"
fi

# §7: no copied shared code — identical non-test files in two places.
dupes=$(go_files | grep -v '_test\.go$' | xargs -r sha256sum | sort | awk '{print $1}' | uniq -d || true)
if [[ -n $dupes ]]; then
  for d in $dupes; do
    go_files | grep -v '_test\.go$' | xargs -r sha256sum | awk -v d="$d" '$1 == d {print "  " $2}' >&2
  done
  finding "identical Go files above exist in more than one place (go-standards §7)"
fi

# §11: tests use the standard library only (depguard enforces imports; this
# catches vendored copies of assertion helpers).
if go_files | grep -qE '(^|/)(assert|require|testify)/'; then
  finding "assertion helper package present (go-standards §11: standard library testing only)"
fi

if [[ $fail -ne 0 ]]; then
  say "structlint: FAIL"
  exit 1
fi
say "structlint: OK"
