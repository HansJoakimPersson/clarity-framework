#!/usr/bin/env bash
# Owner-authorized, same-release placement transition. Never deletes runtime files or commits.
# Run this reviewed helper and its sibling verifier from a trusted tool installation.
set -euo pipefail
umask 077
die() { printf 'PLACEMENT BLOCKED: %s\n' "$*" >&2; exit 2; }
source_repo='' desired='' mode=plan desired_set=no
while [ "$#" -gt 0 ]; do
  case "$1" in
    --source) [ "$#" -ge 2 ] || die 'missing source'; source_repo=$2; shift 2 ;;
    --local-only-skills) [ "$#" -ge 2 ] || die 'missing desired list'; desired=$2; desired_set=yes; shift 2 ;;
    --apply) [ "$mode" = plan ] || die 'conflicting modes'; mode=apply; shift ;;
    --restore) [ "$mode" = plan ] || die 'conflicting modes'; mode=restore; shift ;;
    --verify) [ "$mode" = plan ] || die 'conflicting modes'; mode=verify; shift ;;
    *) die "unknown argument $1" ;;
  esac
done
[ -n "$source_repo" ] && [ -d "$source_repo" ] || die '--source requires a release Git repository'
source_repo=$(CDPATH='' cd -- "$source_repo" && pwd -P)
tool_root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
auth=${CLARITY_VERIFY_RELEASE:-}
tag=${CLARITY_RELEASE_TAG:-}
oid=${CLARITY_RELEASE_OBJECT:-}
signer=${CLARITY_RELEASE_SIGNER:-}
case "$auth" in /*) ;; *) die 'absolute trusted CLARITY_VERIFY_RELEASE required' ;; esac
[ -r "$auth" ] || die 'trusted verifier unavailable'
[ -z "${GIT_INDEX_FILE:-}" ] || die 'custom Git index is not supported'
root=$(git rev-parse --show-toplevel) || die 'not a project Git repository'
cd -- "$root"
ctx=docs/00-ai-context.md
ignore=.gitignore
[ -f "$ctx" ] && [ ! -L "$ctx" ] && [ ! -L docs ] || die 'regular AI Context required'
[ -f "$ignore" ] && [ ! -L "$ignore" ] || die 'tracked regular .gitignore required'
git rev-parse --verify HEAD >/dev/null || die 'committed project baseline required'
export GIT_NO_REPLACE_OBJECTS=1
commit=$(sh "$auth" "$source_repo" "$tag") || die 'source authentication failed'
expected="| **Framework source** | tag=$tag; tag-object=$oid; commit=$commit; signer=$signer |"
[ "$(grep -cF '| **Framework source** |' "$ctx" || true)" = 1 ] &&
  grep -Fx -- "$expected" "$ctx" >/dev/null || die 'recorded source does not match authenticated release'
grep -Fx -- "| **Framework version** | Clarity Framework v${tag#v} |" "$ctx" >/dev/null ||
  die 'recorded framework version differs from authenticated tag'
read_field() {
  local name=$1 count
  count=$(awk -v key="$name:" 'index($0,key)==1 {n++} END {print n+0}' "$ctx")
  [ "$count" -le 1 ] || die "ambiguous $name"
  sed -n "s/^$name:[[:space:]]*//p" "$ctx" | tr -d '[:blank:]'
}
managed=$(read_field skills) || die 'invalid inventory'
old=$(read_field local-only-skills) || die 'invalid placement inventory'
valid_csv() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]]; }
normalize() { case "$1" in none|'') printf '' ;; *) valid_csv "$1" || die 'invalid skill list'; printf '%s' "$1" ;; esac; }
managed=$(normalize "$managed") || exit 2
old=$(normalize "$old") || exit 2
[ -n "$managed" ] || die 'no managed skill inventory'
[ "$(read_field skill-paths)" = .agents/skills,.claude/skills ] || die 'unexpected runtime roots'
if [ "$mode" = restore ] || [ "$mode" = verify ]; then
  [ "$desired_set" = no ] || die 'verification/restoration uses the recorded placement'
  desired=$old
else
  [ "$desired_set" = yes ] || die '--local-only-skills LIST or none required'
  desired=$(normalize "$desired") || exit 2
