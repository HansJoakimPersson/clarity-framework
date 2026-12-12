#!/usr/bin/env bash

# Render a safe, copyable commit block for the exact paths changed by framework-update.
# Active standard docs with a Clarity version marker are included automatically so legacy updater
# procedures that render before stamping cannot leave version-only edits outside the update commit.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

VERSION=''
declare -a UPDATE_PATHS=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:-}"; shift 2 ;;
    --path) UPDATE_PATHS+=("${2:-}"); shift 2 ;;
    *) die "render-update-commit.sh: unknown argument '$1'" ;;
  esac
done

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die 'render-update-commit.sh: --version must be X.Y.Z'
[ "${#UPDATE_PATHS[@]}" -gt 0 ] || die 'render-update-commit.sh: provide at least one --path'

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) ||
  die 'render-update-commit.sh: run from a Git repository'
cd -- "$ROOT"

contains_path() {
  local want=$1 existing
  for existing in "${UPDATE_PATHS[@]}"; do
    [ "$existing" = "$want" ] && return 0
  done
  return 1
}

for path in "${UPDATE_PATHS[@]}"; do
  [ -n "$path" ] || die 'render-update-commit.sh: path may not be empty'
  [[ "$path" != /* && "$path" != *$'\n'* && "$path" != *$'\r'* &&
     "$path" != :* && "$path" != */ && "$path" != *//* ]] ||
    die "render-update-commit.sh: path must be a relative project path: '$path'"
  case "/$path/" in */../*|*/./*|*/.git/*) die 'render-update-commit.sh: invalid path component' ;; esac
  case "$path" in
    AGENTS.md|CLAUDE.md|.gitignore|docs/*.md)
      case "$path" in docs/archive/*) die 'render-update-commit.sh: archive is outside update scope' ;; esac
      ;;
    .agents/skills/*|.claude/skills/*)
      skill_name=${path#*/skills/}
      [[ "$skill_name" =~ ^[a-z0-9][a-z0-9-]*$ ]] ||
        die 'render-update-commit.sh: supply an exact managed skill directory, not a wildcard or broad root'
      ;;
    *) die 'render-update-commit.sh: path outside framework update surface' ;;
  esac
done

# All tracked active standard docs carrying a Clarity marker will be stamped during an upgrade.
# Include them even if they are still clean at render time. Do not traverse docs/archive/.
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
rc=0
git grep -lzE 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' -- 'docs/[0-9][0-9]-*.md' > "$scratch/markers" || rc=$?
[ "$rc" -le 1 ] || die 'render-update-commit.sh: cannot inspect version markers'
while IFS= read -r -d '' marker_path; do
  case "$marker_path" in docs/*/*|*$'\n'*|*$'\r'*) die 'render-update-commit.sh: ambiguous active document path' ;; esac
  contains_path "$marker_path" || UPDATE_PATHS+=("$marker_path")
done < "$scratch/markers"

printf '%s\n' 'set -e' 'cd -- "$(git rev-parse --show-toplevel)"' 'UPDATE_PATHS=('
for path in "${UPDATE_PATHS[@]}"; do
  printf '  %q\n' "$path"
done
printf '%s\n\n' ')'
printf '%s\n' 'git --literal-pathspecs add -- "${UPDATE_PATHS[@]}"'
printf '%s\n' 'git --literal-pathspecs diff --cached --name-only -- "${UPDATE_PATHS[@]}"'
printf 'git --literal-pathspecs commit --only -m "[minor] Update Clarity Framework to v%s" -- "${UPDATE_PATHS[@]}"\n' \
  "$VERSION"
