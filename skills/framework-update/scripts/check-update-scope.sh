#!/usr/bin/env bash

# Classify existing worktree changes before framework-update writes anything. Source and other
# project-owned paths may remain dirty; only paths the framework might update are conflicts.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

FRAMEWORK_SKILLS=''
MANAGED_SKILLS=''
while [ "$#" -gt 0 ]; do
  case "$1" in
    --framework-skills) FRAMEWORK_SKILLS="${2:-}"; shift 2 ;;
    --managed-skills) MANAGED_SKILLS="${2:-}"; shift 2 ;;
    *) die "check-update-scope.sh: unknown argument '$1'" ;;
  esac
done

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die 'check-update-scope.sh: run from a Git repository'
cd -- "$REPO_ROOT"
[ -n "$FRAMEWORK_SKILLS" ] || die 'check-update-scope.sh: --framework-skills is required'
# Local-only placement is experimental. The ordinary embedded update must not reclassify it.
if [ -L docs ] || [ -L docs/00-ai-context.md ]; then die 'UPDATE-SCOPE: symbolic document path requires reconciliation'; fi
if [ -r docs/00-ai-context.md ]; then
  marker_count=$(grep -c '^local-only-skills:' docs/00-ai-context.md || true)
  [ "$marker_count" -le 1 ] || die 'UPDATE-SCOPE: ambiguous local-only marker'
  local_only=$(sed -n 's/^local-only-skills:[[:space:]]*//p' docs/00-ai-context.md | tr -d '[:blank:]')
  case "$local_only" in ''|none) ;; *) die 'UPDATE-SCOPE: local-only runtime profile requires an explicit migration; embedded update refused' ;; esac
fi

ALL_SKILLS="$FRAMEWORK_SKILLS"
[ -z "$MANAGED_SKILLS" ] || ALL_SKILLS="$ALL_SKILLS,$MANAGED_SKILLS"
IFS=',' read -r -a SKILL_NAMES <<< "$ALL_SKILLS"
for skill in "${SKILL_NAMES[@]}"; do
  [[ "$skill" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "check-update-scope.sh: invalid skill name '$skill'"
done

declare -a CONFLICTS=()
declare -a ALLOWED=()
declare -a BOOTSTRAP=()

is_framework_skill_path() {
  local path=$1 root skill
  for root in .agents/skills .claude/skills; do
    for skill in "${SKILL_NAMES[@]}"; do
      [[ "$path" == "$root/$skill" || "$path" == "$root/$skill/"* ]] && return 0
    done
  done
  return 1
}

is_untracked_updater_bootstrap() {
  local status=$1 path=$2 root
  [[ "$status" == '??' ]] || return 1
  for root in .agents/skills .claude/skills; do
    [[ "$path" == "$root/framework-update" || "$path" == "$root/framework-update/"* ]] && return 0
  done
  return 1
}

classify() {
  local status=$1 path=$2
  if is_untracked_updater_bootstrap "$status" "$path"; then
    BOOTSTRAP+=("$status $path")
  elif is_framework_skill_path "$path"; then
    CONFLICTS+=("$status $path")
  else
    case "$path" in
      AGENTS.md|CLAUDE.md|.gitignore|docs/[0-9][0-9]-*.md)
        CONFLICTS+=("$status $path") ;;
      *)
        ALLOWED+=("$status $path") ;;
    esac
  fi
}

# Do not lose a Git status failure in a process substitution.
status_file=$(mktemp)
trap 'rm -f -- "$status_file"' EXIT
trap 'exit 130' HUP INT TERM
git status --porcelain=v1 -z --untracked-files=all > "$status_file" ||
  die 'UPDATE-SCOPE: cannot inspect worktree'
while IFS= read -r -d '' record; do
  status=${record:0:2}
  path=${record:3}
  classify "$status" "$path"

  # Porcelain v1 -z records the second path of a rename/copy as the next NUL-delimited record.
  if [[ ${status:0:1} == R || ${status:0:1} == C ]]; then
    IFS= read -r -d '' original || die 'check-update-scope.sh: malformed rename/copy status'
    classify "$status" "$original"
  fi
done < "$status_file"

if [ "${CONFLICTS[0]+set}" = set ]; then
  printf '%s\n' 'UPDATE-SCOPE: blocked; resolve or explicitly approve these update-surface changes first:' >&2
  printf '  %s\n' "${CONFLICTS[@]}" >&2
  # The block is correct but its cause is usually ordinary: say what clears it.
  copies=0
  for entry in "${CONFLICTS[@]}"; do
    if [[ "${entry:0:2}" == '??' && "${entry:3}" =~ \ [0-9]+(\.[^/\ ]+)*$ ]]; then copies=$((copies + 1)); fi
  done
  printf '%s\n' 'UPDATE-SCOPE: hint: these paths are ones the update itself writes. Commit them (an ordinary commit of your own work is enough) after review, or reconcile them without discarding unique work, then run the update again. Nothing has been changed.' >&2
  if [ "$copies" -gt 0 ]; then
    printf 'UPDATE-SCOPE: hint: %s untracked path(s) end in a space and a number, the name a sync client (iCloud, Dropbox, OneDrive) gives a conflict copy. They may be sync-conflict copies: compare and preserve unique content; do not delete based on the name.\n' "$copies" >&2
  fi
  exit 2
fi

allowed_count=0
if [ "${ALLOWED[0]+set}" = set ]; then
  allowed_count=${#ALLOWED[@]}
fi
printf 'UPDATE-SCOPE: allowed unrelated dirty paths: %s\n' "$allowed_count"
[ "$allowed_count" -eq 0 ] || printf '  %s\n' "${ALLOWED[@]}"
bootstrap_count=0
if [ "${BOOTSTRAP[0]+set}" = set ]; then
  bootstrap_count=${#BOOTSTRAP[@]}
fi
printf 'UPDATE-SCOPE: allowed untracked updater bootstrap paths: %s\n' "$bootstrap_count"
[ "$bootstrap_count" -eq 0 ] || printf '  %s\n' "${BOOTSTRAP[@]}"
