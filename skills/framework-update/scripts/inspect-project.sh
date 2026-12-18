#!/usr/bin/env bash

# Inspect a project against the pinned target release before framework-update writes anything.
#
# check-update-scope.sh answers "is the update surface clean?". This script answers the questions a
# clean tree hides: was a managed skill renamed rather than retired, is the project ahead of the
# newest release, were framework-owned files edited in the project, and what in the project looks
# like a stale or duplicated framework file. It writes nothing.
#
# Output: one line per finding.
#   DECISION <kind> ...   replacing would lose or downgrade something; resolve before applying
#   NOTE     <kind> ...   report in the hand-back; does not block
#   RENAMED  old -> new   update under the new name and rewrite the `skills:` line
#   RETIRED  name         no longer shipped and not renamed
# and a final `INSPECT managed=<resolved names> decisions=N notes=N` line.
#
# Exit: 0 no decision needed, 3 at least one DECISION line, 2 usage error.
#
# Usage: inspect-project.sh --target-root DIR --target-version X.Y.Z
#          [--managed-skills a,b] [--starter NAME] [--current-version X.Y.Z] [--docs DIR]
#          [--base-root DIR] (separately authenticated checkout of the recorded release)
# The three optional values default to what docs/00-ai-context.md records.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

TARGET_ROOT=''
BASE_ROOT=''
TARGET_VERSION=''
MANAGED=''
MANAGED_SET=0
STARTER=''
CURRENT=''
DOCS=docs
while [ "$#" -gt 0 ]; do
  case "$1" in
    --target-root) TARGET_ROOT="${2:-}"; shift 2 ;;
    --base-root) BASE_ROOT="${2:-}"; shift 2 ;;
    --target-version) TARGET_VERSION="${2:-}"; shift 2 ;;
    --managed-skills) MANAGED="${2:-}"; MANAGED_SET=1; shift 2 ;;
    --starter) STARTER="${2:-}"; shift 2 ;;
    --current-version) CURRENT="${2:-}"; shift 2 ;;
    --docs) DOCS="${2:-}"; shift 2 ;;
    *) die "inspect-project.sh: unknown argument '$1'" ;;
  esac
done

[ -n "$TARGET_ROOT" ] || die 'inspect-project.sh: --target-root is required'
[ -d "$TARGET_ROOT/skills" ] || die "inspect-project.sh: target skills directory missing: $TARGET_ROOT/skills"
TARGET_ROOT=$(CDPATH='' cd -- "$TARGET_ROOT" && pwd)
if [ -n "$BASE_ROOT" ]; then
  [ -d "$BASE_ROOT/skills" ] && [ -d "$BASE_ROOT/agents" ] || die "inspect-project.sh: invalid authenticated base checkout"
  BASE_ROOT=$(CDPATH='' cd -- "$BASE_ROOT" && pwd)
