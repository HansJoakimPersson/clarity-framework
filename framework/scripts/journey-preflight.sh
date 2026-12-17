#!/usr/bin/env bash
# Read-only advisory routing from a separately trusted Clarity distribution.
# No project code, network, installation, permission or ownership decision is executed.
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
tool_root=$(CDPATH='' cd -- "$here/../.." && pwd -P)
die() { printf 'CLARITY BLOCKED: %s\n' "$*" >&2; exit 2; }
report() {
  printf 'journey=%s\nreason=%s\nnext_action=%s\n' "$1" "$2" "$3"
  printf '%s\n' 'advisory=true' 'trust=not-established' 'ownership=not-established' 'publication_authority=not-established' 'acceptance=not-established'
}
intent=auto
if [ "$#" -ne 0 ]; then
  [ "$#" -eq 2 ] && [ "$1" = --intent ] || die 'unexpected arguments; use --intent setup|update|diagnose|restore'
  intent=$2
  case "$intent" in setup|update|diagnose|restore) ;; *) die 'unknown journey intent';; esac
fi
printf 'intent=%s\n' "$intent"
# No recorded installation is not an invitation to install when the user requested recovery.
unmanaged() {
  case "$intent" in
    update|restore|diagnose)
      report UJ-10 no-managed-record 'Establish the existing setup and exact source; do not install or overwrite files to satisfy an update or recovery request.' ;;
    *) report "$@" ;;
  esac
}
has_content() {
  local path
  for path in ./* ./.[!.]* ./..?*; do
    [ -e "$path" ] || [ -L "$path" ] || continue
    [ "$path" = ./.git ] && continue
    return 0
  done
  return 1
}
command -v git >/dev/null || die 'Git is required for repository observations'
if ! root=$(git rev-parse --show-toplevel 2>/dev/null); then
  # A failed discovery cannot distinguish an invalid repository from no repository.
  # Never initialize automatically, even if the directory looks empty.
  # Existing content without an established Git root is adoption, not a fresh project.
  if [ -e .git ] || [ -L .git ]; then
    report review repository-discovery-failed 'Inspect the existing Git metadata and ownership; do not initialize or repair automatically.'
  elif has_content; then
    unmanaged UJ-03 existing-content-no-git 'Review existing files and repository ownership before authenticated adoption.'
  else
    unmanaged UJ-02 repository-not-established 'Review repository ownership; use authenticated bootstrap for a new AI project, or UJ-01 for documentation only.'
  fi
  exit 0
fi
root=$(CDPATH='' cd -- "$root" && pwd -P)
if [ "$root" != "$(pwd -P)" ]; then
  report review repository-root-not-selected 'Select the owning Git root before setup or continuation; never initialize a nested repository.'
  exit 0
fi
if [ "$root" = "$tool_root" ]; then
  report maintainer framework-checkout 'Follow the maintainer development guide; run the local deterministic suite before requesting hosted verification.'
  exit 0
fi
state=$(git -c core.fsmonitor=false status --porcelain --untracked-files=normal) || die 'cannot inspect worktree'
if [ -z "$state" ]; then dirty=clean; else dirty=dirty; fi
printf 'worktree=%s\n' "$dirty"
ctx=docs/00-ai-context.md
if [ -L docs ] || [ -L "$ctx" ] || { [ -e "$ctx" ] && [ ! -f "$ctx" ]; }; then
  report review unsafe-context-path 'Preserve existing paths and reconcile document ownership before bootstrap, update or continuation.'
  exit 0
fi
if [ -f "$ctx" ]; then
  # Reuse the canonical status parser; do not duplicate or execute consumer scripts.
  if ! status=$(bash "$here/clarity.sh" status 2>/dev/null); then
    report UJ-10 invalid-or-incomplete-record 'Inspect the canonical AI Context; resolve metadata or ownership conflicts before setup or update.'
    exit 0
  fi
  if printf '%s\n' "$status" | grep -Fxq 'provenance=recorded-not-authenticated'; then
    case "$intent" in
      update)
        report UJ-07 recorded-managed-update 'Independently authenticate the recorded base and owner-selected target; use framework-update for structural migration or explicit clarity update for an isolated compatible candidate.' ;;
      diagnose)
        report UJ-10 recorded-managed-diagnosis 'Run clarity doctor; authenticate the recorded source and run clarity verify --source REPO for payload and placement evidence.' ;;
      restore)
        if printf '%s\n' "$status" | grep -Eq '^profile=(hybrid|external)$'; then
          report UJ-11 recorded-local-runtime 'Stop overlapping work; authenticate the exact recorded release. Use clarity restore --source REPO for missing local-only copies, then clarity verify. Preserve differences.'
        else
          report UJ-10 no-local-only-restore-route 'Inspect drift and authenticate the recorded source. Embedded or document-only content is not automatically restored; reconcile ownership before repair.'
        fi ;;
      setup)
        report UJ-07 already-managed 'Do not bootstrap over a recorded installation; inspect its authenticated source and use the update procedure if an upgrade is intended.' ;;
      *)
        report UJ-05 managed-record-present 'Resume the existing objective; inspect revision, evidence and owners. Use UJ-04 for the next increment or UJ-07 for an explicit authenticated upgrade.' ;;
    esac
  else
    report UJ-10 legacy-or-unfilled-provenance 'Reconcile the recorded installation and independently authenticate its source before runtime verification or update.'
  fi
  exit 0
fi
# Only inspect ordinary active Markdown at the canonical document level. Do not follow
# symbolic paths, traverse archives, read hidden files, or disclose file contents.
for file in README.md AGENTS.md CLAUDE.md docs/*.md; do
  if [ -L "$file" ]; then
    report review non-regular-document 'Reconcile existing document paths and ownership before setup.'
    exit 0
  fi
  [ -f "$file" ] || continue
  rc=0
  grep -Eq '^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+|^\| \*\*Framework version\*\* \| Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' "$file" || rc=$?
  case "$rc" in
    0)
      case "$intent" in
        diagnose|restore) report UJ-10 legacy-version-marker 'Reconcile the legacy or documentation-only setup and authenticate the applicable release before repair.' ;;
        *) report UJ-07 existing-version-marker 'Inspect the existing documentation-only or legacy setup and follow the authenticated update procedure; do not bootstrap over it.' ;;
      esac
      exit 0 ;;
    1) ;;
    *) die 'cannot inspect active document marker' ;;
  esac
done
# Existing instruction/runtime names indicate a reconciliation need, not managed ownership.
for path in AGENTS.md CLAUDE.md .agents .claude; do
  if [ -e "$path" ] || [ -L "$path" ]; then
    unmanaged UJ-03 existing-instructions 'Review existing instructions, skill destinations and dirty work before authenticated adoption; preserve unique project content.'
    exit 0
  fi
done
# No HEAD plus a clean empty Git tree is the narrow new-project case. Existing content
# (including ignored content) is handled conservatively as adoption, never overwritten.
if [ "$dirty" = clean ] && ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  if ! has_content; then
    unmanaged UJ-02 empty-git-project 'Authenticate an owner-approved release and bootstrap the minimal setup; choose UJ-01 if no AI tooling is wanted.'
    exit 0
  fi
fi
unmanaged UJ-03 existing-or-unclassified-project 'Inspect existing code, documents, ownership and dirty work; use authenticated adoption only after reconciliation.'
