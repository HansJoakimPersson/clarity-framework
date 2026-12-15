#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
CHECKER="$SCRIPT_DIR/scripts/check-update-scope.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

make_repo() {
  local name=$1
  local repo="$TEST_ROOT/$name"
  mkdir -p "$repo/src" "$repo/docs" "$repo/.agents/skills/plan-driven-build"
  git -C "$repo" init -q
  git -C "$repo" config user.name 'Clarity test'
  git -C "$repo" config user.email 'clarity-test@example.invalid'
  printf 'class App {}\n' > "$repo/src/App.java"
  printf '# Scope\n' > "$repo/docs/01-vision-scope.md"
  printf '%s\n' 'tracked skill' > "$repo/.agents/skills/plan-driven-build/SKILL.md"
  git -C "$repo" add .
  git -C "$repo" commit -qm initial
  printf '%s\n' "$repo"
}

run_checker() {
  local repo=$1 managed=${2:-}
  (cd "$repo" && bash "$CHECKER" --framework-skills framework-update,plan-driven-build --managed-skills "$managed")
}

clean_repo=$(make_repo clean)
run_checker "$clean_repo" > "$TEST_ROOT/clean.out"
grep -F 'allowed unrelated dirty paths: 0' "$TEST_ROOT/clean.out" >/dev/null
grep -F 'allowed untracked updater bootstrap paths: 0' "$TEST_ROOT/clean.out" >/dev/null

source_repo=$(make_repo source-dirty)
printf '// local work\n' >> "$source_repo/src/App.java"
git -C "$source_repo" add src/App.java
run_checker "$source_repo" > "$TEST_ROOT/source.out"
grep -F 'allowed unrelated dirty paths: 1' "$TEST_ROOT/source.out" >/dev/null

bootstrap_repo=$(make_repo bootstrap)
mkdir -p "$bootstrap_repo/.agents/skills/framework-update" "$bootstrap_repo/.claude/skills/framework-update"
printf '%s\n' skill > "$bootstrap_repo/.agents/skills/framework-update/SKILL.md"
printf '%s\n' skill > "$bootstrap_repo/.claude/skills/framework-update/SKILL.md"
run_checker "$bootstrap_repo" > "$TEST_ROOT/bootstrap.out"
grep -F 'allowed untracked updater bootstrap paths: 2' "$TEST_ROOT/bootstrap.out" >/dev/null

docs_repo=$(make_repo docs-conflict)
printf '// local documentation\n' >> "$docs_repo/docs/01-vision-scope.md"
if run_checker "$docs_repo" > "$TEST_ROOT/docs.out" 2>&1; then
  printf '%s\n' 'expected docs conflict' >&2
  exit 1
fi
grep -F 'docs/01-vision-scope.md' "$TEST_ROOT/docs.out" >/dev/null
grep -F 'hint: these paths are ones the update itself writes. Commit them' "$TEST_ROOT/docs.out" >/dev/null
if grep -F 'conflict copy' "$TEST_ROOT/docs.out" >/dev/null; then
  printf '%s\n' 'an ordinary dirty document must not be called a conflict copy' >&2
  exit 1
fi

copy_repo=$(make_repo conflict-copy)
printf '%s\n' duplicate > "$copy_repo/.agents/skills/plan-driven-build/SKILL 2.md"
if run_checker "$copy_repo" > "$TEST_ROOT/copy.out" 2>&1; then
  printf '%s\n' 'expected a sync-conflict copy inside a managed skill to block' >&2
  exit 1
fi
grep -F 'hint: 1 untracked path(s) end in a space and a number' "$TEST_ROOT/copy.out" >/dev/null
grep -F 'do not delete based on the name' "$TEST_ROOT/copy.out" >/dev/null
test -f "$copy_repo/.agents/skills/plan-driven-build/SKILL 2.md"

skill_repo=$(make_repo skill-conflict)
printf '// local skill edit\n' >> "$skill_repo/.agents/skills/plan-driven-build/SKILL.md"
if run_checker "$skill_repo" > "$TEST_ROOT/skill.out" 2>&1; then
  printf '%s\n' 'expected managed skill conflict' >&2
  exit 1
fi
grep -F '.agents/skills/plan-driven-build/SKILL.md' "$TEST_ROOT/skill.out" >/dev/null

retired_repo=$(make_repo retired-skill-conflict)
mkdir -p "$retired_repo/.agents/skills/retired-skill"
printf '%s\n' 'old framework copy' > "$retired_repo/.agents/skills/retired-skill/SKILL.md"
git -C "$retired_repo" add .agents/skills/retired-skill/SKILL.md
git -C "$retired_repo" commit -qm retired
printf '// local edit\n' >> "$retired_repo/.agents/skills/retired-skill/SKILL.md"
if run_checker "$retired_repo" retired-skill > "$TEST_ROOT/retired.out" 2>&1; then
  printf '%s\n' 'expected retired managed skill conflict' >&2
  exit 1
fi
grep -F '.agents/skills/retired-skill/SKILL.md' "$TEST_ROOT/retired.out" >/dev/null

# The ordinary updater must not convert a local-only deployment silently.
local_repo=$(make_repo local-profile)
printf 'local-only-skills: plan-driven-build\n' > "$local_repo/docs/00-ai-context.md"
git -C "$local_repo" add docs/00-ai-context.md
git -C "$local_repo" commit -qm profile
if run_checker "$local_repo" > "$TEST_ROOT/profile.out" 2>&1; then
  printf '%s\n' 'expected experimental local-only profile to block embedded update' >&2
  exit 1
fi
grep -F 'embedded update refused' "$TEST_ROOT/profile.out" >/dev/null
printf 'local-only-skills: none\n' > "$local_repo/docs/00-ai-context.md"
git -C "$local_repo" add docs/00-ai-context.md
git -C "$local_repo" commit -qm embedded
run_checker "$local_repo" >/dev/null
printf 'local-only-skills: none\n' >> "$local_repo/docs/00-ai-context.md"
git -C "$local_repo" add docs/00-ai-context.md
git -C "$local_repo" commit -qm ambiguous
if run_checker "$local_repo" > "$TEST_ROOT/ambiguous.out" 2>&1; then
  echo 'ambiguous profile marker accepted' >&2; exit 1
fi
grep -F 'ambiguous local-only marker' "$TEST_ROOT/ambiguous.out" >/dev/null

printf '%s\n' 'check-update-scope-test: ok'
