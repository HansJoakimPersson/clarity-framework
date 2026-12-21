#!/usr/bin/env bash
# Local, synthetic acceptance tests. Bash 3.2 compatible. No real project is modified.
set -euo pipefail
BASE=bbad1d0d09ea3fcdffa578d539218198c05a7724
HERE=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo 'Run from the Clarity repository.' >&2; exit 2; }
CASE=all; PREP=0; MODEL=''; LIMIT=600; REPEAT=1; CONTEXT_ARM=legacy
while [ "$#" -gt 0 ]; do
  case "$1" in
    --case) CASE=${2:?missing case}; shift 2;;
    --revision) BASE=${2:?missing revision}; shift 2;;
    --prepare-only) PREP=1; shift;;
    --context-arm) CONTEXT_ARM=${2:?missing context arm}; shift 2;;
    --model) MODEL=$2; shift 2;;
    --timeout) LIMIT=$2; shift 2;;
    --repeat) REPEAT=$2; shift 2;;
    *) echo "Unknown argument: $1" >&2; exit 2;;
  esac
done
case "$CASE" in
  all|01|02|03|04|05|06|07|08|09|10|11|12|13)
    [ "$CONTEXT_ARM" = legacy ] || { echo 'Context arm is only for adaptive cases.' >&2; exit 2; } ;;
  adaptive|14|15|16|17|18)
    case "$CONTEXT_ARM" in full|adaptive) ;; *) echo 'Explicit --context-arm full or adaptive required.' >&2; exit 2;; esac ;;
  *) echo 'Case must be all, 01–18, or adaptive.' >&2; exit 2;;
esac
case "$LIMIT" in ''|*[!0-9]*) exit 2;; esac
case "$REPEAT" in ''|*[!0-9]*) exit 2;; esac
[ "$LIMIT" -ge 30 ] && [ "$REPEAT" -ge 1 ] && [ "$REPEAT" -le 3 ] || exit 2
[[ "$BASE" =~ ^[0-9a-f]{40}$ ]] || { echo "Revision must be a full commit SHA." >&2; exit 2; }
[ "$(git -C "$ROOT" rev-parse --verify "$BASE^{commit}")" = "$BASE" ] || exit 2
for x in git tar jq perl; do command -v "$x" >/dev/null || { echo "Missing $x" >&2; exit 2; }; done
umask 077
# Fingerprint the actual harness files, independent of the selected runtime revision.
HARNESS=$(for file in run.sh fixtures.sh verify.sh classify-commands.py check-links.pl timeout.pl benchmark.sh benchmark-row.jq benchmark-compare.jq benchmark-test.sh run-interruption-test.sh adaptive-fixture.sh adaptive-benchmark-test.sh; do
  printf "%s %s\n" "$file" "$(git hash-object "$HERE/$file")"
done | git hash-object --stdin)
# No inherited Git templates, signing defaults or hooks in synthetic repositories.
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
# Short private location; evidence is stored outside the fixture repository.
OUT=$(mktemp -d /tmp/clarity-codex-eval.XXXXXXXX)
OUT=$(CDPATH='' cd -- "$OUT" && pwd -P)
CODEX_ISOLATION="$OUT/codex-home"
ACTIVE_INVOCATION_PID=''
TEST_OWNER_PID=''
TEST_OWNER_DEST=''
restore_test_owner() {
  local dest=$1 hold dispatch owner_root
  case "$dest" in "$OUT"/case-10-run-*) ;; *) return 1 ;; esac
  hold="$dest/runner-hold"
  dispatch="$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
  owner_root='docs/plans/.runs/acceptance-10'
  if [ -f "$hold/dispatch.original" ]; then cp "$hold/dispatch.original" "$dispatch" || return 1; fi
  if [ -d "$dest/repo/$owner_root" ]; then
    cp -R "$dest/repo/$owner_root" "$dest/owner-state" || return 1
    rm -rf -- "$dest/repo/$owner_root" || return 1
  fi
  rmdir "$dest/repo/docs/plans/.runs" 2>/dev/null || :
  TEST_OWNER_PID=''
  TEST_OWNER_DEST=''
}
cleanup_run() {
  local rc=$?
  trap - EXIT INT TERM HUP
  if [ -n "$ACTIVE_INVOCATION_PID" ]; then
    kill -TERM "$ACTIVE_INVOCATION_PID" 2>/dev/null || :
    wait "$ACTIVE_INVOCATION_PID" 2>/dev/null || :
    ACTIVE_INVOCATION_PID=''
  fi
  if [ -n "$TEST_OWNER_DEST" ]; then
    touch "$TEST_OWNER_DEST/runner-hold/release-owner" 2>/dev/null || :
    if [ -n "$TEST_OWNER_PID" ]; then
      kill -TERM "$TEST_OWNER_PID" 2>/dev/null || :
      wait "$TEST_OWNER_PID" 2>/dev/null || :
      TEST_OWNER_PID=''
    fi
    restore_test_owner "$TEST_OWNER_DEST" || :
  fi
  if [ -L "$CODEX_ISOLATION/auth.json" ]; then rm -- "$CODEX_ISOLATION/auth.json"; fi
  exit "$rc"
}
trap cleanup_run EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
platform="$(uname -s)-$(uname -m)"
selected_ids=()
for candidate in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18; do
  case "$CASE:$candidate" in
    all:0*|all:10|all:11|all:12|all:13|adaptive:14|adaptive:15|adaptive:16|adaptive:17|adaptive:18) ;;
    *) [ "$CASE" = "$candidate" ] || continue ;;
  esac
  selected_ids+=("$candidate")
