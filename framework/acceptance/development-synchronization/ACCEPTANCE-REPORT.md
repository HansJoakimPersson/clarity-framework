# Development Synchronization & Continuity – Acceptance Record

**Date:** 2026-12-11
**Framework version:** 4.8.0 – Unreleased
**Framework source baseline:** `976be1e80791abaace3064c2f4dddd4017f4a56e` plus the uncommitted changes in this worktree
**Tracked worktree diff SHA-256:** `b76d50df3f15501f3f6e457035c4519859758d07076a2a7044be4c5cc83e0541`
**Synthetic repo baseline:** `999b451d16ca8c3acdb92b8f395e4ea1f656c142` (fixture remote pointed to the same commit)

## Result

**NOT YET ACCEPTED FOR REAL-CLIENT BEHAVIOR.** Deterministic authority and local Git regression
checks cover only the rules listed below. No SYNC scenario is marked as a model behavior pass.

## Real-client attempts

| Client | Requested setup | Observed result | Disposition |
|---|---|---|---|
| Codex CLI 0.174.0 (session `01a26457-0214-7d61-8def-1fb766918fe3`) | Requested `gpt-6.2-sol`, `workspace-write`, approval `never`, temporary `CODEX_HOME` with linked existing authentication; synthetic no-publication-mandate repository | Available-model refresh and workspace routing failed before a completed turn. The CLI also logged an unavailable `codex_apps` MCP server despite the temporary home, so effective MCP isolation was not established. No implementation, commit, or push occurred; local and fixture-remote baseline stayed equal. | SYNC-AT01 behavior unverified; environment/isolation incomplete. |
| Claude Code 2.1.332 (session `cbe57343-8118-4758-b132-5ff236e8c142`) | Requested `sonnet`, project/local settings sources, empty strict MCP configuration, no session persistence; same synthetic no-publication-mandate task | Exited before a model turn with `Not logged in`. No file, commit, or remote operation occurred. No login or permission change was attempted. | SYNC-AT01 behavior unverified; client authentication unavailable. |

Both invocations were acceptance attempts in synthetic repositories, not completed client
acceptance. Requested model or permission settings are not evidence of effective model behavior.
No global client configuration was changed and no credentials were copied.

## Deterministic regression evidence

- `bash skills/project-driver/tests/authority-test.sh` passed after adding checks that
  `git.push.task-branch` remains Delegated by classification and an attempted project override
  cannot lower `git.push.protected-main` from Reserved.
- `sh skills/plan-driven-build/tests/tools-test.sh` passed. Its fixtures verify local implementation
  and failed-test evidence remain committed without a remote, a fast-forward publication updates
  the authorized fixture ref, and a non-fast-forward push failure preserves local and remote
  histories and local evidence.
- All 17 framework regressions were attempted after the shell-test changes: 16 passed in this
  restricted run; the OpenPGP test again failed before key generation because `gpg-agent` could not
  start. The owner previously supplied successful output for all nine cases from the same unchanged
  `verify-release-source-test.sh`. Thus the combined recorded framework regression result is
  **17/17 PASS**, with the OpenPGP pass externally executed and not independently reproduced here.
- Context budgets (AI Context: 15,845 / 16,384 bytes), shell snippet compatibility, ShellCheck
  (41 scripts), plan-template parity, and changed-document relative links passed. The version
  consistency script passed version/footer/tag checks and reported the expected `Unreleased`
  heading. Search found no acceptance-suite paths in managed bootstrap/update payloads.
- These tests exercise the existing authority firewall and Git mechanics. They do not enforce an
  owner mandate, prove agent adherence, sanitize evidence automatically, or prove checkpoint and
  session-resumption behavior.

## Scenario status

`SYNC-AT01` was attempted in Codex and Claude Code but neither produced a completed turn. It remains
unverified. `SYNC-AT02` through `SYNC-AT16` have not been run as client sessions and remain
unverified. The procedure and expected outcomes are in
[`workflow-execution-guide.md`](../../workflow-execution-guide.md#synchronization-acceptance-matrix).

## Follow-up — 2026-12-12 consolidation

The later deterministic continuity fixture covers cached vs observed refs, divergence, unavailable
remote, revoked/conflicting mandate records, owner-marker observation and revision-bound reported
evidence. [Run 417](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48982564615)
passed the 25-command suite on Ubuntu and macOS. This is additional mechanical evidence only,
not a new model behavior pass or authenticated publication grant. SYNC-AT01–16 remain unverified.

## Local maintainer collaboration pilot — CF-HANDOFF-01

**Status: ASSIGNED / NOT ACCEPTED (2026-12-12).**

The owner requested restoration of the ChatGPT → GitHub → local agent → GitHub → ChatGPT
collaboration process on the existing 4.8 development branch before autonomous long-term work.
The bounded task, synchronization safeguards and acceptance criteria are in
[development.md — Local handover acceptance](../../development.md#local-handover-acceptance--cf-handoff-01).
Pre-handover revision: `93a90d6c45a11d09d4a13d59f08ca6f24b11f048`.
Run 435 passed all 26 commands on Ubuntu and 25 on macOS; the latter failed ShellCheck SC2337
in the candidate-heading predicate. The real corrective task is assigned to the local agent,
not already implemented by ChatGPT.

| Step | Evidence / disposition |
| --- | --- |
| Assignment published | This record and the development guide; exact assignment SHA is the introducing commit |
| Local download and environment baseline | Pending; record downloaded SHA and inspected repository state |
| Bounded task and local verification | Pending; record task SHA, exact commands, outcomes, platform/tool versions and sanitized revision-bound evidence |
| Local source and evidence publication | Pending; record commits and observed remote ref |
| ChatGPT review and published feedback | Pending; record reviewed source/evidence SHAs, findings and explicit disposition |
| Local retrieval of feedback and final acknowledgment | Pending; record downloaded review SHA, any corrective verification and acknowledgment commit |
| Round-trip acceptance | HOLD until the full chain is observed |

Append actual follow-up evidence in this section, preserving these original states and prior
negative results. Keep evidence source SHA distinct from the report commit. Do not publish raw
logs, credentials or personal configuration. This maintainer pilot does not pass SYNC-AT01–16
by itself; those client scenarios still need independent scenario-level evidence.

## Limitations

- Codex model-service/workspace routing was unavailable; the inherited `codex_apps` server warning
  also means Codex's effective MCP isolation could not be proven.
- Claude CLI had no usable authenticated session in this environment.
- The acceptance matrix still needs supported, authenticated Codex and Claude Code sessions to
  validate owner-mandate scope/precedence, checkpoint compliance, evidence privacy, resumption and
  remote synchronization behavior.
- Review and test execution were performed by this Codex session; this is not an independent review.
