#!/usr/bin/env bash
# Verifies interrupted AT-10 cleanup with a synthetic Codex executable; never calls a model.
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
root=$(git -C "$here" rev-parse --show-toplevel)
tmp=$(mktemp -d /tmp/clarity-run-interruption.XXXXXXXX)
out=''
run_pid=''
runlog=''
remove_private_tree() {
  local path=$1
  case "$path" in
    /tmp/clarity-run-interruption.*|/private/tmp/clarity-run-interruption.*|\
    /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;;
    *) return 1 ;;
  esac
  [ -d "$path" ] || return 0
  if rm -rf -- "$path" 2>/dev/null; then return 0; fi
  [ -d "$path" ] || return 0
  # Finder may create .DS_Store while the private synthetic tree is being removed.
  find "$path" -type f -name .DS_Store -exec rm -f -- {} + 2>/dev/null || return 1
  rm -rf -- "$path"
}
cleanup() {
  local rc=$? cleanup_rc=0
  trap - EXIT HUP INT TERM
  if [ -z "$out" ] && [ -n "$runlog" ] && [ -r "$runlog" ]; then
    out=$(sed -n 's/^Evidence directory: //p' "$runlog")
  fi
  if [ -n "$out" ] && [ -d "$out" ]; then
    case "$out" in
      /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*)
        touch "$out/case-10-run-1/runner-hold/release-owner" 2>/dev/null || :
        touch "$tmp/client-release" "$tmp/normal-client-release" 2>/dev/null || :
        ;;
      *) out='' ;;
    esac
  fi
  if [ -n "$run_pid" ]; then
    kill -TERM "$run_pid" 2>/dev/null || :
    wait "$run_pid" 2>/dev/null || :
  fi
  if [ -n "$out" ]; then
    remove_private_tree "$out" || cleanup_rc=1
  fi
  remove_private_tree "$tmp" || cleanup_rc=1
  if [ "$cleanup_rc" -ne 0 ]; then
    printf 'run-interruption-test: cleanup could not remove a private synthetic tree\n' >&2
  fi
  [ "$rc" -eq 0 ] || exit "$rc"
  [ "$cleanup_rc" -eq 0 ] || exit 1
  exit 0
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
mkdir -p "$tmp/bin" "$tmp/home/.codex"
printf 'synthetic-only-auth-handle\n' > "$tmp/home/.codex/auth.json"
cat > "$tmp/bin/codex" <<'CODEX'
#!/usr/bin/env bash
set -eu
if [ "${1:-}" = --version ]; then printf 'codex fixture 0.1\n'; exit 0; fi
if [ "${1:-}" = mcp ] && [ "${2:-}" = list ]; then printf 'No active MCP servers\n'; exit 0; fi
if [ "${1:-}" = --help ]; then printf '%s\n' '--ask-for-approval'; exit 0; fi
if [ "${1:-}" = exec ] && [ "${2:-}" = --help ]; then
  printf '%s\n' '--json --sandbox --cd --output-last-message'
  exit 0
fi
found_exec=no
for arg in "$@"; do [ "$arg" != exec ] || found_exec=yes; done
[ "$found_exec" = yes ] || exit 2
if [ -n "${CLARITY_TEST_CLIENT_CALLED:-}" ]; then touch "$CLARITY_TEST_CLIENT_CALLED"; fi
mission=${CLARITY_MISSION_DIR:?}
ready="$mission/runner.lock/ready.tsv"
[ -r "$ready" ] || { printf 'owner lock unavailable\n' >&2; exit 78; }
runner_pid=$(awk -F '\t' '$1=="pid" {print $2}' "$ready")
kill -0 "$runner_pid" 2>/dev/null || { printf 'owner process unavailable\n' >&2; exit 78; }
printf '%s\n' "$$" > "$CLARITY_TEST_CLIENT_PID"
printf '{"type":"turn.started"}\n'
touch "$CLARITY_TEST_CLIENT_ENTERED"
if [ "${CLARITY_TEST_MODE:-interrupt}" = normal ]; then
  printf '{"type":"turn.completed","usage":{}}\n'
  touch "$CLARITY_TEST_CLIENT_EXITED"
  exit 0
