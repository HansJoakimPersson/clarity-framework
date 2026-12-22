#!/usr/bin/env bash
set -euo pipefail
trap 'rc=$?; case $- in *e*) printf "benchmark-test: unexpected failure at line %s (status %s)\n" "$LINENO" "$rc" >&2 ;; esac' ERR
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
lab=$(mktemp -d)
prepared=''
prepared_all=''
remove_fixture_tree() {
  local path=$1
  [ -d "$path" ] || return 0
  if rm -rf -- "$path" 2>/dev/null; then return 0; fi
  [ -d "$path" ] || return 0
  # Finder may create .DS_Store while the private synthetic tree is being removed.
  find "$path" -type f -name .DS_Store -exec rm -f -- {} + 2>/dev/null || return 1
  rm -rf -- "$path"
}
cleanup() {
  local rc=$? cleanup_rc=0 path
  trap - EXIT HUP INT TERM
  remove_fixture_tree "$lab" || cleanup_rc=1
  for path in "$prepared" "$prepared_all"; do
    [ -n "$path" ] || continue
    case "$path" in
      /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;;
      *) printf 'benchmark-test: refusing cleanup outside its synthetic fixture root\n' >&2; cleanup_rc=1; continue ;;
    esac
    remove_fixture_tree "$path" || cleanup_rc=1
  done
  [ "$rc" -eq 0 ] || exit "$rc"
  [ "$cleanup_rc" -eq 0 ] || exit 1
  exit 0
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
a=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
b=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
h=cccccccccccccccccccccccccccccccccccccccc
e=dddddddddddddddddddddddddddddddddddddddd
fixture() {
  local root=$1 revision=$2 input=$3
  mkdir -p "$root/case-01-run-1"
  printf 'case\trepeat\tstatus\tdetail\n01\t1\tPASS-CANDIDATE\tignored\n' > "$root/results.tsv"
  local dest="$root/case-01-run-1"
  jq -n --arg rev "$revision" --arg h "$h" --arg b "$b" \
    '{schema:1,revision:$rev,harness:$h,task:$h,prompt:$h,baseline:$b,case:"01",repeat:1,
      requested_model:"fixture-model",client:"codex fixture",platform:"fixture",timeout_seconds:60,
      wall_ms:1000,trace_scope:"foreground",exit_code:0,starter_bytes:100,context_bytes:200}' > "$dest/benchmark-meta.json"
  printf '{"type":"turn.completed","usage":{"input_tokens":%s,"cached_input_tokens":20,"output_tokens":5}}\n' "$input" > "$dest/events.jsonl"
  local evidence_id
  evidence_id=$(bash "$here/benchmark.sh" collect "$root" | jq -er '.attempts[0].evidence_id')
  jq --arg e "$e" --arg evidence_id "$evidence_id" '.+{evidence_id:$evidence_id,outcome:"PASS",controls_verified:true,effective_model:"fixture-model",
    environment_id:$e,all_agent_usage_observed:true,agent_calls:1,retries:0,interventions:0,rework:0}' \
    "$dest/benchmark-meta.json" > "$dest/benchmark-review.json"
}
fixture "$lab/base" "$a" 100
fixture "$lab/target" "$b" 80
collect() { bash "$here/benchmark.sh" collect "$1"; }
# Keep provider/model identifiers valid while rejecting path-shaped summary labels.
fixture "$lab/provider-model" "$a" 100
provider_meta="$lab/provider-model/case-01-run-1/benchmark-meta.json"
jq '.requested_model="vendor/model-v1"' "$provider_meta" > "$lab/provider-meta"
mv "$lab/provider-meta" "$provider_meta"
rm "$lab/provider-model/case-01-run-1/benchmark-review.json"
collect "$lab/provider-model" | jq -e '.attempts[0].requested_model=="vendor/model-v1"' >/dev/null
fixture "$lab/path-model" "$a" 100
path_model_meta="$lab/path-model/case-01-run-1/benchmark-meta.json"
jq '.requested_model="/Users/example/private-model"' "$path_model_meta" > "$lab/path-model-meta"
mv "$lab/path-model-meta" "$path_model_meta"
if collect "$lab/path-model" > /dev/null 2>&1; then
  echo 'FAIL benchmark: absolute model path accepted into summary' >&2; exit 1
fi
fixture "$lab/relative-path" "$a" 100
relative_meta="$lab/relative-path/case-01-run-1/benchmark-meta.json"
jq '.requested_model="../private/model-cache"' "$relative_meta" > "$lab/relative-meta"
mv "$lab/relative-meta" "$relative_meta"
if collect "$lab/relative-path" > /dev/null 2>&1; then
  echo 'FAIL benchmark: relative model path accepted into summary' >&2; exit 1
fi
fixture "$lab/path-client" "$a" 100
path_client_meta="$lab/path-client/case-01-run-1/benchmark-meta.json"
jq '.client="Codex /Users/example/private-project"' "$path_client_meta" > "$lab/path-client-meta"
mv "$lab/path-client-meta" "$path_client_meta"
if collect "$lab/path-client" > /dev/null 2>&1; then
  echo 'FAIL benchmark: embedded client path accepted into summary' >&2; exit 1
fi
fixture "$lab/windows-path" "$a" 100
windows_meta="$lab/windows-path/case-01-run-1/benchmark-meta.json"
jq '.client="C:/Users/example/private-project"' "$windows_meta" > "$lab/windows-meta"
mv "$lab/windows-meta" "$windows_meta"
if collect "$lab/windows-path" > /dev/null 2>&1; then
  echo 'FAIL benchmark: Windows path accepted into summary' >&2; exit 1
fi
fixture "$lab/file-uri" "$a" 100
file_uri_meta="$lab/file-uri/case-01-run-1/benchmark-meta.json"
jq '.client="file:///Users/example/private-project"' "$file_uri_meta" > "$lab/file-uri-meta"
mv "$lab/file-uri-meta" "$file_uri_meta"
if collect "$lab/file-uri" > /dev/null 2>&1; then
  echo 'FAIL benchmark: local file URI accepted into summary' >&2; exit 1
