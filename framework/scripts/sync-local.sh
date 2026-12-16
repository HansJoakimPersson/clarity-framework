#!/usr/bin/env bash
# Fast-forward-only source synchronization. No builds, tests, pushes, or branch creation.
set -euo pipefail
fail() { printf 'SYNC BLOCKED: %s\n' "$*" >&2; exit 1; }
[ "$#" -eq 4 ] && [ "$1" = --remote ] && [ "$3" = --branch ] ||
  fail 'usage: sync-local.sh --remote NAME --branch NAME'
remote_name=$2
branch=$4
[[ "$remote_name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || fail 'invalid remote name'
case "$branch" in ''|-*|refs/*) fail 'explicit short branch name required' ;; esac
git check-ref-format "refs/heads/$branch" >/dev/null || fail 'invalid branch name'
root=$(git rev-parse --show-toplevel 2>/dev/null) || fail 'not in a Git repository'
cd "$root"
[ "$(git symbolic-ref --quiet --short HEAD || true)" = "$branch" ] || fail "switch to $branch after preserving local work"
[ -z "$(git status --porcelain --untracked-files=normal)" ] || fail 'dirty worktree; preserve and commit local work first'
git remote get-url "$remote_name" >/dev/null 2>&1 || fail 'selected remote is not configured'
git fetch --no-tags "$remote_name" "refs/heads/$branch:refs/remotes/$remote_name/$branch" || fail 'fetch failed; local history retained'
remote="refs/remotes/$remote_name/$branch"
[ "$(git symbolic-ref --quiet --short HEAD || true)" = "$branch" ] || fail 'branch changed during fetch'
local_sha=$(git rev-parse HEAD)
remote_sha=$(git rev-parse "$remote")
if [ "$local_sha" = "$remote_sha" ]; then
  printf 'SYNC current %s\n' "$local_sha"
elif git merge-base --is-ancestor HEAD "$remote"; then
  [ -z "$(git status --porcelain --untracked-files=normal)" ] || fail 'worktree changed during fetch'
  git merge --ff-only "$remote" || fail 'fast-forward failed; inspect local state'
  printf 'SYNC fast-forward %s\n' "$(git rev-parse HEAD)"
elif git merge-base --is-ancestor "$remote" HEAD; then
  printf 'SYNC local-ahead local=%s remote=%s; no push performed\n' "$local_sha" "$remote_sha"
else
  fail "diverged local=$local_sha remote=$remote_sha; preserve both histories and reconcile manually"
fi
