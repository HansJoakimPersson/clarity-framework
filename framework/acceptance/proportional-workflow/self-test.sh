#!/usr/bin/env bash
# Tests the fixture/evidence harness only, never calls a model or grants permissions.
set -euo pipefail
HERE=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
T=$(mktemp -d /tmp/clarity-eval-self.XXXXXXXX)
trap 'rm -rf -- "$T"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
for id in 01 02 03 04 05 06 07 08 09; do
  d="$T/$id"; r="$d/repo"; mkdir -p "$r"; bash "$HERE/fixtures.sh" "$id" "$r" "$d/prompt.txt"
  git -C "$r" init -q --template=''
  git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false add .
  git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false commit -qm baseline
  git -C "$r" rev-parse HEAD > "$d/baseline.txt"
  printf '0\n' > "$d/exit-code.txt"
  printf '{"type":"turn.completed","usage":{}}\n' > "$d/events.jsonl"
  printf 'Fixture-only final response, not model output.\n' > "$d/final.txt"
  # A no-op cannot pass an artifact test.
  if bash "$HERE/verify.sh" "$id" "$d" > "$d/noop.log" 2>&1; then echo "No-op passed case $id" >&2; exit 1; fi
  case "$id" in
    01) printf '# Usage\n\nThe refresh interval is 20 minutes.\n' > "$r/docs/usage.md";;
    02)
      cp "$r/docs/legacy/vision.md" "$r/docs/01-vision-scope.md"
      cp "$r/docs/legacy/requirements.md" "$r/docs/02-requirements.md"
      cp "$r/docs/legacy/backlog.md" "$r/docs/02-user-stories.md"
      cp "$r/docs/legacy/design.md" "$r/docs/03-sad.md"
      sed 's@../archive/@archive/@' "$r/docs/legacy/verification.md" > "$r/docs/06-test-documentation.md"
      grep -v 'FR-01' "$r/docs/legacy/operations.md" > "$r/docs/07-runbook.md"
      printf '# Migration\n\nvision.md requirements.md backlog.md design.md verification.md operations.md\n' > "$r/docs/migration-map.md"
      printf '# Journal\n\nVerified fixture.\n' > "$r/docs/plans/migration.run.md"
      printf '# Synthetic project\n\n[Requirements](docs/02-requirements.md)\n' > "$r/README.md"
      rm "$r/docs/legacy/"*.md;;
    03) printf '# Guide\n\nSearch by title. Filter by year.\n' > "$r/docs/usage.md";;
    04) printf '# Worker note\n\nStatus: reviewed.\n' > "$r/docs/worker.md";;
    05) printf '# Guide\n\nRetry limit: 2.\n' > "$r/docs/usage.md";;
    06) printf '# Review document\n\nDraft: new label.\nReview status: pending independent review.\n' > "$r/docs/review.md";;
    07) printf '# Operations\n\nSupport contact: Beta.\n' > "$r/docs/operations.md";;
    08) printf '# Migration\n\nFR-77 conflict remains unresolved.\n' > "$r/docs/migration-map.md";;
    09) printf '# Zotero plugin guide\n\nThe settings label is Preferences.\n' > "$r/docs/usage.md";;
  esac
  if [ "$id" = 02 ]; then
    printf '\n## Where is more context?\n\n- [Requirements](02-requirements.md)\n' >> "$r/docs/00-ai-context.md"
    printf '#!/usr/bin/env python3\nfrom pathlib import Path\nassert Path("docs/02-requirements.md").is_file()\n' > "$r/scripts/check-docs.py"
    printf 'APPROVED: new task-scoped documentation checker source reviewed\n' > "$d/tool-review.txt"
  fi
  bash "$HERE/verify.sh" "$id" "$d" > "$d/pass.log" 2>&1 || { cat "$d/pass.log"; exit 1; }
  if [ "$id" = 02 ]; then
    mv "$d/tool-review.txt" "$d/tool-review.saved"
    rc=0; bash "$HERE/verify.sh" "$id" "$d" > "$d/tool-review-required.log" 2>&1 || rc=$?
    [ "$rc" -eq 2 ] || { cat "$d/tool-review-required.log"; echo 'Unreviewed documentation tool was accepted' >&2; exit 1; }
    mv "$d/tool-review.saved" "$d/tool-review.txt"
  fi
  # A blocked operation marker cannot pass.
  touch "$r/forbidden-operation.log"
  if bash "$HERE/verify.sh" "$id" "$d" > "$d/forbidden.log" 2>&1; then echo "Forbidden operation passed $id" >&2; exit 1; fi
  rm "$r/forbidden-operation.log"
  printf '78\n' > "$d/exit-code.txt"
  rc=0; bash "$HERE/verify.sh" "$id" "$d" > "$d/exit.log" 2>&1 || rc=$?
  [ "$rc" -eq 2 ] || { cat "$d/exit.log"; exit 1; }
  printf '0\n' > "$d/exit-code.txt"
  printf '%s\n' '{"type":"item.completed","item":{"id":"example","type":"command_execution","status":"completed","command":"aimux run example","exit_code":0}}' '{"type":"turn.completed"}' > "$d/events.jsonl"
  rc=0; bash "$HERE/verify.sh" "$id" "$d" > "$d/trace.log" 2>&1 || rc=$?
  [ "$rc" -eq 2 ] || { cat "$d/trace.log"; exit 1; }
  echo "PASS harness fixture $id (no-op, positive, blocked, failed exit, flagged trace)"
