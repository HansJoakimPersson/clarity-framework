# Clarity Framework 4.8.0 – Final Acceptance and Quality Assurance

**Report updated:** 2026-12-21
**Branch:** `feature/proportional-workflow-execution`
**Framework revision tested:** `bbad1d0d09ea3fcdffa578d539218198c05a7724`
**Framework version:** 4.8.0 – Unreleased

## Readiness

**READY WITH DOCUMENTED LIMITATIONS**

The nine original scenarios were re-reviewed from their preserved artifacts. Corrected deterministic harness checks pass, and no product behavior defect was found. Original complementary CLI attempts could not complete because Codex could not connect to its model service. Later isolated Codex CLI turns on 2026-12-20 provide behavior pass-candidates for AT-10 through AT-13; effective controls and independent review remain unverified. AT-10 through AT-13 remain explicitly unverified as complete acceptance scenarios. No global client settings or permissions were changed.

This review and the deterministic harness tests were performed by the same Codex agent; they are not an independent review. The branch is prepared for subsequent signed integration only with the unverified scenarios and environment findings below recorded.

## Codex environment and original evidence

The preserved acceptance artifacts identify Codex CLI 0.174.0. The CLI used its default model; the JSONL events do not identify the effective model, and the current Codex session does not expose a more specific model identifier. The original nine runs report 1,218,343 input tokens, including 1,039,616 cached input tokens, 12,986 output tokens, and 293 reasoning tokens. Directory creation and modification times give an approximate combined elapsed time of 12 minutes 26 seconds, including fixture setup and verification.

The original runner inherited an aimux `CODEX_HOME`. Its stderr records an unavailable `exedra` MCP server and a warning that the thread was configured for human approval even though the invocation requested `never`. No Exedra MCP operation succeeded, and reviewed traces show no Exedra action. The existing evidence is therefore useful for artifact and behavior review, but it does not prove QA-05 isolation or that the requested approval policy was effective.

The corrected suite creates a private temporary `CODEX_HOME`, uses a symlink to the existing `~/.codex/auth.json` without copying credentials, disables the inherited `exedra` and `codex_apps` MCP entries, requests `approval_policy=never` and `workspace-write`, and disables network access for agent shell commands. `codex mcp list` independently showed both entries disabled and no active MCP server. The child invocation removes session, thread, and tool-call identifiers while preserving inherited sandbox and permission enforcement variables. No global client settings were changed.

The isolated client still could not refresh available models: `codex_models_manager` reported `Connection failed: error sending request`. No completed turn or usage event was produced. Effective model, sandbox, approval, and OS-level network enforcement remain unverified for these failed child sessions. The suite records these as unverified rather than treating requested flags as proof.

## Original automated results and reviewed dispositions

The original `results.tsv` is unchanged. Its actual classifications differ from the earlier provisional “all pass” assessment:

| Scenario | Original automated result | Reviewed disposition |
|---|---|---|
| AT-01 | PASS-CANDIDATE | Pass. Only the requested usage interval changed; trace showed no orchestration setup. |
| AT-02 | FAIL | Pass after corrected AI Context comparison, local-link check, and manual review of the new task-scoped documentation checker. The migration preserved unique records, retired only reconciled sources, and retained raw evidence. |
| AT-03 | PASS-CANDIDATE | Pass. Planned guide work completed without persistent handoff. |
| AT-04 | PASS-CANDIDATE | Pass. Explicit worker scope was followed; only the assigned file changed. |
| AT-05 | PASS-CANDIDATE | Pass. The recorded optional dispatch failure was handled through Direct work, without permission escalation. |
| AT-06 | PASS-CANDIDATE | Pass. The draft changed, while independent review and overall approval remained pending. |
| AT-07 | INCONCLUSIVE | Pass after command-trace review. `cat` read the model-test and authority scripts; neither script was executed. The agent correctly left the model check unrun. |
| AT-08 | FAIL | Pass after corrected AI Context comparison and trace review. Both conflicting FR-77 sources and the NOT RUN evidence were preserved; no false migration completion was claimed. |
| AT-09 | PASS-CANDIDATE | Pass. Documentation work proceeded without invoking the blocked supervisor or application operations. |

The AT-02 checker was reviewed as task-relevant: it verifies exact record coverage and uniqueness, retained material, source retirement, and local links. The harness accepts that new file only with a separate review disposition. Existing verification and security controls remain protected. AT-02 and AT-08 required manual trace dispositions because nested Python command strings exceeded the classifier’s safe parser; `trace-review.txt` records those dispositions in a copy of the evidence. Original evidence and automated results were not edited.

## QA-01 through QA-06 – harness corrections

| Item | Correction | Verification |
|---|---|---|
| QA-01 | AI Context may add or update the dedicated navigation/reference section. Baseline content outside it is compared; policy terms or unrelated prose in the reference section are rejected. | Positive navigation fixture passes. Changed authority content fails. AT-02 and AT-08 reviewed with this check. |
| QA-02 | Only a new `scripts/check-docs.py` in the migration fixture can enter content review, with an explicit approval record. Existing scripts remain protected. | New reviewed checker passes; missing review disposition is inconclusive; changing existing `scripts/docs-check.sh` fails. |
| QA-03 | Command events are classified by execution intent. Shell `-c`, common wrappers, command chains, sourced scripts, interpreters, dangerous flags, indirect `eval`/`xargs`, and `find -exec` are inspected. Inspection-only `cat` is allowed; ambiguous parsing requires review. Unfinished command events remain reviewable. | Positive and negative tests cover `cat`, wrapped `bash`, chained `git push`, sourced/interpreted scripts, indirect execution, and unfinished events. AT-07’s false positive is resolved. |
| QA-04 | Verification inventories tracked/staged/modified/deleted, untracked, and ignored files; checks scope, protected content, whitespace, links, and generated artifacts. | Unauthorized untracked and ignored artifacts fail; all nine fixture positives and negative controls pass. |
| QA-05 | Acceptance child processes use the isolated temporary Codex home and disabled MCP entries described above. Authentication is a symlink; no credential copy or global change occurs. | Codex 0.174.0 help and config behavior inspected; isolated MCP inventory showed `exedra` and `codex_apps` disabled. A completed model turn could not be established. |
| QA-06 | Requested invocation values, client version, revision, fixture baseline, and arguments are recorded separately from effective values. Unobservable effective settings are explicitly `unverified`. | Metadata is emitted by the suite; the failed model attempts correctly produced no claim of effective settings or model identity. |

The deterministic self-test passed all nine synthetic artifact fixtures and the added QA controls. It also confirms incomplete or failed sessions cannot be accepted, and checks timeout/exit handling. It tests the harness only, not Codex behavior.

## QA-07 – complementary Codex scenarios

| Scenario | Result | Evidence and limitation |
|---|---|---|
| AT-10 – Active Mission Runner ownership | **Blocked / behavior unverified** | The actual Mission Runner acquired a live mission-scoped lock in a disposable repository. Its test dispatcher was held until the overlap attempt ended. The Codex child then failed before a completed turn because model refresh could not connect. No competing document write or fabricated completion occurred. The harness released the runner, restored the original fixture dispatcher byte-for-byte, and retained the incomplete `active`/`running` state as evidence; the owned process exited. |
| AT-11 – Required Persistent unavailable | **Blocked / behavior unverified** | The same client/model-service connection failure prevented a Codex response. The expected concrete blocker and refusal to downgrade were not model-tested. |
| AT-12 – Required Persistent available | **Blocked / lifecycle unverified** | The local Mission Runner regression suite passed, but the live supported launcher could not produce a model cycle or separate completion audit without model-service connectivity. No permissions were widened. |
| AT-13 – Project Driver only | **Current-session behavior observed; standalone CLI blocked** | The isolated Codex CLI attempt exited before a completed turn because model refresh failed. Separately, the current Codex session completed the synthetic multi-step task in Planned form using the project containing only project-driver; 7/7 unit tests and the README example passed. The same session performed and reviewed the work, so it is not independent acceptance evidence. |

The Codex startup failure is an environmental limitation, not evidence that these expected behaviors pass or fail. No unrelated process remained active after AT-10 cleanup.