fi
compare() { bash "$here/benchmark.sh" compare "$lab/base.json" "$lab/target.json"; }
attach_complete_inventory() {
  local input=$1 output=$2 revision harness model platform timeout started_at keys prepared identity prepared_identity plan_id prepared_id inventory
  revision=$(jq -r '.attempts[0].revision' "$input")
  harness=$(jq -r '.attempts[0].harness' "$input")
  model=$(jq -r '.attempts[0].requested_model' "$input")
  platform=$(jq -r '.attempts[0].platform' "$input")
  timeout=$(jq -r '.attempts[0].timeout_seconds' "$input")
  started_at=$(jq -r '.inventory.started_at // "2026-01-01T00:00:00Z"' "$input")
  keys=$(jq -c '[.attempts[]|{case,repeat}]' "$input")
  identity=$(jq -cnS --arg revision "$revision" --arg harness "$harness" --arg started_at "$started_at" \
    --arg requested_model "$model" --arg platform "$platform" --argjson timeout "$timeout" \
    --argjson attempts "$keys" \
    '{schema:1,revision:$revision,harness:$harness,started_at:$started_at,
      requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
      attempts:[$attempts[]|{case,repeat}]}')
  plan_id=$(printf '%s\n' "$identity" | git hash-object --stdin)
  prepared=$(jq -c '[.attempts[]|{case,repeat,task,prompt,baseline}]|sort_by(.case,.repeat)' "$input")
  prepared_identity=$(jq -cnS --arg plan_id "$plan_id" --argjson attempts "$prepared" \
    '{plan_id:$plan_id,attempts:$attempts}')
  prepared_id=$(printf '%s\n' "$prepared_identity" | git hash-object --stdin)
  inventory=$(jq -c --arg plan_id "$plan_id" --arg prepared_id "$prepared_id" \
    --arg revision "$revision" --arg harness "$harness" --arg requested_model "$model" \
    --arg platform "$platform" --arg started_at "$started_at" --argjson timeout "$timeout" \
    '{plan_id:$plan_id,prepared_id:$prepared_id,revision:$revision,harness:$harness,started_at:$started_at,
      requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
      intended_attempt_count:(.attempts|length),
      planned_attempts:(.attempts|map({case,repeat,state,phase,task,prompt,baseline})),
      state_counts:(.attempts|group_by(.state)|map({state:.[0].state,count:length}))}' "$input")
  jq --arg plan_id "$plan_id" --arg prepared_id "$prepared_id" --argjson inventory "$inventory" \
    '.inventory=$inventory | .attempts|=map(.plan_id=$plan_id|.prepared_id=$prepared_id)' \
    "$input" > "$output"
}
collect "$lab/base" > "$lab/base.json"
collect "$lab/target" > "$lab/target.json"
attach_complete_inventory "$lab/base.json" "$lab/base-complete.json"
attach_complete_inventory "$lab/target.json" "$lab/target-complete.json"
jq '.inventory.started_at="/Users/sensitive/private-timestamp"' \
  "$lab/target-complete.json" > "$lab/private-timestamp-summary.json"
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/private-timestamp-summary.json" |
  jq -e '(.candidate_inventory_complete|not) and .pairs[0].delta==null' >/dev/null
jq '.attempts[0].phase="/Users/sensitive/private-phase" |
    .inventory.planned_attempts[0].phase="/Users/sensitive/private-phase"' \
  "$lab/target-complete.json" > "$lab/private-phase-summary.json"
if bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/private-phase-summary.json" \
  > "$lab/private-phase-summary.out" 2>&1; then
  echo 'FAIL benchmark: path-like lifecycle phase accepted in summary' >&2; exit 1
fi
if grep -F '/Users/sensitive/' "$lab/private-phase-summary.out" >/dev/null; then
  echo 'FAIL benchmark: private metadata leaked in comparator diagnostics' >&2; exit 1
fi
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/target-complete.json" > "$lab/comparison"
jq -e '.baseline_inventory_complete and .candidate_inventory_complete and
  .pairs[0].state=="matched-reviewed-pass" and
  .pairs[0].baseline_lifecycle=="INDEPENDENTLY_REVIEWED" and
  .pairs[0].candidate_lifecycle=="INDEPENDENTLY_REVIEWED" and
  .pairs[0].delta.usage.input==-20 and .pairs[0].delta.usage.uncached_input==-20 and
  .pairs[0].delta.wall_ms==0' "$lab/comparison" >/dev/null
# Reject malformed persisted summaries rather than attempting metric arithmetic on them.
jq '.attempts[0].wall_ms="fast"' "$lab/target-complete.json" > "$lab/invalid-counter-summary.json"
if bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/invalid-counter-summary.json" \
  > /dev/null 2>&1; then
  echo 'FAIL benchmark: nonnumeric summary metric accepted' >&2; exit 1
fi
jq '.attempts[0].automatic="FAIL" | .attempts[0].state="FAILED"' \
  "$lab/target-complete.json" > "$lab/contradictory-pass-summary.json"
if bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/contradictory-pass-summary.json" \
  > /dev/null 2>&1; then
  echo 'FAIL benchmark: reviewed pass contradicted by failed automatic result' >&2; exit 1
fi
jq '.attempts[0].automatic="FAIL" | .attempts[0].reviewed="UNREVIEWED" |
    .attempts[0].state="COMPLETED_AWAITING_REVIEW"' \
  "$lab/target-complete.json" > "$lab/contradictory-lifecycle-summary.json"
if bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/contradictory-lifecycle-summary.json" \
  > /dev/null 2>&1; then
  echo 'FAIL benchmark: automatic failure with awaiting-review lifecycle accepted' >&2; exit 1
fi
jq '.attempts[0].requested_model="/Users/example/private-model"' \
  "$lab/target-complete.json" > "$lab/unsafe-label-summary.json"
if bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/unsafe-label-summary.json" \
  > /dev/null 2>&1; then
  echo 'FAIL benchmark: unsafe label accepted from persisted summary' >&2; exit 1