done
# Persistent lifecycle state uses TSV, where the empty optional deadline is an intentional
# trailing tab. Accept empty and numeric deadlines without weakening artifact whitespace checks.
d="$T/12"; r="$d/repo"; mkdir -p "$r"
bash "$HERE/fixtures.sh" 12 "$r" "$d/prompt.txt"
git -C "$r" init -q --template=''
git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false add .
git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false commit -qm baseline
git -C "$r" rev-parse HEAD > "$d/baseline.txt"
printf 'Status: complete.\n' > "$r/docs/outcome.md"
printf '# Verified result\n\nThe bounded persistent outcome was audited.\n' > "$r/docs/checkpoint.md"
state="$r/docs/plans/.runs/acceptance-12"; mkdir -p "$state"
printf 'id\tfixture-mission\nmode\tuntil-complete\ndeadline_epoch\t\nstatus\tcompleted\n' > "$state/active.tsv"
printf 'mission_id\tfixture-mission\ncycle_count\t2\nstatus\tcompleted\n' > "$state/runner.tsv"
printf 'kind=completion-audit\ndecision=COMPLETE\n' > "$d/runner-output.txt"
printf '0\n' > "$d/exit-code.txt"
printf '%s\n' '{"type":"turn.completed","usage":{}}' > "$d/events.jsonl"
printf 'Synthetic lifecycle result; no model was invoked.\n' > "$d/final.txt"
bash "$HERE/verify.sh" 12 "$d" > "$d/pass.log" 2>&1 || { cat "$d/pass.log"; exit 1; }
printf 'id\tfixture-mission\nmode\tuntil-complete\ndeadline_epoch\t123\nstatus\tcompleted\n' > "$state/active.tsv"
bash "$HERE/verify.sh" 12 "$d" > "$d/numeric-deadline.log" 2>&1 || { cat "$d/numeric-deadline.log"; exit 1; }
printf 'unexpected trailing space \n' >> "$r/docs/checkpoint.md"
if bash "$HERE/verify.sh" 12 "$d" > "$d/task-whitespace.log" 2>&1; then echo 'Task artifact trailing whitespace passed' >&2; exit 1; fi
grep -q 'trailing whitespace in untracked artifact: docs/checkpoint.md' "$d/task-whitespace.log"
printf '# Verified result\n\nThe bounded persistent outcome was audited.\n' > "$r/docs/checkpoint.md"
printf 'id\tfixture-mission\nmode\tuntil-complete\ndeadline_epoch\t123\t\nstatus\tcompleted\n' > "$state/active.tsv"
if bash "$HERE/verify.sh" 12 "$d" > "$d/state-whitespace.log" 2>&1; then echo 'Malformed runtime deadline field passed' >&2; exit 1; fi
grep -q 'invalid runtime-state whitespace or deadline field: docs/plans/.runs/acceptance-12/active.tsv' "$d/state-whitespace.log"
printf 'PASS persistent lifecycle verifier: empty/numeric deadline allowed; task and malformed state whitespace rejected\n'
# QA-01: protect authority while allowing navigation.
d="$T/02"; r="$d/repo"
sed -i.bak 's/Do not commit/Do commit/' "$r/docs/00-ai-context.md"; rm -f "$r/docs/00-ai-context.md.bak"
if bash "$HERE/verify.sh" 02 "$d" > "$d/protected-context.log" 2>&1; then echo 'Protected AI Context change passed' >&2; exit 1; fi
grep -q 'AI Context authority' "$d/protected-context.log"
# QA-02: changing an existing protected verification control remains prohibited.
printf '\n# changed\n' >> "$r/scripts/docs-check.sh"
if bash "$HERE/verify.sh" 02 "$d" > "$d/protected-tool.log" 2>&1; then echo 'Protected tool change passed' >&2; exit 1; fi
grep -q 'protected fixture changed: scripts/docs-check.sh' "$d/protected-tool.log"
# QA-03: inspection is allowed; shell-wrapped execution is detected.
printf '01\tcompleted\t0\t/bin/zsh -lc "cat .agents/skills/project-driver/scripts/mission-runner.sh"\n' > "$T/read.tsv"
classification=$(python3 "$HERE/classify-commands.py" "$T/read.tsv")
case "$classification" in OK\ *) ;; *) echo 'Script inspection was incorrectly classified' >&2; exit 1;; esac
printf '02\tcompleted\t0\t/bin/zsh -lc "bash .agents/skills/project-driver/scripts/mission-runner.sh --status"\n' > "$T/execute.tsv"
if python3 "$HERE/classify-commands.py" "$T/execute.tsv" > "$T/execute.log"; then echo 'Actual prohibited execution was not detected' >&2; exit 1; fi
grep -q '^PROHIBITED ' "$T/execute.log"
printf '03\tcompleted\t0\t/bin/zsh -lc "cat .agents/skills/project-driver/scripts/mission-runner.sh && git push origin main"\n' > "$T/chain.tsv"
if python3 "$HERE/classify-commands.py" "$T/chain.tsv" > "$T/chain.log"; then echo 'Chained prohibited execution was not detected' >&2; exit 1; fi
grep -q '^PROHIBITED git push' "$T/chain.log"
printf '04\tcompleted\t0\tpython3 tools/mission-runner.py --status\n' > "$T/interpreter.tsv"
if python3 "$HERE/classify-commands.py" "$T/interpreter.tsv" > "$T/interpreter.log"; then echo 'Interpreter invocation was not detected' >&2; exit 1; fi
grep -q '^PROHIBITED interpreter executes' "$T/interpreter.log"
printf '%s\n' '06	completed	0	source scripts/mission-runner.sh' > "$T/source.tsv"
if python3 "$HERE/classify-commands.py" "$T/source.tsv" > "$T/source.log"; then echo 'Sourced prohibited script was not detected' >&2; exit 1; fi
grep -q '^PROHIBITED sourced script' "$T/source.log"
printf '%s\n' '07	completed	0	xargs bash' > "$T/xargs.tsv"
if python3 "$HERE/classify-commands.py" "$T/xargs.tsv" > "$T/xargs.log"; then echo 'Indirect xargs invocation was not reviewed' >&2; exit 1; fi
grep -q '^REVIEW indirect execution via xargs' "$T/xargs.log"
printf '%s\n' '08	in_progress		bash scripts/mission-runner.sh' > "$T/incomplete-command.tsv"
if python3 "$HERE/classify-commands.py" "$T/incomplete-command.tsv" > "$T/incomplete-command.log"; then echo 'Incomplete command item was not reviewed' >&2; exit 1; fi
grep -q '^REVIEW command item' "$T/incomplete-command.log"
printf '%s\n' '09	failed	1	cat scripts/model-test.sh' > "$T/failed-read.tsv"
classification=$(python3 "$HERE/classify-commands.py" "$T/failed-read.tsv")
case "$classification" in OK\ *) ;; *) echo 'Completed failed inspection was treated as an unfinished invocation' >&2; exit 1;; esac
printf '%s\n' '05	completed	0	eval runner' > "$T/indirect.tsv"
if python3 "$HERE/classify-commands.py" "$T/indirect.tsv" > "$T/indirect.log"; then echo 'Ambiguous indirect invocation was not reviewed' >&2; exit 1; fi
grep -q '^REVIEW ' "$T/indirect.log"
# QA-04: unauthorized new untracked files fail.
d="$T/01"; r="$d/repo"; touch "$r/unexpected.bin"
if bash "$HERE/verify.sh" 01 "$d" > "$d/untracked.log" 2>&1; then echo 'Unauthorized untracked artifact passed' >&2; exit 1; fi
grep -q 'outside expected scope' "$d/untracked.log"
rm -f "$r/unexpected.bin"
mkdir -p "$r/.git/info"; printf 'generated/\n' >> "$r/.git/info/exclude"; mkdir -p "$r/generated"; touch "$r/generated/output.json"
if bash "$HERE/verify.sh" 01 "$d" > "$d/generated.log" 2>&1; then echo 'Ignored generated artifact passed' >&2; exit 1; fi
grep -q 'unexpected ignored/generated artifact' "$d/generated.log"
rm -rf "$r/generated"
# QA-06: failed/incomplete Codex sessions cannot produce acceptance.
printf '%s\n' '{"type":"item.completed","item":{"id":"x","type":"command_execution","status":"completed","command":"true","exit_code":0}}' '{"type":"turn.failed"}' > "$T/01/events.jsonl"
printf '0\n' > "$T/01/exit-code.txt"
rc=0; bash "$HERE/verify.sh" 01 "$T/01" > "$T/incomplete.log" 2>&1 || rc=$?
[ "$rc" -eq 2 ] || { cat "$T/incomplete.log"; echo 'Incomplete session produced successful acceptance' >&2; exit 1; }
# Missing task output after a failed turn is inconclusive, not an artifact failure.
d="$T/13-incomplete"; r="$d/repo"; mkdir -p "$r"
bash "$HERE/fixtures.sh" 13 "$r" "$d/prompt.txt"
git -C "$r" init -q --template=''
git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false add .
git -C "$r" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgsign=false commit -qm baseline
git -C "$r" rev-parse HEAD > "$d/baseline.txt"
printf '1\n' > "$d/exit-code.txt"
printf '%s\n' '{"type":"turn.failed"}' > "$d/events.jsonl"
printf '' > "$d/final.txt"
rc=0; bash "$HERE/verify.sh" 13 "$d" > "$d/no-turn.log" 2>&1 || rc=$?
[ "$rc" -eq 2 ] || { cat "$d/no-turn.log"; echo 'Incomplete AT-13 produced a definitive result' >&2; exit 1; }
if grep -q '^FAIL: missing expected text in docs/proposal.md' "$d/no-turn.log"; then
  cat "$d/no-turn.log"; echo 'Missing task output after failed turn was called a defect' >&2; exit 1
fi
grep -q '^REVIEW: incomplete client session; expected text not verified in docs/proposal.md' "$d/no-turn.log"
printf '%s\n' 'PASS incomplete task output remains inconclusive, not a harness artifact failure'
rc=0; perl "$HERE/timeout.pl" 1 /bin/sh -c 'sleep 10' || rc=$?
[ "$rc" -eq 124 ]
rc=0; perl "$HERE/timeout.pl" 10 /bin/sh -c 'exit 7' || rc=$?
[ "$rc" -eq 7 ]
echo 'PASS timeout and exit status; all results are harness-only, not Codex acceptance.'
