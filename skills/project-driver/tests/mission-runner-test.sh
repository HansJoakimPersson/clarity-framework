#!/usr/bin/env bash

set -euo pipefail

SKILLDIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
RUNNER="$SKILLDIR/scripts/mission-runner.sh"
MISSION="$SKILLDIR/scripts/mission-control.sh"
TEST_ROOT=$(mktemp -d)
scenario=setup
probe_runner_pid=''
ensure_probe_pid=''
cleanup_test() {
  local rc=$? pid
  for pid in "$ensure_probe_pid" "$probe_runner_pid"; do
    [ -n "$pid" ] || continue
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
  done
  if [ "$rc" -ne 0 ]; then
    printf 'mission-runner-test: failed scenario=%s status=%s\n' "$scenario" "$rc" >&2
    printf '%s\n' "runner output:" "${out:-<none>}" >&2
    if [ -n "${CLARITY_MISSION_DIR:-}" ]; then
      for diagnostic in active.tsv runner.tsv mission-runner.log; do
        if [ -f "$CLARITY_MISSION_DIR/$diagnostic" ]; then
          printf '\n--- %s ---\n' "$diagnostic" >&2
          cat "$CLARITY_MISSION_DIR/$diagnostic" >&2 || true
        fi
      done
    fi
    if [ -f "$TEST_ROOT/signal.out" ]; then
      cat "$TEST_ROOT/signal.out" >&2 || true
    fi
  fi
  rm -rf -- "$TEST_ROOT"
}
trap cleanup_test EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -p "$TEST_ROOT/bin"

cat > "$TEST_ROOT/bin/fake-dispatch.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

log=''
ledger=''
while [ "$#" -gt 0 ]; do
  case "$1" in
    --log) log="$2"; shift 2 ;;
    --ledger) ledger="$2"; shift 2 ;;
    --profile|--phase|--mode|--prompt-file|--job-id|--stall-timeout-seconds|--wall-timeout-seconds|--heartbeat-seconds|--model|--reasoning-effort)
      shift 2 ;;
    --background|--network) shift ;;
    *) printf 'fake-dispatch: unknown arg %s\n' "$1" >&2; exit 2 ;;
  esac
done

count_file=${CLARITY_TEST_CYCLE_COUNT_FILE:?}
count=$(cat "$count_file" 2>/dev/null || printf 0)
count=$((count + 1))
printf '%s\n' "$count" > "$count_file"
mkdir -p "$(dirname -- "$log")"
delay=${CLARITY_TEST_DELAY:-0}
[ "$delay" = 0 ] || sleep "$delay"
if [ "$count" -eq 1 ]; then
  printf 'Nu är den här delen klar. Det som återstår är nästa del.\n' > "$log"
else
  printf 'fake cycle %s complete\n' "$count" > "$log"
fi

exit_code=0
retryable=0
failure_class=none

mode=${CLARITY_TEST_MODE:-complete-on-second}
if [ "${CLARITY_MISSION_COMPLETION_AUDIT:-0}" = 1 ]; then
  case "$mode" in
    complete-on-second|retry-once)
      bash "${CLARITY_TEST_MISSION_CONTROL:?}" confirm-completion         --result complete --reason 'independent audit confirms mission scope' >/dev/null
      ;;
    audit-crash)
      bash "${CLARITY_TEST_MISSION_CONTROL:?}" confirm-completion         --result complete --reason 'audit claims complete before crashing' >/dev/null
      exit_code=7
      failure_class=unknown
      ;;
    premature-completion)
      if [ "$count" -eq 2 ]; then
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" confirm-completion           --result continue --reason 'remaining application work exists' >/dev/null
      else
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" confirm-completion           --result complete --reason 'remaining application work is now complete' >/dev/null
      fi
      ;;
    completion-crash|signal-stop)
      printf 'fake-dispatch: completion audit must not run for mode %s\n' "$mode" >&2
      exit 2
      ;;
    *)
      printf 'fake-dispatch: unexpected completion audit for mode %s\n' "$mode" >&2
      exit 2
      ;;
  esac
