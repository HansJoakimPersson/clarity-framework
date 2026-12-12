#!/usr/bin/env bash
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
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
compare() { bash "$here/benchmark.sh" compare "$lab/base.json" "$lab/target.json"; }
collect "$lab/base" > "$lab/base.json"
collect "$lab/target" > "$lab/target.json"
compare > "$lab/comparison"
jq -e '.pairs[0].state=="matched-reviewed-pass" and .pairs[0].delta.usage.input==-20 and .pairs[0].delta.usage.uncached_input==-20 and .pairs[0].delta.wall_ms==0' "$lab/comparison" >/dev/null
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
# Unobserved worker usage cannot be treated as complete.
jq '.all_agent_usage_observed=false' "$lab/review" > "$dest/benchmark-review.json"
collect "$lab/target" > "$lab/target.json"
compare | jq -e '.pairs[0].state=="matched-reviewed-pass" and .pairs[0].delta.usage==null' >/dev/null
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
trap 'rm -rf -- "$lab" "$prepared"' EXIT
test ! -L "$prepared/codex-home/auth.json"
collect "$prepared" | jq -e --arg rev "$revision" '
  .attempts[0] | .revision==$rev and .automatic=="PREPARED" and
  .wall_ms==null and .usage.input==null and .starter_bytes>0 and .context_bytes>0' >/dev/null
printf 'benchmark-test: ok (synthetic evidence and preparation only)\n'
