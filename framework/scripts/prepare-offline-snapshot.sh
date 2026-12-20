#!/usr/bin/env bash
# Verify an extracted source archive and prepare a disposable, offline test checkout.
# A synthetic commit is NOT the upstream commit, history, signature or release provenance.
set -euo pipefail
export LC_ALL=C
die() { printf 'OFFLINE SNAPSHOT BLOCKED: %s\n' "$*" >&2; exit 2; }
[ "$#" -eq 6 ] && [ "$1" = --source ] && [ "$3" = --tree ] && [ "$5" = --destination ] ||
  die 'usage: prepare-offline-snapshot.sh --source EXTRACTED_DIR --tree EXPECTED_SHA --destination NEW_DIR'
expected=$4
[[ "$expected" =~ ^[0-9a-f]{40}$ ]] || die 'expected Git tree must be a full SHA-1'
source=$(CDPATH='' cd -- "$2" && pwd -P) || die 'source directory unavailable'
parent=$(CDPATH='' cd -- "$(dirname -- "$6")" && pwd -P) || die 'destination parent unavailable'
name=$(basename -- "$6")
case "$name" in ''|.|..) die 'invalid destination name';; esac
dest="$parent/$name"
[ ! -e "$dest" ] && [ ! -L "$dest" ] || die 'destination already exists'
case "$parent/" in "$source/"*) die 'destination must be outside source';; esac
umask 077
lab=$(mktemp -d "$parent/.clarity-offline.XXXXXXXX")
reserved=no
finish() {
  local rc=$?
  trap - EXIT
  if [ "$rc" -ne 0 ] && [ "$reserved" = yes ]; then
    printf 'OFFLINE SNAPSHOT INCOMPLETE: inspect destination before reuse or removal: %s\n' "$dest" >&2
  fi
  rm -rf -- "$lab"
  exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' HUP TERM
mkdir "$lab/home" "$lab/repo"
# Do not inherit Git configuration, hooks, filters, credentials, or object paths.
git_safe() { env -i PATH="$PATH" HOME="$lab/home" LC_ALL=C GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null git -C "$lab/repo" -c core.hooksPath=/dev/null -c core.autocrlf=false -c commit.gpgsign=false "$@"; }
git_safe init -q --template='' --object-format=sha1
(cd "$source" && find . -mindepth 1 -print0) > "$lab/paths" || die 'source inventory failed'
while IFS= read -r -d '' path; do
  rel=${path#./}
  case "/$rel/" in */.git/*) die 'source must be an extracted archive, not a Git checkout';; esac
  file="$source/$rel"
  [ ! -L "$file" ] || die 'symbolic paths unsupported'
  [ ! -d "$file" ] || continue
  [ -f "$file" ] || die 'non-regular source entry'
  mode=100644
  [ ! -x "$file" ] || mode=100755
  oid=$(git_safe hash-object -w --no-filters -- "$file") || die 'cannot hash source entry'
  printf '%s %s\t%s\0' "$mode" "$oid" "$rel"
done < "$lab/paths" > "$lab/index"
git_safe update-index -z --index-info < "$lab/index"
actual=$(git_safe write-tree)
[ "$actual" = "$expected" ] || die "tree mismatch: expected $expected, observed $actual"
# Materialize the verified objects, not a second read of mutable archive paths.
while IFS= read -r -d '' entry; do
  header=${entry%%$'\t'*}; rel=${entry#*$'\t'}
  mode=${header%% *}; oid=${header##* }
  mkdir -p -- "$lab/repo/$(dirname -- "$rel")"
  git_safe cat-file blob "$oid" > "$lab/repo/$rel"
  case "$mode" in 100644) chmod 644 "$lab/repo/$rel";; 100755) chmod 755 "$lab/repo/$rel";; *) die 'unexpected mode';; esac
done < "$lab/index"
# A deterministic synthetic root has the exact tree but no upstream history.
commit=$(printf 'Offline source snapshot (synthetic; not upstream provenance)\n' | \
  env -i PATH="$PATH" HOME="$lab/home" LC_ALL=C GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null \
    GIT_AUTHOR_NAME='Offline snapshot' GIT_AUTHOR_EMAIL=offline@example.invalid \
    GIT_COMMITTER_NAME='Offline snapshot' GIT_COMMITTER_EMAIL=offline@example.invalid \
    GIT_AUTHOR_DATE=2020-01-01T00:00:00Z GIT_COMMITTER_DATE=2020-01-01T00:00:00Z \
    git -C "$lab/repo" -c commit.gpgsign=false commit-tree "$actual")
git_safe update-ref HEAD "$commit"
[ -z "$(git_safe status --porcelain --untracked-files=all)" ] || die 'materialized worktree differs'
# Reserve the final name atomically. A second writer that creates it after the first check must
# not turn mv into a successful move nested inside somebody else's directory.
mkdir "$dest" 2>/dev/null || die 'destination appeared during verification'
reserved=yes
cp -pR "$lab/repo/." "$dest/" || die 'cannot publish verified snapshot into reserved destination'
[ "$(git -C "$dest" rev-parse 'HEAD^{tree}')" = "$expected" ] || die 'published snapshot tree differs'
[ -z "$(git -C "$dest" status --porcelain --untracked-files=all)" ] || die 'published snapshot is not clean'
reserved=no
printf 'source_tree=%s\nsynthetic_revision=%s\ncheckout=%s\n' "$actual" "$commit" "$dest"
printf '%s\n' 'upstream_history=not-established' 'release_provenance=not-established' 'acceptance=not-established'