else
  case "$mode" in
    complete-on-second)
      if [ "$count" -eq 1 ]; then
        printf 'cycle 1\n' >> progress.txt
        git add progress.txt
        git -c user.name=test -c user.email=test@example.invalid commit -m cycle-1 >/dev/null
      else
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      fi
      ;;
    premature-completion)
      if [ "$count" -eq 1 ]; then
        # Reproduce the real defect: a work cycle mistakes one local increment for the whole mission.
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      else
        printf 'remaining mission work\n' >> progress.txt
        git add progress.txt
        git -c user.name=test -c user.email=test@example.invalid commit -m remaining-work >/dev/null
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      fi
      ;;
    audit-crash)
      bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      ;;
    completion-crash)
      bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      exit_code=7
      failure_class=unknown
      ;;
    signal-stop)
      ;;
    stagnant)
      ;;
    bad-ledger)
      exit_code=7
      failure_class=unknown
      ;;
    retry-once|retry-dirty|retry-commit)
      if [ "$count" -eq 1 ]; then
        case "$mode" in
          retry-dirty) printf 'partial change\n' >> README.md ;;
          retry-commit) printf 'partial commit\n' >> README.md
                        git add README.md
                        git -c user.name=test -c user.email=test@example.invalid commit -m partial >/dev/null ;;
        esac
        exit_code=124
        retryable=1
        failure_class=timeout.stalled
      else
        printf 'cycle retry success\n' >> progress.txt
        git add progress.txt
        git -c user.name=test -c user.email=test@example.invalid commit -m cycle-retry >/dev/null
        bash "${CLARITY_TEST_MISSION_CONTROL:?}" checkpoint           --project-complete yes --ready-work no --recoverable no >/dev/null
      fi
      ;;
    *)
      printf 'fake-dispatch: bad CLARITY_TEST_MODE\n' >&2
      exit 2
      ;;
  esac
fi

printf 'job_id\tstatus\tphase\tprofile\tcli\trequested_model\teffective_model\treasoning_effort\trollout_budget_tokens\tattempts\tretryable\tfailure_class\tmodel_policy\tinput_tokens\tcached_input_tokens\tcache_write_input_tokens\toutput_tokens\treasoning_output_tokens\ttotal_tokens\texit_status\n' > "$ledger"
printf 'test\t%s\tfinalization\ttest\tcodex\tprofile-default\tprofile-default\tprofile-default\tunbounded\t1\t%s\t%s\tprofile-default\tunavailable\tunavailable\tunavailable\tunavailable\tunavailable\tunavailable\t%s\n' \
  "$([ "$exit_code" -eq 0 ] && printf passed || printf failed)" "$retryable" "$failure_class" "$exit_code" >> "$ledger"
if [ "$mode" = signal-stop ]; then
  (
    # The test releases the worker explicitly after checking the runner lock.
    # Bound the wait so a failed assertion cannot leave an orphaned fixture indefinitely.
    attempt=0
    while [ ! -e "${CLARITY_TEST_SIGNAL_RELEASE:?}" ] && [ "$attempt" -lt 200 ]; do
      attempt=$((attempt + 1))
      sleep 0.05
    done
    if [ -e "$CLARITY_TEST_SIGNAL_RELEASE" ]; then
      printf '%s\n' "$exit_code" > "${log%.log}.exit"
    else
      printf '%s\n' 124 > "${log%.log}.exit"
    fi
  ) </dev/null >/dev/null 2>&1 &
else
  if [ "$mode" = bad-ledger ]; then
    printf '%s\n' 0 > "${log%.log}.exit"
  else
    printf '%s\n' "$exit_code" > "${log%.log}.exit"
  fi
fi
printf 'DISPATCH started log=%s\n' "$log"
EOF
chmod +x "$TEST_ROOT/bin/fake-dispatch.sh"

cat > "$TEST_ROOT/bin/fake-health.sh" <<'EOF'
#!/usr/bin/env sh
set -eu
log=''
while [ "$#" -gt 0 ]; do
  case "$1" in
    --log) log=$2; shift 2 ;;
    *) exit 2 ;;
  esac
done
exit_file=$(printf '%s' "$log" | sed 's/\.log$/.exit/')
if [ -r "$exit_file" ]; then
  printf 'DISPATCH_HEALTH\tstate=finished\texit=%s\treason=test\n' "$(cat "$exit_file")"
  exit 0
fi
printf 'DISPATCH_HEALTH\tstate=running\n'
exit 10
EOF
chmod +x "$TEST_ROOT/bin/fake-health.sh"

new_repo() {
  repo=$1
  mkdir -p "$repo"
  (
    cd "$repo"
    git init -q
    printf 'base\n' > README.md
    git add README.md
    git -c user.name=test -c user.email=test@example.invalid commit -m base >/dev/null
  )
}