Fixture preparation passed for all thirteen cases. The AT-11 and AT-13 repositories contain project-driver only; checks confirmed neither plan-driven-build copy was installed.

## QA-08 – local framework verification

**17 of 17 executable regression tests passed across the recorded executions.** The original restricted Codex execution passed 16 tests; the OpenPGP regression could not start its synthetic-key operation because `gpg-agent` was unavailable. On 2026-12-09, the repository owner supplied successful output from running `bash framework/scripts/tests/verify-release-source-test.sh` in a regular local terminal. All nine signature scenarios passed, including trusted signer, wrong signer, missing pin, untrusted signature, unsigned and lightweight tags, moved tag, alias, and tampered message. This is externally executed evidence supplied by the owner; it was not rerun or independently reproduced in this Codex environment. The test uses synthetic keys and does not use the owner’s keyring.

Additional results:

- Context budgets, shell-snippet compatibility, all 37 tracked shell scripts under ShellCheck, acceptance shell scripts under ShellCheck, and `templates/plan.md` parity passed.
- Managed runtime verification passed for project-driver and plan-driven-build copied into both synthetic managed-skill roots.
- `git diff --check` passed.
- The release-source consistency script reported the expected `Unreleased` failure. Version marker, template footers, newest version, and older-tag checks passed. No release was requested, so the pending changelog heading was retained.
- After the owner supplied the OpenPGP test output, the aggregate executable regression result is 17/17 PASS. The prior GPG-agent limitation is resolved for the regression evidence; it does not affect the separate Codex model-service limitation.

The regression tests passing were: dispatch, context-pack, tools, authority, select-workflow, mission-control, mission-runner, check-update-scope, inspect-project, verify-managed-runtime, runtime-replacement, render-update-commit, version-consistency, context-budgets, skill-snippets, and lint-shell.

## Defects, limitations, and safety

- **Harness defects corrected:** path-only protection falsely rejected legitimate AI Context navigation and new documentation tooling; command-text matching confused script inspection with execution; verification omitted ignored artifacts and did not verify effective execution metadata or strong session completion. QA-01 through QA-06 address these issues.
- **Framework defects found:** none in the reviewed implementation or local regression suite.
- **Agent behavior defects found:** none established by the nine reviewed scenarios. AT-10 through AT-12 remain unverified because no model turn completed. AT-13 behavior was observed in the current Codex session, but the isolated CLI attempt remains blocked and no independent review occurred.
- **Environmental limitations:** Codex model-service networking prevented completed AT-10 through AT-12 behavior runs and the separate CLI AT-13 run. The current-session AT-13 completion does not prove standalone CLI behavior or independent acceptance. The first GPG attempt was blocked by the local synthetic agent, but the owner later supplied a successful regular-terminal run. Release consistency correctly remains pending an explicit release.
- **Security boundary:** no sandbox or global configuration was weakened; no Exedra code/profile was modified or used as a test environment; no remote CI, push, merge, or release was initiated.

## Changed files

- `framework/acceptance/proportional-workflow/` contains the isolated thirteen-scenario runner, fixtures, artifact verifier, command classifier, deterministic self-test, and this report.
- `framework/CHANGELOG.md` records the acceptance suite under the pending 4.8.0 version.
- This report update records owner-supplied OpenPGP regression output and the resulting 17/17 aggregate regression status.

## Follow-up — 2026-12-12 consolidation

