#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
CHECKER="$SCRIPT_DIR/check-context-budgets.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

make_repo() {
  local name=$1
  local repo="$TEST_ROOT/$name"
  mkdir -p "$repo/agents" "$repo/templates"
  git -C "$repo" init -q
  printf '# starter\n' > "$repo/agents/generic.md"
  printf '# readme\n' > "$repo/agents/README.md"
  printf '# ai context\n' > "$repo/templates/00-ai-context.md"
  git -C "$repo" add .
  git -C "$repo" -c user.name='Clarity test' -c user.email='clarity-test@example.invalid' commit -qm initial
  printf '%s\n' "$repo"
}

ok=$(make_repo ok)
(cd "$ok" && CLARITY_MAX_AGENT_BYTES=64 CLARITY_MAX_AI_CONTEXT_BYTES=64 bash "$CHECKER" > "$TEST_ROOT/ok.out")
grep -F 'PASS  context-budget' "$TEST_ROOT/ok.out" >/dev/null

bad_agent=$(make_repo bad-agent)
awk 'BEGIN { for (i=0; i<100; i++) printf "x" }' >> "$bad_agent/agents/generic.md"
if (cd "$bad_agent" && CLARITY_MAX_AGENT_BYTES=64 CLARITY_MAX_AI_CONTEXT_BYTES=1000 bash "$CHECKER" > "$TEST_ROOT/bad-agent.out" 2>&1); then
  printf 'context-budget-test: oversized agent starter should fail\n' >&2
  exit 1
fi
grep -F 'agents/generic.md' "$TEST_ROOT/bad-agent.out" >/dev/null

bad_context=$(make_repo bad-context)
awk 'BEGIN { for (i=0; i<100; i++) printf "x" }' >> "$bad_context/templates/00-ai-context.md"
if (cd "$bad_context" && CLARITY_MAX_AGENT_BYTES=1000 CLARITY_MAX_AI_CONTEXT_BYTES=64 bash "$CHECKER" > "$TEST_ROOT/bad-context.out" 2>&1); then
  printf 'context-budget-test: oversized AI context should fail\n' >&2
  exit 1
fi
grep -F 'templates/00-ai-context.md' "$TEST_ROOT/bad-context.out" >/dev/null

# The default is a stricter unfilled-template budget, not the installed project limit.
default_context=$(make_repo default-context)
awk 'BEGIN { for (i=0; i<13000; i++) printf "x" }' >> "$default_context/templates/00-ai-context.md"
if (cd "$default_context" && unset CLARITY_MAX_AI_CONTEXT_BYTES && bash "$CHECKER" > "$TEST_ROOT/default.out" 2>&1); then
  printf 'context-budget-test: template above 12 KiB should fail by default\n' >&2
  exit 1
fi
grep -F '(max 12288)' "$TEST_ROOT/default.out" >/dev/null
(cd "$default_context" && CLARITY_MAX_AI_CONTEXT_BYTES=16384 bash "$CHECKER" > "$TEST_ROOT/override.out")

# Protect the real shipped template's consumer-facing anchors during compaction.
template="$SCRIPT_DIR/../../templates/00-ai-context.md"
for anchor in '## AI workflow' '## Where is more context?' 'agents-starter:' 'skills:' 'skill-paths:' \
  '<!-- clarity-authority:start -->' '<!-- clarity-authority:end -->' \
  'mode=autonomous' 'human_gate=reserved-only' 'unknown_reversible=delegated' \
  'unknown_external=escalation' 'local-only-skills:' '| **Framework source** |' '**Development synchronization (owner-maintained; default not authorized):**' \
  '**Build environment:**' '**Plans:**' '**Run journal:**' '**Orchestrator budget:**' \
  '**Context-pack budget:**' '**Parallelism:**' '**Dispatch watchdog:**' '**Mission Runner:**' \
  '**Default gate profile:**' '**Delegated authority:**' '**Escalate when:**' '**Reserved for a human:**' \
  '| Level | Agent / profile pool | Model | Rollout budget | Sandbox + approval | Responsibility |' \
  '| Question | Document | Canonical name |'; do
  grep -F -- "$anchor" "$template" >/dev/null || {
    printf 'context-budget-test: missing shipped template anchor: %s\n' "$anchor" >&2
    exit 1
  }
done
for field in 'status: not-authorized' 'VCS/repository/destination:' 'commit scope:' 'source refs:' \
  'evidence:' 'issue updates:' 'publish checks:' 'identity/signing:' 'owner decision:'; do
  grep -F -- "$field" "$template" >/dev/null || {
    printf 'context-budget-test: missing publication mandate field: %s\n' "$field" >&2
    exit 1
  }