# 1. A successful Codex task is only one cycle. The runner starts another task until mission state is complete.
scenario=1
out=''
REPO1="$TEST_ROOT/repo1"
new_repo "$REPO1"
export CLARITY_MISSION_DIR="$TEST_ROOT/state1"
export CLARITY_DISPATCH_SH="$TEST_ROOT/bin/fake-dispatch.sh"
export CLARITY_HEALTH_SH="$TEST_ROOT/bin/fake-health.sh"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles1"
export CLARITY_TEST_MISSION_CONTROL="$MISSION"
export CLARITY_TEST_MODE=complete-on-second
out=$(
  cd "$REPO1"
  bash "$RUNNER" --goal 'Build the whole app' --max-cycles 5 --max-stagnant-cycles 2 --poll-seconds 1
)
test "$(cat "$TEST_ROOT/cycles1")" = 3
printf '%s\n' "$out" | grep -F 'decision=CONTINUE cycle=1' >/dev/null
printf '%s\n' "$out" | grep -F 'decision=COMPLETE' >/dev/null
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/runner.tsv")" = completed

# 2. Repeated successful-but-empty cycles are bounded instead of looping forever.
scenario=2
out=''
REPO2="$TEST_ROOT/repo2"
new_repo "$REPO2"
export CLARITY_MISSION_DIR="$TEST_ROOT/state2"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles2"
export CLARITY_TEST_MODE=stagnant
set +e
out=$(
  cd "$REPO2"
  bash "$RUNNER" --goal 'Do all remaining work' --max-cycles 10 --max-stagnant-cycles 2 --poll-seconds 1
)
rc=$?
set -e
test "$rc" -eq 32
test "$(cat "$TEST_ROOT/cycles2")" = 2
printf '%s\n' "$out" | grep -F 'decision=STOP_STAGNATED' >/dev/null

# 3. A retryable outer-cycle timeout gets one fresh Codex cycle; the mission can then complete.
scenario=3
out=''
REPO3="$TEST_ROOT/repo3"
new_repo "$REPO3"
export CLARITY_MISSION_DIR="$TEST_ROOT/state3"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles3"
export CLARITY_TEST_MODE=retry-once
out=$(
  cd "$REPO3"
  bash "$RUNNER" --goal 'Build release scope' --max-cycles 5 --max-cycle-restarts 1 --poll-seconds 1
)
test "$(cat "$TEST_ROOT/cycles3")" = 3
printf '%s\n' "$out" | grep -F 'decision=RETRY_CYCLE failure=timeout.stalled restart=1/1' >/dev/null
printf '%s\n' "$out" | grep -F 'decision=COMPLETE' >/dev/null

# A failed writing cycle with changed Git state or network access must not be blindly restarted.
for retry_case in retry-dirty retry-commit retry-network bad-ledger; do
  scenario="$retry_case"
  out=''
  retry_repo="$TEST_ROOT/repo-$retry_case"
  new_repo "$retry_repo"
  export CLARITY_MISSION_DIR="$TEST_ROOT/state-$retry_case"
  export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles-$retry_case"
  export CLARITY_TEST_MODE="$retry_case"
  extra=()
  if [ "$retry_case" = retry-network ]; then
    export CLARITY_TEST_MODE=retry-once
    extra=(--network)
  fi
  set +e
  out=$(cd "$retry_repo" && bash "$RUNNER" --goal 'Recovery fixture' --max-cycles 5 \
    --max-cycle-restarts 1 --poll-seconds 1 ${extra[@]+"${extra[@]}"})
  rc=$?
  set -e
  test "$(cat "$CLARITY_TEST_CYCLE_COUNT_FILE")" = 1
  if [ "$retry_case" = bad-ledger ]; then
    test "$rc" -eq 34
    printf '%s\n' "$out" | grep -F 'decision=STOP_INCONSISTENT_RESULT' >/dev/null
  else
    test "$rc" -eq 33
    printf '%s\n' "$out" | grep -F 'decision=STOP_RETRY_UNSAFE' >/dev/null
  fi
done

