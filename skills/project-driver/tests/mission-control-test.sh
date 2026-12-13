#!/usr/bin/env bash

set -Eeuo pipefail
trap 'rc=$?; case $- in *e*) printf "mission-control-test: unexpected failure at line %s (status %s)\n" "$LINENO" "$rc" >&2 ;; esac' ERR

SKILLDIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
MISSION="$SKILLDIR/scripts/mission-control.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

export CLARITY_MISSION_DIR="$TEST_ROOT/mission"
POLICY="$TEST_ROOT/00-ai-context.md"
cat > "$POLICY" <<'EOF'
# AI Context

<!-- clarity-authority:start -->
mode=autonomous
human_gate=reserved-only
unknown_reversible=delegated
unknown_external=escalation
<!-- clarity-authority:end -->
EOF

out=$(bash "$MISSION" start --goal 'Build the whole app' --mode until-complete)
printf '%s\n' "$out" | grep -F 'decision=STARTED' >/dev/null

out=$(bash "$MISSION" start --goal 'Build the whole app' --mode until-complete)
printf '%s\n' "$out" | grep -F 'decision=RESUME' >/dev/null

out=$(bash "$MISSION" checkpoint --project-complete no --ready-work yes --recoverable no)
printf '%s\n' "$out" | grep -F 'decision=CONTINUE' >/dev/null

set +e
out=$(bash "$MISSION" authorize --action architecture.material-change --impact architecture --reason 'Choose a boundary' --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 10 ]
printf '%s\n' "$out" | grep -F 'decision=ORCHESTRATOR' >/dev/null
if find "$CLARITY_MISSION_DIR/gates" -name '*.tsv' -print -quit | grep . >/dev/null; then
  printf '%s\n' 'mission-control-test: orchestrator escalation created a human gate' >&2
  exit 1
fi

set +e
out=$(bash "$MISSION" authorize --action production.deploy --impact production --reason 'Deploy to production' --policy "$POLICY")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null
gate=$(printf '%s\n' "$out" | sed -n 's/.*gate_id=\([^[:space:]]*\).*/\1/p' | tail -1)
[ -n "$gate" ]
[ -r "$CLARITY_MISSION_DIR/gates/$gate.tsv" ]

set +e
out=$(bash "$MISSION" checkpoint --project-complete no --ready-work yes --recoverable no --gate "$gate")
rc=$?
set -e
[ "$rc" -eq 20 ]
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null

out=$(bash "$MISSION" resolve-gate --gate "$gate" --resolution approved)
printf '%s\n' "$out" | grep -F 'decision=GATE_RESOLVED' >/dev/null