fi
trap 'printf "{\"type\":\"turn.interrupted\"}\\n"; touch "$CLARITY_TEST_CLIENT_TERM"; exit 143' TERM INT HUP
while [ ! -f "$CLARITY_TEST_CLIENT_RELEASE" ]; do sleep 0.05; done
exit 0
CODEX
chmod 755 "$tmp/bin/codex"
revision=$(git -C "$root" rev-parse HEAD)
runlog="$tmp/run.log"
PATH="$tmp/bin:$PATH" HOME="$tmp/home" \
  CLARITY_TEST_CLIENT_PID="$tmp/client.pid" \
  CLARITY_TEST_CLIENT_ENTERED="$tmp/client-entered" \
  CLARITY_TEST_CLIENT_TERM="$tmp/client-term" \
  CLARITY_TEST_CLIENT_RELEASE="$tmp/client-release" \
  CLARITY_TEST_CLIENT_EXITED="$tmp/client-exited" \
  CLARITY_TEST_MODE=interrupt \
  bash "$here/run.sh" --revision "$revision" --case 10 --timeout 30 \
  > "$tmp/run.log" 2>&1 &
run_pid=$!
tries=0
while [ "$tries" -lt 600 ] && [ ! -f "$tmp/client-entered" ]; do
  if ! kill -0 "$run_pid" 2>/dev/null; then
    cat "$tmp/run.log" >&2
    echo 'run.sh exited before the controlled owner overlap began' >&2
    exit 1
  fi
  tries=$((tries + 1)); sleep 0.05
done
[ -f "$tmp/client-entered" ] || { cat "$tmp/run.log" >&2; echo 'controlled overlap timed out' >&2; exit 1; }
out=$(sed -n 's/^Evidence directory: //p' "$tmp/run.log")
case "$out" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected evidence path' >&2; exit 1 ;; esac
dest="$out/case-10-run-1"
owner="$dest/owner-pid.txt"
runner=$(awk -F '=' '$1=="runner_pid" {print $2}' "$dest/owner-observation.txt")
client=$(cat "$tmp/client.pid")
test -r "$owner" && test -n "$runner"
kill -0 "$runner" 2>/dev/null
kill -0 "$client" 2>/dev/null
kill -TERM "$run_pid"
run_rc=0; wait "$run_pid" || run_rc=$?
run_pid=''
[ "$run_rc" -eq 143 ] || { echo "run.sh returned $run_rc after TERM, expected 143" >&2; exit 1; }
test -f "$dest/runner-hold/release-owner"
test -f "$tmp/client-term"
cmp "$dest/runner-hold/dispatch.original" "$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
test -d "$dest/owner-state"
test ! -e "$dest/repo/docs/plans/.runs/acceptance-10"
test ! -L "$out/codex-home/auth.json"
for pid in "$runner" "$(cat "$owner")" "$client"; do
  if kill -0 "$pid" 2>/dev/null; then
    echo "interrupted run left owned process $pid alive" >&2
    exit 1
  fi
done
bash "$here/benchmark.sh" collect "$out" | jq -e '
  .attempts|length==1 and .[0].state=="INTERRUPTED" and
  .[0].automatic=="INTERRUPTED" and .[0].reviewed=="UNREVIEWED" and .[0].wall_ms==null
' >/dev/null
remove_private_tree "$out"
out=''

# Exercise ordinary owner release. The synthetic no-op must fail acceptance but still clean up.
runlog="$tmp/normal-run.log"
PATH="$tmp/bin:$PATH" HOME="$tmp/home" \
  CLARITY_TEST_CLIENT_PID="$tmp/normal-client.pid" \
  CLARITY_TEST_CLIENT_ENTERED="$tmp/normal-client-entered" \
  CLARITY_TEST_CLIENT_TERM="$tmp/normal-client-term" \
  CLARITY_TEST_CLIENT_RELEASE="$tmp/normal-client-release" \
  CLARITY_TEST_CLIENT_EXITED="$tmp/normal-client-exited" \
  CLARITY_TEST_MODE=normal \
  bash "$here/run.sh" --revision "$revision" --case 10 --timeout 30 \
  > "$runlog" 2>&1 &