# 4. An already-open Reserved gate prevents a new Codex cycle from launching.
scenario=4
out=''
REPO4="$TEST_ROOT/repo4"
new_repo "$REPO4"
export CLARITY_MISSION_DIR="$TEST_ROOT/state4"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles4"
export CLARITY_TEST_MODE=complete-on-second
(
  cd "$REPO4"
  bash "$MISSION" start --goal 'Deploy when ready' --mode until-complete >/dev/null
)
mkdir -p "$CLARITY_MISSION_DIR/gates"
mission4=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
cat > "$CLARITY_MISSION_DIR/gates/HG-test.tsv" <<EOF
id	HG-test
status	open
action	production.deploy
impact	production
mission_id	$mission4
EOF
set +e
out=$(
  cd "$REPO4"
  bash "$RUNNER" --max-cycles 5 --poll-seconds 1
)
rc=$?
set -e
test "$rc" -eq 20
test ! -e "$TEST_ROOT/cycles4"
printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE gate_id=HG-test' >/dev/null

# 5. --ensure-running is idempotent only when a live runner lock owns the active mission.
scenario=5
out=''
export CLARITY_MISSION_DIR="$TEST_ROOT/state5"
bash "$MISSION" start --goal 'Mission five' --mode until-complete >/dev/null
mission5=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
mkdir -p "$CLARITY_MISSION_DIR/runner.lock"
sleep 30 &
fake_runner_pid=$!
printf '%s\n' "$fake_runner_pid" > "$CLARITY_MISSION_DIR/runner.lock/pid"
printf 'mission_id\t%s\n' "$mission5" > "$CLARITY_MISSION_DIR/runner.lock/owner.tsv"
{
  printf 'pid\t%s\n' "$fake_runner_pid"
  printf 'mission_id\t%s\n' "$mission5"
  printf 'ready_epoch\t1\n'
} > "$CLARITY_MISSION_DIR/runner.lock/ready.tsv"
out=$(bash "$RUNNER" --ensure-running)
printf '%s\n' "$out" | grep -F 'decision=ALREADY_RUNNING' >/dev/null

# An external replacement is blocked while ownership exists.
rc=0
out=$(bash "$MISSION" start --replace --goal 'Mission five replacement' --mode until-complete 2>&1) || rc=$?
test "$rc" -eq 2
printf '%s\n' "$out" | grep -F 'existing runner ownership blocks' >/dev/null
test "$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = "$mission5"
# Simulate a state mismatch directly in the disposable fixture, not through the controller.
printf 'mission_id\tdifferent-mission\n' > "$CLARITY_MISSION_DIR/runner.lock/owner.tsv"
set +e
out=$(bash "$RUNNER" --ensure-running 2>&1)
rc=$?
set -e
test "$rc" -eq 37
printf '%s\n' "$out" | grep -F 'decision=OWNER_MISMATCH' >/dev/null
kill "$fake_runner_pid" 2>/dev/null || true
wait "$fake_runner_pid" 2>/dev/null || true
rm -rf "$CLARITY_MISSION_DIR"

# 5a. An incomplete or stale lock is not permission to start or replace a mission.
scenario=5a
export CLARITY_MISSION_DIR="$TEST_ROOT/state5a"
mkdir -p "$CLARITY_MISSION_DIR/runner.lock"
printf 'unresolved owner data\n' > "$CLARITY_MISSION_DIR/runner.lock/marker"
rc=0
out=$(bash "$RUNNER" --goal 'Must not create mission' --max-cycles 1 2>&1) || rc=$?
test "$rc" -eq 36
printf '%s\n' "$out" | grep -F 'OWNER_UNRESOLVED' >/dev/null
test ! -e "$CLARITY_MISSION_DIR/active.tsv"
test ! -e "$CLARITY_MISSION_DIR/runner.tsv"
test -f "$CLARITY_MISSION_DIR/runner.lock/marker"
rc=0
out=$(bash "$RUNNER" --goal 'Must not create mission' --ensure-running 2>&1) || rc=$?
test "$rc" -eq 36
test -f "$CLARITY_MISSION_DIR/runner.lock/marker"
test ! -e "$CLARITY_MISSION_DIR/active.tsv"

