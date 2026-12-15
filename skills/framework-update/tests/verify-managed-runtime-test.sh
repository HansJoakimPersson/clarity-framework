#!/usr/bin/env bash

set -Eeuo pipefail
trap 'rc=$?; case $- in *e*) printf "runtime fixture: unexpected failure at line %s (status %s)\n" "$LINENO" "$rc" >&2 ;; esac' ERR

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
VERIFY="$SCRIPT_DIR/scripts/verify-managed-runtime.sh"
REPO_ROOT=$(git rev-parse --show-toplevel)
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

TARGET="$TEST_ROOT/target"
PROJECT="$TEST_ROOT/project"
mkdir -p "$TARGET/skills" "$PROJECT/.agents/skills" "$PROJECT/.claude/skills"
git -C "$PROJECT" init -q
git -C "$PROJECT" config user.name 'Clarity test'
git -C "$PROJECT" config user.email 'clarity-test@example.invalid'
printf '# Runtime verification fixture\n' > "$PROJECT/README.md"
git -C "$PROJECT" add README.md
git -C "$PROJECT" commit -qm initial

for skill in project-driver plan-driven-build; do
  cp -R "$REPO_ROOT/skills/$skill" "$TARGET/skills/$skill"
  cp -R "$REPO_ROOT/skills/$skill" "$PROJECT/.agents/skills/$skill"
  cp -R "$REPO_ROOT/skills/$skill" "$PROJECT/.claude/skills/$skill"
done

# No managed skills is a valid no-op, including on Bash 3.2 with nounset.
(
  cd "$PROJECT"
  bash "$VERIFY" --target-root "$TARGET" --managed-skills '' --smoke no
) > "$TEST_ROOT/none.out"
grep -F 'RUNTIME-VERIFY: ok managed_skills=none smoke=no' "$TEST_ROOT/none.out" >/dev/null

# Exact copied managed runtimes, including nested prompts/scripts, must verify and run their smoke tests.
if (
  cd "$PROJECT"
  bash "$VERIFY"     --target-root "$TARGET"     --managed-skills project-driver,plan-driven-build     --smoke yes
) > "$TEST_ROOT/ok.out" 2> "$TEST_ROOT/ok.err"; then
  :
else
  rc=$?
  printf 'runtime fixture: full managed-runtime smoke verification failed (status %s)\n' "$rc" >&2
  cat "$TEST_ROOT/ok.out" "$TEST_ROOT/ok.err" >&2
  exit "$rc"
fi
grep -F 'RUNTIME-VERIFY: ok managed_skills=project-driver,plan-driven-build smoke=yes' "$TEST_ROOT/ok.out" >/dev/null

# Omitting a newly shipped nested runtime file must fail even if SKILL.md itself exists.
rm "$PROJECT/.claude/skills/project-driver/prompts/mission-completion-audit.txt"
set +e
(
  cd "$PROJECT"
  bash "$VERIFY"     --target-root "$TARGET"     --managed-skills project-driver,plan-driven-build     --smoke no
) > "$TEST_ROOT/missing.out" 2>&1
rc=$?
set -e
test "$rc" -eq 2
grep -E 'differs from target release|payload missing' "$TEST_ROOT/missing.out" >/dev/null
cp "$TARGET/skills/project-driver/prompts/mission-completion-audit.txt"   "$PROJECT/.claude/skills/project-driver/prompts/mission-completion-audit.txt"


# An exact runtime copy still fails if any managed nested file is ignored by Git.
printf '%s\n' '/.claude/skills/project-driver/prompts/mission-completion-audit.txt' > "$PROJECT/.gitignore"
set +e
(
  cd "$PROJECT"
  bash "$VERIFY"     --target-root "$TARGET"     --managed-skills project-driver,plan-driven-build     --smoke no
) > "$TEST_ROOT/ignored.out" 2>&1
rc=$?
set -e
test "$rc" -eq 2
grep -F 'managed runtime file is ignored by Git: .claude/skills/project-driver/prompts/mission-completion-audit.txt' "$TEST_ROOT/ignored.out" >/dev/null
rm "$PROJECT/.gitignore"