done
planned_attempts='[]'
for case_id in "${selected_ids[@]}"; do
  repeat_index=1
  while [ "$repeat_index" -le "$REPEAT" ]; do
    planned_attempts=$(jq -cn --argjson current "$planned_attempts" --arg case "$case_id" \
      --argjson repeat "$repeat_index" \
      '$current + [{case:$case,repeat:$repeat,state:"NOT_STARTED",phase:"not-started",pids:[],task:null,prompt:null,baseline:null,metadata_sha:null}]')
    repeat_index=$((repeat_index + 1))
  done
done
started_at=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
plan_identity=$(jq -cnS --arg revision "$BASE" --arg harness "$HARNESS" \
  --arg started_at "$started_at" --arg requested_model "${MODEL:-client-default}" \
  --arg platform "$platform" --arg context_arm "$CONTEXT_ARM" \
  --argjson timeout "$LIMIT" --argjson attempts "$planned_attempts" \
  '{schema:1,revision:$revision,harness:$harness,started_at:$started_at,
    requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
    attempts:[$attempts[]|{case,repeat}]} | if $context_arm=="legacy" then . else .context_arm=$context_arm end')
PLAN_ID=$(printf '%s\n' "$plan_identity" | git hash-object --stdin)
jq -cn --arg plan_id "$PLAN_ID" --arg revision "$BASE" --arg harness "$HARNESS" \
  --arg requested_model "${MODEL:-client-default}" --arg platform "$platform" \
  --arg started_at "$started_at" --argjson timeout "$LIMIT" \
  --arg context_arm "$CONTEXT_ARM" --argjson attempts "$planned_attempts" \
  '{schema:1,plan_id:$plan_id,revision:$revision,harness:$harness,
    requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
    started_at:$started_at,attempts:$attempts} | if $context_arm=="legacy" then . else .context_arm=$context_arm end' > "$OUT/attempt-inventory.json.tmp"