# 5b. A concurrent ensure-running call must tolerate the live owner's initialization window.
scenario=5b
export CLARITY_MISSION_DIR="$TEST_ROOT/state5b"
bash "$MISSION" start --goal 'Mission five-b' --mode until-complete >/dev/null
mission5b=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
mkdir -p "$CLARITY_MISSION_DIR/runner.lock" "$TEST_ROOT/owner-probe-bin"
sleep 30 &
probe_runner_pid=$!
printf '%s\n' "$probe_runner_pid" > "$CLARITY_MISSION_DIR/runner.lock/pid"
cat > "$TEST_ROOT/owner-probe-bin/sleep" <<'PROBESLEEP'
#!/bin/sh
if [ ! -e "$OWNER_WAIT_MARKER" ]; then : > "$OWNER_WAIT_MARKER"; fi
exec /bin/sleep "$@"
PROBESLEEP
chmod 700 "$TEST_ROOT/owner-probe-bin/sleep"
OWNER_WAIT_MARKER="$TEST_ROOT/owner-waiting" \
  PATH="$TEST_ROOT/owner-probe-bin:$PATH" \
  bash "$RUNNER" --ensure-running > "$TEST_ROOT/owner-probe.out" 2>&1 &
ensure_probe_pid=$!
probe_wait=0
while [ ! -e "$TEST_ROOT/owner-waiting" ] &&
      [ ! -s "$TEST_ROOT/owner-probe.out" ] && [ "$probe_wait" -lt 200 ]; do
  sleep 0.01
  probe_wait=$((probe_wait + 1))
done
if [ ! -e "$TEST_ROOT/owner-waiting" ]; then
  printf '%s\n' 'mission-runner-test: incomplete live owner was not treated as initializing' >&2
  cat "$TEST_ROOT/owner-probe.out" >&2
  exit 1
fi
test ! -s "$TEST_ROOT/owner-probe.out"
printf 'mission_id\t%s\n' "$mission5b" > "$CLARITY_MISSION_DIR/runner.lock/owner.tsv"
{
  printf 'pid\t%s\n' "$probe_runner_pid"
  printf 'mission_id\t%s\n' "$mission5b"
  printf 'ready_epoch\t1\n'
} > "$CLARITY_MISSION_DIR/runner.lock/ready.tsv"
set +e
wait "$ensure_probe_pid"
rc=$?
set -e
ensure_probe_pid=''
test "$rc" -eq 0
grep -F 'decision=ALREADY_RUNNING' "$TEST_ROOT/owner-probe.out" >/dev/null
kill "$probe_runner_pid" 2>/dev/null || true
wait "$probe_runner_pid" 2>/dev/null || true
probe_runner_pid=''

# 5c. Owner metadata publication is atomic; a failed rename leaves no partial live lock.
scenario=5c
REPO5C="$TEST_ROOT/repo5c"
new_repo "$REPO5C"
export CLARITY_MISSION_DIR="$TEST_ROOT/state5c"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles5c"
export CLARITY_TEST_MODE=complete-on-second
bash "$MISSION" start --goal 'Mission five-c' --mode until-complete >/dev/null
mkdir "$TEST_ROOT/failing-owner-mv"
cat > "$TEST_ROOT/failing-owner-mv/mv" <<'FAILINGOWNERMV'
#!/usr/bin/env bash
destination=''
for argument do destination=$argument; done
if [ "$destination" = "$FAIL_OWNER_DEST" ]; then
  printf '%s\n' 'injected owner publication failure' >&2
  exit 1
fi
exec /bin/mv "$@"
FAILINGOWNERMV
chmod 700 "$TEST_ROOT/failing-owner-mv/mv"
set +e
out=$(cd "$REPO5C" && PATH="$TEST_ROOT/failing-owner-mv:$PATH" \
  FAIL_OWNER_DEST="$CLARITY_MISSION_DIR/runner.lock/owner.tsv" \
  bash "$RUNNER" --max-cycles 5 --poll-seconds 1 2>&1)
rc=$?
set -e
test "$rc" -ne 0
printf '%s\n' "$out" | grep -F 'injected owner publication failure' >/dev/null
test ! -d "$CLARITY_MISSION_DIR/runner.lock"
test ! -e "$CLARITY_TEST_CYCLE_COUNT_FILE"
out=$(cd "$REPO5C" && bash "$RUNNER" --max-cycles 5 --poll-seconds 1)
test "$(cat "$CLARITY_TEST_CYCLE_COUNT_FILE")" = 3
printf '%s\n' "$out" | grep -F 'decision=COMPLETE' >/dev/null

# 5d. PID publication failure creates neither a mission nor an unresolved owned lock.
scenario=5d
REPO5D="$TEST_ROOT/repo5d"
new_repo "$REPO5D"
export CLARITY_MISSION_DIR="$TEST_ROOT/state5d"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles5d"
export CLARITY_TEST_MODE=complete-on-second
mkdir "$TEST_ROOT/failing-pid-mv"
cat > "$TEST_ROOT/failing-pid-mv/mv" <<'FAILINGPIDMV'
#!/usr/bin/env bash
destination=''
for argument do destination=$argument; done
if [ "$destination" = "$FAIL_PID_DEST" ]; then
  printf '%s\n' 'injected PID publication failure' >&2
  exit 1
