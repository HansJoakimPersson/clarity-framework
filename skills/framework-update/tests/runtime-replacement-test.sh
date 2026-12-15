#!/usr/bin/env bash

set -Eeuo pipefail
trap 'rc=$?; case $- in *e*) printf "runtime fixture: unexpected failure at line %s (status %s)\n" "$LINENO" "$rc" >&2 ;; esac' ERR

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
VERIFY="$SCRIPT_DIR/scripts/verify-managed-runtime.sh"
INSPECT="$SCRIPT_DIR/scripts/inspect-project.sh"
SCOPE="$SCRIPT_DIR/scripts/check-update-scope.sh"
RENDER="$SCRIPT_DIR/scripts/render-update-commit.sh"
REPO_ROOT=$(git rev-parse --show-toplevel)
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

TARGET="$TEST_ROOT/target"
BASE="$TEST_ROOT/base"
PROJECT="$TEST_ROOT/project"
mkdir -p "$BASE/skills" "$BASE/agents" "$TARGET/skills" "$TARGET/agents" \
  "$PROJECT/.agents/skills" "$PROJECT/.claude/skills" "$PROJECT/docs/archive" "$PROJECT/src"
git -C "$PROJECT" init -q
git -C "$PROJECT" config user.name 'Clarity test'
git -C "$PROJECT" config user.email 'clarity-test@example.invalid'
printf '# Update fixture\n' > "$PROJECT/README.md"
cat > "$PROJECT/docs/00-ai-context.md" <<'EOF'
# AI Context

| **Framework version** | Clarity Framework v4.3.0 |

```text
agents-starter: generic
skills: project-driver,plan-driven-build
skill-paths: .agents/skills, .claude/skills
```

**Development synchronization (owner-maintained; default not authorized):**
`status: authorized`; `VCS/repository/destination: git/https://example.invalid/synthetic/project`;
`commit scope: coherent increments`; `source refs: refs/heads/task-sync`;
`evidence: docs/evidence/summary.md`; `issue updates: none`;
`publish checks: candidate suite; incomplete results allowed`;
`identity/signing: configured human identity`; `owner decision: synthetic fixture, 2026-01-01`.
EOF
awk '/^\*\*Development synchronization/{copy=1} copy{print} copy && /owner decision:/{exit}' \
  "$PROJECT/docs/00-ai-context.md" > "$TEST_ROOT/mandate.before"

printf '# AGENTS.md - Generic Application v1.0\n' > "$BASE/agents/generic.md"
cp "$REPO_ROOT/agents/generic.md" "$TARGET/agents/generic.md"
cp "$BASE/agents/generic.md" "$PROJECT/AGENTS.md"
printf '@AGENTS.md\n' > "$PROJECT/CLAUDE.md"
printf 'Project-specific requirement.\n\n*Clarity Framework v4.3.0*\n' > "$PROJECT/docs/02-requirements.md"
printf 'Historical evidence.\n\n*Clarity Framework v4.3.0*\n' > "$PROJECT/docs/archive/old.md"
printf 'original source\n' > "$PROJECT/src/product.txt"
printf '/.agents/skills/project-driver/SKILL 2.md\n' > "$PROJECT/.gitignore"
for runtime_root in .agents/skills .claude/skills; do
  mkdir -p "$PROJECT/$runtime_root/third-party"
  printf 'project-owned third-party skill\n' > "$PROJECT/$runtime_root/third-party/SKILL.md"
done
for skill in project-driver plan-driven-build; do
  cp -pR "$REPO_ROOT/skills/$skill" "$TARGET/skills/$skill"
  mkdir -p "$BASE/skills/$skill"
  printf 'legacy runtime for %s\n' "$skill" > "$BASE/skills/$skill/SKILL.md"
  printf 'retired framework payload\n' > "$BASE/skills/$skill/stale-v430-file.txt"
  for runtime_root in .agents/skills .claude/skills; do
    cp -pR "$BASE/skills/$skill" "$PROJECT/$runtime_root/$skill"
  done
done
git -C "$PROJECT" add .
git -C "$PROJECT" commit -qm initial
original_head=$(git -C "$PROJECT" rev-parse HEAD)
# A staged source change and a distinct unstaged change must both survive.
printf 'staged source\n' >> "$PROJECT/src/product.txt"
git -C "$PROJECT" add src/product.txt
staged_blob=$(git -C "$PROJECT" rev-parse :src/product.txt)
printf 'unstaged source\n' >> "$PROJECT/src/product.txt"
cp "$PROJECT/src/product.txt" "$TEST_ROOT/source.before"
scope() {
  (cd "$PROJECT" && bash "$SCOPE" --framework-skills project-driver,plan-driven-build --managed-skills project-driver,plan-driven-build)
}
inspect() {
  (cd "$PROJECT" && bash "$INSPECT" --target-root "$TARGET" --target-version 4.8.0 --base-root "$BASE" "$@")
}
scope > "$TEST_ROOT/scope.out"
grep -F 'allowed unrelated dirty paths: 1' "$TEST_ROOT/scope.out" >/dev/null
# Without the explicitly supplied comparison snapshot, old payload cannot be classified safe.
rc=0
inspect --base-root "" > "$TEST_ROOT/no-base.out" || rc=$?
test "$rc" -eq 3
grep -F 'DECISION unknown-base ' "$TEST_ROOT/no-base.out" >/dev/null
# Ignored conflict-looking content is absent from ordinary git status, but not from inspection.
printf 'unique user content\n' > "$PROJECT/.agents/skills/project-driver/SKILL 2.md"
scope >/dev/null
rc=0
inspect > "$TEST_ROOT/drift.out" || rc=$?
test "$rc" -eq 3
grep -F 'DECISION local-edit .agents/skills/project-driver/SKILL 2.md' "$TEST_ROOT/drift.out" >/dev/null
test "$(cat "$PROJECT/.agents/skills/project-driver/SKILL 2.md")" = 'unique user content'
# Explicit fixture-only cleanup; not a recommendation to remove a user's conflict copy.
rm "$PROJECT/.agents/skills/project-driver/SKILL 2.md"
inspect > "$TEST_ROOT/inspect.out"
grep -F 'decisions=0' "$TEST_ROOT/inspect.out" >/dev/null
test "$(git -C "$PROJECT" rev-parse HEAD)" = "$original_head"
# The base here is an inert synthetic snapshot, not an authenticated release. The separate
# verify-release-source suite exercises real synthetic OpenPGP pins. After the above checks,
# model the documented replacement in this disposable consumer, not a live bootstrap agent.
for skill in project-driver plan-driven-build; do
  for runtime_root in .agents/skills .claude/skills; do
    rm -rf -- "${PROJECT:?}/$runtime_root/$skill"
    cp -pR "$TARGET/skills/$skill" "$PROJECT/$runtime_root/$skill"
  done
