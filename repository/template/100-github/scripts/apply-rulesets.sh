#!/usr/bin/env bash
# Apply (create or update) the repository rulesets in .github/rulesets/*.json.
#   scripts/apply-rulesets.sh <owner/repo> [rulesets-dir]
# Needs: gh (authenticated with repo Administration: write), jq.
# Rulesets are matched by their "name"; an existing ruleset with the same name
# is updated in place, so the JSON files stay the single source of truth.
set -euo pipefail

repo=${1:-}
dir=${2:-.github/rulesets}
[[ -n $repo ]] || {
  echo "usage: $0 <owner/repo> [rulesets-dir]" >&2
  exit 2
}
[[ -d $dir ]] || {
  echo "no such directory: $dir" >&2
  exit 2
}

api=(gh api -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")

existing=$("${api[@]}" "/repos/$repo/rulesets?per_page=100")

for file in "$dir"/*.json; do
  name=$(jq -r '.name' "$file")
  id=$(jq -r --arg n "$name" '.[] | select(.name == $n) | .id' <<<"$existing" | head -n1)
  if [[ -n $id ]]; then
    echo "update  $name (id $id) <- $file"
    "${api[@]}" --method PUT "/repos/$repo/rulesets/$id" --input "$file" >/dev/null
  else
    echo "create  $name <- $file"
    "${api[@]}" --method POST "/repos/$repo/rulesets" --input "$file" >/dev/null
  fi
done

echo
echo "Rulesets applied to $repo. Remaining one-time repository settings (UI):"
echo "  Settings > Actions > General: 'Require approval for all external contributors'"
echo "  Settings > General > Releases: 'Enable release immutability'"
echo "  Settings > Code security: enable secret scanning + push protection, Dependabot alerts"