fi
exec /bin/mv "$@"
FAILINGPIDMV
chmod 700 "$TEST_ROOT/failing-pid-mv/mv"
set +e
out=$(cd "$REPO5D" && PATH="$TEST_ROOT/failing-pid-mv:$PATH" \
  FAIL_PID_DEST="$CLARITY_MISSION_DIR/runner.lock/pid" \
  bash "$RUNNER" --goal 'Mission five-d' --max-cycles 5 --poll-seconds 1 2>&1)
rc=$?
set -e
test "$rc" -ne 0
printf '%s\n' "$out" | grep -F 'injected PID publication failure' >/dev/null
test ! -e "$CLARITY_MISSION_DIR/active.tsv"
test ! -e "$CLARITY_MISSION_DIR/runner.tsv"
test ! -d "$CLARITY_MISSION_DIR/runner.lock"
test ! -e "$CLARITY_TEST_CYCLE_COUNT_FILE"
out=$(cd "$REPO5D" && bash "$RUNNER" --goal 'Mission five-d' --max-cycles 5 --poll-seconds 1)
test "$(cat "$CLARITY_TEST_CYCLE_COUNT_FILE")" = 3
printf '%s\n' "$out" | grep -F 'decision=COMPLETE' >/dev/null

# 6. A premature completion claim is rejected by an independent completion audit.
scenario=6
out=''
REPO6A="$TEST_ROOT/repo6a"
new_repo "$REPO6A"
export CLARITY_MISSION_DIR="$TEST_ROOT/state6a"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles6a"
export CLARITY_TEST_MODE=premature-completion
out=$(
  cd "$REPO6A"
  bash "$RUNNER" --goal 'Build the entire application, not just one increment'     --max-cycles 8 --max-stagnant-cycles 2 --poll-seconds 1
)
test "$(cat "$TEST_ROOT/cycles6a")" = 4
printf '%s\n' "$out" | grep -F 'kind=completion-audit' >/dev/null
printf '%s\n' "$out" | grep -F 'decision=COMPLETE' >/dev/null
grep -F 'remaining mission work' "$REPO6A/progress.txt" >/dev/null

# 7. --ensure-running starts a detached owner and waits until the runner lock proves it is alive.
scenario=7
out=''
REPO6="$TEST_ROOT/repo6"
new_repo "$REPO6"
export CLARITY_MISSION_DIR="$TEST_ROOT/state6"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles6"
export CLARITY_TEST_MODE=stagnant
export CLARITY_TEST_DELAY=2
set +e
out=$(
  cd "$REPO6"
  bash "$RUNNER" --goal 'Build all remaining parts' --ensure-running --max-cycles 1 --poll-seconds 1
)
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
  printf 'mission-runner-test: ensure-running failed rc=%s\n' "$rc" >&2
  cat "$CLARITY_MISSION_DIR/mission-runner.log" >&2 2>/dev/null || true
  exit "$rc"
fi
printf '%s\n' "$out" | grep -F 'decision=RUNNING' >/dev/null
runner_pid=$(printf '%s\n' "$out" | sed -n 's/.*decision=RUNNING pid=\([0-9][0-9]*\).*/\1/p')
test -n "$runner_pid"
attempt=0
while kill -0 "$runner_pid" 2>/dev/null && [ "$attempt" -lt 100 ]; do
  attempt=$((attempt + 1))
  sleep 0.05
done
unset CLARITY_TEST_DELAY

# 8. A completion audit that records "complete" but exits non-zero cannot finalize the mission.
scenario=8
out=''
REPO8="$TEST_ROOT/repo8"
new_repo "$REPO8"
export CLARITY_MISSION_DIR="$TEST_ROOT/state8"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles8"
export CLARITY_TEST_MODE=audit-crash
set +e
out=$(
  cd "$REPO8"
  bash "$RUNNER" --goal 'Audit must finish cleanly' --max-cycles 4 --poll-seconds 1
)
rc=$?
set -e
test "$rc" -eq 33
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = completion-pending
printf '%s\n' "$out" | grep -F 'decision=STOP_CYCLE_FAILURE' >/dev/null

