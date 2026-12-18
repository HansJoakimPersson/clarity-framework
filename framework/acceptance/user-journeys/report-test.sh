#!/usr/bin/env bash
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
root=$(CDPATH='' cd -- "$here/../../.." && pwd -P)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
fixture="$lab/framework"
mkdir -p "$fixture/framework/acceptance/user-journeys" "$fixture/framework/scripts"
cp "$here/report.sh" "$here/supporting-checks.json" "$fixture/framework/acceptance/user-journeys/"
cp "$root/framework/scripts/verification-manifest.txt" "$fixture/framework/scripts/"
git -C "$fixture" init -q --template=''
git -C "$fixture" add .
git -C "$fixture" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false commit -qm fixture
report() { bash "$fixture/framework/acceptance/user-journeys/report.sh" "$@"; }
reject() { if report "$@" > "$lab/rejected" 2>&1; then printf 'report accepted invalid evidence\n' >&2; exit 1; fi; }
report > "$lab/plan"
jq -e '.evidence=="not-supplied" and (.journeys|length)==13 and all(.journeys[];.supporting_status=="NOT RUN" and .journey_acceptance=="NOT ESTABLISHED")' "$lab/plan" >/dev/null
# Check the actual canonical journey IDs, not only the fixture map.
diff -u <(sed -nE 's/^## (UJ-[0-9][0-9]) .*/\1/p' "$root/framework/user-journeys.md") <(jq -r '.journeys[].id' "$lab/plan")
revision=$(git -C "$fixture" rev-parse HEAD)
jq -Rn --arg revision "$revision" '
  [inputs|select(length>0)|{command:.,outcome:"pass"}] as $checks |
  {schema:1,kind:"framework-deterministic",revision:$revision,source_state:"unchanged",
    checks:$checks,passed:($checks|length),failed:0,skipped:0,outcome:"pass"}' \
  < "$fixture/framework/scripts/verification-manifest.txt" > "$lab/pass.json"
report --evidence "$lab/pass.json" > "$lab/out"
jq -e '.evidence=="matching-revision-reported" and .acceptance=="not-established" and all(.journeys[];.supporting_status=="PASS (supporting checks only)" and .journey_acceptance=="NOT ESTABLISHED")' "$lab/out" >/dev/null
jq '(.checks[]|select(.command=="bash framework/scripts/tests/continuity-test.sh")|.outcome)="fail" |
    (.checks[]|select(.command=="bash framework/scripts/check-version-consistency.sh --candidate")|.outcome)="skip" |
    .passed-=2 | .failed=1 | .skipped=1 | .outcome="fail"' "$lab/pass.json" > "$lab/mixed.json"
report --evidence "$lab/mixed.json" > "$lab/out"
jq -e '(.journeys|map(select(.id=="UJ-05" or .id=="UJ-12"))|all(.[];.supporting_status=="FAIL")) and
    (.journeys|map(select(.id=="UJ-01" or .id=="UJ-13"))|all(.[];.supporting_status=="PARTIAL")) and
    all(.journeys[];.journey_acceptance=="NOT ESTABLISHED")' "$lab/out" >/dev/null
for filter in '.revision="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"' '.checks|=.[0:1]' \
  '.checks[1]=.checks[0]' '.source_state="changed"' '.passed=999' '.outcome="partial"' '.checks[0].outcome="unknown"'; do
  jq "$filter" "$lab/pass.json" > "$lab/bad.json"
  reject --evidence "$lab/bad.json"
done
printf 'dirty\n' > "$fixture/untracked"
reject --evidence "$lab/pass.json"
rm "$fixture/untracked"
cp "$fixture/framework/acceptance/user-journeys/supporting-checks.json" "$lab/map"
for filter in '.journeys|=.[0:12]' '.journeys[0].checks+=["unknown command"]' '.journeys[1].id="UJ-01"'; do
  jq "$filter" "$lab/map" > "$fixture/framework/acceptance/user-journeys/supporting-checks.json"
  reject
done
printf 'journey-report-test: ok (supporting evidence only)\n'