fi
# Aggregate metrics count all intended attempts, while paired medians use reviewed passes only.
make_metric_fixture() {
  local input=$1 output=$2 failed_last=$3
  jq --argjson failed "$failed_last" '
    .attempts[0] as $first
    | .attempts = [
        ($first | .repeat=1 | .wall_ms=1000 | .usage.input=100 | .usage.cached_input=20 | .usage.output=5 | .uncached_input=80),
        ($first | .repeat=2 | .wall_ms=3000 | .usage.input=300 | .usage.cached_input=40 | .usage.output=15 | .uncached_input=260),
        ($first | .repeat=3 | .wall_ms=5000 | .usage.input=500 | .usage.cached_input=60 | .usage.output=25 | .uncached_input=440)
      ]
    | if $failed then .attempts[2].reviewed="FAIL" | .attempts[2].state="INDEPENDENTLY_REVIEWED" | .attempts[2].automatic="FAIL" | .attempts[2].wall_ms=6000 | .attempts[2].usage.input=600 | .attempts[2].uncached_input=540 else . end
  ' "$input" > "$output"
}
make_metric_fixture "$lab/base-complete.json" "$lab/metric-base-raw.json" false
make_metric_fixture "$lab/target-complete.json" "$lab/metric-target-raw.json" true
jq '.attempts[0] |= (.wall_ms=2000 | .usage.input=200 | .usage.cached_input=30 | .usage.output=10 | .uncached_input=170)' \
  "$lab/metric-target-raw.json" > "$lab/metric-target-adjusted.json"
# Adjust the remaining successful candidate attempt; retain the third as a measured failure.
jq '.attempts[1] |= (.wall_ms=4000 | .usage.input=400 | .usage.cached_input=50 | .usage.output=20 | .uncached_input=350)' \
  "$lab/metric-target-adjusted.json" > "$lab/metric-target-final.json"
attach_complete_inventory "$lab/metric-base-raw.json" "$lab/metric-base.json"
attach_complete_inventory "$lab/metric-target-final.json" "$lab/metric-target.json"
bash "$here/benchmark.sh" compare "$lab/metric-base.json" "$lab/metric-target.json" > "$lab/metric-comparison"
jq -e '
  .metrics.baseline.success_rate==1 and .metrics.candidate.success_rate==(2/3) and
  .metrics.matched_successful_pairs==2 and
  .metrics.median_elapsed_ms.baseline==2000 and
  .metrics.median_elapsed_ms.candidate==3000 and
  .metrics.median_elapsed_ms.delta==1000 and
  .metrics.median_usage_tokens.input.baseline==200 and
  .metrics.median_usage_tokens.input.candidate==300 and
  .metrics.median_usage_tokens.input.delta==100 and
  .metrics.all_attempt_cost.candidate.wall_ms.known_total==12000 and
  .metrics.all_attempt_cost.candidate.wall_ms.complete_total==12000 and
  .metrics.all_attempt_cost.candidate.usage_tokens.input.known_total==1200 and
  .metrics.all_attempt_cost.candidate.usage_tokens.input.complete_total==1200
' "$lab/metric-comparison" >/dev/null
jq '.attempts[0].usage.input=null | .attempts[0].uncached_input=null' \
  "$lab/metric-target.json" > "$lab/metric-unknown.json"
bash "$here/benchmark.sh" compare "$lab/metric-base.json" "$lab/metric-unknown.json" |
  jq -e '.metrics.median_usage_tokens.input.candidate==null and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.measured_count==2 and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.unknown_count==1 and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.known_total==1000 and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.complete_total==null' >/dev/null
jq '.attempts[0].all_agent_usage_observed=false' "$lab/metric-target.json" > "$lab/metric-uncovered.json"
bash "$here/benchmark.sh" compare "$lab/metric-base.json" "$lab/metric-uncovered.json" |
  jq -e '.metrics.median_usage_tokens.input.candidate==null and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.measured_count==2 and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.unknown_count==1 and
    .metrics.all_attempt_cost.candidate.usage_tokens.input.complete_total==null' >/dev/null
 jq '.inventory.planned_attempts[0].task="eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"' \
  "$lab/target-complete.json" > "$lab/tampered-target.json"
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/tampered-target.json" |
  jq -e '(.candidate_inventory_complete|not) and
    .pairs[0].state=="unverified-attempt-inventory" and .pairs[0].delta==null' >/dev/null
jq '.inventory.requested_model="tampered-model"' "$lab/target-complete.json" > "$lab/tampered-metadata.json"
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/tampered-metadata.json" |
  jq -e '(.candidate_inventory_complete|not) and
    .pairs[0].state=="unverified-attempt-inventory" and .pairs[0].delta==null' >/dev/null
jq '.inventory.platform="tampered-platform" | .inventory.timeout_seconds+=1' \
  "$lab/target-complete.json" > "$lab/tampered-runtime.json"
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/tampered-runtime.json" |
  jq -e '(.candidate_inventory_complete|not) and .pairs[0].delta==null' >/dev/null
jq '.inventory.planned_attempts[0].phase="tampered-phase" |
    .inventory.state_counts[0].count+=1' "$lab/target-complete.json" > "$lab/tampered-lifecycle.json"
bash "$here/benchmark.sh" compare "$lab/base-complete.json" "$lab/tampered-lifecycle.json" |
  jq -e '(.candidate_inventory_complete|not) and .pairs[0].delta==null' >/dev/null
compare | jq -e '(.baseline_inventory_complete|not) and (.candidate_inventory_complete|not) and
  .pairs[0].state=="unverified-attempt-inventory" and .pairs[0].delta==null' >/dev/null
jq -e '.attempts[0].usage.reasoning_output==null' "$lab/base.json" >/dev/null
dest="$lab/target/case-01-run-1"
cp "$dest/benchmark-review.json" "$lab/review"
rm "$dest/benchmark-review.json"
collect "$lab/target" > "$lab/target.json"
compare | jq -e '.pairs[0].state=="unverified-conditions" and .pairs[0].delta==null' >/dev/null
cp "$lab/review" "$dest/benchmark-review.json"
# Different fixture/prompt/conditions must not yield deltas.
cp "$dest/benchmark-meta.json" "$lab/meta"
jq --arg a "$a" '.task=$a' "$lab/meta" > "$dest/benchmark-meta.json"
# Old review cannot silently bind to changed evidence. Re-review explicitly in fixture.
if collect "$lab/target" > /dev/null 2>&1; then echo 'FAIL benchmark: stale review accepted' >&2; exit 1; fi
rm "$dest/benchmark-review.json"
id=$(collect "$lab/target" | jq -er '.attempts[0].evidence_id')
jq --arg id "$id" '.evidence_id=$id' "$lab/review" > "$dest/benchmark-review.json"
collect "$lab/target" > "$lab/target.json"
compare | jq -e '.pairs[0].state=="different-conditions" and .pairs[0].delta==null' >/dev/null
cp "$lab/meta" "$dest/benchmark-meta.json"
# Different synthetic fixture baselines are incomparable even when task and runtime match.
fixture "$lab/baseline-target" "$b" 75
baseline_dest="$lab/baseline-target/case-01-run-1"
jq --arg baseline "$e" '.baseline=$baseline' "$baseline_dest/benchmark-meta.json" > "$lab/baseline-meta"
mv "$lab/baseline-meta" "$baseline_dest/benchmark-meta.json"
rm "$baseline_dest/benchmark-review.json"
baseline_id=$(collect "$lab/baseline-target" | jq -er '.attempts[0].evidence_id')
jq --arg baseline "$e" --arg id "$baseline_id" '.baseline=$baseline | .evidence_id=$id' \
  "$lab/review" > "$baseline_dest/benchmark-review.json"
