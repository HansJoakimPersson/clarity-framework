# Local development plan and completion criteria

**Status refreshed: 2026-12-22.** The current baseline is consolidated 4.8.0 on `main`; the next
development branch is `feature/clarity-lifecycle-and-efficiency`. Version 4.8.0 remains Unreleased.
The prior handoff and detailed historical evidence are preserved in
[the dated plan snapshot](archive/local-development-plan-2026-12-21.md) and
[the dated development guide snapshot](archive/development-guide-2026-12-21.md). Historical
results below describe their recorded source revisions only.

## Current verification baseline

The latest complete macOS suite passed **34/34, 0 failed, 0 skipped** on consolidation source
`5409f9654e8ecaef1bf6340b0707805de323206a` (2026-12-22). Private evidence is
`/private/tmp/clarity-framework-verify-5409f96.json`, SHA-256
`1f034f718811f3ed3ede4f6df0eb2dd7ef2662213ac4e5168b93ccb2b1dea9b0`. It ran from 19:49:58 UTC
to 19:55:25 UTC with unchanged source. This is self-reported local deterministic evidence, not
independent review or client acceptance. The evidence-recording documentation commit is later than
the tested source. No hosted CI was started. The previous complete Linux suite passed
**34/34, 0 failed, 0 skipped** on source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`
(2026-12-21). It does not apply automatically to the consolidation commit. A separate exact-source
Linux attempt on `06acb7e`
reached 28 passed, 5 failed and 1 skipped because the environment lacked jq and ShellCheck; it is
not a Linux pass. See the archived snapshots for full environment details, diagnostics and evidence
digests.

The consolidation has a fresh macOS pass. Repeat the suite on the selected source on Linux with
all required tools before closing LD-01. Do not start hosted CI; the workflow is manual-dispatch
only.

## Open acceptance work

| ID | Priority | Work | Completion evidence |
| --- | --- | --- | --- |
| LD-01 | P0 | Run the canonical suite on the selected consolidation source on macOS and Linux. | Revision-bound evidence for both supported OS families, with all required tools present and no skips. |
| LD-02 | P0 | Recheck lifecycle, benchmark, selector, metadata, evidence-parser and generated-starter boundaries after consolidation. | Targeted positive and negative regressions plus the canonical suite; no defect assumed without reproduction. |
| LD-03 | P0 | Retain cross-platform containment checks and clarify historical CI failures. | Current source checks pass; causes of historical runs 442/443 stay marked unknown unless independently established. |
| LD-04 | P0 | Review authenticated bootstrap, update and restore, inventory ownership, source verification, signature selection and effective controls. | Valid signed fixtures and negative trust, collision, downgrade, missing-source and recovery cases pass. |
| LD-05 | P1 | Complete all 13 end-to-end user journeys with disposable consumers. | Independent review of positive, negative and recovery evidence for every journey. Supporting-check reports alone do not count as journey acceptance. |
| LD-06 | P1 | Complete applicable AT, PW-AT, SYNC-AT and handover scenarios using supported Codex and Claude clients. | Exact client/revision, effective permissions, cross-session acknowledgment and independent review. AT-10–13 remain unverified as complete scenarios. |
| LD-07 | P1 | Measure actual workflow efficiency before broadening adaptive context. | Matched repeated full/adaptive trials, inspected instruction expansion and trace integrity, and independent review. |
| LD-08 | P1 | Complete CLI lifecycle usability across setup, update, inspect, continue, restore and recovery. | Real-client scenarios and safe recovery results on the supported environments. |

## Long-term targets

1. Keep generated project instructions within the existing context budgets while preserving
   required authority and safety rules.
2. Reduce setup, continuation and recovery effort without adding runtime components unless
   measured end-to-end results justify them.
3. Keep every acceptance result bound to exact source, environment and evidence; distinguish
   deterministic support checks from real-client outcomes and independent acceptance.
4. Preserve recoverability, user data and third-party content through interruption, update,
   migration and restore scenarios.
5. Keep the framework methodology-agnostic and usable for solo projects through small teams.

## Development cycle

1. Start from the clean, synchronized authoritative development branch and inspect its mandate,
   exact source and current evidence.
2. Select one bounded user outcome and inspect the relevant implementation and test assertions.
3. Reproduce the issue or establish the missing behavior before changing code. Add a regression
   that encodes the intended rule, not merely the current output.
4. Run relevant checks, then the canonical local suite when required by repository policy.
5. Record the tested source separately from any later documentation-only evidence commit. State
   remaining limits plainly.
6. Keep commits scoped, signed with the configured authorized key where available, and attributed
   with the required AI-assisted trailer. Hosted checks and releases have separate authorization.