done

(
  cd "$PROJECT"
  bash "$VERIFY"     --target-root "$TARGET"     --managed-skills project-driver,plan-driven-build     --smoke yes
) > "$TEST_ROOT/verify.out"

grep -F 'RUNTIME-VERIFY: ok managed_skills=project-driver,plan-driven-build smoke=yes' "$TEST_ROOT/verify.out" >/dev/null
for runtime_root in .agents/skills .claude/skills; do
  test -f "$PROJECT/$runtime_root/project-driver/prompts/mission-completion-audit.txt"
  test -f "$PROJECT/$runtime_root/project-driver/scripts/mission-runner.sh"
  test -f "$PROJECT/$runtime_root/plan-driven-build/dispatch.sh"
  test ! -e "$PROJECT/$runtime_root/project-driver/stale-v430-file.txt"
  test ! -e "$PROJECT/$runtime_root/plan-driven-build/stale-v430-file.txt"
done

# Complete the update using the documented metadata changes and actual commit renderer.
cp "$TARGET/agents/generic.md" "$PROJECT/AGENTS.md"
for doc in 00-ai-context.md 02-requirements.md; do
  sed 's/Clarity Framework v4\.3\.0/Clarity Framework v4.8.0/g' "$PROJECT/docs/$doc" > "$TEST_ROOT/stamp"
  cat "$TEST_ROOT/stamp" > "$PROJECT/docs/$doc"
done
(
  cd "$PROJECT"
  bash "$RENDER" --version 4.8.0 --path AGENTS.md \
    --path .agents/skills/project-driver --path .claude/skills/project-driver \
    --path .agents/skills/plan-driven-build --path .claude/skills/plan-driven-build > "$TEST_ROOT/commit.sh"
  bash -n "$TEST_ROOT/commit.sh"
  bash "$TEST_ROOT/commit.sh"
)
git -C "$PROJECT" diff --cached --name-only > "$TEST_ROOT/staged.after"
test "$(cat "$TEST_ROOT/staged.after")" = src/product.txt
test "$(git -C "$PROJECT" rev-parse :src/product.txt)" = "$staged_blob"
cmp "$TEST_ROOT/source.before" "$PROJECT/src/product.txt"
git -C "$PROJECT" diff --name-only HEAD^ HEAD > "$TEST_ROOT/committed"
for path in src docs/archive .gitignore .agents/skills/third-party .claude/skills/third-party; do
  if grep -F "$path" "$TEST_ROOT/committed" >/dev/null; then
    printf 'runtime fixture: unrelated path committed: %s\n' "$path" >&2; exit 1
  fi
done
grep -Fx 'Project-specific requirement.' "$PROJECT/docs/02-requirements.md" >/dev/null
grep -Fx '*Clarity Framework v4.8.0*' "$PROJECT/docs/02-requirements.md" >/dev/null
grep -Fx '*Clarity Framework v4.3.0*' "$PROJECT/docs/archive/old.md" >/dev/null
awk '/^\*\*Development synchronization/{copy=1} copy{print} copy && /owner decision:/{exit}' \
  "$PROJECT/docs/00-ai-context.md" > "$TEST_ROOT/mandate.after"
cmp "$TEST_ROOT/mandate.before" "$TEST_ROOT/mandate.after"
for mandate_field in \
  'status: authorized' \
  'VCS/repository/destination: git/https://example.invalid/synthetic/project' \
  'commit scope: coherent increments' \
  'source refs: refs/heads/task-sync' \
  'evidence: docs/evidence/summary.md' \
  'issue updates: none' \
  'publish checks: candidate suite; incomplete results allowed' \
  'identity/signing: configured human identity' \
  'owner decision: synthetic fixture, 2026-01-01'; do
  grep -F "$mandate_field" "$PROJECT/docs/00-ai-context.md" >/dev/null || {
    printf 'runtime fixture: update lost mandate field: %s\n' "$mandate_field" >&2
    exit 1
  }
done
for runtime_root in .agents/skills .claude/skills; do
  test "$(cat "$PROJECT/$runtime_root/third-party/SKILL.md")" = 'project-owned third-party skill'
done
# A fresh checkout contains the complete Embedded payload, independent of the original workspace.
git clone -q "$PROJECT" "$TEST_ROOT/reopened"
(cd "$TEST_ROOT/reopened" && bash "$VERIFY" --target-root "$TARGET" --managed-skills project-driver,plan-driven-build --smoke no)
test -z "$(git -C "$TEST_ROOT/reopened" status --porcelain --untracked-files=all)"
printf '%s\n' 'runtime-replacement-test: ok (inspection, scoped replacement, installed smoke, isolated commit and fresh checkout)'