fi
TARGET_VERSION=${TARGET_VERSION#v}
[[ "$TARGET_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die 'inspect-project.sh: --target-version must be X.Y.Z'
REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die 'inspect-project.sh: run from the project Git repository'
cd -- "$REPO_ROOT"

CTX="$DOCS/00-ai-context.md"
metadata="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)/metadata.sh"
if [ -L "$CTX" ] || [ -L "$DOCS" ]; then
  die 'inspect-project.sh: symbolic document path requires reconciliation'
fi
if [ -r "$CTX" ]; then
  for field in skills agents-starter; do
    count=$(grep -c "^$field:" "$CTX" || true)
    [ "$count" -le 1 ] || die "inspect-project.sh: ambiguous $field inventory"
  done
  if [ "$MANAGED_SET" -eq 0 ]; then
    MANAGED=$(bash "$metadata" field "$CTX" skills no) || exit 2
  fi
  if [ -z "$STARTER" ]; then STARTER=$(bash "$metadata" field "$CTX" agents-starter no) || exit 2; fi
  [ -n "$CURRENT" ] || CURRENT=$(grep -m1 -F 'Framework version' "$CTX" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)
fi
CURRENT=${CURRENT#v}
[ -z "$CURRENT" ] || [[ "$CURRENT" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die 'inspect-project.sh: --current-version must be X.Y.Z'
case "$STARTER" in none|'['*) STARTER='' ;; esac
[ -z "$STARTER" ] || [[ "$STARTER" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'inspect-project.sh: invalid starter name'
case "$MANAGED" in '['*) MANAGED='' ;; esac
MANAGED=$(bash "$metadata" csv "$MANAGED") || exit 2

# Temporary manifests are outside the project. Check producers before consuming NUL paths.
umask 077
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 130' HUP INT TERM
decisions=0
notes=0
decision() { decisions=$((decisions + 1)); printf 'DECISION %s\n' "$1"; }
note() { notes=$((notes + 1)); printf 'NOTE     %s\n' "$1"; }

# 0 when $1 is a higher version than $2; both are dotted numbers of any length.
version_gt() {
  LC_ALL=C awk -v left="$1" -v right="$2" 'BEGIN {
    split(left,a,"."); split(right,b,".")
    for(i=1;i<=3;i++) {
      sub(/^0+/,"",a[i]); sub(/^0+/,"",b[i])
      if(length(a[i])!=length(b[i])) exit !(length(a[i])>length(b[i]))
      if("x"a[i]!="x"b[i]) exit !("x"a[i]>"x"b[i])
    }
    exit 1
  }'
}

is_conflict_copy() { [[ "$1" =~ \ [0-9]+(\.[^/\ ]+)*$ ]]; }

# Only an explicitly supplied, separately authenticated snapshot is a comparison base.
# A tag ref in the target clone is not authenticated by authenticating the target tag.
# Authentication and extraction of this snapshot are the caller's responsibility.
base_tree() {
  local path=$1
  if [ -n "$BASE_ROOT" ] && [ -e "$BASE_ROOT/$path" ]; then
    printf '%s\n' "$BASE_ROOT/$path"
  fi
  return 0
}

# --- Version direction ---------------------------------------------------------------------------
if [ -n "$CURRENT" ] && version_gt "$CURRENT" "$TARGET_VERSION"; then
  decision "ahead project records Clarity Framework v$CURRENT but the newest release is v$TARGET_VERSION; updating would downgrade it. The project was installed from an unreleased state: wait for a release, or confirm the downgrade"
fi
if [ -n "$CURRENT" ] && [ -z "$BASE_ROOT" ] && ! version_gt "$CURRENT" "$TARGET_VERSION"; then
  note "unknown-base release v$CURRENT has no separately authenticated base snapshot; a difference from the target cannot be told apart from a project edit, so differing framework-owned files require reconciliation before replacement"
fi

# --- Managed skill names: renamed, retired, resolved ---------------------------------------------
declare -a NAMES=()
if [ -n "$MANAGED" ]; then IFS=',' read -r -a NAMES <<< "$MANAGED"; fi
declare -a RESOLVED=()
declare -a INSTALLED_AS=()
declare -a RETIRED=()
declare -a SEEN=()
renamed_to() {
  local old=$1 file="$TARGET_ROOT/skills/RENAMES" from to rest hops=0 current
  current=$old
  [ -r "$file" ] || return 1
  while [ "$hops" -lt 5 ]; do
    to=''
    while read -r from to_candidate rest; do
      case "$from" in ''|'#'*) continue ;; esac
      if [ "$from" = "$current" ]; then to=$to_candidate; break; fi
    done < "$file"
    [ -n "$to" ] || break
    [[ "$to" =~ ^[a-z0-9][a-z0-9-]*$ ]] || return 1
    current=$to
    hops=$((hops + 1))
    [ -d "$TARGET_ROOT/skills/$current" ] && { printf '%s\n' "$current"; return 0; }
  done
  return 1
}
in_resolved() {
  local want=$1 existing
  for existing in ${RESOLVED[@]+"${RESOLVED[@]}"}; do [ "$existing" = "$want" ] && return 0; done
  return 1
}
for name in ${NAMES[@]+"${NAMES[@]}"}; do
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "inspect-project.sh: invalid skill name '$name'"
  for seen in ${SEEN[@]+"${SEEN[@]}"}; do
    [ "$seen" != "$name" ] || die 'inspect-project.sh: duplicate managed name'
  done
  SEEN+=("$name")
  if [ -d "$TARGET_ROOT/skills/$name" ]; then
    if in_resolved "$name"; then decision "ownership-collision multiple managed names resolve to $name"; fi
    RESOLVED+=("$name"); INSTALLED_AS+=("$name")
  elif new_name=$(renamed_to "$name"); then
    printf 'RENAMED  %s -> %s\n' "$name" "$new_name"
    if in_resolved "$new_name"; then decision "ownership-collision multiple managed names resolve to $new_name"; fi
    RESOLVED+=("$new_name"); INSTALLED_AS+=("$name")
  else
    printf 'RETIRED  %s\n' "$name"
    RETIRED+=("$name")
  fi
done

# --- Framework-owned copies edited in the project -------------------------------------------------
same_file() {
  [ -f "$1" ] && [ ! -L "$1" ] && [ -f "$2" ] && [ ! -L "$2" ] &&
    cmp -s "$1" "$2" &&
    { if [ -x "$1" ]; then [ -x "$2" ]; else [ ! -x "$2" ]; fi; }
}
report_local_edits() {
  local installed=$1 base=$2 target=$3 file rel listed=0 differs=0 special component
  for component in "${installed%%/*}" "${installed%/*}" "$installed"; do
    if [ -L "$component" ]; then decision "non-regular $component is a symlink; reconcile before replacement"; return; fi
  done
  if [ ! -e "$installed" ]; then
    [ -z "$target" ] || note "missing $installed is managed but not installed; the update installs it"
    return
  fi
  if [ ! -d "$installed" ]; then decision "non-regular $installed is not a directory"; return; fi
  special=$(find "$installed" ! -type f ! -type d -print) || die 'cannot inspect managed payload'
  if [ -n "$special" ]; then decision "non-regular $installed contains special files or symlinks; reconcile before replacement"; return; fi
  find "$installed" -type f -print0 > "$scratch/installed" || die 'cannot enumerate managed payload'
  # Inspect every regular file, even if directory diff says the contents match.
  # A sync-conflict-looking name is not proof of duplication.
  while IFS= read -r -d '' file; do
    rel=${file#"$installed/"}
    if [ -n "$target" ] && same_file "$file" "$target/$rel"; then continue; fi
    if [ -n "$base" ] && same_file "$file" "$base/$rel"; then continue; fi
    if [ -n "$base" ]; then
      decision "local-edit $installed/$rel differs from the v$CURRENT release it was installed from; preserve or reconcile before replacement"
    else
      differs=$((differs + 1))
      [ "$listed" -ge 5 ] || note "differs $installed/$rel is not what v$TARGET_VERSION ships"
      listed=$((listed + 1))
    fi
  done < "$scratch/installed"
  [ "$differs" -le 5 ] || note "differs $installed has $differs files that differ from v$TARGET_VERSION in total"
  if [ "$differs" -gt 0 ]; then
    decision "unknown-base $installed has $differs differing files and no known installed-release counterpart; authenticate the recorded base or reconcile project content before replacement"
  fi
  return 0
}

i=0
for name in ${RESOLVED[@]+"${RESOLVED[@]}"}; do
  old=${INSTALLED_AS[$i]}
  i=$((i + 1))
  base=$(base_tree "skills/$old")
  for root in .agents/skills .claude/skills; do
    if [ "$old" != "$name" ] && { [ -e "$root/$name" ] || [ -L "$root/$name" ]; }; then
      decision "ownership-collision rename destination $root/$name already exists; preserve and reconcile before replacing"
    fi
    report_local_edits "$root/$old" "$base" "$TARGET_ROOT/skills/$name"
  done
  if [ -d ".agents/skills/$old" ] && [ -d ".claude/skills/$old" ] &&
     ! diff -qr -x .DS_Store ".agents/skills/$old" ".claude/skills/$old" >/dev/null 2>&1; then
    note "pair-drift the .agents and .claude copies of $old differ from each other; one of them was changed in the project"
  fi
done

for old in ${RETIRED[@]+"${RETIRED[@]}"}; do
  base=$(base_tree "skills/$old")
  for root in .agents/skills .claude/skills; do
    report_local_edits "$root/$old" "$base" ""
  done
done

# --- AGENTS.md against its starter ---------------------------------------------------------------
starter_version() { sed -n '1s/.* v\([0-9][0-9]*\.[0-9][0-9]*\)[[:space:]]*$/\1/p' "$1"; }
if [ -n "$STARTER" ] && { [ -L AGENTS.md ] || { [ -e AGENTS.md ] && [ ! -f AGENTS.md ]; }; }; then
  decision "non-regular AGENTS.md must be reconciled before replacement"
elif [ -n "$STARTER" ] && [ -f AGENTS.md ]; then
  target_starter="$TARGET_ROOT/agents/$STARTER.md"
  if [ ! -f "$target_starter" ]; then
    decision "starter-missing agents/$STARTER.md is not shipped by v$TARGET_VERSION; choose a starter before AGENTS.md is replaced"
  elif ! same_file AGENTS.md "$target_starter"; then
    local_v=$(starter_version AGENTS.md)
    target_v=$(starter_version "$target_starter")
    if [ -n "$local_v" ] && [ -n "$target_v" ] && version_gt "$local_v" "$target_v"; then
      decision "starter-ahead AGENTS.md is starter v$local_v but v$TARGET_VERSION ships v$target_v; replacing it is a downgrade"
    else
      base_starter=$(base_tree "agents/$STARTER.md")
      if [ -n "$base_starter" ] && ! same_file AGENTS.md "$base_starter"; then
        decision "local-edit AGENTS.md differs from the v$CURRENT $STARTER starter it was installed from; project rules in it are lost on replacement. Move them to docs/ first, or confirm the loss"
      elif [ -z "$base_starter" ]; then
        decision "unknown-base AGENTS.md differs from the v$TARGET_VERSION $STARTER starter; authenticate the recorded base or reconcile project rules before replacement"
      fi
    fi
  fi
fi

# --- Clutter the update would otherwise carry along -----------------------------------------------
git ls-files --others --cached --exclude-standard -z > "$scratch/paths" || die 'cannot inspect Git inventory'
while IFS= read -r -d '' path; do
  [ -n "$path" ] || continue
  case "$path" in
    .agents/skills/*|.claude/skills/*|"$DOCS"/*|AGENTS*|CLAUDE*) ;;
    *) continue ;;
  esac
  is_conflict_copy "$path" || continue
  note "conflict-copy '$path' may be a sync-conflict copy; compare and preserve unique content before any removal"
done < "$scratch/paths"

if [ -d "$DOCS" ]; then
  for file in "$DOCS"/*.md; do
    [ -f "$file" ] || continue
    base_name=$(basename "$file")
    case "$base_name" in [0-9][0-9]-*.md) continue ;; esac
    if is_conflict_copy "$base_name"; then continue; fi
    if [ -f "$TARGET_ROOT/templates/$base_name" ] ||
       tail -n 5 "$file" | grep -E '^\*Clarity Framework( v[0-9.]+)? (–|-) ' >/dev/null; then
      note "template-copy $file looks like a copy of a framework template, which the update cannot keep current. Review ownership and content; do not remove automatically"
    fi
  done

  # A standard document under another name (for example a translated file name) is still the
  # project's copy of that template; without the mapping the update skips it.
  for template in "$TARGET_ROOT"/templates/[0-9][0-9]-*.md; do
    [ -f "$template" ] || continue
    t_name=$(basename "$template")
    [ -f "$DOCS/$t_name" ] && continue
    number=${t_name%%-*}
    for candidate in "$DOCS/$number"-*.md; do
      [ -f "$candidate" ] || continue
      c_name=$(basename "$candidate")
      [ -f "$TARGET_ROOT/templates/$c_name" ] && continue
      if is_conflict_copy "$c_name"; then continue; fi
      note "doc-name $candidate has no template of that name; by number it may be the project's $t_name. Record the mapping in the AI Context table 'Where is more context?' and lift it against that template"
    done
  done
fi

if [ -r "$CTX" ] && grep -qE -- '--local-fallback' "$CTX"; then
  note "pool-syntax $CTX uses '--local-fallback'; write the fallback as a 'cli:NAME' pool entry instead (for example 'codework1,cli:codex')"
fi

for dir in "$TARGET_ROOT"/skills/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  in_resolved "$name" || note "new-skill $name is shipped by v$TARGET_VERSION and not managed here; see 'Add a skill to a managed project'"
done

resolved_csv=$(IFS=,; printf '%s' "${RESOLVED[*]-}")
printf 'INSPECT managed=%s decisions=%s notes=%s\n' "${resolved_csv:-none}" "$decisions" "$notes"
[ "$decisions" -eq 0 ] || exit 3
