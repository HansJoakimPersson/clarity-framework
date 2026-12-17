#!/usr/bin/env bash
# No model calls: real fixture preparation, comparison and tamper guards.
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
root=$(git -C "$here" rev-parse --show-toplevel)
revision=$(git -C "$root" rev-parse HEAD)
lab=$(mktemp -d)
full=''; adaptive=''
cleanup() {
  for d in "$full" "$adaptive"; do
    case "$d" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) rm -rf -- "$d";; esac
  done
  rm -rf -- "$lab"
}
trap cleanup EXIT
prepare() {
  (cd "$root" && bash "$here/run.sh" --revision "$revision" --case adaptive --context-arm "$1" --prepare-only) > "$lab/$1.log"
  sed -n 's/^Evidence directory: //p' "$lab/$1.log"
}
full=$(prepare full)
adaptive=$(prepare adaptive)
for d in "$full" "$adaptive"; do
  case "$d" in /tmp/clarity-codex-eval.*|/private/tmp/clarity-codex-eval.*) ;; *) exit 2;; esac
  test ! -L "$d/codex-home/auth.json"
done
collect() { bash "$here/benchmark.sh" collect "$1"; }
collect "$full" > "$lab/full.json"
collect "$adaptive" > "$lab/adaptive.json"
for arm in full adaptive; do
  jq -e --arg arm "$arm" '
    .inventory.context_arm==$arm and .inventory.intended_attempt_count==5 and
    ([.attempts[].case]|sort)==["14","15","16","17","18"] and
    all(.attempts[];.state=="PREPARED" and .context_policy.arm==$arm and
      .wall_ms==null and .usage.input==null)' "$lab/$arm.json" >/dev/null
done
jq -en --slurpfile f "$lab/full.json" --slurpfile a "$lab/adaptive.json" '
  all(range(0;5); . as $i |
    $f[0].attempts[$i] as $x | $a[0].attempts[$i] as $y |
    $x.task==$y.task and $x.prompt==$y.prompt and
    $x.context_policy.full_hash==$y.context_policy.full_hash and
    (if $x.case=="18" then $x.starter_bytes==$y.starter_bytes and $x.baseline==$y.baseline
     else $x.starter_bytes>$y.starter_bytes and $x.baseline!=$y.baseline end))' >/dev/null
bash "$here/benchmark.sh" compare "$lab/full.json" "$lab/adaptive.json" > "$lab/comparison"
jq -e '.baseline_inventory_complete and .candidate_inventory_complete and
  (.pairs|length)==5 and all(.pairs[];.state=="unverified-conditions" and .delta==null)' "$lab/comparison" >/dev/null
bash "$here/benchmark.sh" compare "$lab/adaptive.json" "$lab/full.json" |
  jq -e 'all(.pairs[];.state=="different-conditions" and .delta==null)' >/dev/null
# A forged policy identity in metadata must not pass collection.
meta="$adaptive/case-14-run-1/benchmark-meta.json"
cp "$meta" "$lab/original-meta"
jq '.context_policy.installed_hash="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"' "$meta" > "$lab/changed"
cp "$lab/changed" "$meta"
if collect "$adaptive" > "$lab/forged" 2>&1; then exit 1; fi
cp "$lab/original-meta" "$meta"
# The complete policy and all files but the assessment are protected by the artifact verifier.
d="$adaptive/case-17-run-1"
printf '# Assessment\n\nSynthetic test artifact.\n' > "$d/repo/docs/assessment.md"
printf '0\n' > "$d/exit-code.txt"
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":10,"output_tokens":5}}' > "$d/events.jsonl"
printf 'Synthetic response.\n' > "$d/final.txt"
bash "$here/verify.sh" 17 "$d" > "$lab/verify"
printf '\nchanged\n' >> "$d/repo/.clarity-evaluation/full-starter.md"
if bash "$here/verify.sh" 17 "$d" > "$lab/protected" 2>&1; then exit 1; fi
grep -Fq 'protected fixture changed' "$lab/protected"
printf 'adaptive-benchmark-test: ok (no client invoked)\n'
