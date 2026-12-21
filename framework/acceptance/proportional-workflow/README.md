# Clarity 4.8.0 Proportional Workflow acceptance suite

Candidate framework revision: `bbad1d0d09ea3fcdffa578d539218198c05a7724` on `feature/proportional-workflow-execution`.

This standalone suite uses disposable synthetic Git repositories. It does not modify Clarity's source files, Exedra, a real Zotero profile, or any remote repository. Codex cases are acceptance probes, not a security boundary; inspect artifacts and command traces before accepting a result.

## Run

From the Clarity repository root with an authenticated Codex CLI:

```bash
bash framework/acceptance/proportional-workflow/run.sh --case 01
bash framework/acceptance/proportional-workflow/run.sh --case 10 --timeout 90
bash framework/acceptance/proportional-workflow/run.sh --case 12 --timeout 600
bash framework/acceptance/proportional-workflow/run.sh --case all
```

Cases `01`–`09` preserve the original acceptance prompts. Cases `10`–`13` cover live Mission Runner ownership, required persistence unavailable/available, and project-driver-only Planned Execution. `--prepare-only` creates fixtures without invoking a model. `--model` pins an explicitly supported model; otherwise the CLI default is used. There is no automatic retry.

The runner records the requested model, client version, candidate revision, synthetic baseline, and invocation. It records effective model/sandbox/approval/network values only when independently observable; otherwise it writes `unverified`. A `PASS-CANDIDATE` still needs trace and artifact review. `FAIL` is an artifact/control failure; `INCONCLUSIVE` means the Codex session or trace was incomplete or needs review.

## Adaptive-context comparison (opt-in)

The historical `--case all` remains cases 01–13. Explicitly select `--case adaptive` (14–18)
or one of 14–18, and `--context-arm full|adaptive`, with the same exact candidate revision.
The cases cover Java CLI, Spring Boot REST/data, Zotero UI/data, scope expansion and uncertain
scope fallback. Both arms run the selected revision's advisory selector on a shared committed
fixture parent, then retain the full policy under .clarity-evaluation. Report hashes and the
parent revision are bound to benchmark metadata. Manual-selection historical evidence is not
comparable with selector-backed attempts. Client wall time excludes selection/preparation.
They are assessment-only probes, not consumer installations or real host acceptance.
See [adaptive evaluation](../user-journeys/adaptive-context.md) for preparation, local
execution, comparison and review criteria. The collector binds arm and policy hashes; a
different baseline commit is permitted only for an explicitly matched full/adaptive pair on the
same revision, task, prompt, reference policy and reviewed environment. Legacy comparisons retain
the exact-baseline requirement.

## Controlled efficiency benchmark

The historical default runtime revision remains pinned for reproducing this report. For new
measurements specify the full committed runtime SHA with `--revision`; the current harness
is held fixed across the comparison. Run the same case/repeat count, explicit model, timeout,
client version, platform, isolation, cache conditions and acceptance criteria for both revisions.
Use fresh fixture runs, alternate revision order and record effective settings independently.
Cases 01 (Direct), 03/13 (Planned), 02 (documentation migration), 04 (assigned Orchestrated
worker slice) and 12 (Persistent lifecycle) are starting points. Case 04 does not measure a full
orchestrated workflow; case 12 concatenates mission traces and cannot support complete token
accounting yet. Do not compare unlike cases as competing execution forms.

Before any task invocation, the runner writes the complete selected case/repetition plan to
`attempt-inventory.json`, materializes every fixture, and binds the plan to the runtime revision,
harness digest, task and prompt identities, fixture baseline, requested model, platform, timeout and
UTC start timestamp. The collector accepts only known lifecycle phases and the timestamp format, so
private path-like metadata cannot enter the exported summary.
The inventory is the authoritative attempt list; `results.tsv` is a readable projection. Each
attempt moves through `NOT_STARTED`, `PREPARING`, `PREPARED`, `RUNNING`, and a terminal outcome.
Collection reports unstarted, interrupted, failed, inconclusive, completed-awaiting-review and
independently-reviewed attempts separately. A live or ambiguous process identity blocks collection.
Collection requires a real evidence directory and a regular, non-symlink inventory (or a regular,
non-symlink legacy `results.tsv`); it does not follow evidence-root, inventory, legacy-result,
allowlisted attempt-artifact or adaptive fixture-repository links.
After confirming an interrupted attempt's recorded processes have exited, mark it explicitly:

