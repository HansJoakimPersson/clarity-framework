#!/usr/bin/env bash
# Offline metrics from existing private acceptance evidence; never invokes a model.
set -euo pipefail
die() { printf 'BENCHMARK BLOCKED: %s\n' "$*" >&2; exit 2; }
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
command -v jq >/dev/null || die 'jq required'
mode=${1:-}
case "$mode" in
  collect)
    [ "$#" -eq 2 ] || die 'usage: benchmark.sh collect EVIDENCE_DIR'
    root=$2
    [ -r "$root/results.tsv" ] || die 'results.tsv missing'
    # Never use paths supplied by the detail column. Evidence is not executable input.
    lab=$(mktemp -d)
    trap 'rm -rf -- "$lab"' EXIT
    : > "$lab/rows"
    count=0
    while IFS=$'\t' read -r id rep status detail; do
      if [ "$id" = case ] && [ "$rep" = repeat ] && [ "$status" = status ] && [ "$detail" = detail ]; then continue; fi
      [[ "$id" =~ ^(0[1-9]|1[0-3])$ ]] && [[ "$rep" =~ ^[1-3]$ ]] || die 'invalid case/repeat'
      case "$status" in PREPARED|PASS-CANDIDATE|FAIL|INCONCLUSIVE) ;; *) die 'invalid automatic outcome' ;; esac
      dest="$root/case-$id-run-$rep"
      [ -f "$dest/benchmark-meta.json" ] || die "missing revision-bound benchmark metadata: $id/$rep"
      events="$lab/events"
      if [ -f "$dest/events.jsonl" ] && jq -cs 'if all(.[]; type=="object") then . else error("invalid event") end' "$dest/events.jsonl" > "$events" 2>/dev/null; then
        :
      else printf 'null\n' > "$events"; fi
      review="$lab/review"
      if [ -f "$dest/benchmark-review.json" ]; then
        jq -ce 'if type=="object" then . else error("invalid review") end' "$dest/benchmark-review.json" > "$review" || die 'invalid review JSON'
      else printf 'null\n' > "$review"; fi
      jq -en --slurpfile meta "$dest/benchmark-meta.json" --slurpfile events "$events" \
        --slurpfile review "$review" --arg case "$id" --argjson repeat "$rep" --arg automatic "$status" \
        -f "$here/benchmark-row.jq" >> "$lab/rows" || die "invalid benchmark record: $id/$rep"
      count=$((count + 1))
    done < "$root/results.tsv"
    [ "$count" -gt 0 ] || die 'no attempts recorded'
    jq -es 'if (group_by([.case,.repeat]) | any(length!=1)) then error("duplicate attempt")
      else {schema:1,attempts:sort_by(.case,.repeat)} end' "$lab/rows"
    ;;
  compare)
    [ "$#" -eq 3 ] || die 'usage: benchmark.sh compare BASELINE.json CANDIDATE.json'
    jq -en --slurpfile baseline "$2" --slurpfile candidate "$3" -f "$here/benchmark-compare.jq"
    ;;
  *) die 'usage: benchmark.sh collect EVIDENCE_DIR | compare BASELINE.json CANDIDATE.json' ;;
esac
