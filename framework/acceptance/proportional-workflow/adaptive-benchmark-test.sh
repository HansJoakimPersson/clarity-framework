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
      .wall_ms==null and .usage.input==null and .context_policy.selector.evidence_revision!=null)' "$lab/$arm.json" >/dev/null
done
jq -en --slurpfile f "$lab/full.json" --slurpfile a "$lab/adaptive.json" '
  all(range(0;5); . as $i |
    $f[0].attempts[$i] as $x | $a[0].attempts[$i] as $y |
    $x.task==$y.task and $x.prompt==$y.prompt and
    $x.context_policy.full_hash==$y.context_policy.full_hash and
    $x.context_policy.selector==$y.context_policy.selector and
    (if $x.case=="17" then $y.context_policy.selector.expanded.selection=="maven,cli,mcp"
     elif $x.case=="18" then $y.context_policy.selector.starter=="unknown" and $y.context_policy.selection=="all"
     else $y.context_policy.selector.expanded==null end) and
    (if $x.case=="18" then $x.starter_bytes==$y.starter_bytes and $x.baseline==$y.baseline
     else $x.starter_bytes>$y.starter_bytes and $x.baseline!=$y.baseline end))' >/dev/null
bash "$here/benchmark.sh" compare "$lab/full.json" "$lab/adaptive.json" > "$lab/comparison"
jq -e '.baseline_inventory_complete and .candidate_inventory_complete and
  (.pairs|length)==5 and all(.pairs[];.state=="unverified-conditions" and .delta==null)' "$lab/comparison" >/dev/null
bash "$here/benchmark.sh" compare "$lab/adaptive.json" "$lab/full.json" |
  jq -e 'all(.pairs[];.state=="different-conditions" and .delta==null)' >/dev/null
# The two arms use identical committed selection evidence and report bytes.
for id in 14 15 16 17 18; do
  f="$full/case-$id-run-1"; a="$adaptive/case-$id-run-1"
  cmp "$f/selection.txt" "$a/selection.txt"
  test "$(git -C "$f/repo" rev-parse HEAD^)" = "$(git -C "$a/repo" rev-parse HEAD^)"
done
cmp "$full/case-17-run-1/selection-expanded.txt" "$adaptive/case-17-run-1/selection-expanded.txt"
# Changed or absent reports invalidate collection even if the metadata itself is unchanged.
for name in selection.txt selection-expanded.txt; do
  report="$adaptive/case-17-run-1/$name"
  cp "$report" "$lab/saved-report"
  printf 'changed\n' >> "$report"
  if collect "$adaptive" > "$lab/forged" 2>&1; then exit 1; fi
  grep -Eq 'selector report identity mismatch|expanded selector evidence mismatch' "$lab/forged"
  rm "$report"
  if collect "$adaptive" > "$lab/missing-report" 2>&1; then exit 1; fi
  cp "$lab/saved-report" "$report"
done
# Different selection methods may not be compared as the same experimental conditions.
jq '(.attempts[].context_policy) |= del(.selector)' "$lab/adaptive.json" > "$lab/manual.json"
bash "$here/benchmark.sh" compare "$lab/full.json" "$lab/manual.json" |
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
mv "$d/repo" "$lab/adaptive-repo"
ln -s "$lab/adaptive-repo" "$d/repo"
if collect "$adaptive" > "$lab/linked-repo" 2>&1; then
  echo 'FAIL adaptive benchmark: linked fixture repository accepted' >&2; exit 1
fi
grep -Fq 'adaptive fixture repository must be a regular directory' "$lab/linked-repo" || {
  echo 'FAIL adaptive benchmark: linked fixture repository rejected for an unexpected reason' >&2
  cat "$lab/linked-repo" >&2
  exit 1
}
rm "$d/repo"
mv "$lab/adaptive-repo" "$d/repo"
printf '# Assessment\n\nSynthetic test artifact.\n' > "$d/repo/docs/assessment.md"
printf '0\n' > "$d/exit-code.txt"
printf '%s\n' '{"type":"turn.completed","usage":{"input_tokens":10,"output_tokens":5}}' > "$d/events.jsonl"
printf 'Synthetic response.\n' > "$d/final.txt"
bash "$here/verify.sh" 17 "$d" > "$lab/verify"
printf '\nchanged\n' >> "$d/repo/.clarity-evaluation/full-starter.md"
if bash "$here/verify.sh" 17 "$d" > "$lab/protected" 2>&1; then exit 1; fi
grep -Fq 'protected fixture changed' "$lab/protected"
printf 'adaptive-benchmark-test: ok (no client invoked)\n'