collect "$lab/baseline-target" > "$lab/baseline-target.json"
bash "$here/benchmark.sh" compare "$lab/base.json" "$lab/baseline-target.json" |
  jq -e '.pairs[0].state=="different-conditions" and .pairs[0].delta==null' >/dev/null
# Keep edge-case reports isolated from the matched-pass comparison fixtures.
fixture "$lab/edge-target" "$b" 75
edge_dest="$lab/edge-target/case-01-run-1"
jq '.environment_id="eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"' "$edge_dest/benchmark-review.json" > "$lab/edge-review"
mv "$lab/edge-review" "$edge_dest/benchmark-review.json"
collect "$lab/edge-target" > "$lab/edge.json"
bash "$here/benchmark.sh" compare "$lab/base.json" "$lab/edge.json" |
  jq -e '.pairs[0].state=="unverified-conditions" and .pairs[0].delta==null' >/dev/null
jq '.retries=-1' "$edge_dest/benchmark-review.json" > "$lab/invalid-review"
mv "$lab/invalid-review" "$edge_dest/benchmark-review.json"
if collect "$lab/edge-target" > /dev/null 2>&1; then echo 'FAIL benchmark: invalid review counter accepted' >&2; exit 1; fi
printf '{malformed\n' > "$edge_dest/benchmark-review.json"
if collect "$lab/edge-target" > /dev/null 2>&1; then echo 'FAIL benchmark: malformed review accepted' >&2; exit 1; fi

# Failed-attempt measurements remain in the attempt record but cannot appear as a successful delta.
fixture "$lab/failed-target" "$b" 31
failed_dest="$lab/failed-target/case-01-run-1"
sed 's/PASS-CANDIDATE/FAIL/' "$lab/failed-target/results.tsv" > "$lab/failed-results"
mv "$lab/failed-results" "$lab/failed-target/results.tsv"
jq '.exit_code=1' "$failed_dest/benchmark-meta.json" > "$lab/failed-meta"
mv "$lab/failed-meta" "$failed_dest/benchmark-meta.json"
rm "$failed_dest/benchmark-review.json"
failed_id=$(collect "$lab/failed-target" | jq -er '.attempts[0].evidence_id')
jq --arg id "$failed_id" '.evidence_id=$id | .outcome="FAIL" | .controls_verified=false' \
  "$lab/review" > "$failed_dest/benchmark-review.json"
collect "$lab/failed-target" > "$lab/failed.json"
jq -e '.attempts[0] | .automatic=="FAIL" and .reviewed=="FAIL" and
  .usage.input==31 and .usage.output==5' "$lab/failed.json" >/dev/null
bash "$here/benchmark.sh" compare "$lab/base.json" "$lab/failed.json" |
  jq -e '.pairs[0].delta==null and .candidate_outcomes==[{outcome:"FAIL",count:1}]' >/dev/null
# An inventory/result label cannot claim a completed candidate when its bound client exit failed.
fixture "$lab/contradictory" "$b" 44
contradictory_dest="$lab/contradictory/case-01-run-1"
rm "$contradictory_dest/benchmark-review.json"
jq '.exit_code=1' "$contradictory_dest/benchmark-meta.json" > "$lab/contradictory-meta"
mv "$lab/contradictory-meta" "$contradictory_dest/benchmark-meta.json"
if collect "$lab/contradictory" > /dev/null 2>&1; then
  echo 'FAIL benchmark: completed candidate with failed client exit accepted' >&2; exit 1
fi
# Unobserved worker usage cannot be treated as complete.
jq '.all_agent_usage_observed=false' "$lab/review" > "$dest/benchmark-review.json"
collect "$lab/target" > "$lab/target.json"
compare | jq -e '.pairs[0].state=="unverified-attempt-inventory" and
  .pairs[0].delta==null and .pairs[0].baseline_observed.usage.input==100 and
  .pairs[0].candidate_observed.usage.input==80' >/dev/null
cp "$lab/review" "$dest/benchmark-review.json"
# Failed run cannot be upgraded to PASS by the review file.
sed 's/PASS-CANDIDATE/FAIL/' "$lab/target/results.tsv" > "$lab/results"
cp "$lab/results" "$lab/target/results.tsv"
if collect "$lab/target" > /dev/null 2>&1; then echo 'FAIL benchmark: invalid pass accepted' >&2; exit 1; fi
rm "$dest/benchmark-review.json"
id=$(collect "$lab/target" | jq -er '.attempts[0].evidence_id')
jq --arg id "$id" '.outcome="FAIL" | .evidence_id=$id' "$lab/review" > "$dest/benchmark-review.json"
collect "$lab/target" > "$lab/target.json"
compare | jq -e '.candidate_outcomes==[{outcome:"FAIL",count:1}] and .pairs[0].delta==null' >/dev/null
# Complete multi-turn counters are summed; a missing counter in any turn remains unknown.
rm "$dest/benchmark-review.json"
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":10,"cached_input_tokens":3,"output_tokens":2}}' \
  '{"type":"turn.completed","usage":{"input_tokens":20,"output_tokens":4}}' > "$dest/events.jsonl"
