#!/usr/bin/env bash
# Manage GitHub rulesets from the JSON files in .github/rulesets/.
#
#   scripts/rulesets.sh check   Compare live rulesets with the committed files. Read-only.
#   scripts/rulesets.sh apply   Create or update live rulesets to match the committed files.
#                               Run by the owner, with the owner's own credentials, from an
#                               up-to-date, clean checkout of main.
#
# Requires: gh (authenticated), jq.
set -euo pipefail

REPO="${REPO:-jjhegedus/jaackd-millwright}"
DIR="$(git rev-parse --show-toplevel)/.github/rulesets"
MODE="${1:-}"

# Fields that define a ruleset. Everything else the API returns (id, timestamps, links) is ignored.
normalize='{name, target, enforcement, bypass_actors: (.bypass_actors // []), conditions, rules: ([.rules[] | {type} + (if .parameters then {parameters} else {} end)] | sort_by(.type))}'

live_id() {
  gh api "repos/$REPO/rulesets" --jq ".[] | select(.name == \"$1\") | .id"
}

live_normalized() {
  gh api "repos/$REPO/rulesets/$1" | jq -S "$normalize"
}

file_normalized() {
  jq -S "$normalize" "$1"
}

require_clean_main() {
  git fetch -q origin main
  [[ "$(git rev-parse --abbrev-ref HEAD)" == "main" ]] || { echo "Not on main." >&2; exit 1; }
  [[ -z "$(git status --porcelain)" ]] || { echo "Working tree is not clean." >&2; exit 1; }
  [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "main is not equal to origin/main." >&2; exit 1; }
  git verify-commit HEAD >/dev/null 2>&1 || { echo "HEAD is not a verified signed commit." >&2; exit 1; }
}

case "$MODE" in
  check)
    status=0
    for f in "$DIR"/*.json; do
      name="$(jq -r .name "$f")"
      id="$(live_id "$name")"
      if [[ -z "$id" ]]; then
        echo "MISSING  $name (defined in ${f#$PWD/}, not present on GitHub)"
        status=1
      elif ! diff -u <(file_normalized "$f") <(live_normalized "$id") >/tmp/ruleset.diff; then
        echo "DRIFT    $name (--- committed, +++ live)"
        cat /tmp/ruleset.diff
        status=1
      else
        echo "OK       $name"
      fi
    done
    exit $status
    ;;
  apply)
    require_clean_main
    for f in "$DIR"/*.json; do
      name="$(jq -r .name "$f")"
      id="$(live_id "$name")"
      if [[ -z "$id" ]]; then
        echo "Will CREATE ruleset '$name' from $f:"
        file_normalized "$f"
      else
        echo "Will UPDATE ruleset '$name' (--- committed, +++ live):"
        diff -u <(file_normalized "$f") <(live_normalized "$id") || true
      fi
      read -r -p "Proceed? [y/N] " answer
      [[ "$answer" == "y" ]] || { echo "Skipped $name."; continue; }
      if [[ -z "$id" ]]; then
        gh api -X POST "repos/$REPO/rulesets" --input "$f" --jq '"Created \(.name) (id \(.id))"'
      else
        gh api -X PUT "repos/$REPO/rulesets/$id" --input "$f" --jq '"Updated \(.name) (id \(.id))"'
      fi
    done
    ;;
  *)
    echo "Usage: $0 check|apply" >&2
    exit 2
    ;;
esac