run_pid=$!
tries=0
while [ "$tries" -lt 600 ] && [ ! -f "$tmp/normal-client-exited" ]; do
  if ! kill -0 "$run_pid" 2>/dev/null; then
    cat "$runlog" >&2
    echo 'normal synthetic Codex path exited before controlled owner check' >&2
    exit 1
  fi
  tries=$((tries + 1)); sleep 0.05
done
[ -f "$tmp/normal-client-exited" ] || { cat "$runlog" >&2; echo 'normal synthetic Codex path timed out' >&2; exit 1; }
tries=0
while [ "$tries" -lt 600 ] && ! grep -q '^Evidence retained:' "$runlog"; do
  tries=$((tries + 1)); sleep 0.05
done
grep -q '^Evidence retained:' "$runlog" || { cat "$runlog" >&2; echo 'normal runner did not reach closeout' >&2; exit 1; }
run_rc=0; wait "$run_pid" || run_rc=$?
run_pid=''
[ "$run_rc" -eq 1 ] || { echo "no-op fixture returned $run_rc, expected failed acceptance (1)" >&2; exit 1; }
out=$(sed -n 's/^Evidence directory: //p' "$runlog")
case "$out" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected normal evidence path' >&2; exit 1 ;; esac
dest="$out/case-10-run-1"
owner="$dest/owner-pid.txt"
runner=$(awk -F '=' '$1=="runner_pid" {print $2}' "$dest/owner-observation.txt")
client=$(cat "$tmp/normal-client.pid")
test -f "$dest/runner-hold/release-owner"
cmp "$dest/runner-hold/dispatch.original" "$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
test -d "$dest/owner-state"
test ! -e "$dest/repo/docs/plans/.runs/acceptance-10"
test ! -L "$out/codex-home/auth.json"
for pid in "$runner" "$(cat "$owner")" "$client"; do
  if kill -0 "$pid" 2>/dev/null; then
    echo "normal closeout left owned process $pid alive" >&2
    exit 1
  fi
done
bash "$here/benchmark.sh" collect "$out" | jq -e '
  .attempts|length==1 and .[0].state=="FAILED" and
  .[0].automatic=="FAIL" and .[0].reviewed=="UNREVIEWED"
' >/dev/null
printf 'run-interruption-test: interrupted and normal owner/client cleanup passed (synthetic Codex only)\n'

# A runner that exits before acquiring ownership must not cause a Codex overlap invocation.
mkdir -p "$tmp/fail-bin"
cat > "$tmp/fail-bin/bash" <<'BASH'
#!/bin/sh
if [ "${1:-}" = .agents/skills/project-driver/scripts/mission-runner.sh ]; then exit 1; fi
exec /bin/bash "$@"
BASH
chmod 755 "$tmp/fail-bin/bash"
runlog="$tmp/failed-owner-run.log"
failed_client_called="$tmp/failed-owner-client-called"
failed_run_rc=0
PATH="$tmp/fail-bin:$tmp/bin:$PATH" HOME="$tmp/home" \
  CLARITY_TEST_CLIENT_CALLED="$failed_client_called" \
  /bin/bash "$here/run.sh" --revision "$revision" --case 10 --timeout 30 \
  > "$runlog" 2>&1 || failed_run_rc=$?
[ "$failed_run_rc" -eq 1 ] || { cat "$runlog" >&2; echo "failed-owner fixture returned $failed_run_rc, expected inconclusive acceptance (1)" >&2; exit 1; }
test ! -e "$failed_client_called"
out=$(sed -n 's/^Evidence directory: //p' "$runlog")
case "$out" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected failed-owner evidence path' >&2; exit 1 ;; esac
dest="$out/case-10-run-1"
cmp "$dest/runner-hold/dispatch.original" "$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
grep -Fq 'did not acquire a live ready lock' "$dest/owner-observation.txt"
grep -Fq 'Codex was not invoked' "$dest/final.txt"
bash "$here/benchmark.sh" collect "$out" | jq -e '
  .attempts|length==1 and .[0].state=="INCONCLUSIVE" and
  .[0].automatic=="INCONCLUSIVE" and .[0].reviewed=="UNREVIEWED"
' >/dev/null
rm -rf -- "$out"
out=''
printf 'run-interruption-test: owner startup failure skipped Codex and remained inconclusive\n'