# An unresolved controller lock cannot be bypassed or silently deleted.
mkdir "$CLARITY_MISSION_DIR/controller.lock"
rc=0
out=$(bash "$MISSION" resolve-gate --gate "$gate" --resolution declined 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'controller busy or unresolved lock' >/dev/null
test -d "$CLARITY_MISSION_DIR/controller.lock"
bash "$MISSION" status >/dev/null
rmdir "$CLARITY_MISSION_DIR/controller.lock"
# A closed decision cannot be overwritten through the controller API.
set +e
out=$(bash "$MISSION" resolve-gate --gate "$gate" --resolution declined 2>&1)
rc=$?
set -e
[ "$rc" -eq 2 ]
printf '%s\n' "$out" | grep -F 'is not open' >/dev/null
grep -F "$(printf 'resolution\tapproved')" "$CLARITY_MISSION_DIR/gates/$gate.tsv" >/dev/null
set +e
out=$(bash "$MISSION" resolve-gate --gate '../invalid' --resolution approved 2>&1)
rc=$?
set -e
[ "$rc" -eq 2 ]
printf '%s\n' "$out" | grep -F 'invalid gate ID' >/dev/null

# Release two resolvers from a barrier for 50 attempts. For each attempt exactly one may
# publish; the gate, retained decision, and all prior evidence must agree afterward. Keep
# the rejection assertion strict: an invalid/partial decision is never an acceptable outcome.
race_attempts=50
race_successes=0
race_rejections=0
race_resolve() {
  local name=$1 decision=$2 result=0
  : > "$TEST_ROOT/race-$name.waiting"
  while [ ! -e "$race_barrier" ]; do sleep 0.01; done
  bash "$MISSION" resolve-gate --gate "$race_gate" --resolution "$decision" \
    > "$TEST_ROOT/race-$name.out" 2>&1 || result=$?
  printf '%s\n' "$result" > "$TEST_ROOT/race-$name.rc"
}

for ((race_attempt = 1; race_attempt <= race_attempts; race_attempt++)); do
  rc=0
  out=$(bash "$MISSION" authorize --action production.deploy --impact production --policy "$POLICY") || rc=$?
  test "$rc" -eq 20
  race_gate=$(printf '%s\n' "$out" | sed -n 's/.*gate_id=\([^[:space:]]*\).*/\1/p' | tail -1)
  race_barrier="$TEST_ROOT/race-$race_attempt.ready"
  race_resolve "$race_attempt-a" approved &
  pa=$!
  race_resolve "$race_attempt-b" declined &
  pb=$!
  for contender in a b; do
    ready_file="$TEST_ROOT/race-$race_attempt-$contender.waiting"
    ready_wait=0
    while [ ! -e "$ready_file" ] && [ "$ready_wait" -lt 500 ]; do
      sleep 0.01
      ready_wait=$((ready_wait + 1))
    done
    if [ ! -e "$ready_file" ]; then
      printf 'mission-control-test: resolver did not reach start barrier attempt=%s contender=%s\n' \
        "$race_attempt" "$contender" >&2
      exit 1
    fi
  done
  : > "$race_barrier"
  wait "$pa"
  wait "$pb"
  ra=$(cat "$TEST_ROOT/race-$race_attempt-a.rc")
  rb=$(cat "$TEST_ROOT/race-$race_attempt-b.rc")
  case "$ra:$rb" in
    0:2) success=a; rejected=b; winner=approved ;;
    2:0) success=b; rejected=a; winner=declined ;;
    *)
      printf 'mission-control-test: concurrent resolution unexpected attempt=%s rc=%s/%s\n' \
        "$race_attempt" "$ra" "$rb" >&2
      cat "$TEST_ROOT/race-$race_attempt-a.out" "$TEST_ROOT/race-$race_attempt-b.out" >&2
      exit 1
      ;;
  esac
  success_out="$TEST_ROOT/race-$race_attempt-$success.out"
  rejected_out="$TEST_ROOT/race-$race_attempt-$rejected.out"
  if ! grep -F 'decision=GATE_RESOLVED' "$success_out" >/dev/null; then
    printf 'mission-control-test: successful resolver omitted disposition attempt=%s\n' "$race_attempt" >&2
    cat "$success_out" >&2
    exit 1
  fi
  if ! grep -E 'controller busy or unresolved lock|is not open|resolution already claimed|resolution already published' \
    "$rejected_out" >/dev/null; then
    printf 'mission-control-test: contender rejected with unexpected diagnostic attempt=%s gate=%s\n' \
      "$race_attempt" "$race_gate" >&2
    cat "$rejected_out" >&2
    cat "$CLARITY_MISSION_DIR/gates/$race_gate.tsv" \
      "$CLARITY_MISSION_DIR/gates/$race_gate.tsv.resolution/decision.tsv" >&2 2>/dev/null || true
    exit 1
  fi
  if grep -F 'decision=GATE_RESOLVED' "$rejected_out" >/dev/null; then
    printf 'mission-control-test: rejected contender reported resolution attempt=%s\n' "$race_attempt" >&2
    exit 1
  fi
  test ! -d "$CLARITY_MISSION_DIR/controller.lock"
  race_file="$CLARITY_MISSION_DIR/gates/$race_gate.tsv"
  test "$(awk -F '\t' '$1=="status"{print $2}' "$race_file")" = closed
  grep -Fx "$(printf 'resolution\t%s' "$winner")" "$race_file" >/dev/null
  expected_decision="$TEST_ROOT/race-$race_attempt.expected"
  printf 'gate_id\t%s\nmission_id\t%s\nresolution\t%s\n' \
    "$race_gate" "$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" \
    "$winner" > "$expected_decision"
  cmp "$expected_decision" "$race_file.resolution/decision.tsv"
  test -z "$(find "$CLARITY_MISSION_DIR/gates" -type f -name '.decision.*' -print -quit)"
  race_successes=$((race_successes + 1))
  race_rejections=$((race_rejections + 1))
