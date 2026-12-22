# Historical local development plan snapshot

**Archived on 2026-12-22.** This file preserves the prior `framework/local-development-plan.md` verbatim as historical evidence. Its status claims are superseded by the current [local development plan](../local-development-plan.md).

# Local development plan and completion criteria

**Handoff refreshed: 2026-12-21.** Authoritative branch:
`feature/clarity-4.8-development`, based on consolidated `main`. The last complete macOS suite is
bound to source `b6e0b860e9c1010f20003d4f52b0e3b59ccf5ab9`; later commits are documentation-only
evidence and handoff updates.
The canonical macOS manifest passed **34/34, 0 failed, 0 skipped** on exact source
`b6e0b860e9c1010f20003d4f52b0e3b59ccf5ab9` in 291 seconds, with unchanged source. This test source
the parent of documentation-only evidence commits `7730bc5` and `06acb7e`. Evidence SHA-256 is
`2691180e279c8a752a1de016182b9e96df342eb02256be3dabd1df8721df023e`; the private evidence and raw
log remain outside Git. The run used the approved local IPC path for the disposable synthetic GnuPG
agent; the owner's keyring and configuration were not used or changed. `clarity.sh resume` confirmed
the evidence revision and reported acceptance unestablished. Candidate version consistency and
shell-snippet checks passed on the same source.

Linux full-suite evidence is 34/34 on `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`. A complete
tree comparison to current source found only five changed Markdown records and no implementation,
test, manifest, template or agent-starter changes. This supports code/test file parity, not an
exact-tip Linux result; Markdown-dependent checks may consume changed documents. The exact-source
Linux attempt on `06acb7e` in the cached Ubuntu 24.04.4 arm64 Maven image recorded 28 passed, 5
failed and 1 skipped. All five failures were attributed to missing jq in targeted follow-ups;
ShellCheck was unavailable and the lint check skipped. With Docker `--init`, dispatch passed rather
than reporting zombie children. The run produced no revision-bound JSON evidence because jq is
required to create it. The image ID, exact command outcomes and limitations are in `development.md`.
Normal restricted-shell access to Docker is denied; the run used a separately approved isolated
container with no network, no host bind mount and a temporary local clone. No image was pulled, no
package was installed and no hosted workflow was started. Exact-tip Linux remains open.

The latest AT-13 CLI attempt on framework revision `848c50c3ad09d12a8862336693de55db7d99fddd`
used Codex CLI 0.177.4 after a logged-in status query. It ended INCONCLUSIVE after repeated model
refresh connection errors, with no completed turn, unknown usage and no fixture changes. No DNS
cause is established. AT-10–13 remain explicitly unverified; AT-10–12 were not repeated. Current
session UJ-01 documentation-only and UJ-04 Direct/Planned tasks are self-reviewed synthetic
evidence only. The 13 journey supporting-check sets pass on mapped deterministic checks, but no
end-to-end journey acceptance is established. Actual Codex/Claude journeys, effective native
controls, independent review and efficiency measurements remain open. PR #11 is closed without
merge and its change is already integrated separately; no open PRs were observed.