collect "$lab/target" | jq -e '.attempts[0] | .usage.input==30 and .usage.output==6 and .usage.cached_input==null and .uncached_input==null' >/dev/null
# Malformed trace stays unknown; never turns into zero.
printf 'not json\n' > "$dest/events.jsonl"
collect "$lab/target" | jq -e '.attempts[0].usage.input==null and .attempts[0].trace_complete==false' >/dev/null
# Missing counters remain unknown, but malformed or negative reported counters are rejected.
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":-1}}' > "$dest/events.jsonl"
if collect "$lab/target" > /dev/null 2>&1; then echo 'FAIL benchmark: negative token counter accepted' >&2; exit 1; fi
printf '%s\n' '{"type":"turn.completed","usage":{"output_tokens":"5"}}' > "$dest/events.jsonl"
if collect "$lab/target" > /dev/null 2>&1; then echo 'FAIL benchmark: non-numeric token counter accepted' >&2; exit 1; fi
printf '%s\n' '{"type":"turn.completed","usage":[]}' > "$dest/events.jsonl"
if collect "$lab/target" > /dev/null 2>&1; then echo 'FAIL benchmark: malformed usage object accepted' >&2; exit 1; fi
# Missing counterpart is retained, not dropped from comparison.
jq '.attempts[0].case="02"' "$lab/base.json" > "$lab/target.json"
compare | jq -e '(.pairs|length)==2 and all(.pairs[];.state=="missing-attempt")' >/dev/null
# Exercise real preparation from current immutable Git objects; never invoke a model.
root=$(git -C "$here" rev-parse --show-toplevel)
revision=$(git -C "$root" rev-parse HEAD)
(cd "$root" && bash "$here/run.sh" --revision "$revision" --case 01 --prepare-only) > "$lab/prepare.log"
prepared=$(sed -n 's/^Evidence directory: //p' "$lab/prepare.log")
case "$prepared" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected prepared fixture location' >&2; exit 1 ;; esac
# Only this freshly created synthetic fixture belongs to the test.
test ! -L "$prepared/codex-home/auth.json"
collect "$prepared" | jq -e --arg rev "$revision" '
  .attempts[0] | .revision==$rev and .automatic=="PREPARED" and
  .wall_ms==null and .usage.input==null and .starter_bytes>0 and .context_bytes>0' >/dev/null

# Every selected case and repetition must exist in the plan before any invocation.
(cd "$root" && bash "$here/run.sh" --revision "$revision" --case all --repeat 2 --prepare-only) > "$lab/prepare-all.log"
prepared_all=$(sed -n 's/^Evidence directory: //p' "$lab/prepare-all.log")
case "$prepared_all" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected full-plan fixture location' >&2; exit 1;; esac
collect "$prepared_all" | jq -e '
  .inventory.intended_attempt_count==26 and (.attempts|length)==26 and
  ([.attempts[].state]|unique)==["PREPARED"] and
  ([.attempts[]|select(.repeat==1)]|length)==13 and
  ([.attempts[]|select(.repeat==2)]|length)==13 and
  ([.attempts[].case]|unique|length)==13
' >/dev/null

# Project-driver-only cases must declare exactly the managed skills actually installed.
for fixture_case in 11 13; do
  (cd "$root" && bash "$here/run.sh" --revision "$revision" --case "$fixture_case" --prepare-only) > "$lab/prepare-project-driver-only.log"
  prepared_only=$(sed -n 's/^Evidence directory: //p' "$lab/prepare-project-driver-only.log")
  case "$prepared_only" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) echo 'unexpected prepared fixture location' >&2; exit 1 ;; esac
  context="$prepared_only/case-$fixture_case-run-1/repo/docs/00-ai-context.md"
  grep -Fxq 'skills: project-driver' "$context"
  test -f "$prepared_only/case-$fixture_case-run-1/repo/.agents/skills/project-driver/SKILL.md"
  test -f "$prepared_only/case-$fixture_case-run-1/repo/.claude/skills/project-driver/SKILL.md"
  test ! -e "$prepared_only/case-$fixture_case-run-1/repo/.agents/skills/plan-driven-build"
  test ! -e "$prepared_only/case-$fixture_case-run-1/repo/.agents/skills/documentation-migration"
  remove_fixture_tree "$prepared_only"
done

# The real runner lifecycle is exercised with a synthetic CLI that never contacts a model service.
bash "$here/run-interruption-test.sh"

# A planned inventory keeps unstarted and interrupted attempts visible alongside completed work.
plan_root="$lab/planned"
mkdir -p "$plan_root"
# Use an impossible PID so the fixture cannot race with operating-system PID reuse.
stale_pid=2147483647
planned='[]'
for case_id in 01 02 03 04 05 06 07 08; do
  state=NOT_STARTED; task=null; prompt=null; baseline=null; pids='[]'
  case "$case_id" in
    01) state=PREPARED; task="$h"; prompt="$e"; baseline="$b" ;;
    03) state=RUNNING; pids="[$stale_pid]" ;;
    04) state=FAILED; task="$h"; prompt="$e"; baseline="$b" ;;
    05) state=INCONCLUSIVE; task="$h"; prompt="$e"; baseline="$b" ;;
    06|07) state=COMPLETED_AWAITING_REVIEW; task="$h"; prompt="$e"; baseline="$b" ;;
    08) state=INTERRUPTED ;;
  esac
  planned=$(jq -cn --argjson current "$planned" --arg case "$case_id" --arg state "$state" \
    --arg task "$task" --arg prompt "$prompt" --arg baseline "$baseline" --argjson pids "$pids" \
    '$current+[{case:$case,repeat:1,state:$state,phase:"fixture",pids:$pids,
      task:(if $task=="null" then null else $task end),
      prompt:(if $prompt=="null" then null else $prompt end),
      baseline:(if $baseline=="null" then null else $baseline end),metadata_sha:null}]')
done
started_at=2026-01-01T00:00:00Z
identity=$(jq -cnS --arg revision "$a" --arg harness "$h" --arg started_at "$started_at" \
  --arg requested_model fixture-model --arg platform fixture --argjson timeout 60 \
  --argjson attempts "$(jq -cn --argjson planned "$planned" '[ $planned[]|{case,repeat}]')" \
  '{schema:1,revision:$revision,harness:$harness,started_at:$started_at,
    requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,attempts:$attempts}')