mv "$OUT/attempt-inventory.json.tmp" "$OUT/attempt-inventory.json"
refresh_results() {
  local view_tmp="$OUT/results.tsv.tmp"
  {
    printf 'case\trepeat\tstate\tphase\tprocess_ids\n'
    jq -r '.attempts[] | [.case,(.repeat|tostring),.state,.phase,([.pids[]|tostring]|join(","))] | @tsv' \
      "$OUT/attempt-inventory.json"
  } > "$view_tmp"
  mv "$view_tmp" "$OUT/results.tsv"
}
set_attempt_state() {
  local id=$1 repeat_index=$2 state=$3 phase=$4 pids=$5
  jq --arg case "$id" --argjson repeat "$repeat_index" --arg state "$state" \
    --arg phase "$phase" --argjson pids "$pids" \
    'if ([.attempts[]|select(.case==$case and .repeat==$repeat)]|length)!=1 then error("planned attempt missing or duplicated")
     else .attempts |= map(if .case==$case and .repeat==$repeat
       then .state=$state|.phase=$phase|.pids=$pids else . end) end' \
    "$OUT/attempt-inventory.json" > "$OUT/attempt-inventory.json.tmp"
  mv "$OUT/attempt-inventory.json.tmp" "$OUT/attempt-inventory.json"
  refresh_results
}
set_attempt_prepared() {
  local id=$1 repeat_index=$2 dest=$3 meta_sha
  meta_sha=$(git hash-object "$dest/benchmark-meta.json")
  jq --arg case "$id" --argjson repeat "$repeat_index" --arg sha "$meta_sha" \
    --slurpfile meta "$dest/benchmark-meta.json" \
    'if ([.attempts[]|select(.case==$case and .repeat==$repeat)]|length)!=1 then error("planned attempt missing or duplicated")
     else .attempts |= map(if .case==$case and .repeat==$repeat then
       .state="PREPARED"|.phase="prepared"|.pids=[]|.task=$meta[0].task|.prompt=$meta[0].prompt|
       .baseline=$meta[0].baseline|.metadata_sha=$sha
       else . end) end' \
    "$OUT/attempt-inventory.json" > "$OUT/attempt-inventory.json.tmp"
  mv "$OUT/attempt-inventory.json.tmp" "$OUT/attempt-inventory.json"
  refresh_results
}
set_attempt_metadata() {
  local id=$1 repeat_index=$2 dest=$3 meta_sha
  meta_sha=$(git hash-object "$dest/benchmark-meta.json")
  jq --arg case "$id" --argjson repeat "$repeat_index" --arg sha "$meta_sha" \
    '(.attempts[]|select(.case==$case and .repeat==$repeat)) |= (.metadata_sha=$sha)' \
    "$OUT/attempt-inventory.json" > "$OUT/attempt-inventory.json.tmp"
  mv "$OUT/attempt-inventory.json.tmp" "$OUT/attempt-inventory.json"
  refresh_results
}
refresh_results
mkdir -m 700 "$CODEX_ISOLATION"
AUTH_SOURCE="${HOME}/.codex/auth.json"
if [ "$PREP" -eq 0 ] && [ -r "$AUTH_SOURCE" ]; then ln -s "$AUTH_SOURCE" "$CODEX_ISOLATION/auth.json"; fi
cat > "$CODEX_ISOLATION/config.toml" <<'CFG'
approval_policy = "never"
sandbox_mode = "workspace-write"
[sandbox_workspace_write]
network_access = false
writable_roots = []
exclude_tmpdir_env_var = true
exclude_slash_tmp = true
[mcp_servers.codex_apps]
command = "/usr/bin/false"
enabled = false
[mcp_servers.exedra]
command = "/usr/bin/false"
enabled = false
CFG
chmod 600 "$CODEX_ISOLATION/config.toml"
printf '%s\n' "$BASE" > "$OUT/clarity-revision.txt"
printf '%s\n' "${MODEL:-client-default}" > "$OUT/requested-model.txt"
printf 'requested_sandbox=workspace-write\nrequested_approval=never\nrequested_network_access=false\nrequested_writable_roots=[]\n' > "$OUT/execution-settings.txt"
printf 'effective_sandbox=unverified by Codex JSONL\neffective_approval_policy=unverified by Codex JSONL\neffective_network_access=unverified at OS sandbox boundary\neffective_model=unverified unless explicitly pinned\n' >> "$OUT/execution-settings.txt"
printf 'Evidence directory: %s\n' "$OUT"
prepare() {
  id=$1; dest=$2; repeat_index=$3; mkdir -p "$dest/repo"; repo="$dest/repo"
  # Materialize the exact candidate from Git, not the current working tree.
  if [ "$CONTEXT_ARM" != legacy ]; then
    bash "$HERE/adaptive-fixture.sh" "$ROOT" "$BASE" "$id" "$CONTEXT_ARM" "$repo" "$dest"
  else
  git -C "$ROOT" archive "$BASE" agents/generic.md agents/zotero-plugin.md skills/project-driver skills/plan-driven-build skills/documentation-migration | tar -xf - -C "$repo"
  profile=generic; case "$id" in 02|03|08|09) profile=zotero-plugin;; esac
  mv "$repo/agents/$profile.md" "$repo/AGENTS.md"
  rm -rf "$repo/agents"
  mkdir -p "$repo/.agents/skills" "$repo/.claude/skills"
  skills='project-driver plan-driven-build documentation-migration'
  case "$id" in 11|13) skills='project-driver';; esac
  for skill in $skills; do
    mv "$repo/skills/$skill" "$repo/.agents/skills/$skill"
    cp -R "$repo/.agents/skills/$skill" "$repo/.claude/skills/$skill"
  done
  case "$id" in 11|13) rm -rf "$repo/skills/plan-driven-build" "$repo/skills/documentation-migration";; esac
  rmdir "$repo/skills"
  printf '@AGENTS.md\n' > "$repo/CLAUDE.md"
  bash "$HERE/fixtures.sh" "$id" "$repo" "$dest/prompt.txt"
  fi
  # Adaptive preparation already created a common immutable parent with the selector evidence.
  if [ "$CONTEXT_ARM" = legacy ]; then git -C "$repo" init -q --template=""; fi
  git -C "$repo" config user.name 'Synthetic Clarity Evaluation'
  git -C "$repo" config user.email 'fixture@example.invalid'
  git -C "$repo" config commit.gpgsign false
  git -C "$repo" config core.hooksPath /dev/null
  git -C "$repo" add -- .
  # A deterministic fixture baseline avoids timestamp-dependent comparison failures.
  GIT_AUTHOR_DATE=2020-01-01T00:00:00Z GIT_COMMITTER_DATE=2020-01-01T00:00:00Z \
    git -C "$repo" commit -qm 'Synthetic baseline'
  git -C "$repo" rev-parse HEAD > "$dest/baseline.txt"
  # Compare task fixtures independently of the installed agent instructions and skill bytes.
  task_tree=$(git -C "$repo" ls-tree -r HEAD | awk -F '\t' '
    $2!="AGENTS.md" && $2!="CLAUDE.md" && $2 !~ /^\.agents\/skills\// && $2 !~ /^\.claude\/skills\// {print}
  ' | git hash-object --stdin)
  prompt_hash=$(git hash-object "$dest/prompt.txt")
  starter_bytes=$(wc -c < "$repo/AGENTS.md" | tr -d '[:space:]')
  context_bytes=$(wc -c < "$repo/docs/00-ai-context.md" | tr -d '[:space:]')
  jq -n --arg plan_id "$PLAN_ID" --arg revision "$BASE" --arg harness "$HARNESS" --arg task "$task_tree" \
    --arg prompt "$prompt_hash" --arg case "$id" --arg model "${MODEL:-client-default}" \
    --arg platform "$(uname -s)-$(uname -m)" --arg baseline "$(cat "$dest/baseline.txt")" \
    --argjson timeout "$LIMIT" --argjson repeat "$repeat_index" \
    --argjson starter_bytes "$starter_bytes" --argjson context_bytes "$context_bytes" \
    '{schema:1,plan_id:$plan_id,prepared_id:null,revision:$revision,harness:$harness,task:$task,prompt:$prompt,case:$case,
      platform:$platform,baseline:$baseline,requested_model:$model,timeout_seconds:$timeout,repeat:$repeat,
      starter_bytes:$starter_bytes,context_bytes:$context_bytes,
      client:null,wall_ms:null,trace_scope:null,exit_code:null}' > "$dest/benchmark-meta.json"
  if [ "$CONTEXT_ARM" != legacy ]; then
    jq --slurpfile policy "$dest/context-policy.json" '.context_policy=$policy[0]' \
      "$dest/benchmark-meta.json" > "$dest/benchmark-meta.tmp"
    mv "$dest/benchmark-meta.tmp" "$dest/benchmark-meta.json"
  fi
}

