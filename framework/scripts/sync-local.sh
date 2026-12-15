#!/usr/bin/env bash
# Fast-forward-only source synchronization. No builds, tests, pushes, or branch creation.
set -euo pipefail
branch=feature/proportional-workflow-execution
fail() { printf 'SYNC BLOCKED: %s\n' "$*" >&2; exit 1; }
root=$(git rev-parse --show-toplevel 2>/dev/null) || fail 'not in a Git repository'
cd "$root"
[ "$(git symbolic-ref --quiet --short HEAD || true)" = "$branch" ] || fail "switch to $branch after preserving local work"
[ -z "$(git status --porcelain --untracked-files=normal)" ] || fail 'dirty worktree; preserve and commit local work first'
git remote get-url origin >/dev/null 2>&1 || fail 'origin is not configured'
git fetch --no-tags origin "refs/heads/$branch:refs/remotes/origin/$branch" || fail 'fetch failed; local history retained'
remote="refs/remotes/origin/$branch"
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