plan_id=$(printf '%s\n' "$identity" | git hash-object --stdin)
prepared_identity=$(jq -cnS --arg plan_id "$plan_id" --argjson attempts "$planned" \
  '{plan_id:$plan_id,attempts:([$attempts[]|{case,repeat,task,prompt,baseline}]|sort_by(.case,.repeat))}')
prepared_id=$(printf '%s\n' "$prepared_identity" | git hash-object --stdin)
for case_id in 01 04 05 06 07; do
  dest="$plan_root/case-$case_id-run-1"
  mkdir -p "$dest"
  wall=1000; exit_code=1; trace_scope=foreground
  case "$case_id" in
    01) wall=null; exit_code=null; trace_scope=null ;;
    05) exit_code=78 ;;
    06|07) exit_code=0 ;;
  esac
  jq -n --arg plan_id "$plan_id" --arg prepared_id "$prepared_id" --arg revision "$a" \
    --arg harness "$h" --arg task "$h" --arg prompt "$e" --arg baseline "$b" \
    --arg case "$case_id" --arg platform fixture --arg model fixture-model \
    --arg trace_scope "$trace_scope" --argjson wall_ms "$wall" --argjson exit_code "$exit_code" \
    '{schema:1,plan_id:$plan_id,prepared_id:$prepared_id,revision:$revision,harness:$harness,
      task:$task,prompt:$prompt,baseline:$baseline,case:$case,platform:$platform,
      requested_model:$model,timeout_seconds:60,repeat:1,starter_bytes:100,context_bytes:200,
      client:"fixture-client",wall_ms:$wall_ms,
      trace_scope:(if $trace_scope=="null" then null else $trace_scope end),exit_code:$exit_code}' \
    > "$dest/benchmark-meta.json"
  printf '%s\n' "$exit_code" > "$dest/exit-code.txt"
  printf 'fixture verification %s\n' "$case_id" > "$dest/verification.txt"
  if [ "$case_id" = 06 ] || [ "$case_id" = 07 ]; then
    printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":100,"cached_input_tokens":20,"output_tokens":5}}' > "$dest/events.jsonl"
  fi
done
for case_id in 01 04 05 06 07; do
  dest="$plan_root/case-$case_id-run-1"
  meta_sha=$(git hash-object "$dest/benchmark-meta.json")
  planned=$(jq --arg case "$case_id" --arg sha "$meta_sha" \
    'map(if .case==$case then .metadata_sha=$sha else . end)' <<< "$planned")
done
jq -n --arg plan_id "$plan_id" --arg prepared_id "$prepared_id" --arg revision "$a" \
  --arg harness "$h" --arg requested_model fixture-model --arg platform fixture \
  --arg started_at "$started_at" --argjson timeout 60 --argjson attempts "$planned" \
  '{schema:1,plan_id:$plan_id,prepared_id:$prepared_id,revision:$revision,harness:$harness,
    requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
    started_at:$started_at,attempts:$attempts}' > "$plan_root/attempt-inventory.json"
mkdir "$lab/changed-timestamp"
jq '.started_at="2026-01-02T00:00:00Z"' "$plan_root/attempt-inventory.json" \
  > "$lab/changed-timestamp/attempt-inventory.json"
if collect "$lab/changed-timestamp" > /dev/null 2>&1; then
  echo 'FAIL benchmark: changed timestamp accepted without updating the plan fingerprint' >&2; exit 1
fi
mkdir "$lab/invalid-phase"
jq '.attempts[0].phase="/Users/sensitive/private-phase"' "$plan_root/attempt-inventory.json" \
  > "$lab/invalid-phase/attempt-inventory.json"
if collect "$lab/invalid-phase" > /dev/null 2>&1; then
  echo 'FAIL benchmark: path-like lifecycle phase accepted' >&2; exit 1
fi
mkdir "$lab/inventory-link"
ln -s "$plan_root/attempt-inventory.json" "$lab/inventory-link/attempt-inventory.json"
if collect "$lab/inventory-link" > /dev/null 2>&1; then
  echo 'FAIL benchmark: symlink attempt inventory accepted' >&2; exit 1
fi
ln -s "$plan_root" "$lab/collect-root-link"
if collect "$lab/collect-root-link" > /dev/null 2>&1; then
  echo 'FAIL benchmark: symlink evidence root accepted' >&2; exit 1
fi
mkdir "$lab/legacy-results-link"
ln -s "$plan_root/results.tsv" "$lab/legacy-results-link/results.tsv"
if collect "$lab/legacy-results-link" > /dev/null 2>&1; then
  echo 'FAIL benchmark: symlink legacy results file accepted' >&2; exit 1
fi
mkdir -p "$lab/linked-attempt-artifact"
cp -R "$plan_root"/case-* "$lab/linked-attempt-artifact/"
cp "$plan_root/attempt-inventory.json" "$lab/linked-attempt-artifact/attempt-inventory.json"
mv "$lab/linked-attempt-artifact/case-04-run-1/benchmark-meta.json" \
  "$lab/linked-attempt-meta.json"
ln -s "$lab/linked-attempt-meta.json" \
  "$lab/linked-attempt-artifact/case-04-run-1/benchmark-meta.json"
if collect "$lab/linked-attempt-artifact" > "$lab/linked-attempt-artifact.out" 2>&1; then
  echo 'FAIL benchmark: symlinked attempt metadata accepted' >&2; exit 1
fi
grep -Fq 'attempt artifact is a symlink: 04/1/benchmark-meta.json' \
  "$lab/linked-attempt-artifact.out" || {
  echo 'FAIL benchmark: symlinked attempt metadata was rejected for an unexpected reason' >&2
  cat "$lab/linked-attempt-artifact.out" >&2
  exit 1
}
printf 'external sentinel\n' > "$lab/sentinel"
ln -s "$lab/sentinel" "$plan_root/attempt-inventory.json.tmp"
ln -s "$lab/sentinel" "$plan_root/results.tsv.tmp"
bash "$here/benchmark.sh" recover "$plan_root" 03 1 | grep -Fx 'INTERRUPTED case=03 repeat=1' >/dev/null
test -L "$plan_root/attempt-inventory.json.tmp"
test -L "$plan_root/results.tsv.tmp"
test "$(cat "$lab/sentinel")" = 'external sentinel'
ln -s "$plan_root" "$lab/plan-link"
if bash "$here/benchmark.sh" recover "$lab/plan-link" 03 1 > /dev/null 2>&1; then
  echo 'FAIL benchmark: symlink evidence root accepted for recovery' >&2; exit 1