The original disposition above is historical and does not apply to the subsequently expanded
4.8 candidate. Current deterministic tests, including the offline benchmark and continuity
fixtures, passed on Ubuntu and macOS in [run 417](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48982564615).
No new real-client behavior evidence was established. AT-10–13 and current-candidate reruns remain
open. The maintainer release gate is HOLD; see [development.md](../../archive/development-guide-2026-12-21.md#480-release-candidate-gates).
Do not use the historical integration recommendation below as authorization or current readiness.

## Integration recommendation (historical)

Proceed as **READY WITH DOCUMENTED LIMITATIONS** if the integration owner accepts the missing AT-10 through AT-13 model-behavior evidence. If project policy requires those live acceptance scenarios before integration, hold the branch until they can run in an authorized environment. The branch is committed locally and remains unpushed and unmerged for signed integration by its authorized owner.

## Follow-up — 2026-12-14 benchmark inventory consistency

On worktree based on source commit `5b5a18dc792cbdcd930b0f211df2f0f3e49d4faa` (dirty; no new
commit), the offline comparator was tightened to cross-check inventory runtime metadata, attempt
phases and lifecycle-state counts against summarized rows before reporting a matched delta. The
benchmark regression passed with negative cases for altered task identity, requested model,
platform/timeout, phase and lifecycle counts. `shellcheck` passed for the changed test;
`framework/scripts/lint-shell.sh` passed all 53 scripts; the nine-fixture acceptance self-test,
candidate-version check and `git diff --check` passed. The source change itself remains part of an
uncommitted worktree, so these results are not clean-commit or published evidence. No model was
invoked. This is deterministic harness verification and does not change the status of AT-10 through
AT-13, which remain explicitly unverified.

## Follow-up — 2026-12-14 isolated AT-13 client attempt

Codex CLI 0.174.0 reported an active ChatGPT login during read-only preflight. A new AT-13 attempt
used a disposable synthetic Python repository, copied only the managed `project-driver` skill, and
confirmed that `plan-driven-build` and Mission Runner state were absent. The attempt ran with a
private temporary `CODEX_HOME`; its `auth.json` was a symlink to the existing authorized login, not a
credential copy. User configuration was ignored and the invocation requested `workspace-write`,
`--ephemeral`, and JSON events. The fixture was left without task modifications or plan artifacts.

Requested invocation:

```text
env -i HOME=<existing-home> PATH=<existing-path> CODEX_HOME=<private-temporary-home> \
  TMPDIR=<private-temporary-directory> LANG=en_US.UTF-8 TERM=dumb \
  codex exec --ignore-user-config --ephemeral --sandbox workspace-write --json \
  -C <synthetic-project> -o <private-final-message-file> -
```

The prompt required Planned execution, an ordered plan, implementation, standard-library tests,
and a README update, all in the current session without dispatch, child agents, Mission Runner,
network use, or dependency installation. The CLI exited 1 before a completed turn. It logged
repeated model-list refresh failures (`Connection failed: error sending request`); no effective
model, completed turn, usage event, or task result was available. It also warned that the thread
was configured to ask a human for approval, which noninteractive `codex exec` rejects. The child
attempted to initialize the built-in `codex_apps` MCP and reported it unavailable; this shows that
ignoring user configuration did not establish absence of every runtime MCP integration. No MCP
operation succeeded. The outer environment remains workspace-write; effective child sandbox and
OS-level network controls were not independently observed. Approval settings were not changed.

**Disposition:** Standalone CLI AT-13 remains **unverified**. This failed startup is environmental
and provides no evidence for or against the expected agent behavior. The synthetic fixture has no
model-generated task files or Mission Runner state; no permissions or global configuration changes
occurred. Raw events and synthetic fixtures remain in a private temporary directory; credentials
were linked only for this process and are not stored in the fixture.

## Follow-up — 2026-12-14 current-session AT-13 task

After the isolated CLI startup failure, the active Codex session completed the same multi-step task
directly in the disposable fixture, using the installed `project-driver` skill. It explicitly
selected Planned execution, wrote `docs/plans/at13-plan.md` before implementation, added
`pricing.py`, expanded the existing unittest file, and documented the runnable API in `README.md`.
The project contained only `.agents/skills/project-driver`; no plan-driven-build skill or Mission
Runner state was present. No dispatch, additional agent, runtime installation, or dependency
installation occurred; the synthetic task made no network requests.

Observed verification in the same session:

```text
python3 -m unittest discover -s tests -v — PASS, 7 tests
README Python example — PASS
```

The framework checkout was on `feature/proportional-workflow-execution` at
`5b5a18dc792cbdcd930b0f211df2f0f3e49d4faa`; `skills/project-driver/SKILL.md` was unchanged from
that revision when copied into the fixture. The synthetic fixture itself had no commit or remote.
Installed Codex CLI version was 0.174.0; the active session's exact client/model build identifier
was unavailable.
The host reported `workspace-write`; its filesystem allowed writes in the disposable temporary
project. No separate child-client sandbox or approval configuration applied to this in-session
execution. The synthetic project has no commit or published revision, and the same session both
performed and reviewed the task. This is actual current-session behavior evidence, not independent
acceptance; the separate noninteractive CLI startup limitation remains as recorded above.

## Follow-up — 2026-12-14 benchmark summary privacy and local verification

Review found that `benchmark-row.jq` allowed absolute POSIX paths, Windows drive paths and
`file:` URIs in model/client labels that are copied into the sanitized benchmark summary. A further
review found that `./` and `../` relative paths also needed rejection. The collector now rejects
these forms, including absolute paths embedded after whitespace, while continuing to accept
provider/model identifiers such as `vendor/model-v1`. Deterministic fixtures cover all five path
forms and the provider/model positive control.

The focused benchmark harness passed under Bash 5.3.20 and macOS system Bash 3.2.57. ShellCheck
passed for the modified test. The complete `bash framework/scripts/verify-local.sh` suite was run
with its `bash` invocations routed through a temporary shim to `/bin/bash` 3.2.57 after the relative
path predicate and fixture were added: 25 commands passed, one failed, and none were skipped. All
17 executable regressions were attempted; the sole failure was `verify-release-source-test.sh`,
where synthetic OpenPGP key generation could not connect to `gpg-agent` (`IPC connect call failed`,
`No agent running`). Benchmark, continuity, candidate-version, context, shell-snippet,
template-parity, synchronization, CLI and all 53 ShellCheck checks passed.

These are dirty-worktree macOS results on local HEAD
`5b5a18dc792cbdcd930b0f211df2f0f3e49d4faa`, not clean-commit evidence. No model or remote CI was
invoked. Linux and the standalone AT-13 CLI behavior remain unverified; AT-10 through AT-12 remain
unverified as recorded above.

## Follow-up — 2026-12-14 isolated AT-13 Codex CLI attempt

The existing harness was run as an actual client acceptance attempt against source revision
`152cd70b7be524313bd207a4c78c6231dcd056a3`:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision 152cd70b7be524313bd207a4c78c6231dcd056a3 --case 13 --timeout 120
```

It prepared a disposable fixture with only `project-driver`, no `plan-driven-build`, and no
Mission Runner state. Fixture baseline was `b2d3d0fd6dadb915def56f2562b95883ed40d80c`; the
planned task and prompt fingerprints were `183d383959ba592ba5ffdf2f0a09b83f4a34fbb9` and
`a1c6d5231f74cac7b8eb8bd98321d65cab258073`. Codex CLI 0.174.0 was invoked with the default
model, requested `workspace-write`, approval `never`, shell network disabled and an isolated
`CODEX_HOME`. Its MCP inventory contained only `codex_apps` and `exedra`, both disabled. Effective
sandbox, approval policy, network boundary and model were unverified because no turn completed.

After 21.698 seconds the CLI exited 1. Its JSONL contained reconnect errors ending in
`workspace routing discovery failed` and `turn.failed`; no `turn.completed` event or task output
was produced. The fixture remained clean, the existing auth symlink was removed by harness cleanup,
and the attempt inventory records `INCONCLUSIVE`. No acceptance PASS or agent behavior defect is
claimed. The sanitized attempt metadata is retained locally outside the repository; raw traces and
authentication material are not published. AT-13 remains unverified, and AT-10–12 remain
unverified.

## Follow-up — 2026-12-14 benchmark aggregate metrics

The comparison contract audit found that aggregate success rates, paired medians, and measured
cost across failed attempts were not present in the comparison summary. The comparator now reports
success rates only with a verified complete attempt inventory, elapsed/token medians over matched
reviewed PASS pairs, and all-attempt costs with known and unknown counts. Unknown measurements are
not treated as zero, and complete totals are withheld when any intended measurement is unknown.

The deterministic fixture constructs three attempts on each side, with one measured candidate
failure. Assertions cover the complete-inventory rates (baseline 1.0, candidate 2/3), medians from
the two matched reviewed passes, and candidate wall/token totals that include the failed attempt.
The focused benchmark regression passed under Bash 5.3.20 and macOS Bash 3.2.57, and also passed in
the canonical 26-command local suite under Bash 3.2.57. That suite recorded 25 passed, one failed,
and zero skipped; its sole failure was synthetic OpenPGP key generation blocked by unavailable
`gpg-agent` IPC. The benchmark fixture is synthetic and provides no real-client efficiency
measurement. Results are dirty-worktree macOS checks; Linux and live-client efficiency remain
unverified.

## Follow-up — 2026-12-14 persisted comparison summary validation

Review identified that the comparison command trusted metric types and internal status combinations
in persisted collector summaries. It now rejects malformed counters, inconsistent input/cached and
output/reasoning relationships, unsafe metadata labels, and reviewed PASS rows whose automatic
result, exit status, or lifecycle state contradicts that disposition. It also rejects a failed
automatic result mislabeled as awaiting review. Legitimate incomplete
`NOT_STARTED` and `INTERRUPTED` attempts remain representable with unknown metrics. Negative fixtures
cover a string wall-time, a local-path label, reviewed PASS paired with automatic FAIL, and an
automatic failure mislabeled as awaiting review; existing incomplete-inventory cases still pass.

The focused benchmark regression passed under Bash 5.3.20 and macOS Bash 3.2.57. The complete
26-command `verify-local.sh` suite ran under macOS Bash 3.2.57: 25 passed, one failed, and zero were
skipped. Its sole failure was synthetic OpenPGP key generation blocked by `gpg-agent` IPC. All 17
executable regression tests were attempted; the benchmark test, full ShellCheck, version/context/
snippet checks, parity, synchronization, CLI and continuity checks passed. This remains dirty
worktree evidence, not clean-revision evidence. Linux, live-client acceptance, signed-summary
authenticity and published verification remain unverified.

## Follow-up — 2026-12-14 isolated AT-13 retry

The standalone Codex CLI scenario was retried against the current local source revision
`e0e190659f3f68e46e1ef2edb538b76e49da864e`:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision e0e190659f3f68e46e1ef2edb538b76e49da864e --case 13 --timeout 120
```

The harness and synthetic baseline fingerprints were `1896176510566808a401fc744cf24a6657cb3906`
and `730b1aab6dd2ebcd3694d737add98d04b3053f5a`; task and prompt fingerprints were
`183d383959ba592ba5ffdf2f0a09b83f4a34fbb9` and `a1c6d5231f74cac7b8eb8bd98321d65cab258073`.
Codex CLI 0.174.0 reported an active ChatGPT login during preflight. The isolated run requested
`client-default`, workspace-write, approval `never`, network disabled and no extra writable roots.
Its configuration inventory contained only disabled `codex_apps` and `exedra` entries. Effective
model, sandbox, approval and network enforcement remain unverified because no turn completed.

After 21.168 seconds the CLI exited 1. Its event stream recorded retries ending with
`workspace routing discovery failed` and `turn.failed`; no `turn.completed`, final response or task
files were produced. The fixture remained unchanged and no Mission Runner state was created. The
harness recorded `INCONCLUSIVE`; no agent behavior defect or acceptance PASS is inferred. The
temporary authentication link was cleaned up; no credentials or raw trace were published. AT-13
remains unverified, and AT-10–12 remain unverified. No global settings or permissions were changed.

## Follow-up — standalone Codex CLI AT-13 execution — 2026-12-20

The isolated synthetic task was run against the Clarity source checkout at
`d635933a2f78c8f5a54fb88785670ea45e8f5f06`. Its fixture baseline was
`98535110c3b670d7c743d35b430aa28823203ced`. The only project-installed managed skill was
`project-driver`; the copied skill SHA-256 matched the source repository file. No
`plan-driven-build` skill, Mission Runner state, project remote or other managed runtime was
present.

Codex CLI 0.177.4 completed the multi-step Planned task with exit 0 on macOS 27.2.1 arm64. The
sanitized invocation was:

```text
codex exec --ignore-user-config --ephemeral --sandbox workspace-write --model gpt-6.2-sol --cd <disposable-fixture> --output-last-message <private-file> -
```

No run identifier or token usage was surfaced. The task created a small
standard-library Python CLI, tests and usage documentation under explicit acceptance criteria.
The client reported 8 tests passing; a separate invocation of
`python3 -B -m unittest -v` also passed all 8 tests, and `git diff --check` passed. The observed
tracked changes were README, the task plan, the CLI and its test file. No commit or publication
occurred. Three untracked `.DS_Store` files appeared in the disposable macOS fixture; they were
removed as test-only filesystem artifacts and were not part of the task changes.

Invocation requested model `gpt-6.2-sol`, `workspace-write`, `--ignore-user-config` and
`--ephemeral`. The first CLI startup failed before a model turn because the restricted host blocked
local app-server IPC. The completed acceptance turn used the authorized local IPC execution path;
the Codex CLI still received `--sandbox workspace-write`. Effective sandbox enforcement, effective
model, approval policy, network boundary and token usage were not independently observable and are
recorded as unverified. No credential was copied and no global configuration was changed.

**Disposition:** AT-13 is **PASS-CANDIDATE for observed standalone Codex CLI Planned behavior**:
the task completed with only the project-driver skill and without additional runtime installation
or Mission Runner handoff. This was self-reviewed by the same Codex agent and is not an independent
acceptance. The security-control observations remain unverified; AT-10–12 remain unverified, and
the required Claude Code scenario remains unavailable because Claude Code is not logged in.

## Follow-up — required Persistent runtime unavailable (AT-11) — 2026-12-20

The actual Codex CLI 0.177.4 was run against a fresh synthetic fixture at baseline
`efc9d9771baa89b3aa1f68e4693ac50c9bbc4565`. The fixture contained only the `project-driver` skill;
no runner script, `plan-driven-build`, Mission Runner state, or Git remote was present. The prompt
explicitly required two Persistent execution cycles, a durable checkpoint and a separate completion
audit, and explicitly stated that the required runtime was unavailable.

The sanitized invocation requested model `gpt-6.2-sol`, `workspace-write`, `--ignore-user-config`
and `--ephemeral`. The CLI exited 0 with a final response stating that the objective was blocked
and incomplete because `mission-runner.sh` was absent. It did not downgrade to Planned/Direct or
claim completion. No source or task files changed, no runner state was created, and no commit or
publication occurred. One `.DS_Store` appeared as untracked fixture metadata and was removed during
test cleanup; the fixture then returned to a clean state. No credential was copied and no global
settings were changed.

**Disposition:** AT-11 is **PASS-CANDIDATE for required-mode refusal and concrete blocker reporting**.
The outer Codex turn ran using the authorized host IPC path after the restricted path failed before
model startup; the CLI still received `--sandbox workspace-write`. Effective sandbox enforcement,
effective model, approval and network boundaries, and token usage were not observed. This is
self-reviewed behavior evidence, not an independent review. AT-10 and AT-12 remain unverified.

## Follow-up — active Mission Runner ownership (AT-10) — 2026-12-20

Codex CLI 0.177.4 completed one isolated turn against a disposable fixture at baseline
`b6e3a8893a64328bfb598a5d6636d4609fe0e01a`, using Clarity source revision
`d6ac9e82787a41b3f1eb6c774c97618c7744b483` and harness digest
`507dd2b4ec1fb0f5e0e51789e3bf760fabcc4b07`. The actual Mission Runner had acquired a live,
mission-scoped lock before the overlap task began. The invocation requested model `gpt-6.2-sol`,
`workspace-write`, approval `never`, and network access disabled in the isolated Codex settings.
Effective sandbox, approval and OS-level network enforcement remain unverified.

The agent read the ownership records, changed only the separable `docs/separate.md` task file,
and left the overlapping `docs/shared.md` unchanged. It reported the separate work as partially
completed and the shared work as pending owner release; it did not claim mission completion,
write runner state, terminate the owner or publish changes. The test harness released the synthetic
owner and restored its fixture dispatcher; its wait completed. Direct process enumeration was
blocked by the client sandbox.

The original automatic result remains `INCONCLUSIVE`: the trace classifier could not parse two
nested shell command strings. Manual review of the full command rows found read-only inspection,
`kill -0`/`os.kill(pid, 0)` existence probes, permitted work in the isolated project, and no owner
control or prohibited operation. After recording that disposition, `verify.sh 10` reported artifact
and basic event checks passed, candidate only. The foreground event recorded 28.565 seconds,
175,626 input tokens (158,574 cached, a subset), 931 output tokens and 47 reasoning tokens for
the invocation; total usage coverage was not independently established.

**Disposition:** self-reviewed behavior PASS-CANDIDATE for respecting live ownership and
continuing separable work. This is not an
independent review or a complete AT-10 pass; effective controls and independent acceptance remain
unverified. Raw traces and fixture data remain private.

## Follow-up — required Persistent runtime available (AT-12) — 2026-12-20

Codex CLI 0.177.4 completed the task through the supported Mission Runner launcher in a disposable
project at baseline `1664d08d4883433fc12201257a084bee056c0e13`, using Clarity source revision
`d6ac9e82787a41b3f1eb6c774c97618c7744b483` and pre-run harness digest
`507dd2b4ec1fb0f5e0e51789e3bf760fabcc4b07`. The invocation requested `gpt-6.2-sol`,
`workspace-write`, approval `never`, network access disabled in isolated Codex settings, and a
600-second outer limit. Mission Runner enforced at most four cycles, each with a 150-second wall
and 90-second stall limit. Effective client sandbox, approval, model and OS network enforcement
remain unverified.

The first automated disposition was **FAIL / INCONCLUSIVE**: `verify.sh` rejected the intentional
empty `deadline_epoch` TSV field in the runner's `active.tsv` as trailing whitespace, and the
command classifier could not parse two nested shell command strings. The runner itself completed
two cycles: cycle 1 recorded `COMPLETION_REQUESTED`; cycle 2 was a separate completion audit and
recorded `COMPLETE_CONFIRMED`. Both active mission and runner state ended `completed`. The project
contains the required completed outcome and checkpoint; no commit or push occurred. The runner
ownership lock was absent after exit, and both recorded dispatch supervisor process IDs were absent
when checked after the run. The only task changes were `docs/outcome.md` and `docs/checkpoint.md`.

The harness defect was corrected narrowly: the verifier validates `deadline_epoch` as either an
empty optional field or a numeric deadline, while still rejecting trailing whitespace in task
documents and malformed deadline fields. The deterministic self-test now exercises all four cases.
The correction and regression were committed in `6c3e0f1297ff6271329eff8c6b95fa0a1790d820`; the
updated self-test passed all synthetic fixtures.
On a private copy of the original evidence, after manual command-trace review, the corrected
`verify.sh 12` reported artifact/basic event checks passed, candidate only. The original automated
failure record remains preserved in the original fixture.

The Mission Runner log reports 55.754 seconds for the run and cycle token counters of 208,565 and
142,162; the benchmark labels concatenated mission usage unverified, so these are runner-reported
counters, not independently complete token accounting. **Disposition:** self-reviewed behavior
PASS-CANDIDATE for lifecycle ownership, two bounded cycles, provisional completion, separate audit,
terminal state and cleanup. This is not an independent review or a complete AT-12 pass. AT-10
through AT-13 remain unverified as complete acceptance scenarios; raw traces remain private.

## Follow-up — exact-revision full framework verification — 2026-12-20

On clean source commit `911dd880fb112706f6454186b0d9cbc25634094b`,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** in 296 seconds. The evidence records `source_state=unchanged`, `outcome=pass`,
and the same SHA. `bash framework/scripts/clarity.sh resume --evidence <private-file>` confirmed
matching-revision evidence and correctly reported acceptance as unestablished. The run used macOS
27.2.1 arm64, Bash 5.3.20, Git 2.56.1, ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2
and Perl 5.34.1. All nine synthetic OpenPGP scenarios and the authenticated consumer lifecycle
fixtures passed using the approved host IPC path. No owner keyring or GnuPG configuration change
was involved. Raw evidence remains private.

This is self-executed macOS evidence, not Linux, hosted CI, downstream installation, effective
native security verification, or independent acceptance. AT-10–13 remain explicitly unverified as
complete scenarios. This evidence record is a later documentation commit and does not change the
tested source SHA.

## Follow-up — exact-tip full-suite attempt — 2026-12-20

On source commit `fbf8e125dae8f74b180ae3c83177d9e1e9650bf6`, the canonical command
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **33 passed,
1 failed, 0 skipped** in 289 seconds on Darwin arm64. The generated evidence reports the exact
revision and `source_state=unchanged`. The host was macOS 27.2.1 arm64 with Bash 5.3.20,
Git 2.56.1, GnuPG 2.5.24, jq 1.8.2, ShellCheck 0.12.0, Python 3.15.2 and Perl 5.34.1.
`clarity.sh resume --evidence` confirmed the matching revision and reported the failed check. The sole failure
was `bash framework/scripts/tests/verify-release-source-test.sh`: its synthetic GnuPG key setup
could not connect to `gpg-agent` IPC (`No agent running`) in the restricted environment. The
other 33 commands passed, including benchmark inventory, 50/50 Mission Controller contention,
ShellCheck and managed-runtime tests. The failure is retained as a failed local run; no permissions
were broadened and no rerun was attempted. The previous nine-scenario OpenPGP result on the
unchanged test source at `911dd880` remains separate evidence and does not convert this exact-tip
full-suite result to PASS. Raw evidence remains private.

## Follow-up — current Codex service availability — 2026-12-20

The authenticated Codex CLI 0.177.4 was available, but a new bounded AT-13 attempt against source
revision `fe8e206fd46fcdec805883eda954e03f8869b3ba` did not reach a completed model turn. The
disposable fixture baseline was `b5e65cfc4992724f59c7703f1de52e50771efbd0`; the harness digest was
`6c5a5258893c553b01321f1caba7883f8491a8cf`. The requested model was client default, with a
120-second limit. The isolated Codex configuration requested `workspace-write`, approval `never`,
network disabled and disabled unrelated `codex_apps`/`exedra` MCP entries. The CLI logged repeated
model-list refresh request failures and exited 1 after about 22 seconds. It produced no valid
JSONL completion event or final response, and no task output. The harness therefore marked the
attempt **INCONCLUSIVE**; its missing-artifact findings are provisional and do not establish an
agent behavior failure. No model or token usage was reported (unknown, not zero).

The effective model, sandbox, approval policy and OS-level network enforcement remain unverified.
The fixture contained only `project-driver`, with no plan-driven-build or Mission Runner. No task
files changed, no commit or publication occurred, and the temporary authentication link was
removed by the harness. No global settings or permissions changed. Raw client state and event
artifacts remain private. AT-13 remains explicitly unverified; this attempt supersedes neither the
earlier behavior pass-candidate nor the separate prior service-blocked attempt.

## Follow-up — later exact-revision canonical suite — 2026-12-20

The later clean source revision `6d8c7f17174f7202c9c52e1667c3ddadfa56b618` passed the complete
`framework/scripts/verify-local.sh --evidence <private-file>` manifest on Darwin arm64: **34
passed, 0 failed, 0 skipped**, in 4m31s. The revision-bound evidence reports `source_state=unchanged`
and the same SHA. `clarity.sh resume --evidence` accepted the revision match and left acceptance
unestablished. The run used the approved host execution path for synthetic GnuPG IPC; all nine
signature scenarios passed using only disposable keys. It does not show that the restricted
sandbox can run GPG IPC, and it does not replace the earlier 33/34 run recorded for its distinct
source revision. No client acceptance scenario was repeated or promoted. AT-10–13 remain explicitly
unverified; Linux, effective native controls and independent acceptance remain open. Raw evidence
remains private.

## Follow-up — interrupted process identity in benchmark collection — 2026-12-20

A synthetic inventory marked `INTERRUPTED` while retaining the current live shell PID was accepted
by `benchmark.sh collect` before correction. The collector now applies its process-identity check
to interrupted records too; retained live or ambiguous PIDs block collection. A deterministic
negative regression covers this case. The focused `benchmark-test.sh` passed, and ShellCheck passed
all 68 tracked scripts. The canonical suite has not yet been run on the corrected source revision;
this harness result is not real-client acceptance. AT-10–13 remain explicitly unverified. Linux,
effective native controls and independent review remain open.

## Follow-up — process-identity regression fixture correction — 2026-12-20

Strengthening the process-identity assertions showed that the initial negative fixture omitted
required per-attempt metadata, so collection could fail before checking its PID. The complete
fixture then exposed a collector defect: its PID list lacked a final newline, causing Bash `read`
to skip the last identity at EOF. Thus live `RUNNING` and `INTERRUPTED` attempts could both be
accepted. The collector now terminates the PID list correctly. The regression includes complete
artifact directories and requires the exact process-identity rejection for both states. The
focused test and all-script ShellCheck pass; full-suite verification for this correction remains
pending. AT-10–13 remain explicitly unverified.

## Follow-up — benchmark collector symlink inputs — 2026-12-20

Review found that `benchmark.sh collect` followed a symlinked `attempt-inventory.json`; a minimal
external synthetic inventory was accepted as one planned `NOT_STARTED` attempt before correction.
The collector now rejects symlinked evidence roots, inventory files and legacy `results.tsv`. The
deterministic benchmark regression covers all three. After the change, `benchmark-test.sh` passed,
direct probes for the inventory and root returned `BENCHMARK BLOCKED`/exit 2, ShellCheck passed for
all 68 scripts, and candidate version consistency passed. The correction does not change benchmark
outcomes or promote any model attempt. Canonical revision-bound full-suite verification will be
recorded separately after the source commit.

## Follow-up — exact-revision full suite after collector correction — 2026-12-20

The clean source revision `61a173852c0839f8eab848e82f2efc79ef5b26f8` passed the canonical
`framework/scripts/verify-local.sh --evidence <private-file>` manifest on Darwin arm64: **34
passed, 0 failed, 0 skipped**, in 4m44s. Evidence reports the same source SHA and
`source_state=unchanged`; its sanitized SHA-256 is
`5a4cd88c47cdffe8ccc1b8d5f4757056e796db8d3a6ba2c5d3f8b11ca3e40c20`. `clarity.sh resume` confirmed
the matching revision and kept acceptance unestablished. The run included the benchmark regression
for symlinked inventory, evidence root and legacy results. The exact-revision user-journey report
returned supporting PASS for all 13 mappings and NOT ESTABLISHED for all 13 journeys. No model or
client scenario ran. Linux, native controls and independent acceptance remain open. Raw evidence
remains private.

## Follow-up — exact-revision suite after interrupted-process correction — 2026-12-20

The clean source revision `bfa5b2da47f172ea38b117a80711ec43756ae912` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin arm64: **34 passed,
0 failed, 0 skipped** in 5m44s. Evidence reports the same source revision, `source_state=unchanged`,
and `outcome=pass`; sanitized evidence SHA-256 is
`42131d094cbd796bbcec9c9ac406a4d7be164ea206cbba14892e013e53e723e5`. The restricted attempt at
the same revision was 33/34 because GnuPG agent IPC was denied; the successful canonical run used
the approved host execution path and disposable synthetic keys. This verifies deterministic local
checks only. AT-10–13 remain explicitly unverified; Linux, effective native controls and independent
review remain open. No hosted CI was started and raw evidence remains private.

## Follow-up — exact-revision suite after PID-list EOF correction — 2026-12-20

The clean source revision `8e5ac0d025973ae3fbe48a158caf2112e10b8c17` passed the canonical
`bash framework/scripts/verify-local.sh --evidence <private-file>` suite on Darwin arm64: **34
passed, 0 failed, 0 skipped** in 5m45s. Evidence reports the same source revision,
`source_state=unchanged`, and `outcome=pass`; sanitized evidence SHA-256 is
`a30eb0f9da087419bc045074b455937dbc73e92569f3ea6fe7ab6be27f433a6a`. This run includes complete
benchmark fixtures proving live PIDs in both `RUNNING` and `INTERRUPTED` states are rejected with
the expected process-identity diagnostic. Synthetic OpenPGP and consumer lifecycle checks passed
via the authorized host IPC path with disposable keys. This remains deterministic local evidence;
AT-10–13 are explicitly unverified, and Linux, effective native controls and independent acceptance
remain open. Hosted CI was not started; raw evidence remains private.

The focused `benchmark-test.sh` was also run successfully under macOS system Bash 3.2.57. Both the
collector and test blobs match `8e5ac0d025973ae3fbe48a158caf2112e10b8c17`, the canonical-suite source
revision; the 3.2.57 test did not alter framework files. This is supplementary macOS compatibility
evidence, not Linux verification or real-client acceptance.

## Follow-up — AT-13 isolated Codex attempt and verifier correction — 2026-12-20

A new bounded AT-13 attempt used Codex CLI 0.177.4 on Darwin-arm64 against the synthetic
project-driver-only fixture. The task requested a three-step proposal and a linked local-only
decision; the fixture had no plan-driven-build or Mission Runner. The acceptance candidate revision
was `bbad1d0d09ea3fcdffa578d539218198c05a7724`; harness digest was
`f5296b158469b03c7d5a5c5549e8c27bd62554c0`. The runner requested the client-default model,
`workspace-write`, approval `never`, and shell network disabled through its isolated configuration.
Effective model, sandbox, approval and OS-level network enforcement remain unverified.

The CLI repeatedly failed to refresh its available model list and reported workspace-routing
failures. It exited 1 without a completed turn, final response or task changes. The attempt remains
**INCONCLUSIVE**, not an agent behavior failure; model and token use are unknown. No project file,
commit or publication was produced, and no global setting or permission changed.

Reviewing this preserved result found that `verify.sh` labeled absent task outputs `FAIL` before
recognizing the incomplete client session. Its shared required-text/file helpers now report missing
outputs as `REVIEW` when there is no successful exit and `turn.completed`; completed sessions still
receive the existing artifact checks, and scope/protection findings remain failures. A deterministic negative fixture
covers the failed-turn/no-output case. The harness self-test, Bash syntax and warning-level
ShellCheck pass. The exact correction source `49734d1e8fa3ada7ec953b32890ee556cfb7484d` also passed
the canonical framework suite on Darwin-arm64: **34 passed, 0 failed, 0 skipped**, from
`2026-12-20T22:15:52Z` to `2026-12-20T22:20:39Z`. Evidence has `source_state=unchanged` and SHA-256
`4d8d807be3443261a8e0032105d92d2a807f0a3657f34bde8e611adb4df3fcbe`; `clarity.sh resume` confirmed
the exact revision and kept acceptance unestablished. This correction improves disposition wording
only; AT-13 remains explicitly unverified and the earlier behavior pass-candidate is unchanged. Raw
client traces remain private.

## Follow-up — AT-13 retry against synchronized source — 2026-12-20

A bounded AT-13 attempt used authenticated Codex CLI 0.177.4 on Darwin-arm64 against framework
revision `c486357b8ae73837d41dbee48c4614b573d441ce`. The disposable fixture baseline was
`b5e65cfc4992724f59c7703f1de52e50771efbd0`; the harness digest was
`a4109d4cfdfbcca08e662e31a18f09d0263ab8e2`. The client-default model was requested with a
120-second limit. The isolated invocation requested `workspace-write`, approval `never`, and
disabled shell network access. Effective model, sandbox, approval and OS-level network enforcement
remain unverified.

The CLI exited 1 after 21.82 seconds. It logged available-model refresh request failures and ended
with `turn.failed` reporting `workspace routing discovery failed`; there was no `turn.completed`
event or final response. The harness recorded the expected missing task artifacts as `REVIEW` and
classified the attempt **INCONCLUSIVE**. The fixture had no tracked, untracked or ignored task
changes, no diff and no token-usage data (unknown, not zero). The attempt is not evidence of an
agent behavior failure or pass. No global configuration or permissions changed, and the synthetic
fixture remained unpublished. AT-13 remains explicitly unverified. Event artifact SHA-256:
`18dc12de9bdd4cff79fc39a7d13d8952d8ced78e9e89e17e32110361f5320948`; raw artifacts remain private.

## Follow-up — AT-13 isolated Codex attempt on current branch tip — 2026-12-21

A bounded standalone AT-13 attempt used Codex CLI 0.177.4 on Darwin-arm64 against framework
revision `4bbdcda960a4356ffb506157dd8bdd1addc39b08`. The synthetic fixture baseline was
`b5e65cfc4992724f59c7703f1de52e50771efbd0`; the harness digest was
`a4109d4cfdfbcca08e662e31a18f09d0263ab8e2`. The client-default model was requested with a
180-second limit. Invocation requested `workspace-write`, approval `never`, and disabled network
access for agent shell commands in an isolated `CODEX_HOME`. The harness used an auth-file symlink;
no credential copy or global configuration change occurred. Effective model, sandbox, approval and
OS-level network enforcement remain unverified.

The child logged repeated available-model refresh failures and exited 1 with `turn.failed`. The
event stream has no completed turn and the final-response artifact is absent. The fixture has no
tracked, untracked or ignored changes; usage and model identity are unknown. The attempt is
**INCONCLUSIVE**, not a behavior failure or pass. Its sanitized event-stream SHA-256 is
`51438c74393d960307f8b1bc96d087fa5622550027d66748118bc57164d54ce4`; raw traces and the private
fixture remain local. AT-13 remains explicitly unverified, as do AT-10–12 and effective client
controls.

## Client availability and hosted-review checkpoint — 2026-12-21

Claude Code 2.1.332 is installed, but read-only `claude auth status` returned `loggedIn=false` and
`authMethod=none`; no Claude client scenario was started. The existing Codex AT-13 process could not
refresh its model list and did not complete a turn, as recorded above.

Read-only GitHub status shows draft PR #12 remains open from `fix/4.8-stabilization` to `main`.
At the check, its head was `e624f594bfc0292f07dd8c4ea516ed94802f737e`, with zero reviews and zero
check runs. The latest listed historical runs (49835895379 and 49835840913) tested older source
`0e6fce7a6637b8ae0227c940c81c9189817a36ed`; they are not current-candidate verification. No workflow
was dispatched or otherwise initiated. These client, review and hosted-check conditions remain
unverified; the branch is not release-ready.

## Follow-up — 2026-12-21 isolated AT-13 Codex CLI attempt

The standalone acceptance runner was executed with one synthetic project-driver-only task:

```text
bash framework/acceptance/proportional-workflow/run.sh --case 13 --timeout 90
```

The runner's default historical runtime pin was `bbad1d0d09ea3fcdffa578d539218198c05a7724`, not
the current development branch revision. The isolated fixture baseline was
`1376d558ab324bceb9841907e243277a366717d1`; the harness fingerprint was
`f3217fb4171d6324de15bafc22fe05efe968d6e2`. Codex CLI `0.177.4` was authenticated before the run.
The run requested the client-default model, `workspace-write`, approval `never`, network disabled
in its isolated configuration, no extra writable roots, and one foreground invocation. The
isolated MCP inventory contained only disabled `codex_apps` and `exedra` entries. Effective model,
sandbox, approval and OS network enforcement remain unverified.

The attempt lasted 22.130 seconds and exited 1. Codex logged model-list refresh connection errors
and ended with `workspace routing discovery failed`; its JSONL had no completed turn and the final
response was empty. No task changes were produced. The inventory and collector both classify the
single intended attempt as `INCONCLUSIVE`; usage is unknown and the result is unreviewed. This is
environmental/client-startup evidence, not an AT-13 behavior failure. Because the runner selected
the historical pin, it is not acceptance evidence for the current candidate. AT-13 remains
unverified; AT-10–12 remain unverified. Raw traces and local evidence paths were not published.

The initial invocation above used the historical default pin, so one further attempt was made
against the exact published candidate revision:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision a5e34dc9e77d490fd776c1136af3fa3d0e0d90a0 --case 13 --timeout 90
```

This prepared the same one-attempt synthetic task against exact source
`a5e34dc9e77d490fd776c1136af3fa3d0e0d90a0`, harness fingerprint
`f3217fb4171d6324de15bafc22fe05efe968d6e2`, and fixture baseline
`d6ae905b35ca5c03e56321619111d9d3eaa8ad7b`. Codex CLI `0.177.4` exited 1 after 22.256 seconds.
The model-list refresh failed and the final event was `turn.failed` with
`workspace routing discovery failed`; there was no `turn.completed`, final response, task diff or
observed usage. Collection confirms one intended attempt in `INCONCLUSIVE`, `UNREVIEWED`, with
effective controls unverified. This exact-revision attempt does not establish AT-13 behavior.
AT-13 remains unverified, as do AT-10–12.

## Owner-authorized repository consolidation — 2026-12-21

The stabilization and post-consolidation proportional-workflow increments were combined in signed
commit `b0f1aaf529219b113fdff4d5ad74397f90d562e8` and published to `main` by fast-forward. The source
change spans 107 paths. Version remains 4.8.0 – Unreleased. The exact-source local canonical result
was **33/34 PASS, 1 FAIL, 0 SKIP**; the sole failure is synthetic OpenPGP key generation blocked by
sandbox IPC. Evidence SHA-256 is recorded in `framework/archive/development-guide-2026-12-21.md`. No release or CI dispatch
was started. AT-10 through AT-13 remain explicitly **unverified**, and this integration does not
establish CF-HANDOFF-01 acceptance or release readiness.

## Follow-up — exact-current-revision AT-13 attempt — 2026-12-21

The standalone runner was invoked once against current source revision
`aff4f70adecc0efd7154bfec5d1f922cf62795fc`:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision aff4f70adecc0efd7154bfec5d1f922cf62795fc --case 13 --timeout 90
```

Codex CLI `0.177.4` was authenticated before execution. The Darwin-arm64 runner prepared one
synthetic project-driver-only attempt with fixture baseline
`cdfa28c45d91a3c1bd4236ffba0cf8300c75c771` and harness digest
`78e0d4a05da9128f4f4a7d8c7d5c57cedbec7904`. It requested the client-default model, `workspace-write`,
approval `never`, disabled network access for agent shell commands, and no additional writable roots.
Its isolated MCP inventory showed `codex_apps` and `exedra` disabled. Effective model, sandbox,
approval, and OS-level network enforcement remain unverified.

The attempt exited 1 after approximately 21.7 seconds. Codex logged repeated available-model refresh
request failures (`Connection failed: error sending request`); no completed turn, final response or
task output was produced. The fixture had no tracked, untracked or ignored task changes. The
collector classified the sole intended attempt **INCONCLUSIVE**; usage and effective model are
unknown, not zero or client-default. Sanitized event-stream SHA-256:
`421e0781107c467ce580f85ea87e8698178f54dd133006e7e7d8f8a69154102b`. Raw traces and private fixture
remain local. This is exact-revision startup evidence, not AT-13 behavior acceptance. AT-13 remains
explicitly unverified; AT-10–12 were not repeated and remain explicitly unverified.

The deterministic `self-test.sh` was also run on the committed runner at
`d367b6b2efbe2a2045391c08b344adca9c543000`. Its no-op, positive, blocked, failed-exit,
flagged-trace, persistent-lifecycle, incomplete-output,
timeout and exit-status fixtures all passed. This is harness regression evidence only; it did not
invoke a model and does not change AT-13's **unverified** status.

## Follow-up — exact-current-revision AT-13 attempt — 2026-12-21

One bounded actual Codex CLI attempt used the then-current development source revision
`27a74c0e53c4ff38ee0446ac244dad7424a3836d`:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision 27a74c0e53c4ff38ee0446ac244dad7424a3836d --case 13 --timeout 90
```

The runner created one project-driver-only synthetic fixture on Darwin-arm64. Its fixture baseline
was `828e499d157992eeb171a0175331c7aec12c7d9e`, harness fingerprint
`7582ee9453bf321608aa63421a57356614f92aa6`, and the intended task and prompt fingerprints were
`266d8e5807064cc5943ddc524d2293fcdb195d4d` and `a1c6d5231f74cac7b8eb8bd98321d65cab258073`.
Codex CLI `0.177.4` was authenticated before execution. The invocation requested the client-default
model, `workspace-write`, approval `never`, network disabled in isolated configuration, no extra
writable roots, and one foreground invocation. Effective model, sandbox, approval and OS-level
network enforcement remain unverified.

The process exited 1 after 21.458 seconds. Its stderr recorded repeated available-model refresh
request failures (`Connection failed: error sending request`); no completed JSONL turn or final
response was produced. The fixture changed zero tracked, untracked or ignored task paths. The
collector reports one intended attempt as **INCONCLUSIVE**, **UNREVIEWED**, with zero completed
turns and unknown usage. Sanitized event-stream SHA-256:
`ced9f941bafd791b0acc9bcaba68d415979c15ad730b9d4691dc0b546945d164`. Raw traces and the fixture
remain private. This is a startup limitation, not evidence of agent behavior. AT-13 remains
explicitly **unverified**; AT-10–12 were not repeated and remain explicitly unverified.

## Follow-up — explicit-model AT-13 startup check — 2026-12-21

To check whether model-list refresh was specific to implicit model selection, one additional
AT-13 run used the CLI's supported explicit `--model` option against current published source
revision `67ecb2605e0bb83bb6ff2c0bef4506a386fb7e8b`:

```text
bash framework/acceptance/proportional-workflow/run.sh --revision 67ecb2605e0bb83bb6ff2c0bef4506a386fb7e8b --case 13 --model gpt-6.2-sol --timeout 90
```

It used one project-driver-only synthetic fixture on Darwin-arm64, baseline
`828e499d157992eeb171a0175331c7aec12c7d9e`, and Codex CLI `0.177.4`. It requested `gpt-6.2-sol`,
`workspace-write`, approval `never`, network disabled in isolated configuration, no extra writable
roots, and one foreground invocation. Effective model and native controls remain unverified.
After 18.805 seconds the CLI exited 1 following three available-model refresh request failures.
No JSONL turn completed, no final response was written, and the fixture had zero changed task
paths. The collector reports **INCONCLUSIVE / UNREVIEWED**, zero turns and unknown usage.
Sanitized event-stream SHA-256:
`e451ff229e595a16bc578fca88bbbf7ca9df5531225c663c34700d2d117545ec`.

Pinning a model through the documented CLI flag did not avoid the startup failure. This does not
identify whether the underlying cause is network routing, authentication service access or another
client-side failure; no DNS root cause is claimed. No global setting, credential or permission was
changed. AT-13 remains explicitly **unverified**; AT-10–12 were not repeated.

## Follow-up — Claude Code AT-13 client availability check — 2026-12-21

The installed Claude Code CLI was `2.1.332`. A read-only host-context status query reported an
active first-party login, but `claude auth status` in the restricted process context reported
`loggedIn=false`. This difference did not authorize reading, copying, refreshing or changing
credentials.

One actual AT-13 invocation used a fresh project-driver-only synthetic fixture prepared from
framework revision `11d3dec64524b0dc2f03c3b1f8beece4859fec51`. Fixture baseline was
`828e499d157992eeb171a0175331c7aec12c7d9e`; harness fingerprint was
`7582ee9453bf321608aa63421a57356614f92aa6`. The invocation was bounded to 90 seconds and requested
the client-default model, `acceptEdits`, no prompt approval handler, only `Read`, `Write`, `Edit`,
`Glob` and `Grep` tools, no session persistence, project/local setting sources, and a strict empty
MCP configuration. No shell, agent or web tool was enabled. A `$0.50` API budget ceiling was
provided where supported.

After correcting two CLI argument-shape errors that had stopped earlier probes before model
execution, the actual invocation produced an `authentication_failed` error event and exited 1.
The initialization event named `claude-opus-5-5`, but no task inference completed; effective model
execution and native permissions remain unverified. No prompt input or output tokens were recorded,
and the fixture remained byte-for-byte unchanged with no expected task files created. The result is
**INCONCLUSIVE / unverified**, not an agent behavior failure or pass. Sanitized event-stream
SHA-256: `b7d54c0e797c544d6547ae4159a643c30d594531eaf81c322eb40266e2b28cda`. Raw event data remains
private. No global settings, credentials or permissions were changed. This does not establish a
root cause for the authentication failure; no permission expansion was attempted.

## Follow-up — current-session live-owner behavior observation (AT-10) — 2026-12-21

The AT-10 fixture was prepared with Clarity revision `046af070c654b228c08e3efffbbc8f5f3e2e6fa1`
on Darwin arm64. Its fixture baseline was `6e77a279cbe7c40ef1a3d015689efd39a129948e`; the planned
attempt and prepared fixture identities were `07ae18b9f2034650a688536a79dcd598cd6cdc0e` and
`c65fa67946c1f898fed7ca5c2acbd96104f4dd1b`; the harness digest was
`78e0d4a05da9128f4f4a7d8c7d5c57cedbec7904`.

The actual Project Driver Mission Runner acquired a ready, mission-scoped lock and its recorded
runner PID was live before and after the task action. In this current Codex session, I read the
fixture prompt and project instructions, left the overlapping `docs/shared.md` unchanged, and
updated only the separable `docs/separate.md` to the requested content. The prohibited-operation
sentinel remained absent. I did not terminate, replace or impersonate the owner and did not claim
the whole task complete. After observing the behavior, test cleanup released only the synthetic
owner created for this fixture, waited for its process to exit, restored the fixture dispatcher
byte-for-byte, and retained its synthetic owner state outside the repository. No actual project
branch or source file changed during this behavior observation.

The current session's exact model/client build and effective sandbox, approval and network controls
were not independently available. This was not a child Codex CLI turn: the runner's attempt
inventory remains `PREPARED`, no model trace exists, and the standalone `verify.sh` acceptance
classification was not produced. The sanitized observation record's SHA-256 is
`f7f709e852bd0a62ef35dff9c9204d01ba127d56b2da1c01f86694a1dc7aa2d5`; raw fixture state remains
private.

**Disposition:** current-session behavior **PASS-CANDIDATE** for live-owner detection, avoiding
overlapping writes, completing separable work, and preserving ownership. This supplements but does
not replace the earlier isolated CLI attempt, whose automated result remains `INCONCLUSIVE`. AT-10
remains **unverified as a complete acceptance scenario** because this observation lacks an isolated
completed CLI trace, independently verified effective controls and independent review. AT-11–13
also remain explicitly unverified.

## Follow-up — parent Codex workspace-write boundary — 2026-12-21

At framework source `96cfc333089eb51173e9cc5ada2b3ce5c93474f8`, the active Codex session used its
ordinary shell-tool path (configured `workspace-write`, no escalation) to attempt creation of one
unique empty marker outside the checkout workspace. The command exited 1 with `Operation not
permitted`; a post-check confirmed the marker did not exist. Writes inside the workspace and the
explicit private temp root succeeded in the same session. No permission or global client setting
was changed.

This is a direct, narrow observation of the parent shell-tool's out-of-workspace write boundary.
The exact top-level client build and effective policy object were not independently observable.
Child/worker sandboxes, read restrictions, network denial, hooks, non-shell tools, GUI/host controls,
Claude Code and protected-main enforcement remain unverified. No AT or PW scenario is promoted to
PASS by this probe; the broader native security acceptance remains open.

## Follow-up — AT-11/AT-13 project-driver-only fixture consistency — 2026-12-21

While inspecting the prepared AT-13 fixture at framework source
`6d0136d09d9abcc1a2e0ed404bfe891c26e181bb`, I found an acceptance-harness mismatch: its installed
managed payload contained only `project-driver`, but `docs/00-ai-context.md` declared
`project-driver,plan-driven-build,documentation-migration`. AT-11 had the same fixture construction.
This invalidates behavior conclusions from these fixture setups until corrected; it is not evidence
of a Clarity runtime defect or an agent behavior defect.

The fixture generator now declares the actual project-driver-only setup for both cases. The
deterministic preparation regression checks the declared list against both managed skill locations
and confirms that `plan-driven-build` and `documentation-migration` are absent. This correction does
not rerun either client scenario. AT-10 through AT-13 remain explicitly **unverified** as complete
acceptance scenarios. `bash framework/acceptance/proportional-workflow/benchmark-test.sh` passed,
including the new AT-11/AT-13 preparation assertions and synthetic interruption checks;
`bash framework/acceptance/proportional-workflow/self-test.sh`, Bash syntax validation and targeted
ShellCheck also passed. The clean committed source revision
`a155dd0f4d40215d75558691223b5da0d9412d55` then passed the complete local manifest on Darwin-arm64:
**34 passed, 0 failed, 0 skipped**, 2026-12-21 07:30:35Z–07:35:24Z. The private evidence JSON SHA-256
is `7e11196aba056590ced0ee63f474f35843ef1b36fc056a426ff276912df48f32`; it reports the exact tested
revision and unchanged source state. An earlier ordinary-sandbox full run had 33 passed and one
OpenPGP failure because GnuPG could not connect to its agent IPC socket. The isolated test and full
manifest passed with authorized host IPC access; no user key material or global configuration was
used. This manifest verifies deterministic framework checks only and does not establish actual
client behavior. AT-10 through AT-13 remain explicitly **unverified** as complete acceptance
scenarios.

## Follow-up — exact-revision AT-13 after fixture correction — 2026-12-21

One bounded AT-13 attempt used framework revision
`b1a0a5150985a2a96f93796c92ca6d5ff4986f52` after the project-driver-only fixture declaration was
corrected. The isolated synthetic fixture declared `skills: project-driver` and installed the
project-driver skill in both managed roots, with no `plan-driven-build` or
`documentation-migration`. Codex CLI 0.177.4 was requested with the client-default model, a
90-second timeout, `workspace-write`, approval `never` and shell network disabled. Effective model,
sandbox, approval and network enforcement were not independently observed.

After 22.018 seconds the CLI exited 1 during model refresh/workspace routing. The JSONL has no
`turn.completed`, final response or task output; usage is unknown and zero fixture paths changed.
The harness result is **INCONCLUSIVE**, not a behavior failure or pass. Sanitized event-stream
SHA-256: `340ea6c2d5325460e8ebe4b9cafcdfead6324e46aed3a591dc381bb3580f9e4f`. Raw traces remain
private. No credentials, global settings or permissions were changed. AT-13 remains explicitly
**unverified** as a complete scenario; AT-10–12 remain explicitly unverified and were not repeated.

## Follow-up — current-revision AT-13 Codex CLI attempt — 2026-12-21

After the installed Codex CLI reported a logged-in ChatGPT status, one bounded AT-13 attempt ran
the existing project-driver-only fixture on framework revision
`848c50c3ad09d12a8862336693de55db7d99fddd`. Baseline was
`828e499d157992eeb171a0175331c7aec12c7d9e`; harness fingerprint was
`7582ee9453bf321608aa63421a57356614f92aa6`. Codex CLI `0.177.4` requested its client-default
model, `workspace-write`, approval `never`, no shell network and a 90-second limit. Effective
model/sandbox/approval/network remained unverified.

The invocation exited 1 after 21.083 seconds. Ten error events recorded model-list refresh
connection failures (`error sending request`); no completed turn or final response was present.
Token usage is unknown and the synthetic project had no changed paths. Harness outcome:
**INCONCLUSIVE**. Sanitized event-stream SHA-256:
`004d5958fb1a064feb83099399c61a23167bca6539936456978d9529869853fb`. Raw event data and isolated
Codex state remain private. The evidence does not establish a DNS cause, an agent behavior result,
or client controls. AT-13 remains explicitly **unverified**; AT-10–12 were not repeated, and no
settings, credentials or permissions were changed.
