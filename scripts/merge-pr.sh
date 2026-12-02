#!/usr/bin/env bash
# Merge a pull request into main the way GOVERNANCE.md describes: rebase onto main,
# squash into one commit signed by you, put that commit on the PR branch, then
# fast-forward main to it. GitHub then marks the PR merged.
#
#   scripts/merge-pr.sh <pr-number> [-m "summary"] [--dry-run] [--keep-branch]
#
#   -m "summary"   First line of the commit message. Defaults to the PR title.
#   --dry-run      Show what would happen, then undo everything local. Pushes nothing.
#   --keep-branch  Don't delete the PR branch on GitHub after merging.
#
# Requires: gh (authenticated), jq, commit signing configured, and
# gpg.ssh.allowedSignersFile set so the signature can be verified before pushing.
set -euo pipefail

REPO="${REPO:-jjhegedus/jaackd-millwright}"
PR=""
SUMMARY=""
DRY_RUN=0
KEEP_BRANCH=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m) SUMMARY="${2:?-m needs a summary}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --keep-branch) KEEP_BRANCH=1; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) [[ -z "$PR" && "$1" =~ ^[0-9]+$ ]] || { echo "Usage: $0 <pr-number> [-m summary] [--dry-run] [--keep-branch]" >&2; exit 2; }
       PR="$1"; shift ;;
  esac
done
[[ -n "$PR" ]] || { echo "Usage: $0 <pr-number> [-m summary] [--dry-run] [--keep-branch]" >&2; exit 2; }

die() { echo "Error: $*" >&2; exit 1; }
step() { echo; echo "==> $*"; }

# --- Preconditions -----------------------------------------------------------
[[ -z "$(git status --porcelain)" ]] || die "working tree is not clean. Commit or stash first."
START_BRANCH="$(git rev-parse --abbrev-ref HEAD)"

step "Reading PR #$PR"
INFO="$(gh api "repos/$REPO/pulls/$PR")"
STATE="$(jq -r .state <<<"$INFO")"
BRANCH="$(jq -r .head.ref <<<"$INFO")"
HEAD_REPO="$(jq -r .head.repo.full_name <<<"$INFO")"
BASE="$(jq -r .base.ref <<<"$INFO")"
TITLE="$(jq -r .title <<<"$INFO")"
[[ "$STATE" == "open" ]] || die "PR #$PR is $STATE."
[[ "$BASE" == "main" ]] || die "PR #$PR targets '$BASE', not main."
[[ "$HEAD_REPO" == "$REPO" ]] || die "PR #$PR comes from a fork ($HEAD_REPO). This script only handles branches in $REPO."
SUMMARY="${SUMMARY:-$TITLE}"
echo "Title:  $TITLE"
echo "Branch: $BRANCH"

step "Fetching"
git fetch -q origin "+refs/heads/main:refs/remotes/origin/main" "+refs/heads/$BRANCH:refs/remotes/origin/$BRANCH"

# --- Rebase and squash -------------------------------------------------------
cleanup_local() {
  git rebase --abort >/dev/null 2>&1 || true
  git switch -q "$START_BRANCH" 2>/dev/null || git switch -q main
  git branch -q -D merge-pr 2>/dev/null || true
}

step "Rebasing $BRANCH onto main"
git switch -q -C merge-pr "origin/$BRANCH"
if ! git rebase -q origin/main; then
  git rebase --abort
  cleanup_local
  die "rebase onto main has conflicts. Resolve them on the PR branch, then run this again."
fi

# Contributors to credit: every existing Co-Authored-By trailer and every commit
# author on the branch, one entry per email address (trailers take precedence),
# excluding whoever is merging.
ME="$(git config user.email)"
mapfile -t COAUTHORS < <(
  {
    git log --format='%(trailers:key=Co-Authored-By,valueonly,separator=%x0A)' origin/main..HEAD
    git log --format='%an <%ae>' origin/main..HEAD
  } | sed '/^[[:space:]]*$/d' \
    | awk -v me="$ME" '{ e = $0; sub(/.*</, "", e); sub(/>.*/, "", e); e = tolower(e)
                         if (e != tolower(me) && !seen[e]++) print }'
)

git reset -q --soft origin/main
if git diff --cached --quiet; then
  cleanup_local
  die "PR #$PR has no changes relative to main."
fi

MSG="$(mktemp)"
trap 'rm -f "$MSG"' EXIT
{
  echo "$SUMMARY"
  echo
  echo "PR #$PR"
  for a in "${COAUTHORS[@]}"; do echo "Co-Authored-By: $a"; done
} >"$MSG"

step "Changes"
git diff --cached --stat origin/main
step "Commit message"
cat "$MSG"

if [[ $DRY_RUN -eq 1 ]]; then
  git reset -q --hard "origin/$BRANCH"
  cleanup_local
  echo; echo "Dry run: nothing committed or pushed."
  exit 0
fi

echo
read -r -p "Create the signed commit and merge PR #$PR into main? [y/N] " answer
if [[ "$answer" != "y" ]]; then
  git reset -q --hard "origin/$BRANCH"
  cleanup_local
  echo "Cancelled. Nothing committed or pushed."
  exit 1
fi

# --- Commit, verify, push ----------------------------------------------------
step "Committing"
git commit -q -S -F "$MSG"
git verify-commit HEAD >/dev/null 2>&1 || die "the new commit's signature doesn't verify. Nothing has been pushed; you're on branch merge-pr."
git log -1 --format='%h %G? %s'

step "Updating the PR branch"
git push -q --force-with-lease="$BRANCH:origin/$BRANCH" origin "HEAD:$BRANCH"

step "Fast-forwarding main"
git push -q origin HEAD:main

# --- Clean up ----------------------------------------------------------------
step "Cleaning up"
git switch -q main
git pull -q --ff-only origin main
git branch -q -D merge-pr
if [[ $KEEP_BRANCH -eq 0 ]]; then
  git push -q origin --delete "$BRANCH" && echo "Deleted $BRANCH on GitHub."
fi

MERGED="$(gh api "repos/$REPO/pulls/$PR" --jq .merged)"
echo
if [[ "$MERGED" == "true" ]]; then
  echo "PR #$PR merged: $(git log -1 --format='%h %s')"
else
  echo "main was updated, but GitHub doesn't show PR #$PR as merged yet. Check it shortly."
fi