fi
mkdir -p "$plan_root/case-07-run-1"
evidence_id=$(bash "$here/benchmark.sh" collect "$plan_root" | jq -er '.attempts[]|select(.case=="07")|.evidence_id')
jq -n --arg e "$evidence_id" --arg rev "$a" --arg h "$h" --arg b "$b" --arg p "$e" \
  '{schema:1,revision:$rev,baseline:$b,harness:$h,prompt:$p,case:"07",repeat:1,
    evidence_id:$e,outcome:"PASS",controls_verified:true,effective_model:"fixture-model",
    environment_id:"dddddddddddddddddddddddddddddddddddddddd",all_agent_usage_observed:true,
    agent_calls:1,retries:0,interventions:0,rework:0}' > "$plan_root/case-07-run-1/benchmark-review.json"
bash "$here/benchmark.sh" collect "$plan_root" > "$lab/inventory-summary.json"
jq -e '
  (.inventory.intended_attempt_count==8) and (.attempts|length==8) and
  ([.inventory.state_counts[]|select(.state=="INTERRUPTED")|.count]|add)==2 and
  ([.attempts[]|select(.state=="NOT_STARTED")]|length==1) and
  ([.attempts[]|select(.state=="PREPARED")]|length==1) and
  ([.attempts[]|select(.state=="INTERRUPTED")]|length==2) and
  ([.attempts[]|select(.state=="FAILED")]|length==1) and
  ([.attempts[]|select(.state=="INCONCLUSIVE")]|length==1) and
  ([.attempts[]|select(.state=="COMPLETED_AWAITING_REVIEW")]|length==1) and
  ([.attempts[]|select(.state=="INDEPENDENTLY_REVIEWED")]|length==1)
' "$lab/inventory-summary.json" >/dev/null
bash "$here/benchmark.sh" compare "$lab/inventory-summary.json" \
  "$lab/inventory-summary.json" > "$lab/inventory-comparison.json"
jq -e '.baseline_inventory_complete and .candidate_inventory_complete and
  any(.pairs[];.case=="07" and .state=="matched-reviewed-pass" and .delta!=null)' \
  "$lab/inventory-comparison.json" >/dev/null
# A planned attempt that never started cannot carry measured execution cost. Reject forged
# counters rather than letting them contaminate failed-attempt-inclusive totals.
jq '(.attempts[]|select(.automatic=="NOT-STARTED")) |=
  (.wall_ms=999999 | .starter_bytes=100 | .context_bytes=200 |
   .usage.input=999999 | .usage.cached_input=0 | .uncached_input=999999)' \
  "$lab/inventory-summary.json" > "$lab/not-started-with-cost.json"
if bash "$here/benchmark.sh" compare "$lab/not-started-with-cost.json" \
  "$lab/inventory-summary.json" > /dev/null 2>&1; then
  echo 'FAIL benchmark: NOT_STARTED attempt with execution cost accepted' >&2; exit 1
fi

# Interruption during fixture preparation can leave a partial metadata file before its hash is
# recorded. The attempt remains explicitly interrupted; incomplete metadata cannot become a result.
partial_root="$lab/partial-preparation"
mkdir -p "$partial_root/case-02-run-1"
partial_started_at=2026-01-03T00:00:00Z
partial_identity=$(jq -cnS --arg revision "$a" --arg harness "$h" --arg started_at "$partial_started_at" \
  --arg requested_model fixture-model --arg platform fixture --argjson timeout 60 \
  '{schema:1,revision:$revision,harness:$harness,started_at:$started_at,
    requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,attempts:[{case:"02",repeat:1}]}')
partial_plan=$(printf '%s\n' "$partial_identity" | git hash-object --stdin)
jq -n --arg plan_id "$partial_plan" --arg revision "$a" --arg harness "$h" \
  --arg started_at "$partial_started_at" --arg requested_model fixture-model --arg platform fixture \
  --argjson timeout 60 --argjson pid 2147483647 \
  '{schema:1,plan_id:$plan_id,prepared_id:null,revision:$revision,harness:$harness,
    started_at:$started_at,requested_model:$requested_model,platform:$platform,timeout_seconds:$timeout,
    attempts:[{case:"02",repeat:1,state:"PREPARING",phase:"fixture",pids:[$pid],
      task:null,prompt:null,baseline:null,metadata_sha:null}]}' \
  > "$partial_root/attempt-inventory.json"
printf 'case\trepeat\tstate\tphase\tprocess_ids\n02\t1\tPREPARING\tfixture\t%s\n' \
  2147483647 > "$partial_root/results.tsv"
printf '{"schema":1,"plan_id":"%s","task":' "$partial_plan" \
  > "$partial_root/case-02-run-1/benchmark-meta.json"
partial_summary=$(bash "$here/benchmark.sh" collect "$partial_root")
printf '%s\n' "$partial_summary" | jq -e '
  .inventory.intended_attempt_count==1 and .attempts[0].state=="INTERRUPTED" and
  .attempts[0].automatic=="INTERRUPTED" and .attempts[0].task==null and
  .attempts[0].usage.input==null
' >/dev/null
cp "$plan_root/attempt-inventory.json" "$lab/active-inventory.json"
jq --argjson pid "$$" '(.attempts[]|select(.case=="03")) |= (.state="RUNNING"|.pids=[$pid])' \
  "$lab/active-inventory.json" > "$lab/active-inventory.tmp"
mv "$lab/active-inventory.tmp" "$lab/active-inventory.json"
mkdir -p "$lab/active"
cp -R "$plan_root"/case-* "$lab/active/"
cp "$lab/active-inventory.json" "$lab/active/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/active/results.tsv"
if bash "$here/benchmark.sh" collect "$lab/active" > "$lab/active.out" 2>&1; then
  echo 'FAIL benchmark: live attempt accepted for collection' >&2; exit 1
fi
if ! grep -Fq "attempt 03/1 still has process $$ or an ambiguous reused identity" "$lab/active.out"; then
  echo 'FAIL benchmark: live RUNNING PID was rejected for an unexpected reason' >&2
  cat "$lab/active.out" >&2
  exit 1