fi
contains() { case ",$1," in *",$2,"*) return 0 ;; *) return 1 ;; esac; }
validate_list() {
  local list=$1 seen=',' name
  [ -n "$list" ] || return 0
  local -a names
  IFS=',' read -r -a names <<< "$list"
  for name in "${names[@]}"; do
    contains "$managed" "$name" || die "not declared managed: $name"
    contains "$seen" "$name" && die "duplicate skill: $name"
    seen="$seen$name,"
  done
}
validate_list "$managed"; validate_list "$old"; validate_list "$desired"
lab=$(mktemp -d)
metadata_written=no
finish() {
  local rc=$?
  trap - EXIT
  if [ "$rc" -ne 0 ] && [ "$metadata_written" = yes ]; then
    # The real index is unchanged until git apply --cached succeeds. Restore only our two
    # metadata files if that publication did not happen. Never restore or remove runtime files.
    if git diff --cached --quiet HEAD --; then
      cp -p "$lab/context.before" "$ctx" && cp -p "$lab/ignore.before" "$ignore" ||
        printf '%s\n' 'PLACEMENT: automatic metadata rollback failed; inspect before retrying' >&2
    else
      printf '%s\n' 'PLACEMENT: staged state retained; inspect and use documented scoped recovery' >&2
    fi
  fi
  rm -rf -- "$lab"
  exit "$rc"
}
trap finish EXIT
trap 'exit 130' HUP INT TERM
mkdir "$lab/source"
# Use authenticated Git object bytes, not a mutable checkout of that release.
git -C "$source_repo" archive "$commit" -- skills | tar -x -C "$lab/source" ||
  die 'cannot extract authenticated skill source'
verify="$tool_root/verify-managed-runtime.sh"
[ -r "$verify" ] || die 'trusted sibling runtime verifier unavailable'
verify_args=(--target-root "$lab/source" --managed-skills "$managed" --local-only-skills "$old" --smoke no)
if [ "$mode" = restore ] || [ "$mode" = verify ]; then
  git diff --quiet HEAD -- "$ctx" "$ignore" || die 'commit placement metadata before verification/restoration'
else
  status=$(git status --porcelain --untracked-files=all) || die 'cannot inspect worktree'
  [ -z "$status" ] || die 'clean index and worktree required'
fi
for file in "$ctx" "$ignore"; do
  git show "HEAD:$file" | cmp -s - "$file" || die "metadata differs from HEAD: $file"
  git diff --cached --quiet HEAD -- "$file" || die "metadata index differs from HEAD: $file"
done
if [ "$mode" = restore ]; then
  bash "$verify" "${verify_args[@]}" --materialize-missing-local yes
else
  bash "$verify" "${verify_args[@]}" || die 'current runtime must match the pinned release; restore missing local copies first'