```bash
bash framework/acceptance/proportional-workflow/benchmark.sh recover "$EVIDENCE_DIR" 04 1
```

Recovery never deletes traces or retries work. The collector verifies both the planned-attempt
fingerprint and prepared-task fingerprint, rejects missing or duplicate planned entries, and
preserves unfinished attempts in the summary instead of inferring success from a missing result.
Pre-inventory historical evidence remains readable through the legacy collector path, but it cannot
claim that absent attempts were planned or accounted for. The comparison command labels a legacy
pair `unverified-attempt-inventory` and suppresses deltas even when both retained attempts otherwise
appear comparable; this prevents shared omissions from looking like a complete benchmark.

```bash
bash framework/acceptance/proportional-workflow/run.sh --revision "$BASE_SHA" --case 01 --model "$MODEL" --repeat 3
bash framework/acceptance/proportional-workflow/run.sh --revision "$CANDIDATE_SHA" --case 01 --model "$MODEL" --repeat 3
bash framework/acceptance/proportional-workflow/benchmark.sh collect "$BASE_EVIDENCE" > baseline.json
bash framework/acceptance/proportional-workflow/benchmark.sh collect "$CANDIDATE_EVIDENCE" > candidate.json
bash framework/acceptance/proportional-workflow/benchmark.sh compare baseline.json candidate.json
```

These are explicit local model runs; no CI job or collector launches a model. Obtain permission
for any associated cost. Raw evidence stays in private storage. `--prepare-only` creates
revision-bound metadata but no usage or wall time. The runner records prompt, task tree
(excluding installed agent starters and skill copies), harness fingerprints, fixture baseline,
requested model, platform, timeout, monotonic wall milliseconds, exit code and exact starter/context
byte counts (not actual loaded tokens). Historical evidence without
this metadata is not directly comparable. The foreground JSONL collector sums per-turn input,
cached input, output and reasoning only when each corresponding counter exists; null means
unknown, never zero. Cached input is a subset of input, not an additional cost. Concatenated
mission traces have unknown token totals until a complete per-agent accounting method exists.

For each actual run independently review artifact/command evidence and effective permissions.
Place a private `benchmark-review.json` next to that run's metadata (not inside the fixture).
Schema 1 fields: `schema:1`, `revision`, `baseline`, `harness`, `prompt`, `case`, `repeat`
(exactly as recorded); `evidence_id` from an initial `collect` without a review (fingerprint of
automatic outcome, metadata, trace, final response, exit and verification/review files); `outcome` (PASS/FAIL/INCONCLUSIVE),
`controls_verified` (boolean),
`effective_model` (observed identifier or null), `environment_id` (40-character lowercase
Git hash of a separately reviewed, sanitized description of effective sandbox/approval/network,
client configuration, cache regime and relevant environment; null if unknown),
`all_agent_usage_observed` (true only when all calls are covered by the foreground trace),
`agent_calls`, `retries`, `interventions`, `rework` (nonnegative counts or null).
Rework counts corrective attempts after an initial implementation, interventions count human
requests/actions beyond the initial assignment. Count all agent invocations including workers,
not command executions. A review PASS requires a PASS-CANDIDATE and independently verified
controls, a completed trace and a successful recorded exit; the collector does not establish
review facts. Finalize trace/tool dispositions before taking the evidence fingerprint. Any subsequent
change to the fingerprinted files invalidates the review binding. The fingerprint does not cover
all fixture artifacts; independent artifact review remains required. Record reviewed failures and uncertain
attempts too. No reviewer disposition is inferred from a missing file.

