#!/usr/bin/env bash
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
cli="$here/clarity.sh"
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
git init -q --bare "$lab/remote"
git init -q -b task "$lab/owner"
git -C "$lab/owner" config user.name Fixture
git -C "$lab/owner" config user.email fixture@example.invalid
mkdir -p "$lab/owner/docs"
printf '**Development synchronization (owner-maintained; default not authorized):**\n\140status: authorized\140; owner decision: synthetic\n' > "$lab/owner/docs/00-ai-context.md"
printf 'base\n' > "$lab/owner/product"
git -C "$lab/owner" add .
git -C "$lab/owner" commit -qm base
git -C "$lab/owner" remote add origin "$lab/remote"
git -C "$lab/owner" push -q origin task
git clone -q -b task "$lab/remote" "$lab/local"
git -C "$lab/local" config user.name Fixture
git -C "$lab/local" config user.email fixture@example.invalid
cd "$lab/local"
run() { bash "$cli" resume "$@" > "$lab/out"; }
has() { grep -Fx "$1" "$lab/out" >/dev/null; }
target() { run --remote origin --ref refs/heads/task "$@"; }
target
has remote_state=not-observed
has cached_relation=equal
has mandate_record=recorded-authorized-review-required
has publication_authority=not-established
has ownership=not-established
has review=remote-not-observed
has review=locate-applicable-verification-evidence
target --observe-remote
has observed_relation=equal
old=$(git rev-parse HEAD)
printf 'remote\n' >> "$lab/owner/product"
git -C "$lab/owner" commit -qam remote
git -C "$lab/owner" push -q origin task
target --observe-remote
has cached_relation=equal
has observed_relation=unknown
has review=history-relation-not-established
test "$(git rev-parse refs/remotes/origin/task)" = "$old"
git fetch -q origin
target
has cached_relation=local-behind
has review=inspect-incoming-changes-before-editing
# Explicitly absent ref is not the same as an unavailable server.
run --remote origin --ref refs/heads/not-present --observe-remote
has remote_state=ref-not-found
printf 'local\n' >> product
git commit -qam local
target --observe-remote
has observed_relation=diverged
has review=reconcile-both-histories
git remote set-url origin "$lab/missing"
target --observe-remote
has remote_state=unavailable
has review=remote-target-not-confirmed
printf '**Development synchronization (owner-maintained; default not authorized):**\n\140status: revoked\140; owner decision: synthetic\n' > docs/00-ai-context.md
mkdir -p docs/plans/.runs/fixture/runner.lock
run
has mandate_record=revoked
has mandate_record_state=uncommitted-or-untracked
has owner_markers=1
has review=reconcile-possible-live-owner
has review=preserve-and-reconcile-dirty-work
has review=review-mandate-provenance-and-scope
has publication_authority=not-established
has ownership=not-established
git add docs/00-ai-context.md
git commit -qm revoke
run
has mandate_record=revoked
has mandate_record_state=matches-head
# Contradictory status values must not turn into a selected mandate.
printf '**Development synchronization (owner-maintained; default not authorized):**\n\140status: authorized\140; \140status: revoked\140\n' > docs/00-ai-context.md
run
has mandate_record=ambiguous
has publication_authority=not-established
git restore -- docs/00-ai-context.md
git remote remove origin
run
has remote_state=none
# Verify actual report generation with inert synthetic commands; not framework test evidence.
mkdir "$lab/suite"
cd "$lab/suite"
git init -q
git config user.name Fixture
git config user.email fixture@example.invalid
mkdir -p framework/scripts
cp "$here/verify-local.sh" "$here/verification-manifest.txt" framework/scripts/
while read -r path; do
  mkdir -p "$(dirname "$path")"
  printf '#!/bin/sh\nexit 0\n' > "$path"
done < <(awk '$1=="bash" || $1=="sh" {print $2}' framework/scripts/verification-manifest.txt)
mkdir -p templates skills/plan-driven-build
printf 'plan\n' > templates/plan.md
cp templates/plan.md skills/plan-driven-build/plan-template.md
git add .
git commit -qm suite
bash framework/scripts/verify-local.sh --evidence "$lab/pass.json" > "$lab/suite.log"
expected_count=$(wc -l < framework/scripts/verification-manifest.txt | tr -d '[:space:]')
jq -e --arg rev "$(git rev-parse HEAD)" --argjson count "$expected_count" '.revision==$rev and .failed==0 and .source_state=="unchanged" and (.checks|length)==$count' "$lab/pass.json" >/dev/null
run --evidence "$lab/pass.json"
has verification_evidence=matching-revision-reported
has acceptance=not-established
# jq normalizes duplicate object keys. Evidence must reject this ambiguity before interpretation.
python3 - "$lab/pass.json" "$lab/duplicate.json" <<'PY'
import pathlib
import re
import sys

source = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
source, count = re.subn(r'("schema"\s*:\s*1)', r'"schema":0, \1', source, count=1)
if count != 1:
    raise SystemExit("expected one schema field in generated evidence")
pathlib.Path(sys.argv[2]).write_text(source, encoding="utf-8")
PY
if bash "$cli" resume --evidence "$lab/duplicate.json" > "$lab/duplicate.log" 2>&1; then
  echo 'duplicate-key evidence accepted' >&2
  exit 1