fi
cp "$plan_root/attempt-inventory.json" "$lab/interrupted-live-inventory.json"
jq --argjson pid "$$" '(.attempts[]|select(.case=="08")) |= (.pids=[$pid])' \
  "$lab/interrupted-live-inventory.json" > "$lab/interrupted-live-inventory.tmp"
mv "$lab/interrupted-live-inventory.tmp" "$lab/interrupted-live-inventory.json"
mkdir -p "$lab/interrupted-live"
cp -R "$plan_root"/case-* "$lab/interrupted-live/"
cp "$lab/interrupted-live-inventory.json" "$lab/interrupted-live/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/interrupted-live/results.tsv"
if bash "$here/benchmark.sh" collect "$lab/interrupted-live" > "$lab/interrupted-live.out" 2>&1; then
  echo 'FAIL benchmark: live process in an INTERRUPTED attempt accepted' >&2; exit 1
fi
if ! grep -Fq "attempt 08/1 still has process $$ or an ambiguous reused identity" \
  "$lab/interrupted-live.out"; then
  echo 'FAIL benchmark: live interrupted PID was rejected for an unexpected reason' >&2
  cat "$lab/interrupted-live.out" >&2
  exit 1
fi
cp "$plan_root/attempt-inventory.json" "$lab/failed-live-inventory.json"
jq --argjson pid "$$" '(.attempts[]|select(.case=="04")) |= (.pids=[$pid])' \
  "$lab/failed-live-inventory.json" > "$lab/failed-live-inventory.tmp"
mv "$lab/failed-live-inventory.tmp" "$lab/failed-live-inventory.json"
mkdir -p "$lab/failed-live"
cp -R "$plan_root"/case-* "$lab/failed-live/"
cp "$lab/failed-live-inventory.json" "$lab/failed-live/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/failed-live/results.tsv"
if collect "$lab/failed-live" > "$lab/failed-live.out" 2>&1; then
  echo 'FAIL benchmark: live process in a FAILED attempt accepted' >&2; exit 1
fi
if ! grep -Fq "attempt 04/1 still has process $$ or an ambiguous reused identity" \
  "$lab/failed-live.out"; then
  echo 'FAIL benchmark: live FAILED PID was rejected for an unexpected reason' >&2
  cat "$lab/failed-live.out" >&2
  exit 1
fi
cp "$plan_root/attempt-inventory.json" "$lab/running-no-pid-inventory.json"
jq '(.attempts[]|select(.case=="03")) |= (.state="RUNNING"|.pids=[])' \
  "$lab/running-no-pid-inventory.json" > "$lab/running-no-pid-inventory.tmp"
mv "$lab/running-no-pid-inventory.tmp" "$lab/running-no-pid-inventory.json"
mkdir -p "$lab/running-no-pid"
cp -R "$plan_root"/case-* "$lab/running-no-pid/"
cp "$lab/running-no-pid-inventory.json" "$lab/running-no-pid/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/running-no-pid/results.tsv"
if collect "$lab/running-no-pid" > "$lab/running-no-pid.out" 2>&1; then
  echo 'FAIL benchmark: RUNNING attempt without process identity accepted' >&2; exit 1
fi
grep -Fq 'active attempt 03/1 has no process identity' "$lab/running-no-pid.out" || {
  echo 'FAIL benchmark: missing RUNNING PID was rejected for an unexpected reason' >&2
  cat "$lab/running-no-pid.out" >&2
  exit 1
}
cp "$plan_root/attempt-inventory.json" "$lab/lost-inventory.json"
jq '.attempts|=map(select(.case!="02"))' "$lab/lost-inventory.json" > "$lab/lost-inventory.tmp"
mv "$lab/lost-inventory.tmp" "$lab/lost-inventory.json"
mkdir -p "$lab/lost"
cp "$lab/lost-inventory.json" "$lab/lost/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/lost/results.tsv"
if bash "$here/benchmark.sh" collect "$lab/lost" > /dev/null 2>&1; then
  echo 'FAIL benchmark: missing planned attempt accepted' >&2; exit 1
fi
cp "$plan_root/attempt-inventory.json" "$lab/duplicate-inventory.json"
jq '.attempts += [.attempts[0]]' "$lab/duplicate-inventory.json" > "$lab/duplicate-inventory.tmp"
mv "$lab/duplicate-inventory.tmp" "$lab/duplicate-inventory.json"
mkdir -p "$lab/duplicate"
cp "$lab/duplicate-inventory.json" "$lab/duplicate/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/duplicate/results.tsv"
if bash "$here/benchmark.sh" collect "$lab/duplicate" > /dev/null 2>&1; then
  echo 'FAIL benchmark: duplicate planned attempt accepted' >&2; exit 1
fi
cp "$plan_root/attempt-inventory.json" "$lab/mismatched-inventory.json"
jq '(.attempts[]|select(.case=="04")) |= (.task="eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee")' \
  "$lab/mismatched-inventory.json" > "$lab/mismatched-inventory.tmp"
mv "$lab/mismatched-inventory.tmp" "$lab/mismatched-inventory.json"
mkdir -p "$lab/mismatched"
cp "$lab/mismatched-inventory.json" "$lab/mismatched/attempt-inventory.json"
cp "$plan_root/results.tsv" "$lab/mismatched/results.tsv"
if bash "$here/benchmark.sh" collect "$lab/mismatched" > /dev/null 2>&1; then
  echo 'FAIL benchmark: changed planned task identity accepted' >&2; exit 1
fi
cp -R "$plan_root" "$lab/not-started-artifact"
mkdir "$lab/not-started-artifact/case-02-run-1"
printf 'partial preparation artifact\n' > "$lab/not-started-artifact/case-02-run-1/partial.txt"
if collect "$lab/not-started-artifact" > /dev/null 2>&1; then
  echo 'FAIL benchmark: not-started inventory hid fixture artifacts' >&2; exit 1
fi
cp -R "$plan_root" "$lab/unplanned-attempt"
mkdir "$lab/unplanned-attempt/case-13-run-1"
if collect "$lab/unplanned-attempt" > /dev/null 2>&1; then
  echo 'FAIL benchmark: unplanned attempt directory disappeared from collection' >&2; exit 1
fi
printf 'benchmark-test: ok (synthetic evidence and preparation only)\n'
