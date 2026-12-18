#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
branch=main
fail() { printf 'sync-local-test: %s\n' "$*" >&2; exit 1; }
git init -q --bare "$ROOT/remote.git"
git init -q "$ROOT/owner"
git -C "$ROOT/owner" config user.name Fixture
git -C "$ROOT/owner" config user.email fixture@example.invalid
git -C "$ROOT/owner" checkout -qb "$branch"
printf 'base\n' > "$ROOT/owner/base"
git -C "$ROOT/owner" add base
git -C "$ROOT/owner" commit -qm base
git -C "$ROOT/owner" remote add origin "$ROOT/remote.git"
git -C "$ROOT/owner" push -q -u origin "$branch"
git clone -q -b "$branch" "$ROOT/remote.git" "$ROOT/local"
git -C "$ROOT/local" config user.name Fixture
git -C "$ROOT/local" config user.email fixture@example.invalid
sync() { (cd "$ROOT/local" && bash "$SCRIPT_DIR/sync-local.sh" --remote origin --branch "$branch"); }
expect_block() { if sync > "$ROOT/result" 2>&1; then fail 'expected blocked'; fi; grep -F "$1" "$ROOT/result" >/dev/null || fail "missing reason: $1"; }
sync | grep -F 'SYNC current' >/dev/null
printf 'remote\n' > "$ROOT/owner/remote"
git -C "$ROOT/owner" add remote
git -C "$ROOT/owner" commit -qm remote
git -C "$ROOT/owner" push -q
sync | grep -F 'SYNC fast-forward' >/dev/null
[ "$(git -C "$ROOT/local" rev-parse HEAD)" = "$(git -C "$ROOT/owner" rev-parse HEAD)" ] || fail 'not synchronized'
printf 'dirty\n' > "$ROOT/local/dirty"
expect_block 'dirty worktree'
rm "$ROOT/local/dirty"
printf 'local\n' > "$ROOT/local/local"
git -C "$ROOT/local" add local
git -C "$ROOT/local" commit -qm local
local_sha=$(git -C "$ROOT/local" rev-parse HEAD)
sync | grep -F 'SYNC local-ahead' >/dev/null
[ "$(git --git-dir="$ROOT/remote.git" rev-parse "refs/heads/$branch")" != "$local_sha" ] || fail 'unexpected push'
printf 'remote2\n' > "$ROOT/owner/remote2"
git -C "$ROOT/owner" add remote2
git -C "$ROOT/owner" commit -qm remote2
git -C "$ROOT/owner" push -q
expect_block 'diverged local='
[ "$(git -C "$ROOT/local" rev-parse HEAD)" = "$local_sha" ] || fail 'local history changed'
[ "$(git -C "$ROOT/local" rev-parse "refs/remotes/origin/$branch")" = "$(git -C "$ROOT/owner" rev-parse HEAD)" ] || fail 'remote history missing'
git -C "$ROOT/local" checkout -qb other
expect_block 'switch to'
# Explicit target is required; alternate task branch works without hard-coded names.
if (cd "$ROOT/local" && bash "$SCRIPT_DIR/sync-local.sh") > "$ROOT/result" 2>&1; then fail 'missing target accepted'; fi
grep -F 'usage:' "$ROOT/result" >/dev/null
git -C "$ROOT/owner" checkout -qb other
git -C "$ROOT/owner" push -q origin other
branch=other
git -C "$ROOT/local" reset --hard "refs/remotes/origin/$branch" >/dev/null 2>&1 || {
  git -C "$ROOT/local" fetch -q origin "refs/heads/$branch:refs/remotes/origin/$branch"
  git -C "$ROOT/local" reset --hard "refs/remotes/origin/$branch" >/dev/null
}
sync | grep -F 'SYNC current' >/dev/null
printf 'PASS sync-local: current, fast-forward, dirty, ahead/no-push, divergence, wrong branch\n'