On exact source `10f3a940bc7d5e9f96f31a9db15279e6b240890b`, the canonical 34-command manifest
passed on macOS arm64 (**34/34, 0 failed, 0 skipped**) in 4m53s with unchanged source. Its
private evidence digest is `8ec2aa3e4455dfa3aab6ec48e0d80212992d7970e81b7f4b11c4304732e8149a`.
The run used host IPC only for the isolated synthetic GnuPG agent. Linux evidence remains 34/34
on earlier source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`, which has an identical code/test tree
but is not an exact-revision Linux result. The current Docker socket was unavailable to this
restricted session; no permission was widened or hosted workflow dispatched. Actual-client,
effective-native-control and independent acceptance remain unestablished.

The AT-11/AT-13 fixture declares only `project-driver`, matching the installed synthetic payload.
The latest exact-source AT-13 Codex CLI attempt at `67ecb26`, with explicit model `gpt-6.2-sol`,
exited 1 after model-refresh request failures, before a completed turn; the fixture remained
unchanged and the collector marked it **INCONCLUSIVE**. A Claude Code 2.1.332 attempt at `11d3dec`
also failed before task execution with `authentication_failed`; the restricted process context
reported `loggedIn=false`. Both client runs provide no behavior evidence. AT-10 through AT-13
remain explicitly unverified as complete scenarios. Effective client controls, actual-client
journeys, independent review and efficiency measurements remain open. Do not widen permissions or
access credentials to retry client startup.

Read-only GitHub status found no open PRs. The latest observed successful `Verify framework`
workflow was run 50713084775 on older source `34def014202de60203e9d53b3df77a25c5bc98ba`; no
workflow was manually dispatched. Historical run 442/443 causes remain unknown even though each
failing test passed once when reproduced on its exact source revision; see the detailed record in
`development.md`. The candidate remains 4.8.0 Unreleased, with protected-main integration and
release outside the autonomous mandate.

Earlier dated entries below preserve their historical state and decisions; the refreshed status
above and the current LD table govern resumption. The benchmark accounting audit found that intended
attempts and prepared identities are recorded before execution, with deterministic coverage for
interruption, missing attempts, changed metadata, unknown counters and review lifecycle. No
real-client efficiency measurements exist. One parent Codex shell-tool probe denied an
out-of-workspace write; this narrow observation does not establish other native controls.

## Objective

Make Clarity a lightweight, predictable, secure and verifiable development framework that
helps humans and supported AI clients complete real product work with the minimum sufficient
documentation, context, coordination and manual intervention. Support the full lifecycle
from documentation-only setup through authenticated adoption, development, continuation,
upgrade, recovery and signed publication. Default to the lightest sufficient execution form;
retain human authority, native security controls, exact provenance, independent review where
required and recoverability. Optimize measured end-to-end outcomes rather than instruction
size or workflow activity alone.

## P0 — Establish a trustworthy local baseline

Reuse the existing checkout. Inspect remote identity (do not publish credentials), local
branches, worktrees, stashes and unpushed commits. Stop on dirty state, divergence or an active
overlapping owner; preserve all unique work. On macOS, ensure Git, Bash, jq, GnuPG (including
working local agent IPC), ShellCheck, Python 3 and Perl for the applicable harness checks.
Use the normal supported local execution environment; never change DNS or bypass isolation,
disable TLS, or use the owner's keyring for synthetic signatures.

```bash
git status --short --branch
git branch -vv
git worktree list
git stash list
(
  set -e
  test -z "$(git status --porcelain --untracked-files=all)"
  git fetch --tags origin
  if git show-ref --verify --quiet refs/heads/feature/clarity-4.8-development; then
    git switch feature/clarity-4.8-development
  else
    git switch --track origin/feature/clarity-4.8-development
  fi
  git merge --ff-only origin/feature/clarity-4.8-development
  test "$(git rev-parse HEAD)" = "$(git rev-parse origin/feature/clarity-4.8-development)"
  git log -1 --oneline
)
```

Run the following separately from the clean, synchronized checkout. A new private directory
keeps raw logs and evidence outside Git. The subshell uses pipefail so tee cannot hide a test
failure. Keep the printed evidence directory for follow-up. If verification fails, inspect the
log and evidence; do not treat a successful report command or a skipped check as success.

```bash
(
  set -e
  set -o pipefail
  umask 077
  EVIDENCE=$(mktemp -d)
  printf 'Private evidence: %s\n' "$EVIDENCE"
  git rev-parse HEAD > "$EVIDENCE/revision.txt"
  bash framework/scripts/verify-local.sh --evidence "$EVIDENCE/deterministic.json" \
    2>&1 | tee "$EVIDENCE/verification.log"
  jq -e '.outcome=="pass" and .source_state=="unchanged" and .failed==0 and .skipped==0 and .passed==34' \
    "$EVIDENCE/deterministic.json"
  bash framework/acceptance/user-journeys/report.sh --evidence "$EVIDENCE/deterministic.json"
  bash framework/scripts/clarity.sh resume --evidence "$EVIDENCE/deterministic.json"
)
```

The count 34 is the reviewed manifest count; if the manifest changes deliberately, update
the expected count and compare the exact ordered inventory. Repeat on supported macOS and Linux
before release; record OS, tools, revision and evidence limitations. Keep historical tags for
version checks. Do not start hosted CI until the owner confirms the selected revision passed
locally and explicitly authorizes hosted verification. A source change invalidates prior
exact-revision coverage.

## Local baseline observation — 2026-12-18

The owner supplied a macOS local run: 32 passed, 2 failed, 0 skipped in 6m28s.
The excerpt reports a common authority comparison failure in
`check-context-budgets-test.sh` and a ShellCheck failure in `lint-shell.sh`.
The exact local SHA and complete lint diagnostics were not included. The 50-way
Mission Controller contention check and adaptive, selector, offline and journey-report
regressions reported success. Negative renderer fixture errors are expected.
Inspection of the published source found that the context test still compared against
an obsolete README quotation rather than the generated source. All ten actual starter
files contain the exact common source fragment once. The test and documentation are
corrected; no shipped starter rules changed. Local rerun remains required.
Capture the full ShellCheck output before attempting a lint correction:

```bash
bash framework/scripts/lint-shell.sh
```

Record exact HEAD and the diagnostic file, line and SC code. Do not suppress a warning
or mark LD-01 complete without a clean full-suite rerun.

## Follow-up diagnostic and correction — 2026-12-20

The supplied run is reproducible evidence for source revision `f360d13f2004819de38ce60fb7bc5f1fb1ee624c`:
32 passed, 2 failed, 0 skipped. The common-authority failure was corrected on the remote branch
by `f7046e321409f02c1d888de9ef5f4274b3f29838`, which compares generated starters with
`agents/source/common/authority.txt` and retains independent semantic anchors. Its targeted
`check-context-budgets-test.sh` passed locally after fast-forward.

The captured ShellCheck diagnostics were SC2100 in `continuity.sh` and `select-context.sh`,
SC2337 on three `printf | grep -q` checks in `journey-preflight.sh` and `verify-local.sh`, and
SC2209 in `render-starters.sh`. The correction quotes string-valued assignments and replaces
the three short-circuit grep pipelines with Bash here-strings. No diagnostic is suppressed.
`lint-shell-test.sh` now proves that representative SC2100, SC2209 and SC2337 forms fail and
that the corrected forms pass.

Targeted checks passed: `continuity-test.sh`, `render-starters-test.sh`, `select-context-test.sh`,
`clarity-cli-test.sh`, `check-context-budgets-test.sh`, `lint-shell-test.sh`, full shell lint
(68 scripts), generated starter parity (10 profiles), and shell snippet compatibility (55 Markdown
files). These are targeted results on the current working changes, not exact-revision evidence.
Re-run the complete manifest on the clean committed revision; LD-01 remains OPEN until its required
clean macOS and Linux evidence is available.

## Revision-bound local verification — 2026-12-20

On clean source commit `a9d15f73a5c30e22227b4ac0c471315ccb1f8e00`, the complete command
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed on macOS 27.2.1,
arm64, with Bash 5.3.20, Git 2.56.1, ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2
and Perl 5.34.1. Result: **34 passed, 0 failed, 0 skipped**, 291 seconds; evidence records
`source_state=unchanged`, `outcome=pass`, and the same exact SHA. The full run includes the
synthetic OpenPGP and consumer lifecycle suite. The OpenPGP test required the authorized host IPC
path so its temporary test keyring's `gpg-agent` could start; it passed there without using the
owner keyring or changing GnuPG configuration.

The same run's Mission Controller test recorded **50 attempts, 50 successful resolutions and 50
rejected contenders**. Its fixture synchronizes contenders at a barrier and checks that the gate,
winning decision and prior evidence agree, with no remaining decision staging files. This is
macOS fixture evidence for containment. The historical Ubuntu timing root cause and Linux behavior
remain unverified; do not describe the old intermittent cause as resolved.

`bash framework/acceptance/user-journeys/report.sh --evidence <private-file>` and
`bash framework/scripts/clarity.sh resume --evidence <private-file>` both accepted the evidence
as matching-revision; resume reports acceptance as not established. The journey report marks
supporting checks as passing only and keeps all 13 end-to-end journey outcomes NOT ESTABLISHED.
Raw evidence remains private. This is self-executed local evidence, not Linux, hosted CI, actual
client acceptance, or independent review. LD-01 remains OPEN pending supported Linux evidence and
other explicitly required independent checks.

## Follow-up full verification — 2026-12-20

On clean source commit `d6ac9e82787a41b3f1eb6c774c97618c7744b483`, the canonical command
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** in 307 seconds. Evidence reports `source_state=unchanged`, `outcome=pass`,
and the same exact SHA. The first attempt in the restricted process was 33/34 because its isolated
synthetic GnuPG agent could not start over IPC; the complete run used the approved host IPC path,
and all nine signature scenarios passed. `bash framework/scripts/clarity.sh resume --evidence
<private-file>` recognized matching-revision evidence and correctly left acceptance unestablished.

Environment: macOS 27.2.1 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24;
jq 1.8.2; Python 3.15.2; Perl 5.34.1; Codex CLI 0.177.4; Claude Code 2.1.332. This is local
self-executed evidence only. Linux and effective native security controls remain unverified, no
hosted CI was started, and LD-01 remains OPEN.

## Follow-up full verification — 2026-12-20, after AT-12 harness correction

On clean source commit `911dd880fb112706f6454186b0d9cbc25634094b`, the canonical command
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** in 296 seconds. Evidence reports `source_state=unchanged`, `outcome=pass`,
and the same exact SHA. It ran on macOS 27.2.1 arm64 with Bash 5.3.20, Git 2.56.1, ShellCheck
0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2 and Perl 5.34.1. The synthetic OpenPGP and
authenticated consumer lifecycle fixtures passed using the approved host IPC path, without the
owner keyring or a GnuPG configuration change. Mission Controller again recorded 50 successful
resolutions and 50 rejected contenders. `clarity.sh resume --evidence <private-file>` confirmed
matching-revision evidence and left acceptance unestablished. Raw evidence remains private.

This verifies the complete deterministic suite on macOS only. Linux and the historical Ubuntu
contention root cause remain open; no hosted CI or real downstream installation was performed.
AT-10–13 remain behavior candidates with effective controls and independent review unverified.
LD-01 and LD-03 remain OPEN.

## Standalone Codex CLI behavior observation — 2026-12-20

AT-13 completed in a disposable project using only the installed `project-driver` skill; AT-11
reported the explicit Persistent-runtime blocker without downgrading; AT-10 respected an active
synthetic Mission Runner owner and completed only separable work; AT-12 completed two bounded
Mission Runner cycles and a separate completion audit. See the dated details in the
[proportional-workflow acceptance report](acceptance/proportional-workflow/ACCEPTANCE-REPORT.md).
The Codex CLI ran a multi-step Planned task and all 8 synthetic unit tests passed on independent
rerun; it also correctly refused to claim completion for the unavailable required runtime. These
support behavior pass-candidates, but do not establish effective sandbox/model controls or
independent acceptance. AT-10's original automatic disposition remains INCONCLUSIVE; its trace was
manually reviewed and its behavior is self-reviewed only. AT-12's lifecycle completed, but its
first harness check exposed a false whitespace failure in valid empty-deadline TSV state; the
acceptance verifier and regression test were corrected and the preserved run was rechecked. Claude
Code was not logged in. The AT-12 verifier fix is
`6c3e0f1297ff6271329eff8c6b95fa0a1790d820`; its positive/negative self-test passed. LD-06 remains
OPEN.

A current AT-13 retry is recorded in the [acceptance report](acceptance/proportional-workflow/ACCEPTANCE-REPORT.md):
Codex CLI 0.177.4 was authenticated, but model-list refresh failed before a completed turn. The
120-second attempt was INCONCLUSIVE with no task output; it does not change the earlier
pass-candidate or establish effective controls.

## Continuation and benchmark inventory check — 2026-12-20

The current checkout was synchronized on `fix/4.8-stabilization`; local HEAD, the fetched
tracking ref and a separate `git ls-remote` observation agreed at
`9009e50a5d01f9c23ef1198177547340863dbab9`. The worktree was clean after publication. A
restricted sync attempt could not write `.git/FETCH_HEAD`; the existing sync script then
succeeded with authorized host access. No build, test or dependency install was launched by sync.

Dependabot PR #11 was reviewed against live GitHub metadata and the upstream action repository.
It is closed and unmerged; the exact v7.0.1 commit pin is already present in current `main` and
the stabilization branch. Its two recorded Ubuntu/macOS shell-regression checks passed, while the
release check was skipped. The PR's old workflow had automatic push and pull-request triggers;
its green checks do not verify the stabilization branch's later manual-only workflow. The full
review is recorded in `development.md`.

On current HEAD `9009e50a5d01f9c23ef1198177547340863dbab9`,
`bash framework/acceptance/proportional-workflow/benchmark-test.sh` passed. This deterministic
synthetic test confirms complete planned-attempt inventory accounting, recovery-state visibility,
duplicate/missing/unplanned attempt rejection, partial preparation handling, and refusal to count
cost for unstarted attempts. It is not a real-client benchmark or efficiency result. The latest
complete framework suite remains 34/34 on source `911dd880fb112706f6454186b0d9cbc25634094b`;
the commits after it are documentation-only. Do not call the exact current HEAD fully verified
until the canonical suite is run again.

The exact-tip suite was attempted on `fbf8e125dae8f74b180ae3c83177d9e1e9650bf6` with
`bash framework/scripts/verify-local.sh --evidence <private-file>` and completed **33 passed,
1 failed, 0 skipped** in 289 seconds. Evidence recorded the exact revision and unchanged source.
The host was macOS 27.2.1 arm64 (Bash 5.3.20, Git 2.56.1, GnuPG 2.5.24, jq 1.8.2,
ShellCheck 0.12.0, Python 3.15.2 and Perl 5.34.1).
Only `framework/scripts/tests/verify-release-source-test.sh` failed because the restricted
environment could not connect to the temporary GnuPG agent IPC socket. `clarity.sh resume` accepted
the evidence as revision-matched and preserved the failed outcome. No permissions were widened or
test rerun. The earlier nine-scenario OpenPGP run on unchanged test source `911dd880` is separate
and cannot be combined into an exact-tip full-suite PASS.

## LD-04 installation/control audit — 2026-12-20

Reviewed the current bootstrap and framework-update instructions, ownership parser, project
inspection, managed-runtime verifier, placement/restore logic and their existing fixtures. The
exact-tip evidence on `fbf8e12` shows `check-update-scope-test.sh`, `inspect-project-test.sh`,
`verify-managed-runtime-test.sh` and `runtime-replacement-test.sh` passed. Coverage includes a
documentation-only profile with no starter or skills, Java and Zotero profiles, empty/`none`
inventory parsing, third-party directory preservation, rename destination collisions, refusal of
ambiguous ownership, local drift, failed staged copy cleanup, explicit restore, missing source and
wrong signer/downgrade cases. The signed release-source lifecycle fixture had passed within the
separate 34/34 run on `911dd88`; its test source is unchanged since then. No implementation defect
was established in this review, so no product correction was made.

This evidence is deterministic and synthetic. The bootstrap path is a managed skill procedure,
not an executable installer acceptance test, and no live Codex/Claude consumer installation or
effective native permission boundary was established here. LD-04 remains open until the relevant
real-client and consumer acceptance is independently reviewed; test fixtures do not substitute for
that result.

## Native Codex sandbox probe — 2026-12-20

Codex CLI 0.177.4 was logged in, but this test did not require a model call. Using a fresh private
temporary `CODEX_HOME`, no MCP setup, no saved user profile, and the CLI-supported built-in
`:workspace` permission profile, the command
`codex sandbox --permission-profile :workspace --cd <private-fixture> -- <command>` exited 71
before the fixture command started: `sandbox-exec: sandbox_apply: Operation not permitted`. The
outer session sandbox prevented starting macOS Seatbelt. Therefore neither the positive workspace
write nor the negative outside-workspace write was tested, and network behavior was not tested.
The probe file was not created; the fixture was removed. No host escalation or global setting
change was attempted. This is an environmental limitation, not evidence that the Codex sandbox
policy failed. Effective native controls remain unverified. The CLI's sandbox command and test use
are documented in [OpenAI's sandbox guide](https://openai.com/index/inside-the-codex-sandbox/).

## Codex CLI diagnostic snapshot — 2026-12-20

`codex doctor --json` ran without a model turn on CLI 0.177.4. Its redacted report showed the
client authenticated, no configured MCP servers, default model selection, `OnRequest` approval,
and restricted filesystem/network settings. It explicitly did not inspect active thread overrides;
these baseline settings therefore do not establish the effective controls for prior isolated
acceptance runs. The diagnostic itself reported its required ChatGPT inference endpoint
unreachable and a WebSocket DNS lookup failure in this CLI environment. This is not a finding that
GitHub is globally unavailable: approved host-side Git operations succeeded. The overall doctor
result was `fail`; it also could not open one local state database for integrity inspection. No
database repair, global setting change, credential readout or network workaround was attempted.
No framework defect is inferred from this local client-health snapshot.

## User-journey supporting report on matching evidence — 2026-12-20

The first attempt to run `framework/acceptance/user-journeys/report.sh` from the later active HEAD
was correctly rejected because the supplied 33/34 evidence belongs to `fbf8e12`, not the current
documentation descendant. In a disposable temporary clone checked out exactly at `fbf8e12`, the
same report accepted the revision-bound evidence and produced all 13 journey rows. Five journeys
had all mapped deterministic checks pass; eight had a failed supporting check because the
OpenPGP source test failed. Every journey remained `NOT ESTABLISHED`. The clone was removed. This
confirms report/evidence revision binding and failure propagation only; it is not acceptance of
any real-client end-to-end journey.

## Open pull request inventory — 2026-12-20

An earlier read-only GitHub inspection found one open pull request: draft PR #12, targeting `main`,
from `fix/4.8-stabilization` at `234992bb5bc2283525b32dbfa84264ac47ee834e`. It has no recorded review
decision and no status checks in the current GitHub response. Preserve the owner's draft; no PR
state was changed and no hosted workflow was dispatched. This is a status snapshot, not an
integration or review approval.

After the exact-tip verification record was published, a second read-only query observed PR #12
still OPEN and draft, now at head `df6f3fceaeda3aca0f8220c82e869464851e4a75`, with no review decision
or status checks. Local HEAD, upstream tracking ref and direct GitHub branch ref all matched this
commit; the worktree was clean. The signed commit verified with the configured owner key and
retains its AI attribution trailer. No PR state or CI was changed.

## Legacy macOS Bash lifecycle regression — 2026-12-20

On source revision `832efc3b11984a41414c666788b7e5d4dba755a0`, the Mission Controller and Mission
Runner regression tests passed with every `bash` invocation routed to macOS `/bin/bash` 3.2.57
(arm64). Mission Controller reported 50 competing resolutions, 50 winners and 50 rejected
contenders. Mission Runner completed its lifecycle and interruption checks. The expected unresolved
cycle diagnostic was emitted while the test verified that ownership remains for explicit recovery.
These are targeted local macOS shell-compatibility results; they do not establish Linux behavior.
Historical CI log analysis is recorded in [development.md](development.md#historical-concurrency-and-runtime-fixture-triage--2026-12-20).
No product files changed during the tests.

## Linux execution availability — 2026-12-20

The current host has Docker Desktop configured as `desktop-linux`, but `docker info` cannot access
its socket under this session's permissions. Podman, Lima, Colima, Multipass and QEMU are not
installed. No Linux host was available through the selected local tooling. The socket restriction
was not escalated, and no hosted workflow was started. Linux suite and contention evidence remain
unverified; historical CI for consolidated `main` does not substitute for the current candidate.

## Journey support report for the exact-tip run — 2026-12-20

Using an isolated temporary clone at exact tested source `daf88d5de5a2a6f6c2805b0190aafd4fe4983786`,
`framework/acceptance/user-journeys/report.sh --evidence <private verification file>` accepted the
matching-revision 33/34 evidence. Five journeys had all mapped deterministic supporting checks
pass; eight were FAIL because the OpenPGP source check failed. All 13 journey outcomes remained
NOT ESTABLISHED. This report-only step did not execute a test or client scenario and does not
change the end-to-end acceptance status.

## Local documentation-reference review — 2026-12-20

A read-only scan of 56 tracked Markdown files parsed 124 relative inline link targets. All target
files existed. The one parser warning concerned the em-dash heading anchor for CF-HANDOFF-01; the
exact anchor was confirmed in GitHub's rendered `development.md` at source `fe8e206`. This was a
supplementary local scan, not a complete Markdown parser or independent review. It found no
confirmed broken local link; context budgets, generated starter parity and shell snippets also
passed in the exact-tip deterministic suite.

## Remaining work, in dependency order

All items below are OPEN unless their stated acceptance evidence exists on the relevant revision.
Existing isolated, static and historical results are not full integration results. The
[development guide](development.md), [journey matrix](acceptance/user-journeys/README.md)
and [proportional workflow suite](acceptance/proportional-workflow/README.md) remain the
authoritative procedures and evidence sources; this queue does not duplicate their test matrices.

| ID | Priority | Action | Completion evidence |
| --- | --- | --- | --- |
| LD-01 | P0 | Canonical suite passed on macOS at the exact tested source; exact-tip Linux remains open. | Source `b6e0b860e9c1010f20003d4f52b0e3b59ccf5ab9`: Darwin-arm64 34/34, 0 failed/skipped, 291 seconds. Evidence SHA-256 and runtime details are in `development.md`. Linux-aarch64 34/34 applies to `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`; exact-source attempt on `06acb7e` reached 28/34 with five jq-dependent failures and one ShellCheck skip. No Linux PASS is claimed until required tools and revision-bound evidence are available. |
| LD-02 | P0 | Diagnose and repair observed regressions first: benchmark and prepared/interrupted inventory, managed-runtime smoke test, signed-source lifecycle, generated starter parity, selector/metadata and journey report integration. | Reproduce failing case before correction, retain negative regression, rerun affected checks and complete suite. Do not presume every listed area is defective. |
| LD-03 | P0 | **Containment verified; historical CI causes unresolved.** Mission Controller/Runner/dispatch tests cover exclusive decision publication, stale/partial ownership, runner replacement, interruption and cleanup. | At least 50 bounded competing-resolution attempts per OS, exactly one winner per attempt, no overwritten decision or leaked ownership, and targeted Runner/dispatch recovery tests pass on file-identical implementations. Root cause of runs 442/443 remains explicitly unknown. |
| LD-04 | P0 | Audit authenticated bootstrap/update/restore, inventory ownership, source verification, signature executable selection, permissions and native effective controls. Review documentation-only and add-skill branches, including empty inventory and third-party conflicts. | Valid signed fixtures and negative trust, collision, downgrade, missing source and recovery paths pass; no privilege widening or data loss. |
| LD-05 | P1 | Complete all 13 end-to-end journeys using disposable generic, Java and Zotero consumers; use the supporting-check report as navigation only. | 13/13 independently reviewed journey outcomes on applicable supported clients; each has positive and negative/recovery evidence. |
| LD-06 | P1 | Complete AT-01–13, applicable PW-AT01–14, SYNC-AT01–16 and CF-HANDOFF-01 using actual supported Codex and Claude Code configurations; reuse overlapping evidence. | AT-10–13 remain explicitly unverified as complete scenarios; latest AT-13 ended before task execution. Effective controls and independent review remain unverified. Other applicable cases need exact client/revision/effective permissions, cross-session acknowledgment and independent review; no unsupported claims. |
| LD-07 | P1 | Measure actual performance before expanding adaptive installation. Run legacy controlled benchmark and five full/adaptive cases; inspect actual injected instructions, expansion/fallback and trace integrity. | Matched repeated trials and independent review under the measurement protocol below; no required applicable rule lost. |
| LD-08 | P1 | Complete CLI lifecycle usability: setup/adopt, update, inspect/diagnose, continue, restore and recovery. Keep routing advisory until a verified execution path is warranted; remove redundant commands/procedures only after compatibility tests. | New, existing, dirty, diverged, non-Git, corrupt metadata and local-only scenarios produce correct next action; no accidental mutation or loss; actual client discovers authenticated runtime. |
| LD-09 | P1 | Consolidate normative instructions and documentation; separate current maintainer guidance from dated evidence. Preserve canonical owners, project facts, versioned markers, cross-links, historical records and self-contained security floors. | 10/10 generated starter parity; no conflicting normative owner, no broken references, context budgets met; no new mandatory state/document for simple tasks. |
| LD-10 | P2 | Evaluate External/Hybrid runtime and structural cross-release upgrades only after Embedded is accepted. Cover renamed/retired skills, exact base and target provenance, rollback and missing copies. | Individually verified lifecycle and live discovery on both clients; otherwise remain experimental. No new required dependency for documentation-only use. |
| LD-11 | P2 | Consider a typed execution core or central runtime only if measured maintenance/usability benefit warrants an ADR and incremental compatible migration. | Comparative prototype and approved ADR; shell/CLI and signed distribution contracts preserved or explicitly migrated. |
| LD-12 | Gate | Prepare signed integration and release decision after required checks and independent review, clean worktree and explicit owner approval. | Signed squash to protected main, verified attribution and exact resulting tree, rerun required checks on integration revision; signed release tag only with separate release mandate. |

LD-03 containment is verified across supported OS families at the file level. The current macOS
Mission Controller run recorded 50 successful resolutions and 50 rejected contenders at `01f5d7b`;
the Linux/aarch64 run at `3295948` recorded the same with identical controller/test blobs. Current
macOS dispatch and Mission Runner interruption fixtures also passed at `1778e89`; their five
implementation/test blobs match the Linux run at `3295948`, where those targeted checks passed.
The associated tests cover stale/partial ownership, replacement, interruption, retained winning
decisions and cleanup. Runs 442/443 still have no established underlying cause: their exact-revision
failing test commands both passed on later local macOS reruns, while original job output omitted the
diagnostic. Do not equate containment with root-cause resolution. The macOS full-suite result is
bound to source `10f3a94`; exact-tip Linux full-suite verification remains open as stated in the
LD-01 row. Subsequent documentation and acceptance records are not claimed as part of the test run.

### Specific review hypotheses before modifying implementation

Inspect actual source and reproduce rather than mechanically applying speculative fixes:
selector starter-record syntax and evidence parsing (staged/ignored/nested paths); document-only
updater preservation and add-skill inventory; offline helper clean
status/error handling and destination collision; shell portability and GnuPG IPC.
Review recent instruction compaction, CLI intent routing and the supporting-evidence report
against the exact manifest. Preserve fallback and all required controls. Treat the connector
versus Git transport DNS issue as an environmental limitation, not a framework feature request.

Review result, 2026-12-21: the signed upgrade fixture reproduced rejection of a documentation-only
consumer with no starter or skills. `runtime-upgrade.sh` now skips runtime-placement only for an
empty managed/local-only inventory and does not impose the `CLAUDE.md` starter pointer without a
starter. Its regression passes in the authenticated synthetic release test. The documented
add-skill procedure was also executed from an empty inventory and against a one-root name collision;
both disposable repository cases passed with the expected inventory transition and collision
preservation. This is not client acceptance. Other listed hypotheses remain open pending evidence.
The optional offline helper's source verification, clean state, destination reservation/race and
failed-copy reporting were reviewed and its existing regression passed on `29c6c38`; no defect was
reproduced. Keep it as optional maintainer tooling; do not expand it without a genuine product need.
Linux targeted checks at source `3295948` passed the signed release-source fixture and 50/50
Mission Controller contention, dispatch, Mission Runner, runtime replacement and update-scope in an
offline aarch64 container. Full Linux manifest remains unverified because the cached image lacks
`jq`, `ShellCheck`, and Python 3; package installation would require an external access path not
used for this run.

## Long-term measurable targets

Establish and record a controlled baseline before changing defaults. Use explicit comparable
source SHAs, a fixed harness and client/model configuration, the same representative tasks
and acceptance criteria, alternating run order and cache regimes. Use at least three repetitions
per case and arm; include every intended attempt, failure, interruption and unknown usage.
Track preparation/selection overhead separately and include it in end-to-end time. Do not
substitute UTF-8 bytes for model tokens or assume that a preview is automatically loaded.

| Measure | Target / acceptance floor |
| --- | --- |
| Deterministic reliability | All canonical commands pass with zero required skips on both supported OS families; 50/50 contention safety on each. |
| Lifecycle and client coverage | All 13 journeys accepted with positive and recovery/negative evidence; all applicable AT/PW/SYNC and handoff gates accepted independently. |
| Automatically loaded instruction context | At least 40% less measured context on the predeclared representative task population versus baseline; complete applicable rules retained; report each stack and fallback separately. |
| Token cost | At least 30% less aggregate input tokens per planned comparable task, including failed-attempt cost; report cached/uncached/output separately, and unknown counters as unknown. |
| End-to-end time | At least 20% lower median comparable-task elapsed time including preparation, execution, retry and required review; report failures and completion rates separately. |
| Quality and security | No regression in independently reviewed completion, applicable controls, ownership, provenance, privacy, required review or recovery; zero newly accepted critical/high-severity control failures. |
| Documentation and usability | All 10 standalone starters generated identically from their canonical source; each <=24,576 bytes; unfilled AI Context <=12,288 bytes, filled <=16,384; no new required runtime for documentation-only use. One canonical owner per normative instruction; demonstrate fewer redundant manual steps, with counts before/after for setup/update/recovery. |

These are proposed engineering targets, not measured achievements. Do not remove mandatory
context or weaken acceptance to meet them. If a target is unattainable on a representative
stack, record evidence, tradeoffs and the owner-approved revised target rather than silently
changing the benchmark. See [adaptive evaluation](acceptance/user-journeys/adaptive-context.md).

## Local development cycle

1. Reconcile current branch, owner, objective, evidence and next unmet LD criterion. Do not
   create a fresh branch or plan merely for each session.
2. Select a bounded change; reproduce a defect or record the prior behavior. Make the smallest
   implementation/test/documentation change. Preserve standalone agent revision discipline,
   generated parity, shared template parity, signed distribution and human authorization.
3. Run targeted positive and negative checks; review output and diff. Commit a coherent
   increment under configured authorized human identity with AI attribution and signing when
   available. Record exact SHA, checks and failures. Re-run the canonical suite on clean
   revisions before claiming full verification.
4. Perform relevant live-client journeys and independently reviewed comparisons only with
   approved local clients, permissions and cost. Store sanitized evidence in existing reports,
   raw logs outside Git. Never confuse supporting checks with actual journey acceptance.
5. Publish only to the scoped owner-authorized task branch after checking the diff, unique
   local work, remote revision, author/trailer and signature. Inspect any open related PR and
   preserve its review state; do not infer integration or release authority from it. Do not
   reset, force-push, merge to main, delete branches, dispatch CI or release without separate
   authority. Reconcile next step and blockers; repeat until release gates and long-term
   acceptance criteria are met.

## Exact-tip suite rerun — 2026-12-20

After fast-forward-only synchronization, `bash framework/scripts/sync-local.sh --remote origin
--branch fix/4.8-stabilization` reported `SYNC current` at `daf88d5de5a2a6f6c2805b0190aafd4fe4983786`.
The checkout was clean, with no stashes or other registered worktrees. A fresh
`bash framework/scripts/verify-local.sh --evidence <new private absolute file outside the repository>`
run on that exact source revision completed with **33 passed, 1 failed, 0 skipped**. The sole
failure was `framework/scripts/tests/verify-release-source-test.sh`: synthetic OpenPGP key
generation could not connect to `gpg-agent` IPC (`No agent running`) under the current execution
restriction. The remaining 33 commands passed, including 50/50 Mission Controller resolutions,
ShellCheck (68 scripts), generated starter parity, benchmark inventory, continuity, update/runtime
and CLI tests. The verifier recorded `source_state=unchanged`, `outcome=fail` and the exact
revision; `clarity.sh resume --evidence` accepted the revision match and kept acceptance
unestablished. Raw log/evidence remain outside the repository. No permission or GnuPG
configuration was changed. Environment: macOS 27.2.0 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck
0.12.0; GnuPG 2.5.24; jq 1.8.2; Python 3.15.2; Perl 5.34.1. No real client scenario was run.

This rerun replaces the prior statement that the current tip lacked fresh full-suite evidence.
The earlier 34/34 result on `911dd880...` remains valid for that different source revision only.
Linux execution, effective native controls, actual-client journeys and independent review remain
open. The historical run 434 contention failure was subsequently diagnosed; the separate macOS
fixture failures in runs 442/443 remain unresolved after exact-revision local non-reproductions.
Docker is installed but its local socket is not accessible to this session. LD-01 and LD-03 remain
OPEN pending current-candidate Linux evidence.

## Current exact-revision verification — 2026-12-20

The newer source revision `6d8c7f17174f7202c9c52e1667c3ddadfa56b618` is clean and its canonical
`verify-local.sh --evidence` run completed on Darwin arm64 with **34 passed, 0 failed, 0 skipped**
in 4m31s. The private evidence binds that same SHA, reports `source_state=unchanged`, and has
SHA-256 `00ca1dbc13055eb1271c5a6a085a9fd40ca328656947589f04316fa234fb3bd2`. `clarity.sh resume`
confirmed the evidence revision. This run used the approved host execution path for synthetic
OpenPGP IPC; all nine signature scenarios passed with a disposable keyring. It shows the earlier
GPG failure at `daf88d5` was specific to the restricted execution path, not a reproduced framework
failure. No persistent permissions or GnuPG settings changed. Current-candidate Linux suite and
contention checks remain open, so LD-01 and LD-03 are still open. No hosted CI or live-client
acceptance was run.

## macOS system-Bash lifecycle checks — 2026-12-20

At clean source revision `23a5470745d9232a26edc41af16a748b2f168a30`, both Mission Controller and
Mission Runner regression scripts passed with `/bin/bash` 3.2.57. A temporary PATH shim ensured
child Bash processes used the same system shell and was removed after the run. Mission Controller
reported 50 attempts, 50 winners and 50 rejected contenders. Mission Runner passed lifecycle and
interruption checks, including the expected diagnostic that an unresolved cycle retains ownership
for explicit recovery. The canonical 34/34 verification at preceding source `6d8c7f1` used Bash
5.3.20. Both results are local macOS evidence; LD-03's Linux contention requirement remains OPEN.

## Historical publication mandate — 2026-12-20 (superseded branch scope)

On 2026-12-20 the owner authorized continued development and synchronization for this repository,
scoped to `HansJoakimPersson/clarity-framework`, remote `origin`, and
`refs/heads/fix/4.8-stabilization`. That mandate superseded the earlier statement that consolidation
alone did not authorize ongoing publication. On 2026-12-21, after consolidating the candidate into
`main`, the owner authorized the next development phase on
`refs/heads/feature/clarity-4.8-development`; this later instruction supersedes only the prior branch
scope. The current authority and preserved restrictions are in the canonical
[owner mandate](development.md#branches-and-authority). Protected `main`, releases, hosted CI,
force-push, global settings and permission changes remain unauthorized.

## User-journey support report — exact verified revision — 2026-12-20

The existing report consumed the already collected 34/34 evidence in a detached worktree at exact
source revision `6d8c7f17174f7202c9c52e1667c3ddadfa56b618`. All 13 journey mappings reported
supporting checks PASS; every journey still reports `NOT ESTABLISHED`. The report command did not
run tests or clients. An initial run from later source `20f0e1b` was rejected because the evidence
was bound to `6d8c7f1`; rerunning only the report at that exact revision succeeded. The temporary
worktree was removed. This validates mapping consumption, not end-to-end client behavior or
independent acceptance.

## Benchmark collector correction verification — 2026-12-20

The clean correction `61a173852c0839f8eab848e82f2efc79ef5b26f8` passed the canonical suite with
34/34 commands, 0 failures and 0 skips on Darwin arm64 in 4m44s. The private evidence binds that
exact SHA, reports `source_state=unchanged`, and has SHA-256
`5a4cd88c47cdffe8ccc1b8d5f4757056e796db8d3a6ba2c5d3f8b11ca3e40c20`. `clarity.sh resume` confirmed
the revision match. The existing journey report consumed this evidence and showed 13/13 supporting
checks PASS, while all journey acceptance remained NOT ESTABLISHED. Linux and real-client checks
remain open; no CI was started.

## Interrupted-process benchmark correction — 2026-12-20

At source `85aa8e1a3adadb99dea85d74d047aac484596c6f`, a disposable inventory marked
`INTERRUPTED` while retaining the current live shell PID was accepted by `benchmark.sh collect`.
Commit `bfa5b2da47f172ea38b117a80711ec43756ae912` now checks retained identities for interrupted
records and blocks a live or ambiguous PID; the benchmark self-test has a matching negative
regression. The focused `benchmark-test.sh`, ShellCheck across 68 scripts, candidate version check,
context budgets, shell snippets, starter parity and `git diff --check` passed.

On clean source `bfa5b2da47f172ea38b117a80711ec43756ae912`, the canonical
`bash framework/scripts/verify-local.sh --evidence <private-file>` run passed **34/34, 0 failed,
0 skipped** in 5m44s on Darwin arm64. Evidence SHA-256:
`42131d094cbd796bbcec9c9ac406a4d7be164ea206cbba14892e013e53e723e5`; it records the same source
SHA and `source_state=unchanged`. The restricted attempt at this exact revision was 33/34 due to
GnuPG IPC; the complete run used the approved host path and disposable synthetic keys.
`bash framework/scripts/clarity.sh resume --evidence <private-file>` confirmed the revision and
left acceptance unestablished. Source and evidence
summary commits `bfa5b2d` and `aa50342` are signed and published to the authorized branch; remote
tip was independently observed as `aa50342dfee09a46547acd9125541ad6a95d7320`, and local status was
clean and synchronized.

This improves deterministic harness-integrity coverage but does not close LD-01 or LD-03 because
current-candidate Linux verification and contention remain unavailable. AT-10–13 remain explicitly
unverified; actual-client journeys, effective native controls and independent acceptance remain
open. No hosted CI was started, and 4.8.0 remains Unreleased.

## Mission Controller/Runner cross-shell and Linux availability — 2026-12-20

The full suite on source `bfa5b2da47f172ea38b117a80711ec43756ae912` passed the current Mission
Controller and Mission Runner regressions; Mission Controller recorded 50 successful resolutions
and 50 rejected contenders. The four source/test files are byte-identical between that revision
and `23a5470745d9232a26edc41af16a748b2f168a30`, where the two tests passed under macOS system Bash
3.2.57. This reuses that valid implementation-specific evidence without claiming a rerun at the
later documentation-only tip.

A current read-only runtime check found Docker installed but access to its local API socket denied;
Podman, Colima, Lima and QEMU are unavailable. No security permissions were changed and no hosted
CI was started. Read-only logs for historical runs 442/443 are now available: run 442 failed in
`benchmark-test.sh` without a preserved assertion diagnostic; run 443 failed in the managed-runtime
installed-smoke subprocess without preserving the child's output. Each exact-commit targeted test
passed once in a local temporary worktree; this does not explain either CI failure. Later harness
diagnostic improvements and the current exact-tip pass are containment/observability evidence only.
To check a Bash-version hypothesis, each exact historical regression was also run once from an
isolated clone at its recorded commit under macOS system Bash 3.2.57, routing nested Bash calls
through a temporary shim; both passed. This narrows the local reproduction comparison but does not
reproduce the hosted runner or resolve either root cause.
LD-03 remains open for Linux contention and failure-recovery evidence, and both historical causes
remain unresolved.

## Benchmark process-identity regression correction — 2026-12-20

The focused test now asserts the exact live-process diagnostic for complete `RUNNING` and
`INTERRUPTED` fixtures. This exposed two test/code gaps: the previous fixture omitted required
attempt artifacts, and the collector wrote its PID list without a final newline. Bash `read`
therefore skipped the final PID at EOF, allowing live identities through. The collector now prints
a newline before translating the PID list; both complete fixtures require the process-specific
rejection. The focused benchmark test and ShellCheck over 68 scripts passed after the change. The
exact-source canonical suite is recorded below. This correction supersedes the earlier assumption
that the first interrupted-PID regression proved the process check. Raw test fixtures remain
temporary.

## Full verification after PID-list EOF correction — 2026-12-20

The canonical `bash framework/scripts/verify-local.sh --evidence <private-file>` run on clean source
`8e5ac0d025973ae3fbe48a158caf2112e10b8c17` passed **34/34, 0 failed, 0 skipped** in 5m45s on
Darwin arm64. Evidence SHA-256 is
`a30eb0f9da087419bc045074b455937dbc73e92569f3ea6fe7ab6be27f433a6a`; it records the same source
revision and `source_state=unchanged`. The run used approved host GnuPG IPC with disposable keys;
the benchmark test reached and checked exact live-PID rejection for complete `RUNNING` and
`INTERRUPTED` records. `clarity.sh resume --evidence` confirmed the revision and left acceptance
unestablished. This does not close LD-01/03: Linux, historical failure root cause, real-client
acceptance, effective native controls and independent review remain open. No hosted CI was started.

After the full suite, `benchmark-test.sh` passed under macOS system Bash 3.2.57. The
`benchmark.sh` and `benchmark-test.sh` blob IDs are identical between the tested source revision
`8e5ac0d025973ae3fbe48a158caf2112e10b8c17` and the documentation-only HEAD at test time. The
temporary child-Bash shim was removed. This verifies the changed read path under both Bash 5.3.20
and Bash 3.2.57 on macOS, not Linux.

## Canonical suite on the synchronized documentation tip — 2026-12-20

The clean source `7e3df81009a543c500d262e464a2bb28f74294c7` passed the 34-command canonical suite
on Darwin-arm64: **34 passed, 0 failed, 0 skipped** in 5m24s. The private evidence records the same
revision, `source_state=unchanged`, `outcome=pass`, and SHA-256
`97c48f4027422384b268383f8c4aac86688f11fbd435630bb9995957b93674e7`. The sandboxed attempt was
33/34 because temporary GnuPG agent IPC was denied; the complete run used the approved host path
with disposable synthetic keys, without the owner keyring or a GnuPG configuration change.
`clarity.sh resume --evidence` confirmed matching-revision evidence and kept acceptance
unestablished. Linux, current Linux contention, historical 442/443 root cause, actual-client
acceptance, effective native controls and independent review remain open. No hosted CI was started.
Subsequent evidence-summary commits are not represented as having been tested at their own revision.

## Historical run 445 status recheck — 2026-12-20

Read-only GitHub Actions metadata confirms run `49489123341` completed successfully for source
`c69587c5f1c9866681142fd55768fd929638cfe2`. Both macOS and Ubuntu `shell-regressions` jobs passed;
`release-consistency` was skipped for the non-tag push. This closes the earlier unknown-final-status
note for run 445 only. It is not current-candidate evidence and does not resolve runs 442/443. No
workflow was started or rerun.

## Selector ignored-manifest correction — 2026-12-20

A disposable repository with root Maven evidence and a Git-ignored nested Zotero manifest was
incorrectly reduced to Java-only context. The selector now checks only ignored technology-manifest
pathspecs and conservatively falls back to all context for nested evidence, while excluding
`node_modules` package manifests. Its regression covers a newline in the nested path and verifies
that ignored dependency manifests do not block valid Java selection. The focused selector test and
ShellCheck pass. Clean source revision `decc312ef81c43598e24f9ce58102f41ff20b8ee` then passed the
canonical suite on Darwin-arm64: **34 passed, 0 failed, 0 skipped** in 5m25s. Private evidence
records that exact revision, `source_state=unchanged`, `outcome=pass` and SHA-256
`aca65c4a0da23b2fdf264c1a66e9a8efb16ff8f9abec2285c201759af13132c9`. The complete run used
disposable synthetic GPG IPC through the approved local execution path. `clarity.sh resume` confirmed
matching-revision evidence and kept acceptance unestablished. Linux, current Linux contention,
historical 442/443 root cause, actual-client acceptance, effective native controls and independent
review remain open. No hosted CI was started; subsequent evidence-summary commits are not represented
as tested source revisions.

## Current PR and workflow checkpoint — 2026-12-20

Read-only GitHub inspection found draft PR #12 still open from `fix/4.8-stabilization` to
`main`, now at head `1b104630a12d6b2965d6ac564ea7bee03362b9c2`. The API reports no review decision
and no status checks. `gh run list --commit 1b104630a12d6b2965d6ac564ea7bee03362b9c2` returned no
workflow runs. No PR state or workflow was changed. The PR remains a draft and this observation
does not authorize integration.

## Offline snapshot destination race correction — 2026-12-20

A deterministic race injection showed `prepare-offline-snapshot.sh` could return success and nest
its checkout inside a destination created between the absence check and final `mv`. Destination
publication now first reserves the path with `mkdir`, copies the verified checkout into that
reservation, and rechecks the synthetic tree and clean state. The negative regression proves a
competing destination is rejected and its owner note preserved. A failed-copy injection also proves
the helper exits unsuccessfully, reports the retained partial destination, and emits no success
record. Focused test and ShellCheck pass;
the clean source revision `f94c18d1b4ffab7cfda299fb23e86ab829d1f58d` passed the canonical suite on
Darwin-arm64: **34 passed, 0 failed, 0 skipped** in 5m25s. Private evidence records that exact
revision, `source_state=unchanged`, `outcome=pass` and SHA-256
`b2101b475c46e57a07588c4f38b71769e91e91a316f888cd7eb4fa609d460249`. `clarity.sh resume` confirmed
matching-revision evidence and kept acceptance unestablished. Linux, current Linux contention,
historical 442/443 root cause, actual-client acceptance, effective native controls and independent
review remain open. No hosted CI was started; subsequent evidence-summary commits are not
represented as tested source revisions.

## Offline snapshot incomplete-copy recovery — 2026-12-20

The failed-copy injection now confirms that a partial reserved destination remains available for
inspection, receives an explicit incomplete-snapshot diagnostic, and never produces a success
record. Focused test and ShellCheck pass. Exact source revision
`0f1f6126e15d83ccd16e7db75170f8c280023e2d` passed the canonical suite on Darwin-arm64: **34 passed,
0 failed, 0 skipped** in 5m25s. Private evidence binds to that exact revision with
`source_state=unchanged`, `outcome=pass`, and SHA-256
`feb6812e45f70365705b92af73784a1964f06b9b2df1db51262df20e404831e7`; `clarity.sh resume --evidence`
confirmed the relationship and left acceptance unestablished. No hosted CI was started. Linux,
current Linux contention, historical 442/443 root cause, real-client acceptance, effective native
controls and independent review remain open. The evidence-summary commit is documentation-only and
is not claimed as tested at its own revision.

## Benchmark process-state correction — 2026-12-20

The collector previously accepted a `FAILED` attempt while its recorded PID was still alive. It
also serialized an empty PID list as a newline, bypassing the intended missing-process-identity
guard for `RUNNING`. The focused regression first reproduced the accepted contradictory FAILED
record. The correction validates all listed PIDs before state conversion and preserves an actually
empty scratch file; active RUNNING attempts now fail closed when no PID is recorded. Both new
negative fixtures and the benchmark self-test pass. Targeted warning-level ShellCheck and Bash
syntax checks pass. The full suite passed on exact source
`12c94a8ce510861877735fd1fc2fc1058c5dcb79`: **34 passed, 0 failed, 0 skipped** in 5m26s on
Darwin-arm64. Private evidence has `source_state=unchanged`, `outcome=pass`, and SHA-256
`29c343f2dd5946b196d941b20e968c4e9ddbffca554932e5239fcbdd6b0a68b4`; `clarity.sh resume` confirmed
the matching revision and left acceptance unestablished. No client/model or hosted CI was invoked.
Linux and actual-client acceptance remain open; the historical run 442 root cause is not inferred
from this new correction. The evidence-summary commit is docs-only and is not claimed as tested at
its own revision.

## Canonical exact-tip verification — 2026-12-20

The published source tip `5b3f7f1b868ac5411fb4bc785255cf4fafe063d2` passed the 34-command
canonical suite on Darwin-arm64: **34 passed, 0 failed, 0 skipped** in 5m23s. Evidence binds to
that exact revision with `source_state=unchanged`, `outcome=pass`, and SHA-256
`afc3edcddcadeabd35183430ed14e56703d503e686f880a06ed4d5190a13cf02`. Mission Controller reports
50/50 successful resolutions and 50/50 rejected contenders. Synthetic OpenPGP checks passed using
disposable test material. `clarity.sh resume --evidence` recognized the matching revision but left
acceptance unestablished. The journey report marked supporting checks PASS and retained all 13
journey outcomes as NOT ESTABLISHED. Linux verification and contention, historical 442/443 root
cause, actual-client acceptance, effective native controls and independent review remain open; no
hosted CI was started. The evidence-summary commit is documentation-only and is not claimed as
tested at its own revision.

The focused benchmark regression also passed under macOS system Bash 3.2.57 after the complete
suite. The `benchmark.sh` and `benchmark-test.sh` blobs match the tested source revision exactly;
this is targeted compatibility evidence, not a second full-suite result.

## Benchmark artifact symlink rejection — 2026-12-20

Negative fixtures reproduced two collector path-following cases: symlinked per-attempt metadata and
a symlinked adaptive fixture repository. The collector now rejects symlinks for its allowlisted
attempt artifacts and requires a real directory for adaptive fixture repositories. Both focused
benchmark suites, targeted warning-level ShellCheck, Bash syntax and `git diff --check` passed.

Clean source `1ae71910d8e04dfbe1a4ced2c491c3189064a023` passed the canonical
`bash framework/scripts/verify-local.sh --evidence <private-file>` suite on Darwin-arm64 with
**34 passed, 0 failed, 0 skipped** in 5m24s (`2026-12-20T21:15:42Z`–`21:21:06Z`). Evidence binds to
the same revision with `source_state=unchanged`, `outcome=pass`, and SHA-256
`9553b7b0a61ec3fd8f5374106a60ac0812eff8e292cbe06c44024fd80e1edc34`. The restricted first attempt
was 33/34 due to blocked disposable GPG-agent IPC; the full rerun used the authorized local IPC path
and passed all nine signature scenarios. No owner keyring or GPG configuration was used. Resume
inspection confirmed the revision/evidence match and retained acceptance as unestablished. Linux,
actual-client acceptance, independent review and the old run 442/443 root cause remain open. No
hosted CI was started. This records the tested source; the later evidence-summary commit is not
claimed as tested at its own revision.

## Current PR and hosted verification status — 2026-12-20

Read-only GitHub inspection after the recent signed updates found draft PR #12 open from
`fix/4.8-stabilization` to `main` at `9ae58596bc98551b88521ce334996e00696330b8`; no review
decision or check rollup is present and `gh run list --commit` returned none. In the draft branch,
the existing workflow was changed from automatic `push`/`pull_request` triggers to manual
`workflow_dispatch` with a required true local-verification confirmation input. `main` retains its
automatic triggers. This unmerged trigger change remains for owner review at integration. No
workflow was started. Historical
runs 49835840913 and 49835895379 tested older source `0e6fce7`: Ubuntu passed in both, while both
macOS jobs were cancelled with no steps; the metadata does not establish why. These runs do not
verify current source `1ae71910`.

Docker is installed locally, but the Docker API socket denies access. Podman, Colima, Lima and QEMU
are unavailable. No permission was broadened. Linux verification and current-candidate contention
remain open. The local macOS canonical suite passed 34/34 on source `1ae71910`; independent review,
actual-client acceptance and historical run 442/443 causes remain open.

## Java starter PMD guidance consolidation — 2026-12-20

Maven and Gradle repeated the same PMD guidance in the generated Java starter. Moved the optional-use,
normal-verification, focused-rule and advisory-finding policy into its required dependency-policy
section; retained the Maven/Gradle-specific build details and incremented the Java starter from v1.14
to v1.15. Rendered size fell from 24,426 to 23,812 bytes (614 bytes), leaving 764 bytes below the
existing 24,576-byte ceiling. `render-starters-test.sh`, `adaptive-context-test.sh`,
`select-context-test.sh`, renderer parity for all ten starters, context-budget checks, zsh-safe
snippet checks, candidate version consistency, `git diff --check`, and Maven/Gradle preview
assertions all passed. This is measured document-byte reduction only; it makes no model-token or
runtime-efficiency claim.

The exact source commit `b399c0b12f5d2117be9cc365e70840260e26711b` passed the complete local
canonical suite on Darwin-arm64 with **34 passed, 0 failed, 0 skipped** in 4m31s
(`2026-12-20T21:35:33Z`–`21:40:04Z`). Revision-bound evidence has `source_state=unchanged`,
`outcome=pass`, and SHA-256
`84a3320ac4b2282e4e1d9e84e62fbace3699a70b2051e328c753ef672bba085c`. `clarity.sh resume --evidence`
confirmed the exact revision match. The user-journey report marked all 13 supporting-check sets
PASS (supporting checks only), while all 13 journey acceptances remain NOT ESTABLISHED. No live
client or hosted workflow was invoked. Linux, actual-client acceptance, independent review, effective
native controls and historical 442/443 causes remain open. This documents the tested source; the
subsequent evidence-summary commit is not claimed as tested at its own revision.

## Canonical exact-tip verification — 2026-12-20

On clean source `9ae58596bc98551b88521ce334996e00696330b8`,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** on Darwin-arm64 in 4m50s (`2026-12-20T21:59:00Z`–`22:03:50Z`). Evidence has
`source_state=unchanged`, `outcome=pass`, and SHA-256
`1c9f7b1b4fcaa80ea3ca9a55fd860fe79e05bc3bfbae6f17d26bd6b957c18262`. Mission Controller reported
50 successful resolutions and 50 rejected contenders. A restricted-process attempt on the same
revision was 33/34 because disposable synthetic OpenPGP key generation could not reach its GPG
agent. The full-suite rerun used the authorized local IPC path, passed all nine signature scenarios,
and used neither the owner keyring nor changed GnuPG configuration. `clarity.sh resume --evidence`
recognized the exact matching revision and preserved acceptance as unestablished. Linux, independent
review, actual-client acceptance, effective native controls, and historical run 442/443 causes remain
open; no hosted CI was started. Raw evidence remains private, and this section records tested source
`9ae5859`, not the later documentation commit.

## User-journey supporting report for exact-tip verification — 2026-12-20

The existing user-journey report was run in a disposable checkout at exact tested source
`9ae58596bc98551b88521ce334996e00696330b8`; it correctly refused the later documentation HEAD.
Against the matching 34/34 evidence, all 13 mapped supporting-check sets were PASS. All 13
end-to-end journey outcomes remain `NOT ESTABLISHED`, and no journey or client was executed by this
report. This derived result does not replace independent review. Raw evidence and the temporary
checkout remain private.

## Acceptance harness incomplete-session disposition — 2026-12-20

The latest isolated AT-13 Codex CLI attempt (0.177.4, Darwin-arm64) failed model-list refresh and
workspace routing before a completed turn. The fixture had no changed or untracked project files;
model and token usage were unknown, effective sandbox/approval/network settings remained unverified,
and the attempt is INCONCLUSIVE. Inspection of this preserved result showed that `verify.sh` emitted
artifact `FAIL` messages for expected files absent after the failed turn. Updated the shared
required-text/file helpers to report missing outputs as `REVIEW` for incomplete sessions while
retaining security and scope checks. Added a negative regression. The harness self-test, Bash syntax and warning-level ShellCheck
pass. The exact correction source `49734d1e8fa3ada7ec953b32890ee556cfb7484d` passed the canonical
suite on Darwin-arm64 with **34 passed, 0 failed, 0 skipped** in 4m47s
(`2026-12-20T22:15:52Z`–`22:20:39Z`). Evidence has `source_state=unchanged` and SHA-256
`4d8d807be3443261a8e0032105d92d2a807f0a3657f34bde8e611adb4df3fcbe`; resume confirmed the exact
revision and left acceptance unestablished. Linux and actual-client acceptance remain open. No
hosted CI was started. AT-13 remains explicitly unverified.

## Duplicate-key evidence parser correction — 2026-12-21

Review of `continuity.sh` reproduced that `jq` accepts objects with duplicate keys after
normalizing them. Added a pre-parse duplicate-key rejection using Python's standard-library JSON
parser and a synthetic regression that requires ambiguous evidence to be blocked. Existing
continuity evidence classifications remain intact. Signed source commit
`eb0f4f780f852dadc093ac217c0fae3dbe3043ce` passed the clean canonical manifest on Darwin-arm64:
**34 passed, 0 failed, 0 skipped**. Evidence has `source_state=unchanged`, `outcome=pass`, 34
checks, and SHA-256 `89fc0deaa37f20ec4f09ff78db89c722202ae3c9b978d7052a53fd5babfc5b57`; resume
confirmed the exact revision and kept acceptance unestablished. Disposable OpenPGP fixtures passed
with normal local IPC, without the owner keyring or configuration changes. This closes only the
evidence-parser hypothesis on macOS; Linux, client acceptance, native controls, and independent
review remain open. The evidence file remains private, and this section is a separate summary,
not part of the tested source revision.

The Linux Mission Controller run at `3295948e65da8ad8a20371d3c7ededf6812b8269` also applies to the
current tested source at the file level: controller blob
`c12e8e5646f23bfd31edc00ffd8e179d1b21fa5d` and test blob
`73c8239097beeabda6a5df277a4d62fdfd3a7b1e` are identical at both revisions. The recorded result
remains 50 successful resolutions and 50 rejected contenders. This is targeted Linux evidence,
not a full Linux suite result or verification of unrelated components.

The existing user-journey supporting report also ran in a temporary detached worktree at exact
source `eb0f4f780f852dadc093ac217c0fae3dbe3043ce`: matching-revision evidence, **13/13 supporting
sets PASS**, and **13/13 journey acceptances NOT ESTABLISHED**. This derived report did not execute
clients or complete journeys; the temporary worktree was removed.

## Explicit evidence-parser prerequisite — 2026-12-21

Reproduced the no-Python path using a controlled PATH: evidence inspection now reports the exact
missing Python 3 prerequisite instead of calling valid evidence malformed, and ordinary `resume`
without evidence succeeds in the same environment. The continuity regression, syntax, ShellCheck
and candidate-version checks pass. Clean signed source `5ec9e3dcca869e8a8b0356156677ae967915e863`
passed the canonical suite on Darwin-arm64 (**34 passed, 0 failed, 0 skipped**). Private evidence
records `source_state=unchanged`, `outcome=pass`, 34 checks, and SHA-256
`2504ac4d12657f4b934db2986b50c18012375af7e28ce3e4f3b83ee595da29cc`; resume matched the exact
revision and kept acceptance unestablished. The missing-Python behavior is fail-closed for evidence
only and does not add a requirement for ordinary resume. Linux and actual-client acceptance remain
open; evidence remains private.

## AT-13 isolated Codex retry — 2026-12-21

Ran the existing AT-13 harness on branch tip `4bbdcda960a4356ffb506157dd8bdd1addc39b08` with
Codex CLI 0.177.4, a 180-second bound, synthetic baseline
`b5e65cfc4992724f59c7703f1de52e50771efbd0`, and harness digest
`a4109d4cfdfbcca08e662e31a18f09d0263ab8e2`. Isolated invocation requested the client-default
model, `workspace-write`, approval `never`, and shell network disabled. Repeated model-list refresh
failures led to `turn.failed`, exit 1, no final response or completed turn, no fixture changes, and
unknown usage. Result is **INCONCLUSIVE**; effective controls and AT-13 behavior remain unverified.
Event SHA-256 `51438c74393d960307f8b1bc96d087fa5622550027d66748118bc57164d54ce4`. No credentials were
copied or permissions widened; raw traces remain private.

## Client and PR checkpoint — 2026-12-21

Claude Code 2.1.332 is installed but its read-only auth status reports logged out (`authMethod=none`);
no Claude run or authentication change occurred. Draft PR #12 is still open to `main`; at the
observed head `e624f594bfc0292f07dd8c4ea516ed94802f737e` it had no review and no check runs. The most
recent listed CI runs 49835895379 and 49835840913 tested older source
`0e6fce7a6637b8ae0227c940c81c9189817a36ed`, not this candidate. No CI was started. Independent
review, current hosted checks and actual Claude acceptance remain open.

## Handoff refresh after exact-revision suite — 2026-12-21

The branch tip at the start of this documentation refresh was
`5e017fa18819c222242b7b8c986f42171a381572`, a signed documentation commit that records the
preceding source's exact macOS 34/34 result. The tested implementation source is
`2369dc1c52e8637af62312810f3ae4e8b777f7e2`; the report commit itself was not covered by that suite.
The full suite has not been run on Linux, and no supported Linux execution environment is available
in the current host session. Do not mark LD-01 complete or infer cross-platform acceptance from the
macOS result. The workspace was clean and local HEAD matched the separately fetched development
branch before this handoff update.

The exact-source user-journey supporting report also passed all 13 mapped check sets while keeping
all 13 end-to-end journey outcomes `NOT ESTABLISHED`. It consumed the 34/34 evidence without
rerunning tests and is recorded in `development.md`. This does not close LD-05 or establish client
behavior, independent review or owner acceptance.

## Signed source verification and cache audit — 2026-12-21

Reviewed the trusted tag verifier, source preparer, and existing synthetic release-source matrix.
Exact pins and signer identity are checked; the verifier overrides repo-local GPG executable
settings. Cache entries are reauthenticated on reuse and no-replacement published after verified
fetch. The tested-source blobs for the verifier, preparer, and test are unchanged at current HEAD:
`125476b8c54206c9775500ed50f3c03a1d076066`,
`a119d50dd9cd8aacc3ab360a07d92767a801f262`, and
`4896d14222a2b5484c6b42d20c1970119d2bb15d`. The 34/34 canonical run at `5ec9e3d` includes this
test. No additional defect was reproduced; this does not establish native security or client
acceptance, and LD-04 remains open.

## UJ-07 synthetic signed embedded update — 2026-12-21

On synchronized framework source `a4c3bdeecc2a75adad211c80a2846c44299c2b6b`, a disposable Civic
Queue consumer was updated from authenticated synthetic v4.7.0 pins to an authenticated synthetic
v4.8.0 target. `render-starters.sh --check` passed 10/10; the target update-scope check found no
unrelated dirty paths; inspection reported zero decisions. The framework-owned starter and two
managed skills matched the target, and `verify-managed-runtime.sh --smoke yes` passed. The rendered
consumer update commit was `e4122192db42b719a20ffe2621f614f1e9abd878`; Java source and third-party
skill hashes were unchanged. Separate disposable negative cases refused downgrade, a known-base
local edit, unknown-base managed-skill drift and dirty documentation before writes. The consumer
had no build manifest or application test command. Actual-client discovery, effective controls,
signed consumer-commit behavior and independent review remain unverified. Full evidence and precise
source pins are recorded in `development.md`.
UJ-07 is **PARTIAL**, not accepted; resume with the remaining real-client journey work (UJ-02 and
the applicable LD-06 scenarios) when those clients are available.

## UJ-08 synthetic skill addition — 2026-12-21

From the clean UJ-07 synthetic consumer, the optional `documentation-migration` skill was added to
both runtime roots and the exact managed inventory. Target runtime verification passed with smoke
enabled; Java source and the unrelated `vendor-audit` skill remained unchanged. Separate disposable
cases rejected a one-root name collision before creating its peer and rejected a tampered payload
without repairing it. The target renderer produced consumer fixture commit
`6e7e8ade32867986ec5070927ff5feae2c52298b`. Actual client discovery and independent review remain
unverified; UJ-08 is **PARTIAL**. Evidence is recorded in `development.md`.

## UJ-11 synthetic local-only restore — 2026-12-21

Using a private signed synthetic v4.8.0 source and a disposable consumer, the same-release
placement helper staged a single local-only skill, then a signed fixture commit was cloned fresh.
`clarity.sh restore --source` authenticated the recorded source and materialized both absent runtime
copies; a separate helper verification confirmed exact bytes and modes. A wrong tag-object pin and
a unique occupied destination were refused before loss or partial copies. Product source and
third-party skill hashes remained unchanged. This is self-reviewed lifecycle evidence only; live
owner contention, interruption recovery, actual client discovery and independent review remain
open. UJ-11 is **PARTIAL**; exact pins and observations are recorded in `development.md`.

## Linux verification and current handoff — 2026-12-21

The signed source revision `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81` passes the complete local
manifest on both supported OS families: **34/34 Darwin-arm64** and **34/34 Linux-aarch64**, with
zero failures and skips. Revision-bound evidence digests, timestamps, runtime versions and the
initial Linux portability failures/corrections are recorded in `framework/development.md`. Linux
verification used an ephemeral Debian 12 arm64 container and a detached copy of the exact source;
the host checkout was not mounted. The container and test dependencies were disposable. This closes
the full-suite OS verification target for the current candidate only; it does not establish client
behavior or native security acceptance.

The corrected AT-11/AT-13 fixture now declares only `project-driver`, matching the installed
payload. The deterministic preparation regression passes, but AT-10 through AT-13 remain explicitly
unverified as complete real-client scenarios. Codex CLI 0.177.4 reports an active ChatGPT login; a
bounded exact-revision AT-13 attempt against `b1a0a51` still ended before a completed turn after
`workspace routing discovery failed` during model refresh. It changed zero fixture paths and records
unknown usage. Claude Code 2.1.332 was previously observed logged out. No authentication or global
client configuration was changed. Treat this as a startup limitation, not behavior evidence, and
preserve the distinction in any follow-up.

Read-only GitHub status at this handoff refresh showed no open PRs. The five latest observed
successful `Verify framework` runs were on older commits; the latest was run 50713084775 for
`34def014202de60203e9d53b3df77a25c5bc98ba`. No hosted workflow was started. Keep local verification
evidence outside Git and publish only its sanitized digest and revision mapping.

During the source-verification handoff, source `5dfae43` was published first, followed by the
cross-platform evidence commit `b1a0a51` and the AT-13 startup disposition `be34d16`. Before this
handoff refresh, local HEAD and the directly queried GitHub branch tip both matched
`be34d16441e7a6374cc9c2470b1ee42f55aa83a8` with a clean worktree. This handoff refresh records
the historical macOS run 442/443 findings and updates the current plan. That historical update was
published; the current branch and later exact-tip verification are summarized at the top of this
file and in the latest `development.md` record. Do not alter `main`, create a release tag, or infer
release readiness from the green deterministic manifest.