# 9. An open gate from a replaced mission is ignored by the new mission.
scenario=9
out=''
REPO9="$TEST_ROOT/repo9"
new_repo "$REPO9"
export CLARITY_MISSION_DIR="$TEST_ROOT/state9"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles9"
export CLARITY_TEST_MODE=stagnant
bash "$MISSION" start --goal 'Old mission' --mode until-complete >/dev/null
old_mission=$(awk -F '\t' '$1=="id"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")
mkdir -p "$CLARITY_MISSION_DIR/gates"
cat > "$CLARITY_MISSION_DIR/gates/HG-old.tsv" <<EOF
id	HG-old
status	open
action	production.deploy
impact	production
mission_id	$old_mission
EOF
bash "$MISSION" start --replace --goal 'New mission' --mode until-complete >/dev/null
set +e
out=$(
  cd "$REPO9"
  bash "$RUNNER" --max-cycles 1 --poll-seconds 1
)
rc=$?
set -e
test "$rc" -eq 31
test "$(cat "$TEST_ROOT/cycles9")" = 1
if printf '%s\n' "$out" | grep -F 'decision=HUMAN_GATE' >/dev/null; then
  printf '%s\n' 'mission-runner-test: stale gate stopped replacement mission' >&2
  exit 1
fi


# 10. A work cycle that requests completion and then fails cannot advance the mission.
scenario=10
out=''
REPO10="$TEST_ROOT/repo10"
new_repo "$REPO10"
export CLARITY_MISSION_DIR="$TEST_ROOT/state10"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles10"
export CLARITY_TEST_MODE=completion-crash
set +e
out=$(
  cd "$REPO10"
  bash "$RUNNER" --goal 'Failed work must not request completion' --max-cycles 4 --poll-seconds 1
)
rc=$?
set -e
test "$rc" -eq 33
test "$(awk -F '\t' '$1=="status"{print $2}' "$CLARITY_MISSION_DIR/active.tsv")" = active
if awk -F '\t' '$1=="completion_requested_by_cycle"{found=1} END{exit !found}' "$CLARITY_MISSION_DIR/active.tsv"; then
  printf '%s\n' 'mission-runner-test: failed work left a completion request behind' >&2
  exit 1
fi
printf '%s\n' "$out" | grep -F 'decision=STOP_CYCLE_FAILURE' >/dev/null

# 11. TERM requests a graceful stop without dropping the ownership lock while a cycle is still alive.
scenario=11
out=''
REPO11="$TEST_ROOT/repo11"
new_repo "$REPO11"
export CLARITY_MISSION_DIR="$TEST_ROOT/state11"
export CLARITY_TEST_CYCLE_COUNT_FILE="$TEST_ROOT/cycles11"
export CLARITY_TEST_MODE=signal-stop
export CLARITY_TEST_SIGNAL_RELEASE="$TEST_ROOT/signal-release"
signal_out="$TEST_ROOT/signal.out"
set +e
(
  cd "$REPO11"
  bash "$RUNNER" --goal 'Signal-safe mission ownership' --max-cycles 4 --poll-seconds 1
) >"$signal_out" 2>&1 &
signal_launcher=$!
set -e
attempt=0
# Wait for the worker log, not just the lock: the runner's TERM trap must already be installed.
while { [ ! -r "$CLARITY_MISSION_DIR/runner.lock/pid" ] || [ ! -f "$CLARITY_MISSION_DIR/runner/cycle-0001.log" ]; } && [ "$attempt" -lt 200 ]; do
  attempt=$((attempt + 1))
  sleep 0.05
done
test -r "$CLARITY_MISSION_DIR/runner.lock/pid"
test -f "$CLARITY_MISSION_DIR/runner/cycle-0001.log"
signal_runner=$(cat "$CLARITY_MISSION_DIR/runner.lock/pid")
kill -TERM "$signal_runner"
sleep 0.2
test -d "$CLARITY_MISSION_DIR/runner.lock"
kill -0 "$signal_runner" 2>/dev/null
: > "$CLARITY_TEST_SIGNAL_RELEASE"
set +e
wait "$signal_launcher"
rc=$?
set -e
test "$rc" -eq 143
test ! -d "$CLARITY_MISSION_DIR/runner.lock"
grep -F 'decision=STOP_SIGNAL signal=TERM' "$signal_out" >/dev/null

printf '%s\n' 'mission-runner-test: ok'