done
# Validate unique structural fields, not just string presence.
for prefix in 'agents-starter:' 'skills:' 'skill-paths:' 'local-only-skills:' '<!-- clarity-authority:start -->' '<!-- clarity-authority:end -->'; do
  count=$(awk -v prefix="$prefix" 'index($0,prefix)==1 {n++} END{print n+0}' "$template")
  [ "$count" -eq 1 ] || { printf 'context-budget-test: ambiguous template field: %s\n' "$prefix" >&2; exit 1; }
done
# Human-readable mandatory floor must remain available without invoking an optional skill.
for anchor in 'production.deploy' 'production.release' 'production-data.delete' 'migration.destructive' \
  'credential.*' 'permission.*' 'economic.commitment' 'git.push.protected-main' \
  'git.merge.protected-main' 'mission.material-intent-change' \
  'production, irreversible, credential, permission or economic' \
  'Publication requires its own mandate' 'HUMAN_GATE' 'native controls bind'; do
  grep -F -- "$anchor" "$template" >/dev/null || {
    printf 'context-budget-test: missing standalone policy anchor: %s\n' "$anchor" >&2
    exit 1
  }
done
# Exercise the shipped policy using the same parser that consumes it.
authority="$SCRIPT_DIR/../../skills/project-driver/scripts/authority.sh"
bash "$authority" --action git.commit --impact reversible-local --policy "$template" | grep -F 'class=delegated' >/dev/null
expect_class() {
  local expected=$1 class=$2 action=$3 impact=$4 rc=0 classification
  classification=$(bash "$authority" --action "$action" --impact "$impact" --policy "$template") || rc=$?
  [ "$rc" -eq "$expected" ] || {
    printf 'context-budget-test: unexpected shipped-policy result for %s/%s: %s\n' "$action" "$impact" "$rc" >&2
    exit 1
  }
  printf '%s\n' "$classification" | grep -F "class=$class" >/dev/null
}
# Independent expected floor contract; do not generate these cases from classifier implementation.
for action in production.deploy production.release production-data.delete migration.destructive \
  credential.rotate permission.change economic.commitment git.push.protected-main \
  git.merge.protected-main mission.material-intent-change; do
  expect_class 20 reserved "$action" reversible-local
done
for impact in production irreversible credential permission economic; do
  expect_class 20 reserved code.edit "$impact"
done
expect_class 10 escalation custom.unknown unknown
expect_class 0 delegated custom.unknown reversible-local
# The renderer's common source owns the shared rule, not a second prose excerpt.
# Preserve independent semantic anchors and compare the entire contiguous block.
agents="$SCRIPT_DIR/../../agents"
common="$agents/source/common/authority.txt"
rule=$(cat "$common")
[ -n "$rule" ] || { printf 'context-budget-test: missing canonical starter rule\n' >&2; exit 1; }
for anchor in 'Resolve Delegated work; route Escalation to the orchestrator first.' \
  'Reserved actions require' 'explicit authority; publication requires a scoped owner mandate.' \
  'stack defaults, not Reserved floors, required checks or native controls.' \
  'Resume the existing objective: reconcile revision, work and owners;' \
  'acceptance criterion. Report outcome, evidence, blockers and next action.'; do
  grep -Fq -- "$anchor" "$common" || {
    printf 'context-budget-test: missing common authority anchor: %s\n' "$anchor" >&2
    exit 1
  }
done
rule_lines=$(awk 'END {print NR}' "$common")
for starter in "$agents"/*.md; do
  [ "$starter" != "$agents/README.md" ] || continue
  count=$(grep -cF -- '- Resolve Delegated work; route Escalation to the orchestrator first.' "$starter" || true)
  [ "$count" -eq 1 ] || { printf 'context-budget-test: duplicate/missing authority rule: %s\n' "$starter" >&2; exit 1; }
  actual=$(awk -v lines="$rule_lines" '/^- Resolve Delegated work; route Escalation to the orchestrator first\./ {remaining=lines} remaining>0 {print; remaining--}' "$starter")
  if [ "$actual" != "$rule" ]; then
    printf 'context-budget-test: common authority rule drift: %s\n' "$starter" >&2
    exit 1
  fi
done

# Keep Electron's high-risk stack boundaries present in their owning sections after compaction.
electron="$agents/electron-desktop.md"
for anchor in 'contextIsolation: true' 'nodeIntegration: false' 'sandbox: true' \
  'child_process' 'generic process-launch API' 'file paths, and shell' \
  'Do not ship a production build with Electron Developer Tools open.' \
  'Never include private signing keys, certificates, or notarisation credentials in packaged artifacts.'; do
  grep -F -- "$anchor" "$electron" >/dev/null || {
    printf 'context-budget-test: missing Electron security anchor: %s\n' "$anchor" >&2
    exit 1
  }
done
printf 'context-budget-test: ok\n'