fi
IFS=',' read -r -a skills <<< "$managed"
# Verify exact regular payload and index state, including executable modes and hidden local changes.
for name in "${skills[@]}"; do
  for runtime in .agents/skills .claude/skills; do
    path="$runtime/$name"
    for part in "${runtime%/*}" "$runtime" "$path"; do
      [ ! -L "$part" ] || die "symlink in runtime path: $part"
    done
    special=$(find "$lab/source/skills/$name" "$path" ! -type f ! -type d -print) || die 'cannot inspect payload'
    [ -z "$special" ] || die "non-regular payload: $path"
    if [ "$mode" = plan ] || [ "$mode" = apply ]; then
      diff -qr "$lab/source/skills/$name" "$path" >/dev/null || die "payload differs: $path"
    fi
    if ! contains "$old" "$name"; then
      git diff --cached --quiet HEAD -- "$path" || die "embedded index differs from HEAD: $path"
      expected_count=$(find "$lab/source/skills/$name" -type f -print0 | tr -cd '\000' | wc -c | tr -d '[:space:]') ||
        die "cannot count authenticated payload: $name"
      committed_count=$(git ls-tree -r -z --name-only HEAD -- "$path" | tr -cd '\000' | wc -c | tr -d '[:space:]') ||
        die "cannot count committed payload: $path"
      [ "$expected_count" = "$committed_count" ] || die "committed payload inventory differs: $path"
    fi
    while IFS= read -r -d '' target; do
      rel=${target#"$lab/source/skills/$name/"}
      installed="$path/$rel"
      if [ -x "$target" ]; then expected_mode=100755; [ -x "$installed" ] || die "executable bit lost: $installed"
      else expected_mode=100644; [ ! -x "$installed" ] || die "unexpected executable bit: $installed"; fi
      if ! contains "$old" "$name"; then
        git show "HEAD:$installed" | cmp -s - "$target" || die "tracked bytes differ: $installed"
        entry=$(git ls-files --stage -- "$installed") || die 'cannot inspect index'
        [ "${entry%% *}" = "$expected_mode" ] || die "index mode differs: $installed"
      fi
    done < <(find "$lab/source/skills/$name" -type f -print0)
  done
done
if [ "$mode" = restore ]; then
  printf '%s\n' 'PLACEMENT: recorded runtime restored; no commit or publication'
  exit 0
elif [ "$mode" = verify ]; then
  printf '%s\n' 'PLACEMENT: authenticated recorded skill payload verified; no client acceptance implied'
  exit 0
fi
# Only this marked ignore block is owned by the placement helper. Other patterns are preserved.
begin='# clarity-local-only:start'
end='# clarity-local-only:end'
awk -v begin="$begin" -v end="$end" '
  $0==begin { if (inside || seen++) exit 2; inside=1; next }
  $0==end { if (!inside) exit 2; inside=0; next }
  !inside { print }
  END { if (inside) exit 2 }
' "$ignore" > "$lab/ignore.after" || die 'malformed placement ignore block'
# Refuse to remove arbitrary project content, even inside a marker block.
awk -v begin="$begin" -v end="$end" '
  $0==begin { inside=1; next }
  $0==end { inside=0; next }
  inside { print }
' "$ignore" > "$lab/ignore.managed"
if grep -Fx -- "$begin" "$ignore" >/dev/null; then
  : > "$lab/ignore.expected"
  for name in "${skills[@]}"; do
    if contains "$old" "$name"; then
      printf '/.agents/skills/%s/\n/.claude/skills/%s/\n' "$name" "$name" >> "$lab/ignore.expected"
    fi
  done
  cmp -s "$lab/ignore.managed" "$lab/ignore.expected" || die 'placement ignore block differs from recorded managed rules'
fi
if [ -n "$desired" ]; then
  printf '%s\n' "$begin" >> "$lab/ignore.after"
  for name in "${skills[@]}"; do
    if contains "$desired" "$name"; then
      printf '/.agents/skills/%s/\n/.claude/skills/%s/\n' "$name" "$name" >> "$lab/ignore.after"
    fi
  done
  printf '%s\n' "$end" >> "$lab/ignore.after"
fi
awk -v placement="${desired:-none}" '
  /^local-only-skills:/ { next }
  { print }
  /^skill-paths:/ { print "local-only-skills: " placement }
' "$ctx" > "$lab/context.after"
printf 'PLACEMENT: current=%s desired=%s source=%s\n' "${old:-none}" "${desired:-none}" "$commit"
for name in "${skills[@]}"; do
  if contains "$old" "$name"; then before=local; else before=embedded; fi
  if contains "$desired" "$name"; then after=local; else after=embedded; fi
  [ "$before" = "$after" ] || printf 'PLACEMENT: %s %s -> %s (both runtime roots)\n' "$name" "$before" "$after"
done
if [ "$mode" = plan ]; then
  printf '%s\n' 'PLACEMENT: preview only; --apply required to stage changes'
  exit 0
fi
# Build the prospective Git index separately. No partial staging in the real index.
cp -p "$ctx" "$lab/context.before"
cp -p "$ignore" "$lab/ignore.before"
candidate() { GIT_INDEX_FILE="$lab/index" git "$@"; }
candidate read-tree HEAD
metadata_written=yes
cat "$lab/context.after" > "$ctx"
cat "$lab/ignore.after" > "$ignore"
candidate add -- "$ctx" "$ignore"
for name in "${skills[@]}"; do
  for runtime in .agents/skills .claude/skills; do
    path="$runtime/$name"
    if contains "$desired" "$name"; then
      if ! contains "$old" "$name"; then candidate rm -q -r --cached -- "$path"; fi
      [ -z "$(candidate ls-files -- "$path")" ] || die "local-only paths remain staged: $path"
    elif contains "$old" "$name"; then
      candidate add -- "$path" || die "cannot stage embedded payload: $path"
    fi
    while IFS= read -r -d '' target; do
      rel=${target#"$lab/source/skills/$name/"}
      installed="$path/$rel"
      if contains "$desired" "$name"; then
        git check-ignore -q --no-index -- "$installed" || die "local-only file not ignored: $installed"
      else
        if git check-ignore -q --no-index -- "$installed"; then die "embedded file remains ignored: $installed"; fi
        candidate show ":$installed" | cmp -s - "$target" || die "staged payload differs: $installed"
        entry=$(candidate ls-files --stage -- "$installed")
        if [ -x "$target" ]; then expected_mode=100755; else expected_mode=100644; fi
        [ "${entry%% *}" = "$expected_mode" ] || die "staged executable mode differs: $installed"
      fi
    done < <(find "$lab/source/skills/$name" -type f -print0)
  done
done
candidate diff --cached --binary --full-index HEAD -- > "$lab/placement.patch"
if [ -s "$lab/placement.patch" ]; then
  git diff --cached --quiet HEAD -- || die 'real index changed during preparation'
  git apply --cached "$lab/placement.patch" || die 'cannot stage prepared placement patch'
fi
metadata_written=no
printf '%s\n' 'PLACEMENT: staged only; review git diff --cached, commit explicitly, then verify recorded placement'