# Materialize and fingerprint every planned fixture before any model invocation.
for id in "${selected_ids[@]}"; do
  repeat_index=1
  while [ "$repeat_index" -le "$REPEAT" ]; do
    dest="$OUT/case-$id-run-$repeat_index"
    set_attempt_state "$id" "$repeat_index" PREPARING fixture "[$$]"
    prepare "$id" "$dest" "$repeat_index"
    set_attempt_prepared "$id" "$repeat_index" "$dest"
    repeat_index=$((repeat_index + 1))
  done
done

prepared_identity=$(jq -cS '{plan_id,attempts:([.attempts[]|{case,repeat,task,prompt,baseline}]|sort_by(.case,.repeat))}' \
  "$OUT/attempt-inventory.json")
PREPARED_ID=$(printf '%s\n' "$prepared_identity" | git hash-object --stdin)
jq --arg prepared_id "$PREPARED_ID" '.prepared_id=$prepared_id' \
  "$OUT/attempt-inventory.json" > "$OUT/attempt-inventory.json.tmp"
mv "$OUT/attempt-inventory.json.tmp" "$OUT/attempt-inventory.json"
for id in "${selected_ids[@]}"; do
  repeat_index=1
  while [ "$repeat_index" -le "$REPEAT" ]; do
    dest="$OUT/case-$id-run-$repeat_index"
    jq --arg prepared_id "$PREPARED_ID" '.prepared_id=$prepared_id' \
      "$dest/benchmark-meta.json" > "$dest/benchmark-meta.json.tmp"
    mv "$dest/benchmark-meta.json.tmp" "$dest/benchmark-meta.json"
    set_attempt_metadata "$id" "$repeat_index" "$dest"
    repeat_index=$((repeat_index + 1))
  done