done
test "$race_successes" -eq "$race_attempts"
test "$race_rejections" -eq "$race_attempts"
printf 'mission-control-test: contention attempts=%s success=%s rejected=%s\n' \
  "$race_attempts" "$race_successes" "$race_rejections"

# A stale open record must not let a second resolver replace the original claim.
race_file="$CLARITY_MISSION_DIR/gates/$race_gate.tsv"
cp "$race_file" "$TEST_ROOT/closed-gate"
awk -F '\t' '$1!="status" && $1!="resolution"{print}' "$race_file" > "$TEST_ROOT/stale-gate"
printf 'status\topen\n' >> "$TEST_ROOT/stale-gate"
cp "$TEST_ROOT/stale-gate" "$race_file"
rc=0
out=$(bash "$MISSION" resolve-gate --gate "$race_gate" --resolution declined 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'resolution already claimed' >/dev/null
cmp "$race_file" "$TEST_ROOT/stale-gate"
grep -Fx "$(printf 'resolution\t%s' "$winner")" "$race_file.resolution/decision.tsv" >/dev/null
cp "$TEST_ROOT/closed-gate" "$race_file"
# Inject a second-writer condition after the directory claim, but before publication.
# A no-replacement publication must not truncate an already existing decision.
rc=0
out=$(bash "$MISSION" authorize --action production.deploy --impact production --policy "$POLICY") || rc=$?
test "$rc" -eq 20
link_gate=$(printf '%s\n' "$out" | sed -n 's/.*gate_id=\([^[:space:]]*\).*/\1/p' | tail -1)
mkdir -p "$TEST_ROOT/fake-bin"
REAL_LN=$(command -v ln)
export REAL_LN
cat > "$TEST_ROOT/fake-bin/ln" <<'LINKRACE'
#!/bin/sh
printf 'pre-existing decision\n' > "$2"
exec "$REAL_LN" "$@"
LINKRACE
chmod +x "$TEST_ROOT/fake-bin/ln"
rc=0
out=$(PATH="$TEST_ROOT/fake-bin:$PATH" bash "$MISSION" resolve-gate --gate "$link_gate" --resolution approved 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'decision already exists or could not be published' >/dev/null
test "$(cat "$CLARITY_MISSION_DIR/gates/$link_gate.tsv.resolution/decision.tsv")" = 'pre-existing decision'
grep -Fx "$(printf 'status\topen')" "$CLARITY_MISSION_DIR/gates/$link_gate.tsv" >/dev/null
# A well-formed competing decision is classified distinctly from a generic I/O
# failure. It is not approval for the current process and must not be overwritten.
rc=0
out=$(bash "$MISSION" authorize --action production.deploy --impact production --policy "$POLICY") || rc=$?
test "$rc" -eq 20
link_gate=$(printf '%s\n' "$out" | sed -n 's/.*gate_id=\([^[:space:]]*\).*/\1/p' | tail -1)
cat > "$TEST_ROOT/fake-bin/ln" <<'VALIDLINKRACE'
#!/bin/sh
awk -F '\t' '$1!="resolution"{print}' "$1" > "$2"
printf 'resolution\tdeclined\n' >> "$2"
exec "$REAL_LN" "$@"
VALIDLINKRACE
chmod +x "$TEST_ROOT/fake-bin/ln"
rc=0
out=$(PATH="$TEST_ROOT/fake-bin:$PATH" bash "$MISSION" resolve-gate --gate "$link_gate" --resolution approved 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'resolution already published; claim retained' >/dev/null
grep -Fx "$(printf 'resolution\tdeclined')" "$CLARITY_MISSION_DIR/gates/$link_gate.tsv.resolution/decision.tsv" >/dev/null
grep -Fx "$(printf 'status\topen')" "$CLARITY_MISSION_DIR/gates/$link_gate.tsv" >/dev/null
# An interrupted claim with no decision bytes is not permission to retry.
rc=0
out=$(bash "$MISSION" authorize --action production.deploy --impact production --policy "$POLICY") || rc=$?
test "$rc" -eq 20
pending_gate=$(printf '%s\n' "$out" | sed -n 's/.*gate_id=\([^[:space:]]*\).*/\1/p' | tail -1)
mkdir "$CLARITY_MISSION_DIR/gates/$pending_gate.tsv.resolution"
rc=0
out=$(bash "$MISSION" resolve-gate --gate "$pending_gate" --resolution approved 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'resolution already claimed' >/dev/null
grep -Fx "$(printf 'status\topen')" "$CLARITY_MISSION_DIR/gates/$pending_gate.tsv" >/dev/null
test ! -e "$CLARITY_MISSION_DIR/gates/$pending_gate.tsv.resolution/decision.tsv"

out=$(bash "$MISSION" checkpoint --project-complete no --ready-work yes --recoverable no)
printf '%s\n' "$out" | grep -F 'decision=CONTINUE' >/dev/null

set +e
out=$(bash "$MISSION" checkpoint --project-complete yes --ready-work no --recoverable no 2>&1)
rc=$?
set -e
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'completion must be requested by a runner-owned work cycle' >/dev/null

# A runner-owned execution cycle may only request completion; Mission Runner must accept the
# provisional request after a clean process exit, then a separate audit must confirm it.
out=$(bash "$MISSION" start --replace --goal 'Build all remaining application work' --mode until-complete)
printf '%s\n' "$out" | grep -F 'decision=STARTED' >/dev/null
export CLARITY_MISSION_CYCLE=0001
mission_id=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
export CLARITY_MISSION_ID="$mission_id"
# The test is a standalone shell, matching the runner's owner PID on Bash 3.2 and newer.
runner_owner_pid=$$
mkdir -p "$CLARITY_MISSION_DIR/runner.lock"
printf '%s\n' "$runner_owner_pid" > "$CLARITY_MISSION_DIR/runner.lock/pid"
printf 'mission_id\t%s\n' "$mission_id" > "$CLARITY_MISSION_DIR/runner.lock/owner.tsv"

runner_finalize() {
  runner_finalize_out="$TEST_ROOT/runner-finalize.out"
  CLARITY_MISSION_RUNNER_FINALIZE=1 CLARITY_MISSION_RUNNER_PID="$runner_owner_pid"     bash "$MISSION" "$@" >"$runner_finalize_out" 2>&1
  out=$(cat "$runner_finalize_out")
}

out=$(bash "$MISSION" checkpoint --project-complete yes --ready-work no --recoverable no)
printf '%s\n' "$out" | grep -F 'decision=COMPLETION_REQUESTED' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = active

# A work cycle cannot finalize its own completion request.
set +e
out=$(bash "$MISSION" finalize-completion-request --cycle 0001 2>&1)
rc=$?
set -e
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'only Mission Runner may finalize' >/dev/null

# Even a worker that copies the finalize flag/PID cannot finalize through a child shell: its direct
# parent is not the runner owner recorded in runner.lock.
set +e
out=$(CLARITY_MISSION_RUNNER_FINALIZE=1 CLARITY_MISSION_RUNNER_PID="$runner_owner_pid"   bash "$MISSION" finalize-completion-request --cycle 0001 2>&1)
rc=$?
set -e
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'is not the runner owner' >/dev/null

runner_finalize finalize-completion-request --cycle 0001
printf '%s\n' "$out" | grep -F 'decision=COMPLETION_PENDING' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = completion-pending

# A different goal cannot silently reuse an active/pending mission.
set +e
out=$(bash "$MISSION" start --goal 'Build a different product' --mode until-complete 2>&1)
rc=$?
set -e
test "$rc" -eq 40
printf '%s\n' "$out" | grep -F 'decision=GOAL_CONFLICT' >/dev/null

# Only a completion-audit cycle may resolve completion-pending.
set +e
out=$(bash "$MISSION" confirm-completion --result complete --reason 'not an audit' 2>&1)
rc=$?
set -e
test "$rc" -eq 2

export CLARITY_MISSION_COMPLETION_AUDIT=1
export CLARITY_MISSION_CYCLE=0002
out=$(bash "$MISSION" confirm-completion --result continue --reason 'FR-002 is still incomplete')
printf '%s\n' "$out" | grep -F 'decision=AUDIT_RECORDED' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = completion-pending
# The audit cycle may record a result but cannot apply it itself.
set +e
out=$(bash "$MISSION" finalize-completion-audit --cycle 0002 2>&1)
rc=$?
set -e
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'only Mission Runner may finalize' >/dev/null

runner_finalize finalize-completion-audit --cycle 0002
printf '%s\n' "$out" | grep -F 'decision=CONTINUE_AFTER_AUDIT' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = active

unset CLARITY_MISSION_COMPLETION_AUDIT
export CLARITY_MISSION_CYCLE=0003
out=$(bash "$MISSION" checkpoint --project-complete yes --ready-work no --recoverable no)
printf '%s\n' "$out" | grep -F 'decision=COMPLETION_REQUESTED' >/dev/null
runner_finalize finalize-completion-request --cycle 0003
printf '%s\n' "$out" | grep -F 'decision=COMPLETION_PENDING' >/dev/null
export CLARITY_MISSION_COMPLETION_AUDIT=1
export CLARITY_MISSION_CYCLE=0004
out=$(bash "$MISSION" confirm-completion --result complete --reason 'all mission scope verified')
printf '%s\n' "$out" | grep -F 'decision=AUDIT_RECORDED' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = completion-pending
runner_finalize finalize-completion-audit --cycle 0004
printf '%s\n' "$out" | grep -F 'decision=COMPLETE_CONFIRMED' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = completed
rm -rf "$CLARITY_MISSION_DIR/runner.lock"
unset CLARITY_MISSION_CYCLE CLARITY_MISSION_COMPLETION_AUDIT CLARITY_MISSION_ID

# A stale runner-owned cycle cannot mutate a replacement mission.
out=$(bash "$MISSION" start --replace --goal 'Old runner mission' --mode until-complete)
old_id=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
out=$(bash "$MISSION" start --replace --goal 'Replacement mission' --mode until-complete)
replacement_id=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
export CLARITY_MISSION_ID="$old_id"
export CLARITY_MISSION_CYCLE=0099
set +e
out=$(bash "$MISSION" checkpoint --project-complete no --ready-work yes --recoverable no 2>&1)
rc=$?
set -e
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F "cycle belongs to mission $old_id, active mission is $replacement_id" >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = active
unset CLARITY_MISSION_ID CLARITY_MISSION_CYCLE

out=$(bash "$MISSION" start --replace --goal 'Work until deadline' --mode until-complete-or-deadline --deadline-epoch 1)
printf '%s\n' "$out" | grep -F 'decision=STARTED' >/dev/null
set +e
out=$(bash "$MISSION" checkpoint --project-complete no --ready-work yes --recoverable no)
rc=$?
set -e
[ "$rc" -eq 30 ]
printf '%s\n' "$out" | grep -F 'decision=STOP_DEADLINE' >/dev/null

printf '%s\n' 'mission-control-test: ok'
