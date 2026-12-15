#!/usr/bin/env bash
# Canonical local/CI deterministic checks. Does not launch AI clients or publish changes.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
passed=0
failed=0
skipped=0
evidence=''
lab=''
if [ "$#" -ne 0 ]; then
  [ "$#" -eq 2 ] && [ "$1" = --evidence ] || { echo 'usage: verify-local.sh [--evidence NEW_ABSOLUTE_FILE]' >&2; exit 2; }
  case "$2" in /*) ;; *) echo 'evidence must be an absolute path outside the repository' >&2; exit 2 ;; esac
  parent=$(CDPATH='' cd -- "$(dirname -- "$2")" && pwd -P)
  evidence="$parent/$(basename -- "$2")"
  root=$(pwd -P)
  case "$evidence" in "$root"|"$root/"*) echo 'evidence must be outside the repository' >&2; exit 2 ;; esac
  [ ! -e "$evidence" ] && [ ! -L "$evidence" ] || { echo 'evidence path must not exist' >&2; exit 2; }
  command -v jq >/dev/null || { echo 'jq required for evidence output' >&2; exit 2; }
  export GIT_NO_REPLACE_OBJECTS=1
  revision=$(git rev-parse --verify HEAD)
  before=$(git status --porcelain --untracked-files=all)
  [ -z "$before" ] || { echo 'revision-bound evidence requires a clean checkout' >&2; exit 2; }
  umask 077
  lab=$(mktemp -d)
  trap 'rm -rf -- "$lab"' EXIT
  trap 'exit 130' HUP INT TERM
  started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  : > "$lab/checks.jsonl"
fi
check() {
  printf '\nCHECK %s\n' "$*"
  local outcome
  if "$@"; then
    if [ "$*" = 'bash framework/scripts/lint-shell.sh' ] && ! command -v shellcheck >/dev/null 2>&1; then
      outcome=skip; skipped=$((skipped + 1))
    else outcome=pass; passed=$((passed + 1)); fi
  else outcome=fail; failed=$((failed + 1)); fi
  if [ -n "$evidence" ]; then
    jq -cn --arg command "$*" --arg outcome "$outcome" '{command:$command,outcome:$outcome}' >> "$lab/checks.jsonl"
  fi
}
check sh skills/plan-driven-build/tests/dispatch-test.sh
check sh skills/plan-driven-build/tests/context-pack-test.sh
check sh skills/plan-driven-build/tests/tools-test.sh
check bash skills/project-driver/tests/authority-test.sh
check sh skills/project-driver/tests/select-workflow-test.sh
check bash skills/project-driver/tests/mission-control-test.sh
check bash skills/project-driver/tests/mission-runner-test.sh
check bash skills/framework-update/tests/check-update-scope-test.sh
check bash skills/framework-update/tests/inspect-project-test.sh
check bash skills/framework-update/tests/verify-managed-runtime-test.sh
check bash skills/framework-update/tests/runtime-replacement-test.sh
check bash skills/framework-update/tests/render-update-commit-test.sh
check bash framework/scripts/tests/check-version-consistency-test.sh
check bash framework/scripts/check-version-consistency.sh --candidate
check bash framework/scripts/tests/verify-release-source-test.sh
check bash framework/scripts/tests/check-context-budgets-test.sh
check bash framework/scripts/check-context-budgets.sh
check bash framework/scripts/tests/check-skill-snippets-test.sh
check bash framework/scripts/check-skill-snippets.sh
check bash framework/scripts/tests/lint-shell-test.sh
check bash framework/scripts/lint-shell.sh
check bash framework/scripts/tests/sync-local-test.sh
check cmp templates/plan.md skills/plan-driven-build/plan-template.md
check bash framework/scripts/tests/clarity-cli-test.sh
check bash framework/acceptance/proportional-workflow/benchmark-test.sh
check bash framework/scripts/tests/continuity-test.sh
printf '\nVERIFY passed_commands=%s failed_commands=%s skipped_commands=%s\n' "$passed" "$failed" "$skipped"
if [ -n "$evidence" ]; then
  source_state=unchanged
  after=$(git status --porcelain --untracked-files=all)
  if [ "$(git rev-parse HEAD)" != "$revision" ] || [ -n "$after" ]; then source_state=changed; fi
  finished=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  jq -n --slurpfile checks "$lab/checks.jsonl" --arg revision "$revision" \
    --arg platform "$(uname -s)-$(uname -m)" --arg source_state "$source_state" \
    --arg started "$started" --arg finished "$finished" --argjson passed "$passed" \
    --argjson failed "$failed" --argjson skipped "$skipped" \
    '{schema:1,kind:"framework-deterministic",revision:$revision,platform:$platform,
      source_state:$source_state,started_at:$started,finished_at:$finished,
      passed:$passed,failed:$failed,skipped:$skipped,checks:$checks,
      outcome:(if $source_state=="changed" then "source-changed" elif $failed>0 then "fail"
        elif $skipped>0 then "partial" else "pass" end),
      limitation:"Self-reported local deterministic checks; clean tracked/unignored state before and after only. Not independent acceptance or publication evidence."}' > "$lab/evidence.json"
  (set -C; cat "$lab/evidence.json" > "$evidence") || { echo 'cannot create evidence without overwriting' >&2; exit 2; }
  printf 'VERIFY evidence=%s\n' "$evidence"
  [ "$source_state" = unchanged ] || exit 2
fi
[ "$failed" -eq 0 ]