# Project-driver can be managed without plan-driven-build: only selected dispatch forms need it.
rm -rf "$PROJECT/.agents/skills/plan-driven-build" "$PROJECT/.claude/skills/plan-driven-build"
(
  cd "$PROJECT"
  bash "$VERIFY" --target-root "$TARGET" --managed-skills project-driver --smoke yes
) > "$TEST_ROOT/driver-only.out"
grep -F 'RUNTIME-VERIFY: ok managed_skills=project-driver smoke=yes' "$TEST_ROOT/driver-only.out" >/dev/null
cp -R "$TARGET/skills/plan-driven-build" "$PROJECT/.agents/skills/plan-driven-build"
cp -R "$TARGET/skills/plan-driven-build" "$PROJECT/.claude/skills/plan-driven-build"

verify_plan_only() {
  (
    cd "$PROJECT"
    bash "$VERIFY" --target-root "$TARGET" --managed-skills plan-driven-build --smoke no
  )
}

# plan-driven-build is verified on its own, not only as a project-driver dependency.
verify_plan_only > "$TEST_ROOT/plan-only.out"
grep -F 'RUNTIME-VERIFY: ok managed_skills=plan-driven-build smoke=no' "$TEST_ROOT/plan-only.out" >/dev/null

# Representative Embedded consumers select their own starter and only their declared skills.
make_consumer_profile() {
  local name=$1 starter=$2 skills=$3 project="$TEST_ROOT/profile-$1" skill
  mkdir -p "$project/docs" "$project/.agents/skills" "$project/.claude/skills"
  git -C "$project" init -q
  git -C "$project" config user.name 'Clarity test'
  git -C "$project" config user.email 'clarity-test@example.invalid'
  if [ "$starter" = none ]; then
    test ! -e "$project/AGENTS.md" && test ! -e "$project/CLAUDE.md"
  else
    cp "$REPO_ROOT/agents/$starter.md" "$project/AGENTS.md"
    printf '@AGENTS.md\n' > "$project/CLAUDE.md"
  fi
  cat > "$project/docs/00-ai-context.md" <<EOF
# AI Context

| **Framework version** | Clarity Framework v4.8.0 |

\`\`\`text
agents-starter: $starter
skills: $skills
skill-paths: .agents/skills, .claude/skills
\`\`\`
EOF
  for skill in ${skills//,/ }; do
    [ -n "$skill" ] || continue
    cp -R "$TARGET/skills/$skill" "$project/.agents/skills/$skill"
    cp -R "$TARGET/skills/$skill" "$project/.claude/skills/$skill"
  done
  git -C "$project" add .
  git -C "$project" commit -qm "synthetic $name consumer"
  (
    cd "$project"
    bash "$VERIFY" --target-root "$TARGET" --managed-skills "$skills" --smoke no
  ) > "$TEST_ROOT/profile-$name.out"
  grep -F "RUNTIME-VERIFY: ok managed_skills=${skills:-none} smoke=no" \
    "$TEST_ROOT/profile-$name.out" >/dev/null
  if [ "$starter" = none ]; then
    test ! -e "$project/AGENTS.md" && test ! -e "$project/CLAUDE.md"
  else
    cmp "$REPO_ROOT/agents/$starter.md" "$project/AGENTS.md"
    test "$(cat "$project/CLAUDE.md")" = '@AGENTS.md'
  fi
}
make_consumer_profile documentation none ''
make_consumer_profile java java-application project-driver,plan-driven-build
make_consumer_profile zotero zotero-plugin project-driver

# Finder metadata is not a difference.
: > "$PROJECT/.agents/skills/plan-driven-build/.DS_Store"
verify_plan_only > /dev/null
rm "$PROJECT/.agents/skills/plan-driven-build/.DS_Store"

# Sync-conflict copies are differences, and the message says what they are.
# Several matches must still produce the diagnostic when pipefail is enabled.
cp "$PROJECT/.agents/skills/plan-driven-build/SKILL.md" "$PROJECT/.agents/skills/plan-driven-build/SKILL 2.md"
cp "$PROJECT/.agents/skills/plan-driven-build/SKILL.md" "$PROJECT/.agents/skills/plan-driven-build/SKILL 3.md"
if verify_plan_only > "$TEST_ROOT/copy.out" 2>&1; then
  printf '%s\n' 'expected a sync-conflict copy to fail verification' >&2
  exit 1
fi
grep -F 'sync-conflict copy' "$TEST_ROOT/copy.out" >/dev/null
grep -F 'preserve unique content' "$TEST_ROOT/copy.out" >/dev/null
rm "$PROJECT/.agents/skills/plan-driven-build/SKILL 2.md" "$PROJECT/.agents/skills/plan-driven-build/SKILL 3.md"

# A release whose payload lacks a required file fails even when both copies match it exactly.
for root in "$TARGET/skills" "$PROJECT/.agents/skills" "$PROJECT/.claude/skills"; do
  rm "$root/plan-driven-build/evidence.sh"
done
if verify_plan_only > "$TEST_ROOT/payload.out" 2>&1; then
  printf '%s\n' 'expected a missing plan-driven-build payload file to fail' >&2
  exit 1
fi
grep -F 'plan-driven-build payload missing: .agents/skills/plan-driven-build/evidence.sh' "$TEST_ROOT/payload.out" >/dev/null
for root in "$TARGET/skills" "$PROJECT/.agents/skills" "$PROJECT/.claude/skills"; do
  cp "$REPO_ROOT/skills/plan-driven-build/evidence.sh" "$root/plan-driven-build/evidence.sh"
done

# dispatch.sh is run by path: a copy that lost its mode is caught here, not at the first dispatch.
for root in "$TARGET/skills" "$PROJECT/.agents/skills" "$PROJECT/.claude/skills"; do
  chmod -x "$root/plan-driven-build/dispatch.sh"
done
if verify_plan_only > "$TEST_ROOT/mode.out" 2>&1; then
  printf '%s\n' 'expected a non-executable dispatch.sh to fail' >&2
  exit 1
fi
grep -F 'not executable: .agents/skills/plan-driven-build/dispatch.sh' "$TEST_ROOT/mode.out" >/dev/null

# Local-only and hybrid placement is experimental; use a separate consumer fixture.
HYBRID="$TEST_ROOT/hybrid"
mkdir -p "$HYBRID" "$TARGET/skills/local-demo" "$TARGET/skills/embedded-demo"
printf 'local skill\n' > "$TARGET/skills/local-demo/SKILL.md"
mkdir -p "$TARGET/skills/local-demo/nested"
printf 'nested payload\n' > "$TARGET/skills/local-demo/nested/resource.txt"
printf 'embedded skill\n' > "$TARGET/skills/embedded-demo/SKILL.md"
git -C "$HYBRID" init -q
git -C "$HYBRID" config user.name Fixture
git -C "$HYBRID" config user.email fixture@example.invalid
for runtime_root in .agents/skills .claude/skills; do
  mkdir -p "$HYBRID/$runtime_root/third-party"
  cp -R "$TARGET/skills/embedded-demo" "$HYBRID/$runtime_root/embedded-demo"
  printf 'project-owned\n' > "$HYBRID/$runtime_root/third-party/SKILL.md"
done
printf '/.agents/skills/local-demo/\n/.claude/skills/local-demo/\n' > "$HYBRID/.gitignore"
git -C "$HYBRID" add .
git -C "$HYBRID" commit -qm fixture
hybrid() {
  (cd "$HYBRID" && bash "$VERIFY" --target-root "$TARGET" \
    --managed-skills embedded-demo,local-demo --local-only-skills local-demo --smoke no "$@")
}
if hybrid > "$TEST_ROOT/local-missing.out" 2>&1; then echo 'missing local runtime passed' >&2; exit 1; fi
grep -F 'missing installed skill' "$TEST_ROOT/local-missing.out" >/dev/null
# A missing ignore rule blocks the entire preflight before either copy is created.
printf '/.agents/skills/local-demo/\n' > "$HYBRID/.gitignore"
if hybrid --materialize-missing-local yes > "$TEST_ROOT/local-ignore.out" 2>&1; then echo 'missing ignore rule passed' >&2; exit 1; fi
grep -F 'local-only directory not ignored' "$TEST_ROOT/local-ignore.out" >/dev/null
test ! -e "$HYBRID/.agents/skills/local-demo"
test ! -e "$HYBRID/.claude/skills/local-demo"
git -C "$HYBRID" checkout -- .gitignore
# Simulate a copy that writes a partial staging file and then fails. No installed path
# or staging directory may remain; a fresh retry must succeed without deleting user data.
mkdir -p "$TEST_ROOT/fake-bin"
cat > "$TEST_ROOT/fake-bin/cp" <<'COPYFAIL'
#!/bin/sh
for last do :; done
printf 'partial\n' > "$last/partial"
exit 1
COPYFAIL
chmod +x "$TEST_ROOT/fake-bin/cp"
if PATH="$TEST_ROOT/fake-bin:$PATH" hybrid --materialize-missing-local yes > "$TEST_ROOT/copy-failure.out" 2>&1; then
  echo 'failed copy unexpectedly passed' >&2; exit 1
fi
grep -F 'copy failed before installation' "$TEST_ROOT/copy-failure.out" >/dev/null
test ! -e "$HYBRID/.agents/skills/local-demo"
test ! -e "$HYBRID/.claude/skills/local-demo"
test -z "$(find "$HYBRID" -name '.clarity-stage.*' -print)"
hybrid --materialize-missing-local yes > "$TEST_ROOT/hybrid.out"
grep -F 'local_only_skills=local-demo' "$TEST_ROOT/hybrid.out" >/dev/null
hybrid >/dev/null
test -z "$(git -C "$HYBRID" status --porcelain --untracked-files=all)"
for runtime_root in .agents/skills .claude/skills; do
  test "$(cat "$HYBRID/$runtime_root/third-party/SKILL.md")" = project-owned
  test "$(cat "$HYBRID/$runtime_root/local-demo/nested/resource.txt")" = 'nested payload'
done
# Fresh materialization is idempotent and cannot overwrite a modified copy.
hybrid --materialize-missing-local yes >/dev/null
printf 'unique local edit\n' > "$HYBRID/.agents/skills/local-demo/SKILL.md"
if hybrid --materialize-missing-local yes > "$TEST_ROOT/local-drift.out" 2>&1; then echo 'modified local runtime passed' >&2; exit 1; fi
test "$(cat "$HYBRID/.agents/skills/local-demo/SKILL.md")" = 'unique local edit'
cp "$TARGET/skills/local-demo/SKILL.md" "$HYBRID/.agents/skills/local-demo/SKILL.md"
git -C "$HYBRID" add -f .agents/skills/local-demo/SKILL.md
if hybrid > "$TEST_ROOT/local-tracked.out" 2>&1; then echo 'tracked local runtime passed' >&2; exit 1; fi
grep -F 'tracked in index' "$TEST_ROOT/local-tracked.out" >/dev/null
git -C "$HYBRID" reset -q HEAD -- .agents/skills/local-demo/SKILL.md
# External profile: all selected runtime skills local-only (no embedded subset).
(cd "$HYBRID" && bash "$VERIFY" --target-root "$TARGET" --managed-skills local-demo \
  --local-only-skills local-demo --smoke no) >/dev/null
if (cd "$HYBRID" && bash "$VERIFY" --target-root "$TARGET" --managed-skills local-demo \
  --local-only-skills third-party --smoke no) > "$TEST_ROOT/local-scope.out" 2>&1; then echo 'undeclared local skill passed' >&2; exit 1; fi
grep -F 'not declared managed' "$TEST_ROOT/local-scope.out" >/dev/null
mv "$HYBRID/.agents/skills/local-demo" "$TEST_ROOT/local-saved"
ln -s "$TEST_ROOT/local-saved" "$HYBRID/.agents/skills/local-demo"
if hybrid > "$TEST_ROOT/local-link.out" 2>&1; then echo 'symlink local runtime passed' >&2; exit 1; fi
grep -F 'symlink in runtime path' "$TEST_ROOT/local-link.out" >/dev/null
# Restore the fixture, then check embedded payload mode and link drift, too.
rm "$HYBRID/.agents/skills/local-demo"
mv "$TEST_ROOT/local-saved" "$HYBRID/.agents/skills/local-demo"
chmod +x "$HYBRID/.agents/skills/embedded-demo/SKILL.md"
if hybrid > "$TEST_ROOT/embedded-mode.out" 2>&1; then echo 'embedded mode drift passed' >&2; exit 1; fi
grep -F 'unexpected executable bit' "$TEST_ROOT/embedded-mode.out" >/dev/null
chmod -x "$HYBRID/.agents/skills/embedded-demo/SKILL.md"
mv "$HYBRID/.agents/skills/embedded-demo/SKILL.md" "$TEST_ROOT/embedded-saved"
ln -s "$TEST_ROOT/embedded-saved" "$HYBRID/.agents/skills/embedded-demo/SKILL.md"
if hybrid > "$TEST_ROOT/embedded-link.out" 2>&1; then echo 'embedded payload symlink passed' >&2; exit 1; fi
grep -F 'non-regular payload' "$TEST_ROOT/embedded-link.out" >/dev/null
rm "$HYBRID/.agents/skills/embedded-demo/SKILL.md"
mv "$TEST_ROOT/embedded-saved" "$HYBRID/.agents/skills/embedded-demo/SKILL.md"
hybrid >/dev/null
# Check ignore rules even for already tracked Embedded payload.
printf '/.agents/skills/embedded-demo/SKILL.md\n' >> "$HYBRID/.gitignore"
if hybrid > "$TEST_ROOT/tracked-ignore.out" 2>&1; then echo 'tracked but ignored runtime passed' >&2; exit 1; fi
grep -F 'managed runtime file is ignored by Git' "$TEST_ROOT/tracked-ignore.out" >/dev/null
git -C "$HYBRID" restore -- .gitignore
# Force producer failures independently of platform permissions.
real_find=$(command -v find)
real_git=$(command -v git)
export real_find real_git
mkdir -p "$TEST_ROOT/failing-producer"
cat > "$TEST_ROOT/failing-producer/find" <<'FINDFAIL'
#!/bin/sh
for arg do [ "$arg" != -print0 ] || exit 7; done
exec "$real_find" "$@"
FINDFAIL
chmod +x "$TEST_ROOT/failing-producer/find"
if PATH="$TEST_ROOT/failing-producer:$PATH" hybrid > "$TEST_ROOT/find-failed.out" 2>&1; then echo 'failed traversal passed' >&2; exit 1; fi
grep -F 'cannot enumerate payload' "$TEST_ROOT/find-failed.out" >/dev/null
rm "$TEST_ROOT/failing-producer/find"
cat > "$TEST_ROOT/failing-producer/git" <<'GITFAIL'
#!/bin/sh
[ "$1" != check-ignore ] || exit 128
exec "$real_git" "$@"
GITFAIL
chmod +x "$TEST_ROOT/failing-producer/git"
if PATH="$TEST_ROOT/failing-producer:$PATH" hybrid > "$TEST_ROOT/git-failed.out" 2>&1; then echo 'failed ignore check passed' >&2; exit 1; fi
grep -F 'cannot determine Git ignore status' "$TEST_ROOT/git-failed.out" >/dev/null
hybrid >/dev/null
printf '%s\n' 'PASS local-only materialization: hybrid, local-only, ignored, untracked, no overwrite, name scope, failed-copy recovery, modes and links'
printf '%s\n' 'verify-managed-runtime-test: ok'
