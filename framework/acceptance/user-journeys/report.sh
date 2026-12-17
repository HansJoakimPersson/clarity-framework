#!/usr/bin/env bash
# Read existing deterministic verification evidence once; never run clients or acceptance checks.
set -euo pipefail
export LC_ALL=C GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
root=$(CDPATH='' cd -- "$here/../../.." && pwd -P)
die() { printf 'JOURNEY REPORT BLOCKED: %s\n' "$*" >&2; exit 2; }
[ "$#" -eq 0 ] || { [ "$#" -eq 2 ] && [ "$1" = --evidence ] || die 'usage: report.sh [--evidence FILE]'; }
command -v jq >/dev/null || die 'jq required'
[ "$(git -C "$root" rev-parse --show-toplevel)" = "$root" ] || die 'trusted framework checkout required'
revision=$(git -C "$root" rev-parse --verify HEAD)
manifest="$root/framework/scripts/verification-manifest.txt"
map="$here/supporting-checks.json"
# Match exact command strings in canonical order, with no silent duplicate or missing mappings.
commands=$(jq -Rn '[inputs|select(length>0)]' < "$manifest")
jq -en --argjson commands "$commands" --slurpfile map "$map" '
  ($commands|length)>0 and ($commands|unique|length)==($commands|length) and
  ($map|length)==1 and $map[0].schema==1 and
  ($map[0].journeys|map(.id))==["UJ-01","UJ-02","UJ-03","UJ-04","UJ-05","UJ-06","UJ-07","UJ-08","UJ-09","UJ-10","UJ-11","UJ-12","UJ-13"] and
  all($map[0].journeys[]; . as $j |
    ($j.remaining|type)=="string" and ($j.remaining|length)>0 and
    ($j.checks|type)=="array" and ($j.checks|length)>0 and
    ($j.checks|unique|length)==($j.checks|length) and
    all($j.checks[]; . as $c | ($commands|index($c))!=null))
' >/dev/null || die 'invalid journey mapping or manifest'
if [ "$#" -eq 0 ]; then
  evidence=null
else
  [ -f "$2" ] && [ ! -L "$2" ] || die 'regular verification evidence required'
  [ -z "$(git -C "$root" -c core.fsmonitor=false status --porcelain --untracked-files=all)" ] ||
    die 'matching-revision evidence requires a clean framework checkout'
  evidence=$(jq -ces --arg revision "$revision" --argjson commands "$commands" '
    if length==1 then .[0] else error("non-singleton evidence") end |
    . as $e |
    if $e.schema==1 and $e.kind=="framework-deterministic" and $e.revision==$revision and
       $e.source_state=="unchanged" and ($e.checks|map(.command))==$commands and
       all($e.checks[]; .outcome|IN("pass","fail","skip")) and
       $e.passed==([$e.checks[]|select(.outcome=="pass")]|length) and
       $e.failed==([$e.checks[]|select(.outcome=="fail")]|length) and
       $e.skipped==([$e.checks[]|select(.outcome=="skip")]|length) and
       $e.outcome==(if $e.failed>0 then "fail" elif $e.skipped>0 then "partial" else "pass" end)
    then $e else error("revision, source state, inventory or counters do not match") end
  ' "$2") || die 'verification evidence rejected'
fi
jq -n --arg revision "$revision" --argjson evidence "$evidence" --slurpfile map "$map" '
  {schema:1,kind:"user-journey-supporting-checks",revision:$revision,
   evidence:(if $evidence==null then "not-supplied" else "matching-revision-reported" end),
   acceptance:"not-established",
   journeys:[$map[0].journeys[] | . as $j |
     [$j.checks[] | . as $c | {command:$c,outcome:(if $evidence==null then "not-run" else
       ($evidence.checks[]|select(.command==$c)|.outcome) end)}] as $checks |
     {id:$j.id,checks:$checks,
      supporting_status:(if $evidence==null then "NOT RUN"
        elif any($checks[];.outcome=="fail") then "FAIL"
        elif any($checks[];.outcome=="skip") then "PARTIAL"
        else "PASS (supporting checks only)" end),
      journey_acceptance:"NOT ESTABLISHED",remaining:$j.remaining}]}
'