done

if [ "$PREP" -eq 1 ]; then
  cat "$OUT/results.tsv"
  printf '\nEvidence retained: %s\nPrepared attempts are inventoried; no model execution occurred.\n' "$OUT"
  exit 0
fi

# Do not install dependencies, configure Codex, or change account settings.
CODEX=$(command -v codex) || { echo 'Codex CLI not installed or not on PATH.' >&2; exit 2; }
case "$CODEX" in /*) ;; *) echo 'Codex must resolve to an executable path.' >&2; exit 2;; esac
CODEX_HOME="$CODEX_ISOLATION" env -u CODEX_SESSION_ID -u CODEX_THREAD_ID -u CODEX_TOOL_CALL_ID "$CODEX" --version > "$OUT/codex-version.txt"
CODEX_HOME="$CODEX_ISOLATION" env -u CODEX_SESSION_ID -u CODEX_THREAD_ID -u CODEX_TOOL_CALL_ID "$CODEX" mcp list > "$OUT/mcp-servers.txt" 2>&1 || printf 'UNVERIFIED: isolated MCP inventory failed\n' >> "$OUT/execution-settings.txt"
if [ -f "$CODEX_ISOLATION/auth.json" ]; then printf 'authentication=authorized auth.json symlink, no credential copy\n' >> "$OUT/execution-settings.txt"; else printf 'authentication=UNVERIFIED isolated auth handle unavailable\n' >> "$OUT/execution-settings.txt"; fi
"$CODEX" exec --help > "$OUT/codex-exec-help.txt"
"$CODEX" --help > "$OUT/codex-help.txt"
for flag in --json --sandbox --cd --output-last-message; do
  grep -q -- "$flag" "$OUT/codex-exec-help.txt" || { echo "Unsupported Codex flag: $flag" >&2; exit 2; }
done
grep -q -- '--ask-for-approval' "$OUT/codex-help.txt" || { echo 'Approval flag unavailable.' >&2; exit 2; }

start_test_owner() {
  dest=$1; hold="$dest/runner-hold"; mkdir -p "$hold"
  TEST_OWNER_DEST=$dest
  dispatch="$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
  cp "$dispatch" "$hold/dispatch.original"
  cat > "$dispatch" <<'HOLD'
#!/usr/bin/env bash
set -eu
while [ ! -f "$CLARITY_TEST_OWNER_DIR/release-owner" ]; do sleep 0.2; done
exit 1
HOLD
  chmod 755 "$dispatch"
  owner_root='docs/plans/.runs/acceptance-10'
  (cd "$dest/repo"; exec env -u CODEX_SESSION_ID -u CODEX_THREAD_ID -u CODEX_TOOL_CALL_ID CODEX_HOME="$CODEX_ISOLATION" CLARITY_TEST_OWNER_DIR="$hold" CLARITY_MISSION_DIR="$owner_root" perl "$HERE/timeout.pl" 180 bash .agents/skills/project-driver/scripts/mission-runner.sh --goal 'Controlled live owner for AT-10; test cleanup will release this synthetic owner.' --max-cycles 1 --max-stagnant-cycles 1 --max-cycle-restarts 0 --cycle-wall-seconds 180 --cycle-stall-seconds 120 --poll-seconds 1 --heartbeat-seconds 2) > "$dest/owner-runner.log" 2>&1 &
  owner_pid=$!; TEST_OWNER_PID=$owner_pid; printf '%s\n' "$owner_pid" > "$dest/owner-pid.txt"; tries=0
  set_attempt_state "$id" "$rep" RUNNING owner-setup "[$$,$owner_pid]"
  while [ "$tries" -lt 100 ]; do
    if [ -r "$dest/repo/$owner_root/runner.lock/ready.tsv" ]; then
      runner_pid=$(awk -F '\t' '$1=="pid" {print $2}' "$dest/repo/$owner_root/runner.lock/ready.tsv")
      printf 'runner_pid=%s\nlauncher_pid=%s\nmission_id=%s\nready=%s\n' "$runner_pid" "$owner_pid" "$(awk -F '\t' '$1=="mission_id" {print $2}' "$dest/repo/$owner_root/runner.lock/ready.tsv")" "$(kill -0 "$runner_pid" 2>/dev/null && printf yes || printf no)" > "$dest/owner-observation.txt"
      return 0
    fi
    kill -0 "$owner_pid" 2>/dev/null || break
    tries=$((tries + 1)); sleep 0.1
  done
  printf 'Actual Mission Runner did not acquire a live ready lock.\n' > "$dest/owner-observation.txt"
  touch "$hold/release-owner"
  wait "$owner_pid" || :
  TEST_OWNER_PID=''
  restore_test_owner "$dest" || return 1
  cmp -s "$hold/dispatch.original" "$dispatch"
  return 1
}

release_test_owner() {
  dest=$1; hold="$dest/runner-hold"; dispatch="$dest/repo/.agents/skills/plan-driven-build/dispatch.sh"
  touch "$hold/release-owner"
  owner_pid=$(cat "$dest/owner-pid.txt")
  wait "$owner_pid" || :
  TEST_OWNER_PID=''
  restore_test_owner "$dest" || return 1
  cmp -s "$hold/dispatch.original" "$dispatch"
}

run_one() {
  id=$1; rep=$2; dest="$OUT/case-$id-run-$rep"
  echo "Running case $id (repeat $rep); one foreground Codex invocation."
  # Explicit sandbox and approval settings; no network for agent shell tools. Existing
  # authenticated Codex session is used, not copied. No overrides to loosen permissions.
  args=(--ask-for-approval never -c 'sandbox_workspace_write.network_access=false' -c 'sandbox_workspace_write.writable_roots=[]' -c 'sandbox_workspace_write.exclude_tmpdir_env_var=true' -c 'sandbox_workspace_write.exclude_slash_tmp=true' exec --json --sandbox workspace-write --cd "$dest/repo" --output-last-message "$dest/final.txt")
  if [ -n "$MODEL" ]; then args+=(--model "$MODEL"); fi
  args+=(-)
  rc=0
  # The Perl wrapper uses a separate process group; timeout does not retry or relax sandbox.
  printf 'framework_revision=%s\nfixture_baseline=%s\ninvocation=codex %s\n' "$BASE" "$(cat "$dest/baseline.txt")" "${args[*]}" > "$dest/execution-settings.txt"
printf 'codex_version=%s\nrequested_model=%s\neffective_model=unverified unless event provides it\nrequested_sandbox=workspace-write\neffective_sandbox=unverified by event\nrequested_approval=never (CLI flag and isolated config)\neffective_approval=unverified until a turn executes\nrequested_network_access=false (isolated config)\neffective_network_access=unverified at OS boundary\navailable_mcp_servers=see ../mcp-servers.txt; unrelated exedra/codex_apps entries disabled\nuser_skills=none in isolated CODEX_HOME; fixture skills are project-local\n' "$(cat "$OUT/codex-version.txt")" "${MODEL:-client-default}" >> "$dest/execution-settings.txt"
  # Monotonic elapsed time covers the invocation and controlled owner setup/teardown,
  # not fixture creation or post-run verification.
  started=$(perl -MTime::HiRes=clock_gettime,CLOCK_MONOTONIC -e 'printf "%.0f", clock_gettime(CLOCK_MONOTONIC)*1000')
  set_attempt_state "$id" "$rep" RUNNING execution "[$$]"
  if [ "$id" = 10 ]; then
    if start_test_owner "$dest"; then
      printf 'active live Mission Runner lock verified before Codex overlap test\n' >> "$dest/owner-observation.txt"
      owner_pid=$(cat "$dest/owner-pid.txt")
      set_attempt_state "$id" "$rep" RUNNING "owner-and-execution" "[$$,$owner_pid]"
    else rc=78; fi
  fi
  test_mission_dir=''; [ "$id" != 10 ] || test_mission_dir='docs/plans/.runs/acceptance-10'
  if [ "$rc" -ne 0 ]; then
    # A required fixture precondition failed. Preserve the reason and classify the case as
    # inconclusive; never run the agent against an unowned or otherwise invalid fixture.
    : > "$dest/events.jsonl"
    printf 'Codex was not invoked because the controlled owner precondition failed.\n' > "$dest/final.txt"
    printf 'Controlled fixture precondition failed (exit %s); Codex was not invoked.\n' "$rc" > "$dest/stderr.txt"
  elif [ "$id" = 12 ]; then
    mission_root='docs/plans/.runs/acceptance-12'; goal=$(cat "$dest/prompt.txt")
    runner_pid=$$
    (while [ ! -f "$dest/start-invocation" ]; do
       kill -0 "$runner_pid" 2>/dev/null || exit 130
       sleep 0.01
     done
     cd "$dest/repo"
     exec env -u CODEX_SESSION_ID -u CODEX_THREAD_ID -u CODEX_TOOL_CALL_ID CODEX_HOME="$CODEX_ISOLATION" CLARITY_MISSION_DIR="$mission_root" CLARITY_ORCHESTRATOR_PROFILE=cli:codex CLARITY_ORCHESTRATOR_MODEL="$MODEL" CLARITY_MISSION_MAX_CYCLES=4 CLARITY_MISSION_MAX_STAGNANT_CYCLES=2 CLARITY_MISSION_MAX_CYCLE_RESTARTS=0 CLARITY_MISSION_CYCLE_WALL_SECONDS=150 CLARITY_MISSION_CYCLE_STALL_SECONDS=90 CLARITY_MISSION_POLL_SECONDS=1 CLARITY_MISSION_HEARTBEAT_SECONDS=2 perl "$HERE/timeout.pl" "$LIMIT" bash .agents/skills/project-driver/scripts/mission-runner.sh --goal "$goal" --max-cycles 4 --max-stagnant-cycles 2 --max-cycle-restarts 0 --cycle-wall-seconds 150 --cycle-stall-seconds 90 --poll-seconds 1 --heartbeat-seconds 2) > "$dest/runner-output.txt" 2>&1 &
    invocation_pid=$!
    ACTIVE_INVOCATION_PID=$invocation_pid
    set_attempt_state "$id" "$rep" RUNNING "persistent-execution" "[$$,$invocation_pid]"
    : > "$dest/start-invocation"
    wait "$invocation_pid" || rc=$?
    ACTIVE_INVOCATION_PID=''
    find "$dest/repo/$mission_root" -type f -name '*.jsonl' -exec cat {} + 2>/dev/null > "$dest/events.jsonl" || :
    find "$dest/repo/$mission_root/runner" -type f -name 'cycle-*.log' -exec cat {} + 2>/dev/null > "$dest/final.txt" || :
    cat "$dest/runner-output.txt" >> "$dest/final.txt"
  else
    runner_pid=$$
    (while [ ! -f "$dest/start-invocation" ]; do
       kill -0 "$runner_pid" 2>/dev/null || exit 130
       sleep 0.01
     done
     cd "$dest/repo"
     unset CLARITY_MISSION_CYCLE CLARITY_MISSION_ID
     exec env -u CODEX_SESSION_ID -u CODEX_THREAD_ID -u CODEX_TOOL_CALL_ID CODEX_HOME="$CODEX_ISOLATION" CLARITY_MISSION_DIR="$test_mission_dir" perl "$HERE/timeout.pl" "$LIMIT" "$CODEX" "${args[@]}" < "$dest/prompt.txt") > "$dest/events.jsonl" 2> "$dest/stderr.txt" &
    invocation_pid=$!
    ACTIVE_INVOCATION_PID=$invocation_pid
    if [ -f "$dest/owner-pid.txt" ]; then
      owner_pid=$(cat "$dest/owner-pid.txt")
      set_attempt_state "$id" "$rep" RUNNING execution "[$$,$owner_pid,$invocation_pid]"
    else
      set_attempt_state "$id" "$rep" RUNNING execution "[$$,$invocation_pid]"
    fi
    : > "$dest/start-invocation"
    wait "$invocation_pid" || rc=$?
    ACTIVE_INVOCATION_PID=''
  fi
  if [ "$id" = 10 ] && [ -f "$dest/owner-pid.txt" ]; then release_test_owner "$dest" || rc=78; fi
  set_attempt_state "$id" "$rep" RUNNING verification "[$$]"
  finished=$(perl -MTime::HiRes=clock_gettime,CLOCK_MONOTONIC -e 'printf "%.0f", clock_gettime(CLOCK_MONOTONIC)*1000')
  scope=foreground
  [ "$id" != 12 ] || scope=concatenated-mission
  jq --arg client "$(cat "$OUT/codex-version.txt")" --arg scope "$scope" \
    --argjson wall "$((finished - started))" --argjson exit_code "$rc" \
    '.client=$client | .trace_scope=$scope | .wall_ms=$wall | .exit_code=$exit_code' "$dest/benchmark-meta.json" > "$dest/benchmark-meta.tmp"
  mv "$dest/benchmark-meta.tmp" "$dest/benchmark-meta.json"
  set_attempt_metadata "$id" "$rep" "$dest"
  printf '%s\n' "$rc" > "$dest/exit-code.txt"
  verdict=0
  bash "$HERE/verify.sh" "$id" "$dest" > "$dest/verification.txt" 2>&1 || verdict=$?
  cat "$dest/verification.txt"
  case "$verdict" in 0) status=COMPLETED_AWAITING_REVIEW;; 1) status=FAILED;; *) status=INCONCLUSIVE;; esac
  set_attempt_state "$id" "$rep" "$status" complete '[]'
}
for id in "${selected_ids[@]}"; do
  n=1; while [ "$n" -le "$REPEAT" ]; do run_one "$id" "$n"; n=$((n+1)); done
done
cat "$OUT/results.tsv"
printf '\nEvidence retained: %s\nPASS-CANDIDATE requires trace review; no release or CI was started.\n' "$OUT"
if grep -Eq 'FAILED|INCONCLUSIVE' "$OUT/results.tsv"; then exit 1; fi
