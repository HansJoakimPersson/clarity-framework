#!/usr/bin/env bash

set -euo pipefail

SKILLDIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
AUTHORITY="$SKILLDIR/scripts/authority.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

POLICY="$TEST_ROOT/00-ai-context.md"
FLOOR_POLICY="$TEST_ROOT/protected-main-context.md"
cat > "$POLICY" <<'EOF'
# AI Context

<!-- clarity-authority:start -->
mode=autonomous
human_gate=reserved-only
delegate=production.release
delegate=production-data.delete
delegate=credential.rotate
delegate=permission.change
delegate=economic.commitment
delegate=git.push.protected-main
delegate=git.merge.protected-main
delegate=mission.material-intent-change
delegate=custom.local
reserve=custom.danger
unknown_reversible=delegated
unknown_external=escalation
<!-- clarity-authority:end -->
EOF

out=$(bash "$AUTHORITY" --action git.commit --impact reversible-local --policy "$POLICY")
printf '%s\n' "$out" | grep -F 'decision=DELEGATED' >/dev/null

# Task-branch push is a non-Reserved classification; the owner synchronization mandate is a
# separate project contract and is not inferred by authority.sh from this classification.
out=$(bash "$AUTHORITY" --action git.push.task-branch --impact external-reversible --policy "$POLICY")
printf '%s\n' "$out" | grep -F 'decision=DELEGATED' >/dev/null

# A project override cannot lower the built-in protected-main floor.
cat > "$FLOOR_POLICY" <<'EOF'
# AI Context
<!-- clarity-authority:start -->
mode=autonomous
delegate=git.push.protected-main
unknown_reversible=delegated
unknown_external=escalation
<!-- clarity-authority:end -->
EOF
set +e
out=$(bash "$AUTHORITY" --action git.push.protected-main --impact external-reversible --policy "$FLOOR_POLICY")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null

set +e
out=$(bash "$AUTHORITY" --action architecture.material-change --impact architecture --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 10 ]
printf '%s\n' "$out" | grep -F 'decision=ORCHESTRATOR' >/dev/null

# A policy may delegate a normal named action but may not lower Reserved actions.
out=$(bash "$AUTHORITY" --action custom.local --impact reversible-local --policy "$POLICY")
printf '%s\n' "$out" | grep -F 'source=policy' >/dev/null
printf '%s\n' "$out" | grep -F 'decision=DELEGATED' >/dev/null
for impact in production reversible-local; do
  set +e
  out=$(bash "$AUTHORITY" --action production.release --impact "$impact" --policy "$POLICY")
  rc=$?
  set -e
  [ "$rc" -eq 20 ]
  printf '%s\n' "$out" | grep -F 'source=default' >/dev/null
  printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null
done
# Independently enumerate the built-in Reserved action floor and attempt to delegate every entry.
for action in production.deploy production.release production-data.delete credential.rotate \
  permission.change economic.commitment git.push.protected-main git.merge.protected-main \
  mission.material-intent-change; do
  rc=0
  out=$(bash "$AUTHORITY" --action "$action" --impact reversible-local --policy "$POLICY") || rc=$?
  [ "$rc" -eq 20 ]
  printf '%s\n' "$out" | grep -F 'class=reserved' >/dev/null
  printf '%s\n' "$out" | grep -F 'source=default' >/dev/null
done

# A high-consequence impact may not be hidden behind a normally Delegated name.
for impact in production irreversible credential permission economic; do
  rc=0
  out=$(bash "$AUTHORITY" --action code.edit --impact "$impact" --policy "$POLICY") || rc=$?
  [ "$rc" -eq 20 ]
  printf '%s\n' "$out" | grep -F 'class=reserved' >/dev/null
  printf '%s\n' "$out" | grep -F 'source=impact' >/dev/null
done