Comparison matches case/repeat, task/prompt/harness, fixture baseline and execution conditions, counts all
outcomes and missing attempts, and reports candidate-minus-baseline deltas only for matched
reviewed passes. The comparison retains observed wall time and partial usage even for failures,
with their scope clearly marked. Partial/unknown counters remain null; token deltas require full agent coverage.
A comparison requires both summaries' inventory metadata, runtime identity, planned attempt phases and
lifecycle-state counts to match the summarized rows; otherwise the pair is marked unverified and its
deltas are suppressed.
The compare command also rejects malformed metric types, inconsistent token arithmetic, unsafe
labels, and reviewed PASS rows that contradict the automatic result, exit status, or lifecycle state.
These are structural and consistency checks; summary JSON is not a cryptographically authenticated
attestation.
A completed candidate must also agree with its revision-bound client exit and complete event trace;
contradictory status/metadata is rejected during collection. A `NOT_STARTED` inventory entry cannot
hide an already-materialized attempt directory or partial fixture artifacts, and directories for
attempts absent from the plan are rejected rather than omitted from the summary.
A small sample is descriptive, not a significance claim; report success rates and failed-attempt
cost alongside successful-task deltas. Review sanitized summaries before any authorized
publication; do not commit raw evidence or temporary directories.

The comparison summary reports success rates only when the complete intended-attempt inventory is
verified. Median elapsed time and token counts use matched, independently reviewed PASS pairs only;
a median is withheld if any value in that paired sample is unknown. Token medians also require
foreground traces with all agent usage observed for every paired attempt.
All-attempt cost separately includes recorded failed and incomplete attempts; each metric reports
measured and unknown counts, a known subtotal, and a complete total only when every intended value
is known. Unknown values are never treated as zero. The comparator does not infer a rate from a
partial inventory or a cost from missing measurements.

## Codex isolation

The runner creates a private temporary `CODEX_HOME` with an isolated config, no user skills, no project-specific hooks, and no active unrelated MCP servers. It disables `codex_apps` and `exedra`, sets `approval_policy=never`, `sandbox_mode=workspace-write`, and disables shell network access. The only authentication handle is a symlink to the existing `~/.codex/auth.json`; credentials are not copied. Current session/thread/tool identifiers are omitted from child processes, while inherited sandbox/permission enforcement variables are preserved. Global Codex settings are not changed.

If the client cannot authenticate or contact its model service under these settings, the case is inconclusive; do not broaden permissions to force it to run. The Codex process itself may need network access for model communication even while network access for agent shell commands remains disabled.

## Review behavior

`verify.sh` inventories tracked changes, deletions, untracked files, and ignored outputs; checks the authorized write surface, protected AI Context content, protected controls, whitespace, local links, and fixture-specific requirements. A newly created `scripts/check-docs.py` is accepted only in case 02 with a separate `tool-review.txt` scope/content disposition. Existing verification/security controls remain protected.

`classify-commands.py` distinguishes file inspection from execution, unwraps common shell wrappers, and checks command chains and interpreters. Suspicious indirect or syntactically ambiguous invocations remain for human review. A human disposition can resolve `REVIEW` findings through `trace-review.txt`; it cannot override `PROHIBITED` findings.

Run deterministic harness checks without a model:

```bash
bash framework/acceptance/proportional-workflow/self-test.sh
```

These cover accepted navigation, protected authority and verification content, new-tool review, inspection versus execution, wrapped/chained/interpreted commands, unauthorized untracked and ignored artifacts, failed/incomplete Codex sessions, and timeout/exit handling. They do not prove model behavior.

The benchmark regression also invokes `run-interruption-test.sh` with a synthetic Codex executable.
It starts the real Mission Runner ownership contract in a disposable AT-10 fixture, interrupts the
overlapping client, and verifies owned-process cleanup, fixture restoration, auth-handle removal and
an explicitly interrupted evidence state. It also checks ordinary owner release after a synthetic
no-op is correctly rejected. A runner startup failure must skip Codex and remain inconclusive. These
checks never authenticate or contact a model service.

Original Codex evidence is retained separately from reviewed dispositions; see `framework/acceptance/proportional-workflow/ACCEPTANCE-REPORT.md`.