fi
grep -Fxq 'CONTINUITY BLOCKED: invalid deterministic evidence contract' "$lab/duplicate.log"
# Evidence validation must state its optional Python prerequisite without affecting ordinary
# resume. Restrict PATH to explicit tool links so Python cannot be found through another prefix.
no_python_bin="$lab/no-python-bin"
mkdir "$no_python_bin"
for tool in git jq awk wc tr find cmp sed grep sort uniq cat dirname mktemp rm sh uname; do
  tool_path=$(command -v "$tool")
  [ -n "$tool_path" ] || { printf 'continuity-test: missing test utility %s\n' "$tool" >&2; exit 1; }
  ln -s "$tool_path" "$no_python_bin/$tool"
done
bash_path=$(command -v bash)
ln -s "$bash_path" "$no_python_bin/bash"
if PATH="$no_python_bin" "$bash_path" -c 'command -v python3 >/dev/null 2>&1'; then
  echo 'continuity-test: isolated PATH unexpectedly exposes Python 3' >&2
  exit 1
fi
no_python_rc=0
PATH="$no_python_bin" "$bash_path" "$cli" resume --evidence "$lab/pass.json" > "$lab/no-python.log" 2>&1 ||
  no_python_rc=$?
if [ "$no_python_rc" -ne 2 ]; then cat "$lab/no-python.log" >&2; exit 1; fi
grep -Fxq 'CONTINUITY BLOCKED: Python 3 required for duplicate-key evidence validation' "$lab/no-python.log"
PATH="$no_python_bin" "$bash_path" "$cli" resume > "$lab/no-python-no-evidence.log"
grep -Fxq 'acceptance=not-established' "$lab/no-python-no-evidence.log"
run
has acceptance=not-established
# A plausible report with internally consistent counters but missing/repeated commands is not
# coverage of the suite, even on the same clean revision.
jq '.checks |= .[0:1] | .passed=1 | .failed=0 | .skipped=0 | .outcome="pass"' "$lab/pass.json" > "$lab/incomplete.json"
run --evidence "$lab/incomplete.json"
has verification_evidence=matching-revision-incomplete-or-different-inventory
jq '.checks[1].command=.checks[0].command' "$lab/pass.json" > "$lab/repeated.json"
run --evidence "$lab/repeated.json"
has verification_evidence=matching-revision-incomplete-or-different-inventory
printf 'dirty\n' > untracked
run --evidence "$lab/pass.json"
has verification_evidence=dirty-source-not-covered
has review=verification-not-current-or-incomplete
if bash framework/scripts/verify-local.sh --evidence "$lab/dirty.json" >/dev/null 2>&1; then echo 'dirty evidence accepted' >&2; exit 1; fi
test ! -e "$lab/dirty.json"
rm untracked
printf '#!/bin/sh\nexit 1\n' > skills/plan-driven-build/tests/dispatch-test.sh
git add .
git commit -qm failing
run --evidence "$lab/pass.json"
has verification_evidence=other-revision
if bash framework/scripts/verify-local.sh --evidence "$lab/fail.json" > "$lab/fail.log"; then echo 'failing suite passed' >&2; exit 1; fi
jq -e '.failed==1 and .outcome=="fail"' "$lab/fail.json" >/dev/null
run --evidence "$lab/fail.json"
has evidence_reported_outcome=fail
has verification_evidence=matching-revision-reported
has review=inspect-failed-or-skipped-checks
# Even a report with a matching SHA cannot cover source that changed during checks.
printf '#!/bin/sh\nprintf changed > unexpected-output\n' > skills/plan-driven-build/tests/dispatch-test.sh
git add .
git commit -qm changing
if bash framework/scripts/verify-local.sh --evidence "$lab/changed.json" > "$lab/changed.log"; then echo 'changed source passed' >&2; exit 1; fi
jq -e '.source_state=="changed" and .outcome=="source-changed"' "$lab/changed.json" >/dev/null
rm unexpected-output
run --evidence "$lab/changed.json"
has verification_evidence=changed-source-not-covered
if bash framework/scripts/verify-local.sh --evidence "$lab/pass.json" >/dev/null 2>&1; then echo 'existing evidence overwritten' >&2; exit 1; fi
jq '.passed=999' "$lab/fail.json" > "$lab/invalid.json"
if bash "$cli" resume --evidence "$lab/invalid.json" >/dev/null 2>&1; then echo 'invalid evidence accepted' >&2; exit 1; fi
# Internal version-history skips must not be hidden behind a successful exit code.
rm -f unexpected-output
printf '#!/bin/sh\nexit 0\n' > skills/plan-driven-build/tests/dispatch-test.sh
printf '#!/bin/sh\nprintf "SKIP  changelog tags: fixture\\n"\n' > framework/scripts/check-version-consistency.sh
git add .
git commit -qm skip
bash framework/scripts/verify-local.sh --evidence "$lab/skip.json" > "$lab/skip.log"
jq -e '.skipped>=1 and .outcome=="partial" and any(.checks[]; .command=="bash framework/scripts/check-version-consistency.sh --candidate" and .outcome=="skip")' "$lab/skip.json" >/dev/null
printf 'continuity-test: ok (synthetic Git and evidence only)\n'