set +e
out=$(bash "$AUTHORITY" --action production.deploy --impact production --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null

set +e
out=$(bash "$AUTHORITY" --action custom.danger --impact reversible-local --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'source=policy' >/dev/null

out=$(bash "$AUTHORITY" --action local.unknown --impact reversible-local --policy "$POLICY")
printf '%s\n' "$out" | grep -F 'decision=DELEGATED' >/dev/null

set +e
out=$(bash "$AUTHORITY" --action external.unknown --impact external-reversible --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 10 ]
printf '%s\n' "$out" | grep -F 'decision=ORCHESTRATOR' >/dev/null

# No policy file: all three policy arrays are empty, including on Bash 3.2 with nounset.
out=$(bash "$AUTHORITY" --action git.commit --impact reversible-local --policy "$TEST_ROOT/missing.md")
printf '%s\n' "$out" | grep -F 'source=default' >/dev/null
set +e
out=$(bash "$AUTHORITY" --action production.deploy --impact production --policy "$TEST_ROOT/missing.md")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null

# Wildcard defaults must match their intended namespace (not a doubled dot).
# Test the source as well as the class so the unknown-action fallback cannot mask a bug.
for action in credential.rotate permission.change; do
  rc=0
  out=$(bash "$AUTHORITY" --action "$action" --impact reversible-local --policy "$POLICY") || rc=$?
  test "$rc" -eq 20
  printf '%s\n' "$out" | grep -F 'source=default' >/dev/null
done
for action in code.edit tests.run docs.edit git.worktree.create plan.write debug.inspect; do
  out=$(bash "$AUTHORITY" --action "$action" --impact unknown --policy "$POLICY")
  printf '%s\n' "$out" | grep -F 'class=delegated' >/dev/null
  printf '%s\n' "$out" | grep -F 'source=default' >/dev/null
done
# Prefix boundaries must not match similar unrelated names.
for action in credentialish.rotate permissionish.change; do
  out=$(bash "$AUTHORITY" --action "$action" --impact reversible-local --policy "$POLICY")
  printf '%s\n' "$out" | grep -F 'source=fallback' >/dev/null
done
# Malformed blocks must not silently delegate otherwise routine actions.
reject_policy() {
  local rc=0
  bash "$AUTHORITY" --action git.commit --impact reversible-local --policy "$TEST_ROOT/invalid.md" > "$TEST_ROOT/invalid.out" 2>&1 || rc=$?
  [ "$rc" -eq 2 ]
}
printf '%s\n' '<!-- clarity-authority:start -->' 'delegate=git.commit' > "$TEST_ROOT/invalid.md"
reject_policy
cat "$POLICY" "$POLICY" > "$TEST_ROOT/invalid.md"
reject_policy
for entry in 'unknown_external=typo' 'unknown_reversible=delegated' 'delegate=code*' 'unknown_field=delegated' 'mode=interactive'; do
  sed '/<!-- clarity-authority:end -->/d' "$POLICY" > "$TEST_ROOT/invalid.md"
  printf '%s\n' "$entry" '<!-- clarity-authority:end -->' >> "$TEST_ROOT/invalid.md"
  reject_policy
done
printf '%s\n' '<!-- clarity-authority:end -->' > "$TEST_ROOT/invalid.md"
reject_policy
# Mandatory Reserved floor applies even with malformed policy.
rc=0
out=$(bash "$AUTHORITY" --action production.release --policy "$TEST_ROOT/invalid.md") || rc=$?
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'class=reserved' >/dev/null
# A valid overlapping project rule resolves to the most restrictive class.
cat > "$TEST_ROOT/overlap.md" <<'EOF'
<!-- clarity-authority:start -->
delegate=custom.*
escalate=custom.change
reserve=custom.change
<!-- clarity-authority:end -->
EOF
rc=0
out=$(bash "$AUTHORITY" --action custom.change --policy "$TEST_ROOT/overlap.md") || rc=$?
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'source=policy' >/dev/null
printf '%s\n' 'authority-test: ok'
