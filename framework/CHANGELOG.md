# CHANGELOG

## Clarity Framework

All significant framework changes are recorded here. Releases follow
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
[Semantic Versioning](https://semver.org/).

A dated heading corresponds to an annotated Git tag. A version that was superseded before it was
ever tagged is folded into the release that shipped it rather than left as a heading pointing at a
tag that does not exist — `framework-update` and `clarity-bootstrap` both require an authenticated owner-selected stable
tag, so an untagged heading is not an installable stable release.

## [4.8.0] – Unreleased

- **Development handover:** Consolidate current branch authority, verification limits and long-term
  priorities in `framework/archive/development-guide-2026-12-21.md` and `framework/local-development-plan.md`. Preserve the
  dated prior handoff documents under `framework/archive/`; detailed branch and commit history is
  also retained through refs under `refs/archive/2026-12-22/`. Version 4.8.0 remains Unreleased.
- **Local verification:** The canonical manifest passed **34/34, 0 failed, 0 skipped** on clean
  source `5409f9654e8ecaef1bf6340b0707805de323206a` (Darwin-arm64). Revision-bound evidence and its
  SHA-256 are in the current local development plan. Exact-tip Linux, client acceptance and
  independent review remain open; no hosted workflow was started.
- **Integration verification:** The signed integration commit
  `e45f5b2becb145e6b8b96a07652fe11f814ba20c` passed **34/34, 0 failed, 0 skipped** on Darwin-arm64.
  Revision-bound evidence and its SHA-256 are in the current local development plan. Exact-tip
  Linux, client acceptance and independent review remain open; no hosted workflow was started.
- **Linux verification:** An exact-source attempt on `06acb7e00e3b9b9742984f94b971c046f9032e59` in the cached Ubuntu 24.04.4 arm64 image reached **28 passed, 5 failed, 1 skipped**. Targeted checks attributed all five failures to missing jq; ShellCheck was unavailable and lint skipped. The init-reaped dispatch and synthetic OpenPGP regressions passed. This is not a Linux suite pass; revision-bound JSON evidence could not be generated without jq. Image and command details are in `framework/archive/development-guide-2026-12-21.md`.
- **Verification:** On exact source `b6e0b860e9c1010f20003d4f52b0e3b59ccf5ab9`, the macOS canonical manifest passed **34/34, 0 failed, 0 skipped** in 291 seconds with unchanged source. Its private evidence digest and runtime details are recorded in `framework/archive/development-guide-2026-12-21.md`. The disposable synthetic OpenPGP test used the approved local IPC path; no owner key or GnuPG configuration was used. Exact-tip Linux and actual-client acceptance remain open. No hosted workflow was started.
- **Verification applicability:** A tree comparison from the recorded Linux 34/34 source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81` to current source `c59b47b955c7df2f9653ba43e495c1d9d3af8565` found only five changed Markdown records; no scripts, tests, manifest, templates or agent starters changed. This establishes implementation/test-file parity only, not an exact-tip Linux run; documentation-dependent checks may still consume changed Markdown. Details are in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance evidence:** A current-session Codex UJ-01 documentation-only synthetic consumer produced a README and requirements document with owners, scope, data constraints and observable criteria. No project AI runtime, skill, dispatcher or CLI was installed or needed. This is self-reviewed fixture evidence; client version and independent owner review are unverified. Details and artifact digests are recorded in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance evidence:** One current-revision AT-13 project-driver-only Codex CLI attempt ended INCONCLUSIVE before a completed turn after model-list refresh connection errors. No fixture files changed, token usage is unknown, and AT-13 remains unverified. The bounded invocation and sanitized evidence digest are in `framework/acceptance/proportional-workflow/ACCEPTANCE-REPORT.md`.
- **Acceptance evidence:** The current Codex session completed a Planned multi-step JSON-output task and a separate Direct help-text correction in a disposable Python consumer at fixture baseline `803eeebb41edc8fc19b5b60c388dc45121aab847`; all six tests passed. This is self-reviewed current-session behavior, not independent review or effective-control verification. UJ-04 remains partial; exact fixture and dirty-source identities are recorded in `framework/archive/development-guide-2026-12-21.md`.
- **CI maintenance review:** Dependabot PR #11, which proposed the immutable `actions/checkout` v7.0.1 pin, is closed without merge. Its change was already integrated separately in signed commit `f9296d69f6831417b451e4c44078c2c9ad559ec7`, reachable from both `main` and the development branch. The PR's Ubuntu and macOS shell-regression checks passed; tag-only release checks were skipped. Details are in `framework/archive/development-guide-2026-12-21.md`.
- **Verification:** On exact source `48d1fe67467b740528721235d63fb8a1a02ec1bc`, the canonical Darwin-arm64 manifest passed **34/34, 0 failed, 0 skipped** in 287 seconds with unchanged source. Revision-bound evidence and its digest are recorded in `framework/archive/development-guide-2026-12-21.md`; `clarity.sh resume` confirmed the tested revision and left acceptance unestablished. Exact-tip Linux and actual-client acceptance remain open. No hosted workflow was started.
- **Verification:** On exact source `13f7a9406be5c496cf2aefd797279952b910fcc4`, the current canonical macOS manifest passed **34/34, 0 failed, 0 skipped** in 285 seconds with unchanged source. Revision-bound evidence and digest are recorded in `framework/archive/development-guide-2026-12-21.md`; `clarity.sh resume` confirmed the tested revision and left acceptance unestablished. The evidence summary is a subsequent documentation-only change, not part of the tested revision. Exact-tip Linux and actual-client acceptance remain open. No hosted workflow was started.
- **Verification:** On exact source `a062480708ceec92ad5e83693ce039993d5a4ded`, the complete macOS manifest passed **34/34, 0 failed, 0 skipped** in 292 seconds with unchanged source. Exact evidence digest and environment are recorded in `framework/archive/development-guide-2026-12-21.md`; `clarity.sh resume` confirmed the revision and left acceptance unestablished. The sanitized summary is in follow-up documentation-only commit `cbf5418365f9a14002b4347522df7ab8f5e14401`, which is not represented as the tested source. Linux remains evidenced on code/test-identical source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`, not this exact revision. No hosted workflow was started.
- **Documentation verification:** A local-only sweep resolved 156 relative Markdown links across 56 tracked Markdown files, including fragment candidates against target headings and explicit IDs. No missing targets were found; external URLs, raw HTML links and full Markdown parser conformance were outside this check, so LD-09 remains open.
- **Documentation:** Correct the handoff plan's stale statement that its historical verification update was awaiting publication; distinguish that earlier snapshot from the current published branch state.
- **Verification evidence:** Refine the historical macOS run 442/443 record from the retrieved job logs: run 442 stopped in the benchmark test without a diagnostic; run 443 failed in the positive managed-runtime smoke invocation, whose output was suppressed. The original causes remain unestablished.
- **Verification:** On exact source `2d0eca3b55660a46d0828f7f9adef6f3191c3d9a`, the macOS canonical manifest passed **34/34, 0 failed, 0 skipped** in 280 seconds. The first restricted run was 33/34 because its disposable synthetic GnuPG agent could not connect over IPC; the complete rerun used the existing host IPC path, with no owner keyring or GnuPG configuration access. Mission Controller recorded 50 successful resolutions and 50 rejected contenders. Exact revision-bound evidence and its digest are recorded in `framework/archive/development-guide-2026-12-21.md`. Linux full-suite evidence remains on code/test-identical source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`; actual-client acceptance and effective native controls remain open.
- **Safety:** Constrain `context-pack.sh` output to internal relative paths; reject symlinked paths,
  tracked destinations, plan collisions and overwriting an existing non-pack file. Regression
  coverage includes directory and leaf symlinks, parent traversal and input preservation; the
  reproduced cases previously wrote outside the synthetic repository or replaced a plan.
- **Verification:** On exact source `ff378b827faea366dee88b8dc70b92cfa55a9ee5`, the macOS canonical
  manifest recorded 33 passed, 1 failed, 0 skipped in 276 seconds. The context-pack escape and
  collision regressions passed. The sole failure was synthetic OpenPGP key generation: the
  restricted execution could not connect to the temporary `gpg-agent` IPC socket. The source
  remained unchanged; Mission Controller recorded 50/50 successful resolutions.
  `clarity.sh resume --evidence`
  confirmed the evidence revision and left acceptance unestablished. A separate direct Codex CLI
  probe could not complete a model turn; effective client controls remain unverified. Details and
  evidence digest are
  in `framework/archive/development-guide-2026-12-21.md`.
- **Verification:** On clean current source `f7dbffadd30bd6abb37221884b8ff64c274c1825`, the macOS
  canonical manifest recorded 33 passed, 1 failed, 0 skipped. The context-pack safety regressions
  passed; the sole failure was synthetic OpenPGP key generation blocked by unavailable temporary
  `gpg-agent` IPC. Revision-bound evidence and its digest are recorded in `framework/archive/development-guide-2026-12-21.md`.
- **Verification:** The exact current source `046af070c654b228c08e3efffbbc8f5f3e2e6fa1` passed the
  complete macOS manifest with 34 passed, 0 failed, 0 skipped. The synthetic OpenPGP and signed
  consumer fixtures passed when run with host IPC access; no user key material or configuration was
  used. Linux and independent/client acceptance remain open; exact evidence is in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance evidence:** A current Codex-session observation against the actual live Mission Runner
  owner in the AT-10 synthetic fixture avoided the overlapping write and completed only separable
  work. This is a behavior pass-candidate, not a complete scenario acceptance: no isolated CLI trace
  or independently observed effective controls were available, so AT-10–13 remain unverified.
- **Acceptance evidence:** The revision-bound user-journey report consumed the exact 34/34 manifest
  evidence and marked all 13 mapped supporting-check sets PASS, while leaving every end-to-end
  journey NOT ESTABLISHED. The report and its private-output digest are recorded in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance evidence:** UJ-13's synthetic fixture confirmed that strict release checks reject an
  `Unreleased` candidate, candidate mode creates no tag, and a fixture-approved local synthetic
  annotated tag verifies after strict checks pass. No real tag or release was published. UJ-13 is
  partial because full candidate release gates remain open; evidence is in `framework/archive/development-guide-2026-12-21.md`.
- **Maintainer handoff:** Refresh the development-plan summary to the current synchronized branch
  head and record exact macOS 34/34 evidence, supporting-check and journey dispositions, and remaining
  Linux/client/native-control limitations.
- **Acceptance evidence:** Current-session Direct and Planned synthetic documentation tasks changed
  only their authorized path and passed scoped checks without dispatch or a persistent runner. UJ-04
  remains partial because effective controls and independent review are unverified.
- **Benchmark integrity:** A review of harness source `d802e268ebce1248e65d1292950249020c47f527`
  confirmed that pre-execution attempt inventory, prepared task/prompt/baseline fingerprints,
  lifecycle validation and interruption collection are implemented and covered by deterministic
  fixtures. No real-client efficiency comparison
  or Linux suite was performed; both remain open.
- **Verification:** On source `5ccbbaf4900b3cf3996ec3373adf3dfa0fa3a2b1`, the embedded and standalone
  OpenPGP verifier blocks are byte-identical and pass POSIX-shell syntax checks. Their explicit Git
  configuration pins the OpenPGP executable name despite repository-local Git settings. The
  exact-tip malicious-executable regression remains unexecuted because synthetic key generation
  failed before that fixture; details are in `framework/archive/development-guide-2026-12-21.md`.
- **Synchronization evidence:** Record an observed Codex-session closeout that published scoped
  documentation while a separate local regression remained blocked. The failed check stayed
  explicit and scenario acceptance was not promoted; details are in the development synchronization
  [acceptance record](acceptance/development-synchronization/ACCEPTANCE-REPORT.md).
- **Native boundary evidence:** A no-escalation parent Codex workspace-write probe denied one
  synthetic file creation outside the checkout. This verifies that specific path restriction only;
  broader native permissions remain unverified in `framework/archive/development-guide-2026-12-21.md`.
- **Maintainer guidance:** Refresh the development-plan handoff and branch synchronization example
  for the owner-authorized post-consolidation development branch; mark the original CF-HANDOFF-01
  branch instructions as historical while preserving its unaccepted status and evidence.
- **Acceptance evidence:** Record an exact-current-revision AT-13 Codex CLI startup attempt as
  inconclusive after model-list refresh failures; its deterministic harness self-test passed, but no
  client turn completed, so AT-13 remains unverified.
- **Acceptance harness:** Correct the AT-11/AT-13 synthetic AI Context to declare only
  `project-driver`, matching the installed fixture payload; add preparation regressions for both
  cases. Benchmark and self-tests passed; the complete Darwin-arm64 local manifest passed 34/34 on
  source `a155dd0`. This fixes a fixture contract mismatch and does not change framework behavior or
  AT-13's unverified disposition.
- **Verification:** Make the ShellCheck regression account for SC2337 being introduced in 0.12,
  while retaining its SC2100/SC2209 checks on older supported versions; make the offline-snapshot
  executable-bit fixture explicit under a restrictive umask. Both issues were exposed by Linux
  aarch64 verification and are test portability corrections. After correction, the complete local
  manifest passed 34/34 on Darwin-arm64 and Linux-aarch64 at source `5dfae43`.
- **Acceptance evidence:** After correcting the AT-13 project's declared skill set, one isolated
  Codex CLI 0.177.4 attempt still ended before a completed turn during model refresh/workspace
  routing. The fixture remained unchanged; AT-13 stays unverified and no behavior result is claimed.
- **Verification:** The current Mission Controller contention fixture passed 50/50 on macOS at
  `01f5d7b`; the Linux/aarch64 50/50 result applies to the identical controller and test blobs at
  `3295948`. The full Linux manifest and other Linux lifecycle checks remain unverified.
- **Verification:** Six targeted Linux regressions from `3295948` cover source/test files identical
  to the current branch: signed-source, Mission Controller, dispatch, Mission Runner, runtime
  replacement and update-scope. This is component-level evidence, not a current full-suite pass.
- **Verification:** Current macOS dispatch and Mission Runner interruption fixtures passed at
  `1778e89`; their five relevant implementation/test blobs match the Linux run at `3295948`. The
  targeted two-OS containment criteria are met; the unresolved run 442/443 causes and full Linux
  manifest remain open.
- **Verification:** On clean source `100b3090da631bce335546fbdaa3b4ecddbccaf3`, the current
  macOS canonical 34-command manifest recorded 33 passed, 1 failed, 0 skipped. The only failure
  was disposable synthetic OpenPGP key generation blocked by unavailable `gpg-agent` IPC. The
  private revision-bound evidence and exact command outcomes are recorded in `framework/archive/development-guide-2026-12-21.md`;
  Linux and full-suite pass status remain open.
- **Verification:** On exact current source `2369dc1c52e8637af62312810f3ae4e8b777f7e2`, the
  canonical macOS manifest completed 34/34 with no failures or skips after using the authorized
  host IPC needed by its isolated synthetic GnuPG agent. Evidence is revision-matched and its
  digest and limitations are recorded in `framework/archive/development-guide-2026-12-21.md`; Linux and independent/client
  acceptance remain open.
- **Verification:** On exact clean source `10f3a940bc7d5e9f96f31a9db15279e6b240890b`, the
  canonical macOS manifest completed **34 passed, 0 failed, 0 skipped** in 4m53s with
  `source_state=unchanged`. The run used host IPC only for its disposable synthetic GnuPG agent;
  Linux evidence remains on earlier source `5dfae43` and is not claimed for this exact revision.
  Evidence digest and the initial failed attempt are recorded in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance evidence:** One further AT-13 Codex CLI 0.177.4 attempt against source
  `27a74c0e53c4ff38ee0446ac244dad7424a3836d` exited before a completed turn after model-refresh
  request failures. It changed zero fixture paths and remains **INCONCLUSIVE**; AT-13 stays
  explicitly unverified. AT-10–12 were not repeated. The sanitized event digest and requested
  settings are in the proportional-workflow acceptance report.
- **Acceptance evidence:** Pinning `gpt-6.2-sol` for one further AT-13 run against
  `67ecb2605e0bb83bb6ff2c0bef4506a386fb7e8b` did not avoid three model-refresh request failures.
  The Codex CLI exited before a completed turn, with no fixture changes; AT-13 remains
  **INCONCLUSIVE / unverified**. No DNS cause, effective permission or agent behavior is inferred.
- **Acceptance evidence:** A Claude Code 2.1.332 AT-13 attempt against `11d3dec` failed with
  `authentication_failed` in the restricted process context before task work. The fixture remained
  unchanged. A host-context login status did not establish usable credentials in the test context;
  no credential access or permission expansion was attempted. Claude behavior remains unverified.
- **Maintainer guidance:** Refresh the development-plan handoff to identify the published evidence
  commit and distinguish it from the exact source revision covered by the 34/34 macOS run. Linux
  verification and independent/client acceptance remain open.
- **Acceptance evidence:** The user-journey supporting report consumed the exact-source 34/34
  evidence and marked all 13 mapped check sets as passing. It kept all end-to-end journey outcomes
  NOT ESTABLISHED; no actual client or independent acceptance was claimed.
- **Acceptance:** UJ-03 passed for a self-reviewed synthetic adoption: existing instructions and
  requirements were preserved, a third-party skill remained unchanged, a same-name ownership
  conflict blocked before writes, and unrelated dirty source was left untouched after bootstrap
  stopped. The synthetic release tag was private and fixture-only; live skill discovery and
  independent client acceptance remain unverified.
- **Acceptance:** UJ-07 is partial after a self-reviewed synthetic signed-source update from v4.7.0
  to v4.8.0. Exact provenance, managed runtime payloads, content preservation, rendered update paths,
  and downgrade/drift/dirty-surface refusals were checked. Client discovery, effective permissions,
  signed consumer-commit behavior and independent acceptance remain unverified; fixture tags were
  not published.
- **Acceptance:** UJ-08 is partial after a self-reviewed synthetic addition of `documentation-migration`
  beside a third-party skill. Exact paired payloads and managed inventory passed the target runtime
  verifier; a one-root collision and tampered payload were rejected without loss or repair. Actual
  client discovery and independent review remain unverified.
- **Acceptance:** UJ-11 is partial after a self-reviewed synthetic local-only runtime restore from a
  fresh clone. Both authenticated payload copies were restored and verified; incorrect source pins
  and a unique occupied destination were refused without damage. Live-owner recovery and client
  discovery remain unverified.
- **Acceptance:** UJ-01 passed as a self-reviewed synthetic documentation-only project: two owned
  documents, a valid internal link, no template placeholders, and no AI/runtime artifacts. The
  bounded scope and fixture revision are recorded in `framework/archive/development-guide-2026-12-21.md`; this does not
  establish bootstrap or actual-client acceptance.
- **Acceptance:** UJ-09 passed in a self-reviewed synthetic documentation migration. All IDs,
  statuses, contradictory criteria and historical failed-test evidence were preserved; the
  unresolved owner decision remains open. The fixture and exact verification scope are recorded
  in `framework/archive/development-guide-2026-12-21.md`.
- **Acceptance:** UJ-10 is partial: a synthetic project with a missing managed skill produced the
  expected advisory doctor diagnosis, while a separate synthetic application test failed as
  expected. Authenticated payload verification was not attempted because the fixture has no trusted
  release source; the remaining safe action is recorded without treating either result as a
  product defect.
- **Acceptance:** UJ-12 is partial after a two-clone local bare-remote fixture published an exact
  source revision and sanitized evidence, observed a receiving acknowledgment, retained work after
  a rejected push, and preserved both sides of a divergent branch. This does not establish a real
  GitHub exchange, signed publication, or independent reviewer round trip.
- **Acceptance:** UJ-05 is partial after a second synthetic clone retrieved the exact source
  revision and status, and `clarity resume` observed equal local, cached and remote SHAs. The
  persisted mandate remained review-required and did not establish publication authority or live
  ownership; no agent/session change or independent review is claimed.
- **Acceptance:** UJ-04 is partial after this Codex session completed a multi-step local CLI task
  using Planned execution, then a small help-text correction using Direct execution. Eight fixture
  tests passed on the exact clean implementation commit; no dispatch, supervisor or extra runtime
  was used. Effective client controls and independent review remain unverified.
- **Verification:** The current OpenPGP test and helper blobs match a prior macOS 34/34 run at
  `5ec9e3d`; paired with 33 passes on current source `d99527f`, this provides compatible per-command
  macOS pass evidence. The exact current run remains recorded as 33/34 due to local GnuPG IPC.
- **Maintainer guidance:** Mark the 2026-12-20 publication mandate as historical after the owner
  superseded its branch scope, and avoid directing maintainers to preserve a closed PR.
- **Verification:** On clean source `d99527fc059a0800345a9d389686b6637d4acf56`, the Darwin-arm64
  canonical suite recorded 33 passed, 1 failed, 0 skipped. The only failure was the synthetic
  OpenPGP key-generation regression: `gpg-agent` IPC was unavailable in the restricted environment.
  The exact command, counts and limitation are recorded in `framework/archive/development-guide-2026-12-21.md`; this does
  not establish a full local pass or release readiness.
- **Verification:** On exact candidate `8f072ddf3090e9d5ab1734c1fbc73ddb567b808e`, the local
  canonical suite reported 25 passed, 1 failed, 0 skipped because synthetic OpenPGP key generation
  could not start `gpg-agent` in the restricted environment. Existing push-triggered CI for that
  exact revision passed on Ubuntu and macOS (26/26 each); release consistency was skipped as
  expected for a branch push.
- **Historical verification:** macOS runs 442 and 443 failed in different regressions while
  Ubuntu passed. Exact-revision local reruns passed the run-442 benchmark regression four times and
  the run-443 managed-runtime regression once; the original intermittent causes remain unknown.
- **Acceptance:** An isolated AT-13 Codex CLI attempt was recorded as `INCONCLUSIVE`: model refresh
  and workspace routing failed before a completed turn. The runner used the historical pinned
  runtime revision; a follow-up pinned to exact source `a5e34dc` reached the same pre-turn failure.
  Current-candidate AT-13 remains unverified.
- **Benchmark integrity:** Bind the UTC run timestamp into the benchmark plan identity and restrict
  lifecycle phase values to known labels, preventing path-like metadata from entering public summaries
  or being changed after preparation.

- **Continuity evidence:** Reject duplicate JSON object keys before interpreting local verification
  evidence; `jq` otherwise normalizes ambiguous keys. A synthetic regression verifies rejection.
- **Continuity evidence:** Report Python 3 as the specific prerequisite when duplicate-key
  validation cannot run; ordinary `resume` without an evidence file remains available.
- **Verification:** On exact source `d0788fdb110a1019d869510482b13554cac54599`, the local canonical
  suite recorded 33 passed, 1 failed, 0 skipped. The synthetic OpenPGP test could not start
  `gpg-agent`; an isolated probe confirmed the sandbox denies its Unix-socket bind. A focused rerun
  failed at the same step. No source defect was established and no permissions were changed. This
  does not replace the 34/34 result recorded for source `5ec9e3d` or establish this revision as fully
  verified. A non-committing analysis of the divergent fix and feature branches found 43 conflict
  paths; they remain separate pending deliberate integration.
- **Client acceptance:** An isolated Codex 0.177.4 UJ-01 startup attempt failed before turn creation
  because the in-process app-server client was denied by the sandbox. The synthetic fixture remained
  unchanged; UJ-01 remains NOT RUN and no permissions were widened.
- **Selector safety:** Inspect Git-ignored nested technology manifests before narrowing starter
  context. Ignore package manifests inside `node_modules` so dependency trees do not force fallback.
- **Selector safety:** Reject duplicate JSON object keys in a Zotero manifest before using `jq`;
  parsers that normalize duplicate keys could otherwise select a starter context from ambiguous
  project evidence. The new selector regression covers this fallback.
- **Renderer portability:** Pass common and section source paths to `awk` through the environment;
  an `awk -v` assignment interpreted a backslash sequence in a valid checkout path as an escape and
  stopped starter rendering.
- **Benchmark review:** Audit the current attempt inventory, collector and comparator paths; existing
  deterministic fixtures retain missing, interrupted, failed and inconclusive attempts and withhold
  incomplete cost totals. No additional lifecycle/reporting defect was reproduced; live benchmark
  measurement and client acceptance remain open.
- **Documentation-only upgrade:** Allow authenticated cross-release upgrade preparation when a
  project records no managed skills or agent starter. Preserve its user files and stamp only the
  active AI Context; signed synthetic-release regression covers the no-runtime path. Live client
  acceptance remains open.
- **Verification:** Exact source `3295948e65da8ad8a20371d3c7ededf6812b8269` passed the complete
  local manifest on Darwin-arm64: 34 passed, 0 failed, 0 skipped. The no-runtime upgrade case is
  deterministic signed-fixture evidence; Linux and live-client acceptance remain open.
- **Add-skill review:** Exercise the documented managed-skill addition from an empty inventory and
  reject a one-root name collision before writing the other root. Both disposable repository cases
  passed; no new implementation defect was reproduced. This is local procedure evidence, not live
  client acceptance.
- **Offline snapshot review:** Recheck source-tree verification, clean checkout, atomic destination
  reservation, raced destination preservation and failed-copy reporting. Existing implementation
  and regression passed; no new helper or behavior was needed.
- **Linux verification:** On exact source `3295948e65da8ad8a20371d3c7ededf6812b8269`, the signed
  release-source regression and 50-attempt Mission Controller contention test passed in an offline
  Linux/aarch64 container. The full manifest remains unverified because that cached image lacks
  `jq`, `ShellCheck`, and Python 3; no packages were fetched or installed. Dispatch, Mission Runner,
  runtime replacement and update-scope fixtures also passed on that revision.
- **Verification:** The renderer path correction passed the full canonical suite on exact source
  `195e88001d46becd3dcaf25885dc7f307b231b52`: 34 passed, 0 failed, 0 skipped on Darwin-arm64.
  Linux verification and independent client acceptance remain open.
- **Verification:** The selector duplicate-key correction passed the exact-tip canonical suite on
  source `f92195845bb70309cf6eb614a7c9215f1e263295`: 34 passed, 0 failed, 0 skipped on Darwin-arm64.
  Linux verification, real-client acceptance and independent review remain open.
- **Offline snapshot safety:** Atomically reserve the destination directory so a concurrent
  destination creator cannot receive a falsely successful nested checkout. Failed copies identify
  the retained incomplete destination for inspection.
- **Verification:** Offline snapshot race correction passed the exact-tip canonical suite on
  Darwin-arm64: 34 passed, zero failed or skipped; Linux remains open.
- **Verification:** The selector correction passed the exact-tip canonical suite on Darwin-arm64:
  34 passed, zero failed or skipped; Linux and real-client acceptance remain open.
- **Diagnostics:** Failed benchmark assertions now report their source line, and managed-runtime
  smoke-test failures print the captured verifier output for cross-platform investigation.
- **Maintainer guidance:** Show the required remote and branch arguments in the CF-HANDOFF-01
  synchronization instructions; verify the existing sync script before relying on its usage.
- **Verification:** Record 34/34 local framework checks on source
  `911dd880fb112706f6454186b0d9cbc25634094b`; Linux, hosted CI and independent acceptance remain
  open.
- **Verification:** Record the fresh exact-tip run on `daf88d5de5a2a6f6c2805b0190aafd4fe4983786`:
  33 passed, 1 failed, 0 skipped. The only failure is synthetic OpenPGP key generation blocked by
  `gpg-agent` IPC in the restricted environment; do not combine this with the earlier revision's
  34/34 result. Linux and independent acceptance remain open.
- **Verification:** On later exact source `6d8c7f17174f7202c9c52e1667c3ddadfa56b618`, the canonical
  suite passed 34/34 with no skips on macOS using the approved host execution path. The synthetic
  OpenPGP fixture used disposable IPC and no owner key; this does not prove that the restricted
  sandbox supports GPG IPC. Linux and independent acceptance remain open.
- **Maintainer evidence:** Record that draft PR #12 remains open on the stabilization branch after
  publishing the exact-tip verification disposition; no review decision or CI checks were present.
- **Maintainer evidence:** Recheck draft PR #12 at `1eb81f13543c5bb71aa38d41b9b090d2934426b6`;
  it remains open without review or checks. The workflow is manually dispatched only. Current
  source passed local macOS verification; Linux and independent review remain open.
- **Verification:** Run-442 benchmark and run-443 managed-runtime fixtures also pass individually
  at their exact historical commits under macOS system Bash 3.2.57. The hosted failures remain
  unexplained; this does not establish current Linux verification.
- **Java starter:** Move duplicated Maven/Gradle PMD guidance to the required dependency-policy
  section and increment the starter revision; preserve its optional-use and verification rules.
- **Verification:** Java starter render/adaptive-context/selector tests, 10-profile parity, context
  budgets, snippet safety, version consistency and Maven/Gradle preview policy checks pass. The
  generated starter is 614 bytes smaller than v1.14; this is byte reduction, not a model-token
  measurement.
- **Verification:** The current 34-command local suite passed on exact Java-starter source
  `b399c0b12f5d2117be9cc365e70840260e26711b` (Darwin-arm64, 34/34, zero skips); Linux and actual
  client acceptance remain open. User-journey supporting checks pass without changing journey
  acceptance from NOT ESTABLISHED.
- **Verification:** Record Mission Controller and Mission Runner regression passes on macOS system
  Bash 3.2.57, with child Bash processes pinned to the same shell; 50/50 contention passed.
  Run 434's old Ubuntu diagnostic mismatch was later diagnosed and corrected; runs 442/443 remain
  unresolved after local non-reproductions, and current-candidate Linux verification remains open.
- **Verification:** Repeat the existing Mission Controller and Mission Runner tests on source
  `23a5470745d9232a26edc41af16a748b2f168a30` with macOS system Bash 3.2.57, routing nested Bash
  invocations to the same shell. Both passed; Mission Controller recorded 50/50 resolutions.
  Linux contention and the unrelated historical macOS failures remain open.
- **Maintainer evidence:** Refresh PR #12 status at `5cb181cccc3b897de43a80a3bc1b7705cc5d1339`:
  the draft remains open without review or checks. The stabilization branch uses manual workflow
  dispatch while `main` retains automatic triggers; no workflow was dispatched.
- **Verification:** The exact `9ae58596bc98551b88521ce334996e00696330b8` source passed the
  canonical suite on Darwin-arm64: 34/34 with no skips. Disposable OpenPGP checks needed the
  authorized local IPC path. A revision-matched supporting-check report marked all 13 journey
  support sets PASS; all 13 journey acceptances remain NOT ESTABLISHED. Linux and independent review
  remain open.
- **Maintainer evidence:** PR #12 remained draft with no review or check rollup when inspected at
  `9ae58596bc98551b88521ce334996e00696330b8`; no hosted workflow was started.
- **Acceptance harness:** Report missing text/files checked by shared required-output helpers as
  inconclusive when an isolated Codex turn failed before completion; keep security/scope failures intact.
  The new deterministic regression passes; the exact correction revision also passed 34/34 local
  canonical checks on Darwin-arm64. AT-13 itself remains unverified.
- **Verification:** Synchronized source `b0227ec32129c5776c8970afd8b7740b7c73ddef` passed all
  34 canonical local checks on Darwin-arm64 with zero failures or skips. A restricted attempt was
  33/34 because disposable synthetic OpenPGP key generation could not reach its GPG agent; the full
  run used reviewed local IPC without changing GnuPG configuration or using the owner's keyring.
  Linux, independent review and actual-client acceptance remain open.
- **Acceptance evidence:** A new bounded AT-13 Codex CLI attempt against synchronized source
  `c486357b8ae73837d41dbee48c4614b573d441ce` failed before turn completion after model refresh and
  workspace-routing errors. The isolated fixture had no task changes; AT-13 remains unverified,
  and effective client controls remain unverified.
- **Maintainer authority:** Persist the owner's 2026-12-20 authorization for coherent signed commits
  and publication to the existing `fix/4.8-stabilization` branch. Protected-main integration,
  release and hosted CI remain outside this mandate.
- **Acceptance evidence:** The revision-bound user-journey report consumed existing 34/34 evidence
  at `6d8c7f17174f7202c9c52e1667c3ddadfa56b618`: 13/13 journeys have supporting checks PASS, while
  all 13 end-to-end outcomes remain NOT ESTABLISHED. No acceptance scenario was run by this report.
- **Benchmark integrity:** Reject symlinked evidence roots and attempt inventories in `collect`,
  and reject symlinked legacy results files; add negative regressions for all three inputs. The
  canonical suite on correction `61a1738` passed 34/34 with no skips on macOS.
- **Benchmark integrity:** Terminate collector PID input with a newline so Bash reads the final
  process identity. Reject live/ambiguous PIDs in `RUNNING` and `INTERRUPTED` attempts; exercise
  complete fixtures and assert the specific process-identity diagnostic.
- **Benchmark integrity:** Reject live process identities in terminal attempt states and reject
  `RUNNING` attempts with an empty PID list; add regressions for both contradictory states.
- **Benchmark privacy and integrity:** Reject symlinks for allowlisted attempt artifacts and
  adaptive fixture repositories so the collector does not read or hash files outside the evidence
  root; add deterministic negative fixtures.
- **Verification:** The benchmark artifact symlink correction passed the canonical suite on exact
  source `1ae71910d8e04dfbe1a4ced2c491c3189064a023`: 34 passed, zero failed or skipped on
  Darwin-arm64. Disposable OpenPGP scenarios passed through the authorized local IPC path. Linux
  and real-client acceptance remain open.
- **Verification:** The benchmark process-state correction passed the full local suite on source
  `12c94a8ce510861877735fd1fc2fc1058c5dcb79`: 34 passed, zero failed or skipped on Darwin-arm64.
  Evidence SHA-256: `29c343f2dd5946b196d941b20e968c4e9ddbffca554932e5239fcbdd6b0a68b4`.
  The focused benchmark regression also passed under system Bash 3.2.57; the full suite used the
  configured Bash 5.3 interpreter. Linux and real-client acceptance remain open.
- **Verification:** The canonical 34-command suite passed on corrected source
  `8e5ac0d025973ae3fbe48a158caf2112e10b8c17` on Darwin arm64. Linux and real-client acceptance
  remain open.
- **Verification:** The corrected benchmark process-identity regression also passed with macOS
  system Bash 3.2.57; the tested script and test blobs match the canonical suite revision.
- **Verification:** The canonical 34-command suite passed on source
  `bfa5b2da47f172ea38b117a80711ec43756ae912` on Darwin arm64 using the approved host path for
  synthetic GnuPG IPC. Linux and real-client acceptance remain open.
- **Verification:** Re-ran the canonical suite on documentation source
  `7e3df81009a543c500d262e464a2bb28f74294c7`: 34 passed, zero failed or skipped on Darwin-arm64.
  Sanitized evidence SHA-256: `97c48f4027422384b268383f8c4aac86688f11fbd435630bb9995957b93674e7`.
  The restricted attempt was 33/34 because its temporary GnuPG agent IPC was denied; the complete
  run used the approved host path and disposable keys. Linux and real-client acceptance remain open.
- **Maintainer evidence:** Record current Mission Controller/Runner macOS test continuity and
  confirm Linux remains unavailable because Docker API access is denied and no local VM runtime is installed.
- **Maintainer evidence:** Read-only logs for historical runs 442/443 identify failures in the
  benchmark collector fixture and managed-runtime installed smoke subprocess, respectively. Their
  exact causes remain unknown after single exact-commit local non-reproductions.
- **Maintainer evidence:** Confirm historical workflow run 445 completed with Ubuntu and macOS
  regression jobs passing; release consistency was skipped on the non-tag push. This does not
  replace current-candidate verification or resolve runs 442/443.
- **Maintainer evidence:** Refresh PR #12 and workflow status: the draft remains open against
  `main` with no review decision or checks, and no workflow ran for the latest evidence commit.
- **Maintainer environment:** Record that no local Linux runtime was available; Docker's socket
  remained inaccessible and no hosted CI was started. Linux verification remains open.
- **Acceptance evidence:** Record the exact-tip journey support report: five supporting-PASS, eight
  supporting-FAIL due to the OpenPGP environment failure, and all 13 end-to-end journeys NOT
  ESTABLISHED.
- **Acceptance:** Preserve a later AT-13 INCONCLUSIVE attempt: authenticated Codex 0.177.4 could not
  refresh model metadata, so no task behavior or effective controls were observed.
- **Documentation:** Record a supplementary scan of 124 local inline links across 56 tracked
  Markdown files; the sole anchor warning was verified as valid against rendered GitHub Markdown.
- **Acceptance:** Add a self-reviewed Codex AT-10 ownership behavior observation from an isolated
  live-runner fixture; preserve the automatic inconclusive result and unverified control limits.
- **Acceptance harness:** Validate empty and numeric `deadline_epoch` TSV values in AT-12 runtime
  state; add regression coverage that keeps task-document and malformed-state whitespace failures
  active. AT-12 remains a self-reviewed behavior candidate pending independent review.

### Added

- Correct the common authority contract regression to compare generated starters against the
  canonical source fragment instead of a stale README quotation. Keep independent required
  semantic anchors; remove the duplicate quotation without changing shipped agent rules.

- Document the current local development handoff: safe branch synchronization, exact-revision
  34-command verification, prioritized outstanding lifecycle/security/efficiency actions,
  measurable completion criteria and separate integration/release gates. No runtime change;
  full local verification remains outstanding.

- Map all 13 user journeys to existing deterministic supporting checks and explicit remaining
  end-to-end work. Add a revision-bound report that consumes the canonical verification evidence
  once, propagates failed/skipped checks, rejects inconsistent inventory and never promotes
  supporting results to actual acceptance. Add a synthetic report regression to the local suite.

- Add explicit setup, update, diagnosis and restoration intent to advisory CLI journey routing.
  Distinguish non-Git adoption from an empty project, avoid suggesting setup for recovery or
  upgrade, and require the owning Git root for runtime mutations. Extend local route fixtures
  and user-facing journey guidance; authenticated procedures remain the write paths.

- Clarify instruction ownership across standalone starters, AI Context and invoked skills;
  compact repeated workflow prose and remove the duplicated Reserved-action enumeration from
  project-driver while retaining the complete local floor, classifier and native controls.
  Correct the orchestrator reading budget to include applicable authority and mandate fields,
  and extend the context regression to protect the human-readable standalone floor.

- Harden advisory context selection against staged root-manifest changes, staged submodules and
  visible new nested manifests, with local negative regression fixtures. Preserve full-context
  fallback; ignored untracked content and dynamic dependencies remain outside the heuristic.

- Add a maintainer-only offline source preparation helper and local regression for execution
  environments without GitHub transport. Verify an independently pinned Git tree and create a
  disposable synthetic repository without network, upstream history or release provenance.
  Document the separate archive/bundle paths and evidence limitations; no CI is required.

- Connect the advisory selector to both isolated adaptive benchmark arms using exact-revision
  helpers and a shared committed evidence parent. Bind selection and scope-expansion reports
  to comparison metadata, reject changed reports and mixed selection methods, and preserve the
  full-policy fallback. Extend existing local regressions; no consumer default changes.

- Add an experimental advisory context selector for bounded task IDs and committed root
  Java/Zotero technology evidence. Include positive capability indicators, retain full context
  on uncertainty, and add local negative fixtures. No automatic installation or model loading.

- Extend the local benchmark with explicitly selected full/adaptive arms and five synthetic
  instruction-applicability scenarios. Bind policy hashes and arm to the attempt inventory,
  preserve existing cases and comparison requirements, protect the full reference policy,
  and add prepare-only regression coverage. Live execution and independent review remain open.

- Split Java and Zotero technical instructions into explicitly required/optional source sections
  while preserving complete released starters byte-for-byte. Add a read-only experimental
  task-context preview through the trusted CLI, full-parity preflight and negative regression
  cases. Record reproducible static selection byte counts and the independent local benchmark
  gate. No consumer installation or default behavior changes; live adaptive acceptance open.

- Extend the signed-source regression into a local core-journey fixture covering new setup,
  adoption without product changes, a bounded increment, clone continuation and a signed
  cross-release candidate. Verify generated starters, third-party and product preservation;
  document targeted commands and keep live client acceptance separate. Correct metadata
  source parsing and retain all new execution results as unrun until observed.

- Consolidate canonical metadata syntax validation in the trusted updater's shared reader.
  CLI, update inspection, runtime placement/upgrade and bootstrap use consistent field and
  inventory parsing, reject duplicates/interior whitespace, and retain the existing AI Context
  storage format and explicit legacy reconciliation. Validate canonical source/version consistency
  in the same reader and extend local negative tests. No trust or authorization is inferred.

- Generate all ten standalone agent starters from fixed common fragments and stack-specific
  source profiles. Maintain versioned standalone outputs and verify byte-for-byte regeneration,
  inventory and context budgets locally. Compact shared instructions without removing authority,
  identity, signing, documentation or continuation controls. Bootstrap and update check generated
  parity in the authenticated release when its renderer exists; legacy releases retain exact-copy
  behavior. Refuse non-regular output paths.

- Harmonize the daily-development and continuation contract in all ten stack starters (bump
  each starter revision), AI Context and both identical plan templates: select the next unmet
  acceptance criterion, report outcome/evidence/blockers/next action, and reuse existing records.
  Preserve standalone starters and the existing context budgets.

- Make resume observations actionable through fixed, advisory review flags for possible ownership,
  uncommitted/stashed work, other worktrees, remote history and revision-bound verification gaps.
  Preserve every applicable observation and the existing no-authority boundary.

- Add optional read-only `clarity next` journey routing, reusing canonical status validation.
  Distinguish empty/new, adoption, recorded managed, legacy and ambiguous paths without running
  project code or inferring ownership, trust or publication authority. Extend CLI fixtures.

- Tighten core lifecycle handoffs: bootstrap uses its authenticated checkout for runtime
  verification, distinguishes documentation-only setup, and returns the first product increment.
  Bootstrap and update reject ambiguous final inventory records instead of selecting the first;
  update hands back the existing product objective and identifies unobserved client discovery.

- Define thirteen user journeys from documentation-only use and onboarding through daily work,
  continuation, orchestration, update, recovery, handover and release. Add a local acceptance
  matrix with observable positive/negative outcomes; no new journey is claimed verified.
  Route README, quick start and specialist guides through the common journey map.

- Adopt local-first verification for framework development: no automatic hosted workflow triggers
  on the task branch; require explicit owner confirmation of local success before manual CI.
  Preserve release consistency checks and existing signing and integration controls.

- Stabilization: context packing accepts only reviewed Git-tracked non-hidden Markdown, rejects
  ambiguous selectors, and checks remaining byte budget before materializing sections. Explicit
  maintainer synchronization supports selected remote/branch pairs without automatic publication.
  Preserve dated development evidence while distinguishing it from current repository status.
- Define the deterministic verification inventory in a shared manifest, surface internal candidate
  version-history skips, and distinguish incomplete or different evidence inventories from current
  suite coverage. Fetch tag history during CI candidate verification.
- Pin the OpenPGP verifier executable to the trusted owner PATH in all three verifier copies;
  exercise repository-local GPG program overrides in the synthetic signed-source regression.
- Add practical quick-start journeys, a scoped stabilization plan, and a published remote handoff
  review with its outstanding local acknowledgment and real-client limitations.

- Read-only continuity checkpoint in the common CLI, distinguishing local, cached and explicitly
  observed remote revisions, mandate records, ownership markers and revision-bound reported
  verification. Optional private deterministic evidence with individual pass/fail/skip outcomes;
  flag contradictory mandate markers and changed-source reports instead of treating them as current.
- Revision-selectable acceptance runner, monotonic timing, task/harness fingerprints and offline
  benchmark collection/comparison. Keep unreviewed and incomplete metrics distinct from measured
  outcomes; report complete-inventory success rates, matched-pass medians, and all-attempt cost
  including measured failures without treating unknown counters as zero. No model invocation in the
  deterministic benchmark fixture. Bind reviews to retained evidence fingerprints, measure static
  context sizes and verify actual fixture preparation.
- Experimental common CLI for recorded status, advisory diagnostics, authenticated skill
  verification/restoration, placement, candidate preparation, source cache and maintainer commands.
  Reuse trusted helpers, preserve their exit codes and retain explicit initialization/migration gates.
  Check embedded committed inventory and index in authenticated verification, while allowing
  unrelated worktree changes.
- Optional owner-managed authenticated release bundle cache with exact tag-object key, fresh
  source repository, per-use signature checks, offline fail-closed behavior and synthetic GPG
  regressions. Bootstrap/update can use the trusted helper without replacing their own verifier.
  Record stable release object, commit and signer provenance in the existing AI Context header.
- Permit separate authenticated installed-release inspection when a target-only cache lacks older
  tag refs. Block replacement of differing content with unknown base; retain inspection failures.
- Experimental local-only/hybrid runtime verification and missing-copy materialization with
  name-scoped, ignored, untracked paths, no overwrite, and an embedded-updater compatibility guard.
- Experimental authenticated same-release placement migration with preview, isolated prospective
  index, scoped metadata rollback, and fresh-checkout restoration; no runtime deletion or commit.
- Stage and verify missing local copies before exposing them to a client. Check all managed
  payloads for non-regular files and executable-mode drift; test failed-copy recovery.
- Experimental signed cross-release candidate preparation for unchanged skill names and
  version-compatible active templates, retaining all three placement profiles and the original
  checkout as rollback point. Reject structural migration, wrong pins and non-forward releases;
  normalize only standard version markers and check final staged scope/metadata.
- Proportional Workflow & Execution: Direct, Planned, Orchestrated and Persistent forms selected
  before runtime setup; documentation and governance do not depend on multi-agent automation.
- Standalone documentation-migration skill with inventory, per-source mapping, reconciliation,
  coverage/evidence verification and retirement of redundant active documents.
- Advisory execution routing and scenario regression; real client acceptance scenarios documented
  separately from shell fixture results.
- Isolated Codex acceptance suite with artifact and command-trace review for thirteen proportional
  workflow scenarios, plus deterministic harness regressions and reviewed evidence reporting.
- Optional Development Synchronization & Continuity contract: persistent owner-scoped publication
  mandates, meaningful increment checkpoints, evidence exchange/privacy, recovery and handover
  guidance across all four execution forms; no mandatory adapter or remote is introduced.

### Changed

- Clear all observed ShellCheck warnings without suppressions: quote string-valued status and
  mode assignments, and use here-strings for `grep -q` status checks so `pipefail` cannot race
  against early pipe closure. Add regression coverage for SC2100, SC2209 and SC2337.
- Record standalone Codex CLI Planned execution evidence for a synthetic project with only the
  project-driver skill; retain effective sandbox/model and independent review as unverified.
- Record Codex CLI behavior for a required Persistent task with no runtime: the agent reported a
  concrete blocker and did not downgrade or claim completion; retain effective controls as unknown.
- Record the clean 34/34 macOS local suite and 50/50 Mission Controller contention result on the
  exact tested source revision; keep Linux and the historical Ubuntu root cause open.
- Consolidate the reviewed 4.8.0 development candidate into protected `main` through signed
  integration commits; retain the Unreleased version and pending acceptance limitations.
- Pin GitHub Actions checkout to immutable v7.0.1 after the provenance and runner-compatibility
  review of Dependabot PR #11; keep the version 4.8.0 changelog Unreleased.
- Record the authoritative status of Dependabot PR #11 as closed and unmerged, with its immutable
  checkout pin already present in current main and the stabilization branch; distinguish its
  successful GitHub-hosted checks from the branch's later manual-only CI policy.
- Record the current deterministic benchmark-inventory regression as passing while keeping actual
  client efficiency, Linux execution and exact-tip complete-suite coverage distinct.
- Preserve the exact-tip 33/34 local verification result and GnuPG-agent IPC limitation without
  claiming the prior external OpenPGP run as an exact-revision full-suite pass.
- Record the LD-04 audit: existing deterministic installation and ownership fixtures cover the
  identified cases, with no reproduced product defect; live-client/native acceptance remains open.
- **Maintainer evidence:** Confirm PR #12 is closed without merge after the stabilization contents
  were incorporated in signed consolidation; no open PR is currently listed. Its close state is not
  independent review, current hosted verification, or release acceptance.
- Document the Codex CLI sandbox probe blocked before command execution by the outer Seatbelt
  policy; keep effective native filesystem and network enforcement unverified.
- Record the redacted Codex doctor snapshot without conflating ChatGPT endpoint DNS failure with
  GitHub reachability or treating configuration status as an effective-control test.
- Verify the journey supporting report against its matching 33/34 evidence revision; retain every
  end-to-end journey as NOT ESTABLISHED.
- Stress Mission Controller gate resolution with 50 barrier-released contender pairs per test
  invocation. Verify exactly one winner, intact matching gate/decision records, and no leftover
  decision staging files, and bound child completion with cleanup on timeout; retain the historical
  Ubuntu diagnostic as unresolved pending a root cause. Interrupted resolver wrappers terminate
  and wait for only their owned Mission Controller child. Inject failure after decision publication
  but before gate-record replacement; remove the owned staging file, keep the gate open, retain the
  exact decision claim, and reject retry.
- Independently enumerate every built-in Reserved action and consequence impact in authority
  regression fixtures, each with a matching project-policy delegation attempt; require the Reserved
  decision to retain priority.
- Exercise an interrupted dispatch supervisor handoff before its first heartbeat. The unresolved
  launch lock blocks retry and preserves the incomplete log until explicit inspection.
- Inventory every intended acceptance and benchmark attempt before execution. Bind planned cases,
  repetitions, fixtures and prompts to the runtime and harness; preserve unstarted, interrupted,
  failed, inconclusive, awaiting-review and independently-reviewed outcomes in collection. Reject
  malformed reviews, contradictory lifecycle labels/artifacts, unplanned attempt directories, and
  invalid review/token counters; suppress comparisons across unverified environments, and retain
  failed-attempt usage without presenting it as a successful delta.
  Validate persisted comparison rows and counters before arithmetic; reject unsafe summary labels
  and a reviewed PASS that contradicts its recorded execution state.
  When interruption leaves partial fixture metadata before its fingerprint is recorded, retain the
  planned attempt as interrupted with unknown metrics instead of failing collection or inferring a
  result. Use out-of-range synthetic process identities in interruption fixtures to avoid PID-reuse
  races. Collect attempt directories without relying on empty-array expansion under `set -u`, so
  Bash 3.2 cannot accept a live inventory with no attempt artifacts as an empty successful result.
  Reject POSIX and Windows absolute paths, `./` and `../` paths, and local `file:` URIs from public
  summary labels while preserving provider/model identifiers such as `vendor/model-v1`.
  Suppress benchmark deltas when the compared attempts use different synthetic fixture
  baselines. Bound the AT-10 owner process and clean up only acceptance-owned client/runner processes
  on interruption and normal closeout; preserve truthful outcomes and restore the synthetic dispatch
  fixture. If the owner cannot establish its live lock, skip Codex execution and retain an
  inconclusive result rather than running an invalid overlap scenario.
  Make benchmark and interruption-fixture cleanup tolerate a concurrently created Finder metadata
  file while restricting removal to allowlisted test-owned temporary trees. Use private unique
  temporary files during attempt recovery so a pre-planted temporary-path symlink cannot overwrite
  an external file. Keep legacy benchmark evidence readable, but label comparisons without a
  complete attempt inventory unverified and suppress their deltas. Validate inventory runtime
  metadata, attempt phases and lifecycle-state counts against collected rows before reporting a
  matched delta. Reject execution counters, usage and completion metadata on `NOT_STARTED` attempts
  so unexecuted work cannot inflate all-attempt cost summaries.
- Record clean, revision-bound 26/26 local verification for the signed stabilization source commit,
  while keeping Linux and actual-client acceptance limitations explicit.
- Extend managed-runtime regression coverage across synthetic documentation-only, Java and Zotero
  consumer profiles, verifying each selected starter and declared skill set. Keep these profile
  checks read-only and reuse the shared smoke regression instead of replaying it per profile.
  Preserve every field of a scoped synthetic publication mandate through the isolated update and
  version-stamping fixture.
- Clarify that an empty managed `skills:` value means no managed skills, allowing documentation-only
  projects to use bootstrap and update setup without inventing a skill name.
- Consolidate synchronization policy in the Workflow Execution Guide and retain a short AI Usage
  summary with a direct link to the canonical contract. Audit standalone starter and skill language
  so dispatched-worker commit limits and test-only no-push rules do not contradict scoped publication
  mandates; keep continuity observations explicitly non-authorizing.
- Align worktree guidance with execution form: isolate dispatched writes, concurrent writers and
  changes that need recovery isolation; sequential Direct/Planned edits may use the owning branch.
- Use a here-string for candidate changelog-heading validation, avoiding ShellCheck SC2337 under
  `pipefail`; cover both supported dash forms, malformed and repeated candidate headings, and strict
  release-mode rejection.
- Consolidate maintainer verification into one local/CI command; add fast-forward-only source
  synchronization and a regression fixture for clean, dirty, ahead and divergent histories.
- Clarify release-candidate status, owner-selected release pins, operation authority and the
  framework repository's single development branch and local handover.
- Record revision-specific consolidation evidence and the long-term maintainer objective in the
  existing development guide for resumable local work.
  Document the initial fast-forward needed before the sync script exists in an older checkout.
- Record the observed remote-tip ancestry and distinguish owner-reported CI from independently
  retrieved results; retain the pending handoff-review state.
- Clarify that a DNS/API failure from a restricted invocation is not evidence of global GitHub
  unavailability, and record per-platform status observations and their later completion.
- Record completed 26/26 Ubuntu and macOS verification for the exact published source revision,
  and document the separate Dependabot checkout-action review without treating it as merge approval.
- Distinguish the verified runtime source SHA from its later documentation-only descendant while
  exact-revision CI is pending; retain the explicit unverified live-client and handoff status.
- Record the read-only hygiene inventory, preserving ignored local files and stale worktree metadata
  when the repository metadata cannot be safely changed in this environment.
- Bind a clean-revision macOS Bash 3.2 verification result to commit `152cd70`; report the
  sandbox-blocked OpenPGP case as failed and retain its detailed evidence privately.
- Reconcile the current OpenPGP blocker with the owner's recorded 9/9 external result by verifying
  the current signature-test and helper blobs are unchanged; preserve both evidence provenances.
- Record an isolated AT-13 Codex CLI attempt as inconclusive after workspace-routing retries; keep
  client behavior unverified and preserve the existing no-permission-widening boundary.
- Clarify owner-authorized continuation while handoff review remains pending, and record the
  revision-bound macOS contention and full-suite checkpoint with its local GnuPG IPC limitation.
- Reduce redundant explanatory prose in the AI Context template while preserving its project
  fields, managed-skill inventory, runtime contract and authority block. Enforce a 12 KiB unfilled
  template budget (installed projects retain 16 KiB), check stable template anchors, and compact
  Java and Zotero starter navigation without removing stack-specific safeguards. Preserve project
  content when adopting compacted guidance through framework-update.
- Keep Java's test-first and verification policy in its detailed Testing section; the workflow now
  points there instead of repeating those rules. Bump the Java starter revision to v1.10.
- Consolidate Electron's duplicate forbidden-action list into Security, Configuration, Native
  Platform and Packaging owners. Preserve renderer process-launch and shell-argument boundaries,
  production Developer Tools restriction, and packaged signing-secret prohibition; bump the starter
  to v1.6.
- Standardize the short authority/publication rule in all standalone starters; check its parity
  against the canonical excerpt and enforce plan-template copy parity in local/CI verification.
- Separate worker role, invocation and subscription allocation; use direct Codex pools without
  aimux when no separate capacity is required. Preserve explicit project resource and security policy.

- Project Driver operates without plan-driven-build for Direct/Planned execution. Mission Runner
  is conditional on Persistent execution; existing ownership and independent audit controls remain.
- Optional execution failure permits an explicitly recorded simpler authorized route, never
  a permission bypass, missed required review or competing live owner.
- All ten agent starters distinguish explicit worker assignments from plan scope and limit
  verification to relevant operations. Bootstrap, updater, managed-runtime verification, templates
  and guides defer dispatch configuration until that execution form is selected.
- Runtime verification covers standalone project-driver installation without a live client.
  Operation-specific project resource controls remain binding.
- AI Context and run-plan templates distinguish local implementation/commits, remote publication,
  verification and acceptance. Bootstrap/update do not infer publication authority; failed checks,
  remote outages and divergent history retain their existing security boundaries.

### Fixed

- Publish new Mission Controller human-gate records from private staging files, making the gate
  record the atomic visibility point after its reason is safely published. Failed publication
  removes only this attempt's staging files and orphan reason, preserving existing gate records.
  Add a deterministic failed-publication regression.
- Treat a live Mission Runner lock with incomplete owner metadata as an initialization window,
  not an immediate owner mismatch. Continue bounded readiness checks, while still rejecting an
  observed different mission. Add a deterministic concurrent-startup regression.
- Stage Mission Runner owner metadata and atomically publish it after lock acquisition. Clean
  only the owned staging file on handled failure; test failed publication and successful retry.
- Atomically publish the Mission Runner PID and clean a newly acquired empty lock when PID
  publication fails; do not create mission state or launch a worker without a complete owner.
- Ignore macOS Finder's root `.DS_Store` in the synthetic signed-source consumer fixture and verify
  the project rule remains preserved, preventing unrelated Finder metadata from failing the test.
- Make Java and iOS/Spring Boot starter documentation proportionate to public contracts and
  non-obvious behavior rather than requiring comments on every private method. Make Java closeout
  conditional on configured CI, and keep PMD optional unless a project adopts it. Bump the starters
  to v1.12 and v1.6.
- Launch supervised background workers in a dedicated Bash process group and terminate that group
  on timeout. A deterministic regression reproduced a child surviving when it appeared after a
  process-tree snapshot; group signaling now covers descendants that inherit the worker group.
  This remains cleanup behavior, not a native security boundary.
- Establish the local maintainer handover pilot CF-HANDOFF-01 in the existing development guide
  and synchronization acceptance record. Assign the actual macOS ShellCheck regression as the
  bounded round-trip task; keep long-term implementation gated on reviewed synchronization.

- Distinguish an existing valid gate decision from a failed or invalid decision publication;
  both reject the contender. Preserve the existing claim and verify exact gate/mission identity.
- Bind each mission's dedicated goal record to its active state by mission ID. Publish a replacement
  by atomically replacing the state record last, so a failed update cannot pair an old mission ID
  with a new goal; retain legacy goal-file compatibility only when the field is absent, and reject
  empty, duplicate, malformed or symlinked goal references. Test failed state publication and
  legacy/corrupt state handling.

- Run version consistency in candidate mode before release; check structural markers and unique
  template footers without treating historical narrative as a version stamp. Strict release mode
  still rejects the undated candidate heading.

- Align skill closeout, review, verification and debugging with proportional execution, exact evidence,
  existing authority, and preservation of unique work. Treat malformed classification as a blocker;
  never delete conflict-looking files by name or infer approval from a gate record.

- Make the README outcome-first, reduce setup choices, remove unsafe standalone skill copy examples,
  and clarify optional CLI operations versus authenticated initialization and structural upgrade.
  Reject malformed whitespace within inventory names instead of silently joining them.

- Publish gate decisions using a no-replacement hard link and check the retained decision as
  well as the gate record; preserve collisions for reconciliation. Correct mission staging names.

- Exercise the Embedded replacement lifecycle in the existing consumer fixture, including unknown
  base, ignored unique content, installed runtime smoke checks, scoped commit and fresh checkout.
  Restrict rendered update commits to exact update paths and literal Git pathspecs.

- Reject failed payload enumeration and Git ignore probes instead of accepting incomplete
  verification; inspect ignore rules even for tracked managed files. Preserve conflict-looking
  files and refuse occupied unmanaged destinations when adding or bootstrapping skills.

- Correct default authority namespace patterns: an extra literal dot prevented matching credential,
  permission and routine delegated action prefixes. Test default provenance so fallback classification
  cannot conceal a broken wildcard. Keep independent mandatory floor expectations unchanged.

- Clarify instruction precedence across all standalone starters; project rules cannot override
  mandatory Reserved floors, required checks or native controls. Consolidate rule ownership in
  the execution guide and validate the shipped context policy and unique inventory markers.

- Reject malformed authority policy blocks, invalid patterns and duplicate scalar fields before
  non-Reserved classification. Acquire Mission Runner ownership before state initialization;
  retain unresolved locks rather than automatically deleting them. Serialize cooperating mission
  controller writers, reject replacement under runner ownership, and preserve ownership when a
  dispatched cycle has no consistent terminal result. Retain a permanent per-gate resolution
  claim to reject competing decisions even after the controller mutex is released; preserve
  incomplete claims for review. Acquire background dispatch launch ownership
  before artifact inspection; refuse incomplete prior attempts instead of overwriting evidence.
  Resolve the actual Git index path for preflight lock detection.

- Require an explicit independently authenticated comparison snapshot for ordinary upgrade drift
  inspection; never trust an older tag just because it is present in the target clone. Preserve
  conflict-looking, retired, non-regular and mode-modified payloads pending reconciliation.
  Block occupied rename destinations, ambiguous inventories and failed update-scope inspection.

- Project health checks declared Clarity-managed skill names, missing copies and ambiguous
  inventory rather than assuming matching directory intersections prove runtime health.
  Third-party skills are excluded; pair comparison does not authenticate a release.

- Project health counts tracked/untracked paths without whitespace splitting, and recognizes a
  GitHub Actions workflow with either YAML extension alone.

## [4.7.0] – 2026-12-06

### Added

- Zotero plugin agent starter, including host compatibility, lifecycle, privileged runtime safety,
  native UI, persistence, XPI distribution, local-first verification and isolated test profiles
  and data directories. CI is optional and cannot substitute for actual Zotero host evidence.
- Authenticated distribution: bootstrap and updater authenticate the owner-pinned OpenPGP tag
  and enrolled signer before checkout or execution. A trusted local verification helper and
  synthetic signature regression cover invalid, untrusted, unsigned and moved tags. Existing
  installations must use a verified transition; see the native security guide.
  The signature regression uses a short, private temporary keyring for socket compatibility
  and reports key generation failures without accessing the operator's keyring.
- Weekly Dependabot checks for GitHub Actions dependencies.
- AI-assisted commit provenance policy: authorized human author and committer, a separate
  `AI-assisted: Tool (Model)` trailer, truthful signing status, signed official release tags,
  and verification after publication. Applied across all agent starters, project instructions,
  and commit-producing workflow guidance.

### Fixed

- Built-in Reserved actions and high-consequence impacts cannot be downgraded by project policy;
  sequential re-resolution of closed gates is rejected, and gate IDs are validated.
- Context packing rejects symbolic links in reference paths and non-regular files; this is a
  static containment check, not a race-proof sandbox.
- Nested sandbox errors direct the owner to review the launcher rather than suggest unsandboxed
  retry as a routine recovery. The native security guide documents responsibilities, limits,
  migration and acceptance checks. Native platform permissions remain authoritative.

- Workspace-write dispatches explicitly request network access true or false in both launch paths.
  Full access is limited to standalone foreground dispatch; validated execution parameters are
  frozen before sourcing host-side environment scripts. A hook that terminates the launcher before
  returning cannot report a successful dispatch, even if the shell returns zero.
- Mission Runner rejects inconsistent completion records and unsafe automatic retries after
  writing-cycle timeouts. Supervisor publishes its sentinel after ledger and health records;
  a restored protected-file violation is a failed dispatch, not a successful result.
- Resolve ShellCheck SC2337 warnings in template inspection, runtime verification and the
  mission-control regression test. Consume the full producer output instead of using early-exit
  grep under pipefail; keep producer failures visible and cover template footer and conflict-copy
  diagnostics in regression tests.
- Bash 3.2 compatibility in authority policy iteration and shell lint file enumeration; preserve
  authority precedence, handle empty arrays and repositories, and preserve filenames with spaces.
  Add regression coverage for absent policy and linter argument boundaries.
- Use the standalone Mission Runner process PID instead of Bash 4-only BASHPID and guard
  empty argument and updater arrays on Bash 3.2; exercise empty update scopes and managed-skill
  lists. Runner ownership and authority precedence are unchanged.
- Mission Runner regression diagnostics identify failed scenarios; the TERM test waits until
  the worker starts and releases it only after confirming the runner retains its lock.
- The 4.1.0 and 1.4.0 headings now say they were never tagged and name the release that shipped
  them, as every other untagged heading already did.

### Changed

- `check-version-consistency.sh` adds two checks: the version marker matches the newest version
  heading in the changelog, and every dated heading below the newest has a `vX.Y.Z` tag or says
  `never tagged`. The tag check skips when the clone has no tags.
- CI runs `lint-shell.sh` itself, not only its regression test, and runs the regression tests on
  macOS as well as Ubuntu, both blocking after successful macOS regression verification. A tag push runs
  `check-version-consistency.sh` against full history. `actions/checkout` is pinned to a commit SHA.
- `lint-shell.sh` no longer claims the repository has no CI.
- Pending versions accumulate same- or lower-increment changes until release; maintenance-only
  releases require an explicit patch increment. Release pushes target only the intended tag.
- Unsigned AI-assisted work stays on task branches; integration into `main` requires a verified
  signed commit retaining AI attribution. The repository owner must activate the ruleset after
  establishing a working signing path.

## [4.6.0] – 2026-10-13

The orchestrator's procedure is shorter, and a small change no longer pays for the full chain.

This release also carries the changes prepared as 4.5.0, which was never tagged: fixes for the
problems recorded in three project retrospectives of v4.4.0. They fall into four groups: the workflow claimed more than it proved, the orchestrator could not see what a dispatch
was doing or had cost, the snippets and scripts assumed bash and a tidy machine, and an update
could not carry a project across a rename or notice that it was moving it backwards.

### Added

- **Short path in `plan-driven-build`.** A new "Choose the path" section offers three outcomes
  after step 1: do not run the workflow, the short path (steps 0, 1, 3a, 3c, 4, 4b, 5, 6–8 — no
  critique and no revision), or the full path. The short path requires all of: at most 3 steps and
  5 files; no change to a requirement, ADR, schema or migration, public interface, security
  boundary, or dependency line; no change to how outside input is parsed; every Verification row a
  command that is green on the baseline; no open Escalation or Reserved question. Baseline,
  orchestrator-run evidence, and verification are unchanged. A run leaves the short path — step 2
  on the plan as it stands — when the build stops part-way, verification returns `not done`, or a
  second build round is needed. `journal-template.md` gains a `Path` row and a "skipped" status.
- **`skills/plan-driven-build/reference.md`.** Situational material moved out of `SKILL.md`: shell
  rules, project-health notes, profile pools, gate-profile and discipline-hook tables, failure
  classes (now one table with an action per class), preflight, model evidence, dispatch files and
  token figures, build environment, waiting without notifications, budget stop, timed-out build,
  plan gap, usage limit, and the reasons behind the rules. It opens with a situation-to-section
  table and is read one section at a time. `verify-managed-runtime.sh` requires it in both
  runtime copies.
- **Evidence the verifier can read.** `plan-driven-build` ships `evidence.sh`, which runs one
  orchestrator-owned command — a baseline, a browser check, the project gate — with stdin closed and
  an optional timeout, and appends a bounded, commit-stamped entry to an evidence file. The
  verification prompt receives that file and reports each Definition-of-Done condition as
  `done`, `not done`, `not in evidence`, or `uncertain` instead of inferring a result it could not
  run. New workflow step 4b runs the orchestrator-owned verification; step 3a measures a baseline
  before the plan is approved, so "the tests pass" is judged against what passed before.
- **Plan fields for what is being claimed.** `templates/plan.md` adds `Milestone` and `Track`
  (product or research) to the header, a `Verification` table with an `Owner` (Implementation or
  Orchestrator) and `Baseline` per command, a `Real input for self-check` section, and a
  `Follow-up rounds` table (reproduction, observed, expected). `Delivers` must name a requirement
  or state `None – maintenance: <reason>`. The plan carries a size test (about 12 files or 8 steps)
  above which it is split.
- **Story status `Built`.** `templates/02-requirements.md` and `templates/02-user-stories.md` add
  `Built` between `In review` and `Done`: verified against the plan with a green gate, but not yet
  observed on real input. `Done` keeps its meaning and gains a definition. Existing documents stay
  valid. `templates/06-test-documentation.md` Definition of Done gains the matching line.
- **Revise dispatch.** `prompts/3-revise.txt` and step 3b: review findings are applied to the plan
  by a Reasoning dispatch rather than by the orchestrator editing the plan in its own context.
- **Budget-stop protocol.** The build report carries an `IMPLEMENTATION_STEPS_COMPLETE` marker and
  the sentinel a `steps_complete` field, so a build that exhausts its rollout budget is handled by
  rule: finished steps go to verification, unfinished ones get a checkpoint commit, a
  `Follow-up rounds` row, and a re-dispatch; a second stop splits the plan.
- `dispatch.sh --protect FILE` snapshots files an implementation dispatch must not change (the plan
  and the run journal) and restores them when it does.
- `dispatch-tail.sh` prints the last events of a dispatch's JSONL stream as one bounded line each;
  `usage.awk` extracts token usage, including from a run that died on its budget before any turn
  completed. Token figures are refreshed on every heartbeat.
- `project-health.sh` reports, without blocking, the rules nothing enforced: AI Context size, plans
  that outlived their change, old uncommitted work, a cloud-synced or space-containing repository
  path, drift between the two runtime copies of a skill, documents that describe CI the repository
  does not have, an env file without a preflight, and a run of plans that deliver no requirement.
  Run at step 0 and at closeout.
- `framework-update` ships `scripts/inspect-project.sh`. Before anything is written it reports a
  project that is ahead of the newest release (so an update never downgrades it), a framework-owned
  file edited since the release the project records, renamed and retired skills, conflict copies,
  project copies of the templates, documents without a canonical name, and an outdated model-pool
  syntax. `skills/RENAMES` records skill renames; a project managing a skill under its old name is
  carried to the new one.
- `framework-update` documents "Add a skill to a managed project", including collecting every value
  the skill's runtime contract needs in one question.
- `project-driver` adds a direction review — before the first increment, at each milestone boundary,
  and after every fifth increment — that checks recent plans against vision, scope, and milestone.
- `framework/scripts/check-skill-snippets.sh` rejects shell snippets in Markdown that zsh reads
  differently from bash, and runs in CI.
- Every agent starter gains a short "Clarity Documents" rule set: the file is framework-owned,
  document names resolve through the AI Context table, and documents are changed in the section
  that owns the fact rather than by appended dated notes. Starter versions are incremented.
- `templates/00-ai-context.md` lists the framework's default authority action names beside the
  `clarity-authority` block, states that client permission settings are separate from it, and adds
  a **Canonical name** column to "Where is more context?" so a project may name its documents in
  its own language.

### Changed

- **`skills/plan-driven-build/SKILL.md` is 543 lines instead of 953.** It holds the steps, the
  reading budget, the path choice, and one table that routes a failed build to the matching
  `reference.md` section. No command, flag, placeholder, or script changed; the step 4 snippet no
  longer sets `MAX_SELF_HEAL_RESTARTS`, which now lives with the restart procedure that uses it.
  `setup.md` and `framework/ai-usage-guide.md` point at the new locations.
- Read-only dispatches run with stdin closed and under a foreground watchdog (15 minutes without
  output, one hour wall), and a dispatch started from inside another sandbox fails at once as
  `environment.sandbox-nested` instead of hanging. `dispatch.sh` prints where a dispatch put its
  files and warns when the repository path contains a space.
- `plan-driven-build/SKILL.md` snippets are zsh-safe: argument lists are built with `set --`, a
  variable followed by a colon is braced, and dates come from `date`. `framework-update` and
  `clarity-bootstrap` brace `${NEW}:skills` and `${CLARITY_TAG}:skills`.
- `setup.md` covers a sandboxed orchestrator, what the build sandbox cannot do, repositories in
  cloud-synced directories, reading a dispatch's output, and sizing the rollout budget from the
  plan. The `MAVEN_OPTS` example uses a relative repository path, and the preflight example runs
  the build tool. The AI Context example budget is no longer `120000`.
- `verify-managed-runtime.sh` verifies the `plan-driven-build` payload and runs its regression
  tests whenever that skill is managed, not only as a `project-driver` dependency; it ignores
  `.DS_Store`, requires `dispatch.sh` to be executable, and names a sync-conflict copy for what it
  is. `check-update-scope.sh` says what clears a block.
- `clarity-bootstrap` writes `.agents/preflight.sh` when `plan-driven-build` is selected and the
  stack has a build tool, and records project-specific document names against canonical ones.
- The AI Context length rule is one page above `## AI workflow` and 16 KB for the file; the
  template and `framework/ai-usage-guide.md` no longer contradict the workflow section's size.
- `AGENTS.md` lists all fifteen regression tests, which CI already ran in part.

### Fixed

- A build that exhausted its rollout budget reported no token usage.
- `render-update-commit-test.sh` no longer uses GNU-only `sed -i` to stamp its fixture documents, so
  the regression test also runs on macOS/BSD. Test-only change; shipped scripts are unaffected.

## [4.4.0] – 2026-10-12

### Added

- `project-driver` now ships `scripts/mission-control.sh`, which persists a Mission Mandate across
  increments and resumed sessions, enforces mandatory continuation checkpoints, supports explicit
  deadlines, and issues durable human-gate tokens only for Reserved actions.
- `project-driver` now ships `scripts/authority.sh`, a central consequence-based resolver that
  classifies actions as Delegated, Orchestrator Escalation, or Reserved `HUMAN_GATE`. Projects can
  override named actions through the machine-readable `clarity-authority` block in
  `docs/00-ai-context.md`.
- Regression tests now cover authority classification, mission resume/continuation, deadline stops,
  and the invariant that Escalations do not create human gates.
- Background implementation dispatch now has an independent supervisor, atomic health heartbeat, a
  mechanical health probe, no-progress stall detection, and a hard wall-clock ceiling. Regression
  coverage includes a worker that never returns and a noisy worker that never finishes.
- `project-driver` now ships `scripts/mission-runner.sh` and
  `prompts/mission-cycle.txt`. The runner chains disposable supervised Codex `exec` tasks around
  one persistent Mission Mandate, so one model task may finish after an increment without ending the
  user's multi-increment mission.
- Mission Runner regression coverage verifies multi-cycle continuation after a successful task exit,
  bounded repeated no-progress, one retryable outer-cycle restart, and an immediate stop before
  launching work when a Reserved human gate is already open.
- `mission-runner.sh --ensure-running` provides an idempotent ownership handoff for continuation
  mandates. It returns `ALREADY_RUNNING` for an existing live owner or starts a detached runner and
  waits until the runner lock proves ownership before returning `RUNNING`.
- Runner-owned Codex cycles receive explicit `CLARITY_MISSION_CYCLE` / `CLARITY_MISSION_ID`
  environment markers, and regression coverage now includes the concrete early-stop pattern where a
  cycle says its current part is done and names remaining work while the mission remains active.
- `project-driver` now ships `prompts/mission-completion-audit.txt`. A fresh independent Codex
  cycle audits the original Mission Mandate before completion may be finalized.
- `framework-update` now ships `verify-managed-runtime.sh` and a regression fixture that proves
  updated projects receive the complete managed runtime payload in both runtime roots and can run
  the installed project-driver/dispatch regressions after update.

### Changed

- An active Mission Mandate takes precedence over routine gate-profile pauses. Successful increments,
  retries, debugging, replanning, commits, local worktree integration, and selection of the next
  ready increment no longer become "should I continue?" approval checkpoints.
- Escalation is now explicitly an orchestrator-routing class rather than a synonym for human
  approval. `plan-driven-build` and `clarity-bootstrap` return Escalations to the outer
  orchestrator during project-driven work; only Reserved consequences may cross the approval
  firewall to the human.
- Dirty working trees encountered during an active mission are isolated with clean worktrees when
  safe instead of automatically becoming user decisions. Unsafe overlap is reported as a repository
  blocker rather than a routine approval request.
- Every non-trivial project-driver writing increment now uses an orchestrator-owned worktree as a
  recovery boundary, including sequential work. A supervised timeout may receive one clean restart
  from the same recorded baseline by default; the restart count is persisted in local run state so
  resumed sessions cannot reset the recovery budget.
- Dispatch liveness is fail-closed: stale or lost supervisor health is an environment failure rather
  than an indefinitely healthy-running state. One blocked increment no longer prevents
  project-driver from continuing independent ready Delegated work.
- Long Mission Mandates no longer depend on one Codex session voluntarily staying alive. Persistent
  runtime state now owns continuation: `active` launches another fresh Codex work cycle,
  `completed` ends successfully, and Reserved gates, deadlines, blockers, cycle failures, or
  bounded stagnation are explicit runner stop states.
- `plan-driven-build` now distinguishes `INCREMENT_COMPLETE` from `MISSION_COMPLETE`. During an
  active project-driver mission, verification and closeout return a bounded result to the outer
  orchestrator rather than presenting one finished increment as completion of the user's whole
  request.
- Multi-increment continuation mandates now require Mission Runner ownership **before the first
  implementation increment**. The interactive project-driver session persists/resumes the mission,
  calls `--ensure-running`, and hands off; it may not silently fall back to executing one increment
  itself. Runner-owned cycles are the only sessions that continue into the delivery loop.
- Mission completion is now runner-finalized in both phases. A work cycle can only record a
  provisional completion request while the mission remains `active`; Mission Runner promotes it to
  `completion-pending` only after the work process exits successfully. A separate completion-audit
  cycle then records a provisional result, which Mission Runner applies only after the audit process
  exits successfully.
- Runner ownership and human gates are mission-ID scoped. A same-goal mission resumes, a different
  supplied goal returns `GOAL_CONFLICT`, and replacement missions do not inherit old runner/gate
  authority.
- `agents/java-application.md` (starter v1.3) restores concrete defaults that the 4.3.0 size
  reduction had generalized away, while staying inside the 24 KiB starter budget: conditional
  reading rules for `docs/02`–`04`, Google Java Style and SLF4J/Logback fallbacks, TDD scope,
  Javadoc and completion-note expectations, Maven/Gradle command blocks with PMD static-analysis
  gates, specific Lombok, Picocli CLI, REST status-code/error-format, Flyway/Testcontainers
  persistence, dependency-risk, packaging, Spring Boot, and MCP transport/security/testing rules.
- The Java starter's Web Frontend profile now distinguishes embedded from standalone run models,
  names Playwright as the default browser-test framework, and gains an Accessibility Testing
  subsection requiring `@axe-core/playwright` checks at WCAG 2.2 Level AA.

### Fixed

- Long project-driving instructions such as "build the whole app", "continue until it is finished",
  or "keep going overnight" are no longer treated as conversational context that can be forgotten
  after an increment. They become persisted execution mandates with no normal `ASK_TO_CONTINUE`
  transition.
- A background dispatcher can no longer leave the orchestrator believing a hung worker is healthy
  for hours simply because no task notification or completion sentinel arrived. The supervisor
  bounds both silence and total runtime, tears down the observable worker process tree parent-first
  to reduce child-respawn races, and writes exit 124 with `timeout.stalled` or `timeout.wall`. A
  later 4.8.0 follow-up closes a reproduced process-tree snapshot race with worker process groups.
- A normal Codex final answer after one mergeable increment no longer terminates a long Mission
  Mandate. `mission-runner.sh` deliberately ignores model prose for lifecycle control and reads
  persistent Mission state instead.
- The external Mission Runner is no longer merely optional guidance. Previously an interactive
  project-driver could still implement the first increment itself, emit a polished completion
  summary plus "remaining/next" work, and end the Codex task before the runner ever owned
  continuation. Mandatory idempotent handoff closes that path.
- Runner-owned cycle reports are explicitly machine-facing and may not address the human with
  "next step", "remaining work", or an invitation to continue; those phrases cannot substitute for
  persistent Mission continuation.
- A work cycle can no longer mark the whole mission complete after one locally successful increment.
  Its completion claim must survive a separate whole-mission audit.
- A completion audit that records `complete` and then crashes cannot leave persistent state falsely
  completed; audit results are applied only after clean cycle exit. Finalize transitions also require
  the direct caller PID to own the active mission runner lock, so a worker cannot self-finalize by
  copying runner environment flags.
- Stale runner locks and open human gates from replaced missions can no longer satisfy or stop the
  current mission. Runner readiness is published atomically and bound to the active Mission ID.
- Runner-owned state mutations are now rejected when `CLARITY_MISSION_ID` does not match the active
  mission, so an in-flight cycle from a replaced mission cannot mutate its successor.
- A failed work cycle can no longer leave a completion request that later advances to audit; only a
  clean work-cycle exit allows Mission Runner to promote the request to `completion-pending`.
- HUP/INT/TERM now request a graceful Mission Runner stop while ownership remains locked through the
  current supervised cycle, preventing a second runner from starting while the first is still alive.
- Managed runtime verification now fails when any target runtime file is ignored by Git, preventing
  locally present nested scripts/prompts from disappearing on the next checkout.

## [4.3.0] – 2026-09-18

### Added

- New `project-driver` skill provides the outer autonomous loop from documented product intent to
  successive verified increments, invoking `plan-driven-build` as the execution engine and stopping
  only for material Escalation/Reserved decisions.
- New `context-pack.sh` compiles exact plan references into a frozen 64 KiB-default project-document
  context shared by review, implementation, and verification; whole-file reads over 24 KiB and
  automatic reads from `docs/archive/` fail closed.
- New context-budget CI check caps stack `AGENTS.md` starters at 24 KiB and
  `templates/00-ai-context.md` at 16 KiB to prevent silent instruction truncation and context creep.

### Changed

- `framework-update` now treats the resolved stable target tag as authoritative for both procedure
  and helper scripts, checks it out detached, and continues routine reversible/content-preserving
  upgrades autonomously instead of imposing a universal pre-update approval gate.
- Update commits now include every active standard document carrying a Clarity version marker,
  even for legacy updater flows that rendered the commit list before stamping. Archived history is
  excluded from version stamping/automatic commit discovery, and retired managed skills remain in
  the preflight conflict surface until safely removed.
- Framework updates are explicitly structural migrations rather than documentation-retention sweeps:
  new archive lifecycle rules apply to subsequent project work and do not retroactively relocate
  project history during an upgrade.

- Clarity now uses Delegated / Escalation / Reserved decision classes. Reversible implementation,
  commit, temporary branch/worktree, bounded replanning, and internal-integration choices are
  Delegated by default; uncertainty alone no longer creates an approval gate.
- `clarity-bootstrap` is infer-first and asks only for material gaps rather than requiring approval
  of its inferred document, starter, skill, Git, and commit choices.
- `plan-driven-build` replaces universal scope/merge gates with impact gates, allows local reversible
  plan corrections inside approved intent, and treats merges from orchestrator-created worktrees
  back to the owning task branch as internal execution plumbing.
- Review/build/verification now consume the same frozen context pack instead of independently scanning
  project documentation; plans must cite exact Markdown headings for large documents.
- Project documentation now has hot/warm/cold lifecycle rules. Superseded ADR bodies, terminal story
  detail, resolved debt, and historical incident/release records move under `docs/archive/` while
  active documents retain only current truth and compact indexes.
- `project-driver` may form waves of at most two dependency-independent increments, using separate
  worktrees, distinct profile leases where available, no worker-to-worker synchronization, serialized
  integration, and a single writer for shared coordination documents.
- Codex dispatch now uses JSONL execution events and records native input, cached-input,
  cache-write-input, output, reasoning-output, and total token usage in the ledger.
- The Java agent starter was reduced from roughly 40 KiB to about 14 KiB while retaining its core and
  stack-profile rules, leaving headroom for nested project instructions.
- Discipline skills now expose integration contracts for conditional use by `plan-driven-build`,
  keeping verification, debugging, review, and branch-closeout policy modular while the orchestrator
  retains workflow state, dispatch, runtime policy, and material impact gates.
- Implementation dispatches now fail closed unless an exact model and positive rollout-token budget
  are explicit. Profile selection determines which subscription pays; it can no longer silently
  change the model used for code-writing work.
- `dispatch.sh` now enforces phase permissions, forwards Codex's native rollout budget, preserves
  raw stdout/stderr per foreground attempt for reliable failure classification, and records the
  execution ceiling in its ledger and summaries.
- Background dispatches now validate supplied model evidence before writing a success sentinel and
  classify rollout-budget exhaustion and routing failures in the same ledger contract as foreground
  dispatches.
- Added GitHub Actions verification for all five shipped shell regression suites, including new
  coverage for pinned Implementation models, rollout budgets, background model mismatches, phase
  enforcement, and stderr-only rate-limit/budget failures.

## [4.2.0] – 2026-09-17

### Changed

- Background dispatch guidance now prefers harness task notifications over `ScheduleWakeup`,
  arbitrary delays, or duplicate sentinel-polling loops, while retaining bounded sentinel polling
  for plain CLI environments without task notifications.
- `plan-driven-build` dispatches now run a bounded Git/environment preflight, classify retryable
  failures, cap read-only retries, record a compact attempt ledger, and support fail-closed model
  evidence for parent and child agents. Dispatches also carry an explicit execution phase.
- The five discipline skills now expose integration contracts and `plan-driven-build` invokes them
  conditionally at debugging, verification, review, and branch-closeout boundaries.

## [4.1.0] – 2026-09-12 *(never tagged; shipped in v4.2.0)*

### Added

- Five new discipline skills, each self-contained under 320 words, applying to any task rather than
  to one named workflow: `verification-before-completion`, `systematic-debugging`,
  `requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch`. `skills/README.md`
  documents them as independent of the three workflow skills and of each other.
- `skills/README.md` gained a `Writing or auditing a skill` section: required frontmatter fields,
  the rule that a skill's `description` states only its trigger and never summarizes its procedure
  (an agent that reads a summarized workflow tends to follow the summary instead of opening the
  file), when extra files are warranted over a single `SKILL.md`, and a preference for tables and
  guardrail lists over prose and flowcharts.
- `framework/scripts/check-version-consistency.sh` and `framework/scripts/lint-shell.sh`, each with a
  regression test under `framework/scripts/tests/`, automate the release procedure's version-marker,
  template-footer, and CHANGELOG checks, and run `shellcheck` at warning severity over every tracked
  shell script. AGENTS.md's test list and "files that move together" table now cover
  `framework/scripts/`.
- `plan-driven-build/SKILL.md`'s Step 3 now scans the plan itself once more before presenting it —
  placeholders, self-contradicting tasks, and two-ways-to-read requirements — bounded to the plan
  text already in hand, not the source-diff reading the orchestrator's context budget forbids.

### Changed

- `description` fields on `clarity-bootstrap`, `plan-driven-build`, and `framework-update` rewritten
  to state only their trigger, matching the rule above; the prior wording summarized each skill's
  steps, which the same rule identifies as the failure mode it exists to prevent.

## [4.0.0] – 2026-09-11

### Changed (breaking)

- `plan-driven-build`'s `dispatch.sh` now resolves which CLI and model runs each dispatch from
  aimux's own `~/.aimux/config.yaml` instead of a hardcoded `codex` binary and a reimplemented
  `CODEX_HOME` account switch. The dispatch contract changed:
  - `--account NAME[,NAME...]` → `--profile NAME[,NAME...]` (an ordered pool of aimux **profile**
    names, each looked up in `~/.aimux/config.yaml`).
  - `--cli` removed — the CLI now comes from the resolved profile's `cli` field. Switching a
    level's tool is `aimux profile update <name> --cli <cli>`.
  - `--fallback NAME` removed — append `NAME` to the `--profile` list instead.
  - The old `--profile` account-alias is removed; `--profile` now means the aimux profile pool.
  - A pool entry written `cli:NAME` runs that CLI directly with no aimux wrapper and no
    subscription separation — an explicit opt-in fallback, reported on a `FALLBACK:` line.
  - The `DISPATCH` summary line reports `profile=` instead of `account=`.
- `docs/00-ai-context.md`'s AI-workflow runtime-contract table: the "Agent / account pool" column
  is now "Agent / profile pool", and its Model column is a per-dispatch override only (the profile
  carries its own model).

### Migration — projects running `plan-driven-build`

1. `dispatch.sh --account X` → `dispatch.sh --profile X`. A pool stays comma-separated.
2. `dispatch.sh --cli codex` → drop it. Ensure each named profile exists in aimux and is
   authenticated: `aimux profile add <name> --cli codex && aimux auth login <name>`.
3. `dispatch.sh --fallback Y` → append `Y` to the `--profile` list.
4. No aimux installed? Pass `--profile cli:codex` to run codex directly (unseparated), or install
   aimux and add a profile.
5. `docs/00-ai-context.md`: rename the "account pool" column to "Profile pool"; the values are now
   aimux profile names, which already imply the CLI and model.
6. Re-run `framework-update` to refresh the skill copies and the template.

## [3.6.0] – 2026-09-08

### Added

- `docs/00-ai-context.md`'s AI workflow section gained a `Default gate profile` field, and
  `plan-driven-build`'s step 1 now proposes it instead of always defaulting a new plan to
  `semi-automatic`. On a real project the looser profile was re-authorized by hand at least 5
  separate times over two weeks as trust in the workflow grew — a persistent per-project setting
  captures that once.
- `plan-template.md` and `templates/plan.md` (kept identical) gained a third `## Steps` callout: in
  a whole-module compilation language (Java, C#, Go), a step must not write a test referencing a
  production symbol a later step introduces — the module fails to compile, not just to pass, so
  Implementation cannot improvise the missing type. Observed on a real Java plan that split test
  authoring from the implementation it exercised across separate steps.
- `plan-driven-build/SKILL.md`'s Step 0 prerequisite that the working tree be clean now allows a
  user-confirmed exception when the dirty paths belong to other in-flight work (e.g. a concurrent
  agent on the same tree), recorded under the journal's Deviations rather than assumed silently.
  `journal-template.md` gained a matching Deviations bullet. Observed blocking Step 0 twice on a
  real project before being resolved ad hoc.
- `templates/00-ai-context.md`'s `Current status` section gained a callout that it is a snapshot,
  not a log, pointing delivered-FR history to `08-change-management.md` §3 instead. A real project's
  copy of this section grew to over 60% of the document across two weeks before being pruned.
- `framework-update/SKILL.md`'s Step 5 project-owned merge procedure now names the orphaned-content
  heading explicitly (`## Parked content (no matching section in current template)`) and requires
  re-attempting to place previously parked entries against the current template on every subsequent
  run, before parking anything new. Without it, content parked once stayed parked across every later
  release even after a matching section reappeared.
- `plan-template.md` and `templates/plan.md` (kept identical) gained a Definition of Done note: a
  condition that checks an **Excluded** boundary held must scan the whole diff or package, not a
  single named file or class. A narrower check had repeatedly passed while other excluded files were
  touched elsewhere in the same change.
- `plan-driven-build/SKILL.md`'s background-build wait loop now compares `build.log`'s size across
  the wait window and flags a live-but-unchanged log as a likely stall, instead of relying on `kill
  -0` alone. A live PID proves the process exists, not that it is making progress — observed hanging
  silently three separate times on a real project.
- `plan-driven-build/SKILL.md`'s Step 4 background-dispatch guidance now warns against wrapping
  `dispatch.sh --background` in a second layer of backgrounding (`&`, an outer `nohup`, `disown`).
  On a real project a double-backgrounded orphan outlived its own round and later overwrote another
  round's `--log`/`--out` path, which looked like a hostile concurrent writer until traced.
- `plan-driven-build/SKILL.md`'s usage-limit-mid-run guidance now covers borrowing an account from a
  different level's pool for the one blocked call, logged under the journal's Deviations, before
  falling back to stop-and-report or `aimux handoff`. A real project needed this in both directions
  when one level's pool ran out mid-plan while the other still had headroom.
- `plan-driven-build/SKILL.md`'s Step 1 now asks for a full diagnostic sweep before writing `TASK`
  when the task fixes a defect suspected to recur across a family of similar units. A real project
  needed five separate build-and-reverify rounds to work through five sibling test classes because
  each round only surfaced the next one.
- `plan-template.md` and `templates/plan.md` (kept identical) gained a fourth `## Steps` callout: a
  schema-wide directive ("all N tables") must name every affected table explicitly and state what is
  excluded and why, since a count drifts silently as the schema section is edited later.
- `templates/04-data-model-api.md`'s "Data lifecycle and integrity" section gained a rule that an
  append-only or immutable audit table must reference the mutable entity it observed by a plain
  identifier column, never an enforced foreign key — an enforced FK to a mutable row blocked routine
  cleanup and broke test teardown twice on a real project.

### Changed

- `README.md`'s "New project" getting-started step replaced the manual "copy `skills/clarity-bootstrap/`
  to both runtime roots" instruction with a two-command `curl`/`cp` one-liner that fetches
  `SKILL.md` directly, so bootstrapping a new project no longer requires a separate clone of this
  repository first.

## [3.5.0] – 2026-09-03

### Added

- `agents/java-application.md` § Persistence Tests gained guidance on isolating test state when
  test classes share one Testcontainers instance for speed: each test must leave the database as it
  found it (truncate or roll back), never assume execution order. On a real Spring Boot project,
  exactly this cross-contamination pattern cost five separate remediation runs before the actual
  isolation gap was found.
- `dispatch.sh` gained `--mode danger-full-access`, which removes codex's macOS sandbox entirely.
  Scoped to the one case that needs it: Playwright/Chromium's Mach-port rendezvous IPC is denied
  under `--mode workspace-write` (`bootstrap_check_in ... MachPortRendezvousServer: Permission
  denied (1100)`), confirmed against a two-week production run where the same Chromium binary
  launched cleanly unsandboxed on the same machine. `--network` now also applies under this mode.
- `plan-template.md` and `templates/plan.md` (kept identical) gained guidance under `## Steps`: a
  step whose Verification launches a real browser must be its own step, dispatched under
  `--mode danger-full-access` instead of `workspace-write`; and a preference for `(cd dir && cmd)`
  subshells over chaining a relative `cd` into a Verification line, after a chained `cd` left the
  shell in the wrong directory and produced a false "JAR not found" past a successful build.
- `plan-template.md` and `templates/plan.md` `## At closeout` gained a check for whether
  `docs/02-requirements.md` §2.6 has passed roughly 20 active stories without being split into
  `docs/02-user-stories.md` — observed reaching ~4x that threshold unsplit on a real backlog.
- `templates/08-change-management.md` gained a `Decision log` section (Date / Status / Scope plus
  prose), validated against a real project that used the same ad hoc pattern at nearly every plan
  closeout across a two-week run — the plan template already asked "what belongs in
  `docs/08-change-management.md`?" without the template offering a place to answer it.

### Fixed

- `prompts/1-plan.txt` told the planning agent to "touch no file other than the one you are writing
  to," but that dispatch runs under `--mode read-only`, where the agent has no file-write access at
  all — it must reply with the finished plan as its chat message, not attempt to save one. The
  prompt now also requires verifying a cited path exists before including it in the plan.

## [3.3.0] – 2026-08-19

### Fixed

- `ai-usage-guide.md` § 5 still required the review level to use a different account from the plan's
  author, contradicting the rule stated everywhere else in this release. Accounts distribute cost;
  prompts distribute judgment.
- `plan-driven-build/SKILL.md` step 8 referred to the plan's `Vid avslut` section, a heading that no
  longer exists — the template names it `At closeout`. An orchestrator following the instruction
  literally looked for a section that was not there.
- `clarity-bootstrap` step 6 described a marker block without naming the file it belongs in, and its
  `agents-starter` placeholder still read `inga`. The marker now has a named destination and the
  placeholder is English.
- The `skills:` ownership list `framework-update` depends on had no home in
  `templates/00-ai-context.md`, so it could never exist in practice and every update fell back to
  asking the user which skills were Clarity-owned.
- `documentation-guide.md` § 13 introduced the four-level runtime contract with a colon, then placed
  two paragraphs on file ownership before the list that answered it.
- The review dispatch in `plan-driven-build` step 2 took no model override while steps 1, 4, and 5
  did, so a project setting a reasoning model got it everywhere except the review.
- `settings.example.json` anchored its patterns on literal paths (`mkdir -p docs/plans/`,
  `cp .agents/skills/plan-driven-build/`) while `SKILL.md` runs those commands through variables
  (`mkdir -p "$RUN"`). Permission patterns match the command text before expansion, so the file
  prompted for exactly the commands it was meant to pre-approve. The patterns are now the plain
  verbs, and `setup.md` explains the matching rule and states which half of the file is load-bearing:
  `deny` mechanizes the reading budget, `allow` is adjustable convenience.
- `templates/08-change-management.md` was titled "Change Log & Technical Debt" while every reference
  to it — the README ownership table, `documentation-guide.md` §11, the plan template's closeout
  questions — calls it Change Management. It also lacked the `Status` field and the `Version history`
  section every other document-style template carries; `09-visual-profile.md` lacked the same
  section.
- `templates/08-change-management.md` §4 sent full post-mortems to `/docs/incidents/`, a path the
  framework defines nowhere: no template, no entry in the README project structure, and nothing
  selectable in `clarity-bootstrap`. The incident table is the record; a project that writes longer
  post-mortems links to them from it and chooses where they live.
- `templates/06-test-documentation.md` §3 used `TC-001` and `TC-001-2` for its own test-case examples
  while §2 defines the format as `TC-[story-ID]-[number]` and demonstrates `TC-FR001-001`. The
  traceability table in `02-requirements.md` already followed the convention; only §3 diverged.
- The four dispatch blocks in `plan-driven-build/SKILL.md` tested `[ -n "$MODEL_REASONING" ]`
  unguarded while step 0 told the orchestrator it could "leave empty" — an orchestrator that left the
  variable unassigned rather than assigned-empty hit `parameter not set` under `set -u` instead of
  falling back to the account's own model. The tests are now `${VAR:-}` and step 0 shows the
  assignment explicitly.
- `clarity-bootstrap` used "roughly 20 stories" as the threshold for splitting the backlog into
  `02-user-stories.md`, while the guide and both templates say "roughly 20 **active** stories".
  Dropped stories keep their IDs and stay listed, so counting them would split a document earlier
  than intended.
- `AGENTS.md` had no rule keeping the story block in `templates/02-requirements.md` §2.6 identical to
  the one in `templates/02-user-stories.md`. Splitting a backlog moves stories between the two, so a
  field added to one and not the other disappears on the move — the same class of drift the existing
  `plan.md` / `plan-template.md` row already guards against.
- Four starters told an agent that "completion notes always include modified files", the exact
  opposite of the rule the other four and `prompts/4-build.txt` state: do not list changed files,
  the diff already shows them. `agents/macos-swift.md` carried both — the corrected rule in its
  Workflow and the old one in its Definition of Done. A dispatched agent in a Java, Swift, R/Shiny,
  or iOS project therefore received contradictory reporting instructions from `AGENTS.md` and the
  build prompt, and spent report budget listing what the diff already showed. An earlier release
  fixed the Workflow lines in four starters and never reached the Definition of Done lines.
- `agents/README.md` did not say how a starter's Definition of Done relates to the project's own in
  `docs/06-test-documentation.md` §8. Both carry the name; the starter's is the stack baseline and
  the project's is authoritative.
- `plan-driven-build/setup.md` § 3 listed only `docs/plans/.runs/` as the project's `.gitignore`
  entries, contradicting its own § 2 — which calls `.agents/build-env.local.sh` "gitignored
  machine-specific override" and tells Maven projects to put the dependency cache under `.m2/` and
  "gitignore it" — and contradicting `clarity-bootstrap`, which adds all three automatically. Anyone
  setting the workflow up by hand therefore committed another developer's toolchain paths and a
  dependency cache. All three are now listed, each with the reason it is excluded.
- `README.md`'s Ownership table covered only `CLAUDE.md`, `AGENTS.md`, and `docs/` — but
  `framework-update` declares that section normative and reads it to decide what it may replace, and
  the paths with the most delicate rule were missing from it: the managed skill directories, whose
  ownership is name-scoped rather than wildcard-scoped. The rule existed in `skills/README.md` and in
  the update skill's own prose, just not in the place both point at. The table now carries it.
- Five templates carried no `*Clarity Framework vX.Y.Z*` footer: `01-vision-scope.md`,
  `02-requirements.md`, `02-user-stories.md`, `03-sad.md`, and `08-change-management.md`, which also
  ended mid-table with no closing separator. `framework-update` step 2 falls back to that footer to
  detect a project's framework version when `00-ai-context.md` is absent — and the documents that
  lacked it are exactly the minimum set a personal or side project adopts, so the fallback failed
  for the projects most likely to need it. The release checklist in `AGENTS.md` gained a step for
  this: its existing check compares markers against each other and therefore cannot see a missing
  one.
- `render-update-commit.sh` emitted its commit message in Swedish — `"[minor] Uppdatera Clarity
  Framework till vX.Y.Z"` — so every project that ran `framework-update` got a Swedish commit in its
  history, against the repository rule that all framework content is English. Its regression test
  asserted the Swedish string, so the suite stayed green while the output was wrong.
- `AGENTS.md` never told anyone to run the three shipped regression tests. Commit discipline required
  a CHANGELOG entry, consistent guides, and updated version markers, but said nothing about tests —
  which is how the defect above survived. Running them is now part of a complete commit when a
  shipped script changes, with a note that a green assertion can lock in a defect just as easily as
  it can catch one.
- Nothing stated plainly that `plan-driven-build` requires a second AI CLI. `dispatch.sh` stops hard
  without one, but `README.md` and `skills/README.md` described dispatch to "other CLIs or accounts"
  as though a single-CLI project could still run the workflow. Both now say it outright, as does the
  skill's prerequisite list.
- `README.md`'s repository structure omitted the framework repo's own `AGENTS.md` and `CLAUDE.md`.
- `agents/java-application.md`, `agents/macos-swift.md`, and `agents/r-shiny.md` still routed ADRs to
  `docs/08-change-management.md` after the ADR home was settled, so a starter contradicted the guide
  it points at. They now name `03-sad.md` §6 as where an ADR is written and describe `08` as the
  index of superseded ones.
- `agents/generic.md` — the neutral fallback used when no stack starter matches — never mentioned
  `docs/03-sad.md`. Every other starter reads it; the one meant to work anywhere omitted the
  document that answers where a change belongs.
- ADRs had three homes described across the framework, and `README.md` contradicted itself in one
  file: line 31 placed them in `03-sad.md`, line 108 in `08-change-management.md`. The templates
  already implemented a coherent split that none of the prose described. Confirmed and written down:
  ADRs are authored in `03-sad.md` §6, next to the architecture they explain, and
  `08-change-management.md` §2 is an index of which ones were superseded so the history survives a
  SAD rewrite. `README.md`, `documentation-guide.md` §3/§6/§11, `templates/00-ai-context.md`, and
  both templates now say the same thing.
- "Definition of Done" named four different things: a document-completeness checklist in four
  templates, the project's story-level DoD in `06-test-documentation.md`, the plan's own DoD, and a
  framework-level checklist in the documentation guide. `plan-driven-build` step 5 verifies "each
  condition under Definition of Done", so the collision was operational, not just editorial. The
  document-completeness checklists in `04`, `05`, `07`, and `09` are now **Document completeness**,
  the guide's §14 is **Documentation completeness checklist**, and *Definition of Done* means only
  the project's DoD and a plan's DoD.
- `README.md` described `framework/PROJECT-INSTRUCTIONS.md` as a template for Claude Code and Codex.
  Its content is for chat-based projects — project knowledge plus custom instructions — while
  `AGENTS.md` is what governs the CLI clients.
- `agents/README.md` prescribed a heading structure only one of eight starters followed. It now
  requires the three sections all of them share — Workflow, When You Are a Dispatched Agent, and
  Definition of Done — plus an opening rules section under either accepted name, and leaves the rest
  to the stack. A starter for shell scripts and one for a Java build do not have the same shape.
- `setup.md` § "Implementation and the network" used `--account implementation` as its example,
  contradicting § 1's own rule against naming or using a subscription after the level it fills. Now
  reads `--account "$ACCT_IMPLEMENTATION"`, matching `SKILL.md`. The § 4 setup-verification example
  had the same problem with a literal `reasoning` account name; replaced with a placeholder.
- `plan-driven-build` now tells the orchestrator how to handle an Implementation stop caused by an
  internally inconsistent plan. It must propose the smallest concrete scope correction, stop for
  approval, patch the plan and journal after approval, and then re-dispatch instead of handing the
  diagnosis back to the user as an open-ended choice. *(Was 3.2.2, never tagged.)*
- `dispatch.sh --background` now starts the build child through `nohup` and writes a
  `DISPATCH child started` marker to the log. Some CLI harnesses can clean up ordinary background
  children when the short-lived wrapper command exits; the symptom is a vanished PID, empty log, and
  no sentinel. The marker makes that failure distinguishable from a build that started and failed.
  *(Was 3.2.1, never tagged.)*

### Added

- `agents/hugo-static-site.md` — a starter for static websites built with Hugo. Neither
  `vanilla-web-spa.md` nor `generic.md` fits: Hugo has a build step, a templating language, a content
  model with two bundle types, and its own development server. The mandatory core carries the rules
  that break Hugo projects most often — never edit a theme in place but override it from the
  project's own `layouts/`, and know that `assets/` is processed while `static/` is copied verbatim.
  Optional profiles cover the three theme models (project-owned layouts, Hugo Module, Git submodule),
  Tailwind and plain CSS, multilingual sites, and deployment, so one starter serves a one-page site
  and a large documentation site without either carrying the other's machinery. Verification is
  Playwright against `hugo server` plus axe, matching the other web starters, with an explicit note
  that a green `hugo` build is not verification.
- `agents/hugo-static-site.md` gained a **Third-Party Assets and Dependencies** profile, following the
  precedent set by the Dependency Policy profile in `agents/java-application.md`: the starter carries
  the routes and their costs, while which library a project uses is an ADR in `docs/03-sad.md` §6.
  It names the three ways to bring an asset in — `js.Build`, vendored, CDN — and states that a CDN
  reference sends every visitor's IP to a third party before consent, which is why self-hosting is
  the default and why an approved CDN reference needs Subresource Integrity.
- The Hugo Module profile was widened from themes to modules generally. A module may provide a single
  partial, shortcode, or asset rather than a whole theme, and `module.mounts` remaps where its files
  land — an architectural change rather than configuration tidying.
- `dispatch.sh --cli NAME` selects a CLI adapter, defaulting to `codex`. Everything tool-specific —
  binary name, how sandbox, approval, output-file, network and model are spelled, and which
  configuration-directory variable the account pool sets — is confined to one adapter block and one
  `cli_exec` branch. Previously `SKILL.md` told a project to change tools by editing `dispatch.sh`
  and `prompts/`, which contradicts the rule that a copied skill is framework-owned, must not be
  edited, and is replaced wholesale on update: the edit would have been reverted at the next
  `framework-update`. Selecting a tool is now a flag; supporting a new one is a framework change.
  `codex` remains the only adapter implemented.
- `dispatch.sh --account` now accepts a comma-separated, priority-ordered pool of aimux accounts
  instead of a single name. Resolved once per dispatch: `read-only` dispatches retry the next
  account in the pool automatically when one fails (side-effect-free, safe to retry);
  `workspace-write` dispatches pick the first account whose profile exists and never retry after
  launch, because a failed build cannot be safely resumed on a different account without knowing
  what it already wrote. Rate-limit detection is unverified — a retry currently fires on any
  non-zero codex exit, which may also retry a genuine task failure. Flagged in the script's own
  header comment.
- `dispatch.sh --model NAME`, passed straight through to codex independent of which account in a
  pool ends up running the dispatch. Lets a pool of otherwise-interchangeable accounts share one
  capability tier instead of requiring each account to carry its own `aimux profile update -m`
  config. The exact codex flag is unverified against the installed CLI version — check
  `codex exec --help` first, per the skill's existing setup convention for unverified flags.
- `tests/dispatch-test.sh`: coverage for pool retry on `read-only` failure, no retry on
  `workspace-write` failure, the logged-in-account fallback message, and `--model` pass-through.
- A **Clarity-managed setup** block in `templates/00-ai-context.md` holding `version`, `updated`,
  `agents-starter`, `skills`, and `skill-paths`. `clarity-bootstrap` writes it and `framework-update`
  reads and refreshes it; its `skills:` line is the ownership boundary that separates a Clarity skill
  from a project- or third-party-owned one.

### Changed

- Review no longer requires a different aimux account from Reasoning. What separates them is a
  different prompt file (`prompts/2-review.txt` vs `prompts/1-plan.txt`), not a different
  subscription — the earlier requirement conflated judgment independence with billing separation
  for no real benefit. `SKILL.md`, `setup.md`, and `templates/00-ai-context.md`'s runtime contract
  table updated accordingly; the table also gained a Model column, independent of the account pool
  column.
- `setup.md` no longer narrates prior skill behavior ("an earlier version of this skill required a
  distinct Review account", "the dispatcher previously set only the sandbox") — it states the
  current rule only. The history stays in this changelog, not in the living documentation.

## [3.2.0] – 2026-08-13

### Added

- `plan-driven-build` now supports an explicit `dispatch.sh --env-file FILE` hook for project-owned
  build environment bootstrap. The dispatcher stays language-agnostic: Java, Node, Go, and other
  toolchains belong in the project's env file, not in the workflow infrastructure.
- Step 4 documents the standard build-env paths, `.agents/build-env.sh` for portable committed
  bootstrap and `.agents/build-env.local.sh` for gitignored machine-specific overrides. The run
  journal now records which env file was used and any environment corrections made during the build.
- `clarity-bootstrap` adds `.agents/build-env.local.sh` to `.gitignore` when `plan-driven-build` is
  selected, matching the new local override convention.
- The build-env guidance now covers workspace-local dependency caches, including Maven
  `maven.repo.local` under `.m2/repository`, so dependency resolution can write inside the sandbox
  without granting access to user-level caches such as `~/.m2`.

### Changed

- Levels are bound to aimux accounts through the project's runtime contract instead of by name.
  `setup.md` previously told projects to create accounts called `reasoning`, `implementation`, and
  `review`, which contradicted the framework's own doctrine that an aimux account selects which
  subscription pays and is not a persona. An account is a subscription; naming one after a level
  collapses the two and makes that subscription unusable for any other level.

  The `Agent / account` column in `templates/00-ai-context.md` is now the mapping. Step 0 of
  `plan-driven-build` reads it into `ACCT_REASONING` / `ACCT_IMPLEMENTATION` / `ACCT_REVIEW`, and
  the dispatch commands pass those variables. Any account may fill any level, one account may fill
  several, and a project may hold any number of subscriptions — changing which one pays for a level
  is an edit to that table and nothing else. `dispatch.sh` is unchanged; it already took
  `--account NAME` generically.

- Step 0 verifies each mapped account's directory exists and prints `ok` or `MISSING` per level,
  replacing a prerequisite that asked the reader to eyeball `aimux profile list`. A level whose
  account is missing runs on the logged-in account with cost unseparated — previously visible only
  as a `FALLBACK:` line per dispatch, which is easy to scroll past and gives no signal until a usage
  report weeks later shows every session attributed to one account.

- The run journal records the account that actually paid for each step, rather than a level name
  that says nothing about which subscription was billed.

- `setup.md` states that spreading load across subscriptions is a change to the mapping between
  runs, not a rotation within one: rotating per dispatch starts every dispatch on a cold prompt
  cache and can land the review on the subscription that drafted the plan.

- `docs/00-ai-context.md` now treats the build environment as part of the AI runtime contract, so a
  project can state both the toolchain bootstrap path and the build-level guard that fails when the
  wrong runtime is active.
- The Java AGENTS starter now calls out build-level Java version enforcement, such as Maven Enforcer,
  as the source of truth when a project has a fixed Java baseline.

## [3.1.0] – 2026-08-13 *(never tagged; shipped in v3.2.0)*

### Changed

- The default gate profile is `semi-automatic` instead of `interactive`. A gate belongs where a
  decision is the user's and hard to walk back — scope, before any code exists, and merge, before
  the work reaches the shared branch. A commit inside a round is reversible and touches nobody else,
  so stopping there bought a confirmation rather than a decision. `interactive` stays available for
  unfamiliar or risky work. `templates/plan.md` and its copy state the reasoning.
- `dispatch.sh` takes `--account` rather than `--profile`, and reports `account=` and
  "no aimux account 'implementation'" rather than "no aimux profile". `--profile` is kept as a
  deprecated alias, so existing invocations and the regression test still pass. An aimux account
  selects which subscription pays; naming it a profile suggested a missing behavioral persona and
  collided with both the Codex profile and the plan's gate profile.

### Fixed

- The build dispatch had no waiting mechanism. Step 4 said to poll the sentinel but never said when,
  how often, or that the orchestrator must block — so it announced it was watching, ended its turn,
  and the run stalled until the user asked about it. Step 4 now carries a bounded blocking wait that
  distinguishes three outcomes: sentinel written, process still alive, and process gone without a
  sentinel. The last case is a killed build leaving a partial tree; without the `kill -0` check it
  was indistinguishable from a slow build, so waiting on it never ended.
- The build dispatch could not resolve dependencies. `workspace-write` denies network access by
  default, and `-a never` — which is what stops a background dispatch from hanging on a prompt
  nobody answers — leaves the build no way to ask for it, so any download failed the run. Step 4
  now passes a new `dispatch.sh --network` flag that sets `sandbox_workspace_write.network_access`
  for that single dispatch. The read-only levels keep the default, the account's stored
  configuration is untouched, and the sandbox still confines writes to the workspace. `--network`
  is rejected for any mode other than `workspace-write`.

## [3.0.1] – 2026-08-13 *(never tagged; shipped in v3.2.0)*

### Fixed

- `clarity-bootstrap` left a project without version control on first run. The Git decision sat in
  the guardrails, before the questions and before the step 4 approval gate, and produced only a
  report — so the user was asked about documents, starters, and skills but never about Git, and
  learned only at step 6 that `.gitignore` handling, `git check-ignore` verification, and the
  bootstrap commit had all been skipped, leaving the documents unversioned in a framework whose
  second core principle is *documentation as code*.

  Initialization is now a question in step 1, part of the proposal in step 4 with its consequences
  stated, and the first action of step 5, so files land inside the bootstrap commit instead of
  arriving as untracked clutter. Step 6's Git-dependent checks are unconditional again, with a
  single explicit closing note reserved for the one path that still lacks a repository — the user
  declining the recommendation.

  Detection distinguishes three states and compares the toplevel with `-ef` rather than by string,
  so a symlinked repository root is not misread. A directory already inside another repository is
  never initialized again, which would nest one repository in another.

## [3.0.0] – 2026-08-13 *(never tagged; shipped in v3.2.0)*

### Breaking changes

- `CLAUDE.md` contains exactly `@AGENTS.md` and nothing else. It is a pointer that lets Claude Code
  load what Codex reads directly; it is no longer the home for project-specific instructions.
- Everything project-specific lives in `docs/`, routed to the document that governs it. `README.md`
  carries the routing table: architecture to `03-sad.md` with ADRs in `08-change-management.md`,
  behavior to `02-requirements.md`, data and interfaces to `04-data-model-api.md`, delivery to
  `05-deployment-view.md`, test rules to `06-test-documentation.md`, operations to `07-runbook.md`,
  visual rules to `09-visual-profile.md`, and everything else to `00-ai-context.md`.
- Precedence changed. It was: session instruction, `CLAUDE.md`, `AGENTS.md`, skill, `docs/`. It is
  now: session instruction, `docs/`, `AGENTS.md`, skill. `CLAUDE.md` is absent because it holds no
  rules.

**Migration.** A project with content in `CLAUDE.md` below the import must move it into the `docs/`
document that governs each rule, then reduce `CLAUDE.md` to the single line. `framework-update`
detects the content, proposes a destination per rule, and reduces the file only after that migration
is approved — it never silently discards a project's rules.

### Added

- A `Project conventions` section in `templates/00-ai-context.md` as the home for agent-facing rules
  that no numbered document covers, kept short and pointing decisions at ADRs.
- An `Ownership` section in `README.md` stating what each of the three files holds, and the same
  division in `framework/documentation-guide.md` §13.

### Changed

- `agents/README.md`, all eight stack starters, `skills/README.md`, both skills, `templates/plan.md`
  with its `plan-driven-build/plan-template.md` copy, and all four dispatch prompts now point at
  `docs/` instead of `CLAUDE.md` for project-specific rules.
- `clarity-bootstrap` and `framework-update` treat project content found in `CLAUDE.md` as
  project-owned: it must be migrated to `docs/` with approval before the file is reduced.

## [2.2.0] – 2026-08-12

### Added

- A sizing rule for plans: one plan is one mergeable increment — the smallest change that can merge
  on its own without leaving the product broken or half-migrated, usually a single user story. The
  rule, its size test, and its lower bound are stated in `templates/plan.md`, its
  `skills/plan-driven-build/plan-template.md` copy, and `framework/ai-usage-guide.md` §9.
  `prompts/1-plan.txt` now instructs the planning level to plan only the first increment when the
  task spans more, and to list the rest under `Excluded` rather than compressing scope by making
  steps vaguer. A milestone is delivered by a sequence of plans; it lives in the story map's release
  slices and in Change Management, not in a plan.

### Fixed

- `skills/plan-driven-build/SKILL.md` step 2 dispatched `--profile granskning`, but `setup.md`
  creates the account as `review`. The review level therefore never found its profile and always
  fell back to `reasoning`, silently defeating the account separation the step exists for.
- `skills/plan-driven-build/SKILL.md` referred to a plan field named `Rapportbudget`; the template
  emits `Report budget`.
- Remaining Swedish placeholders in the `templates/00-ai-context.md` technology-stack table
  (`t.ex.` and `Databas`), missed by the v2.1.0 language sweep.

## [2.1.0] – 2026-08-12 *(never tagged; shipped in v2.2.0)*

### Added

- User stories are documented as the unit of product work rather than only a requirement format.
  `templates/02-requirements.md` gains a role table with stable role IDs, an INVEST quality bar with
  behavior-based splitting guidance, a story lifecycle, a Definition of Ready, an epic overview, and
  per-story status, size, and dependency fields.
- Visual requirements views: a Mermaid story-lifecycle state diagram, a Mermaid journey diagram for
  the story-map backbone, a release-slice story-map table, and a Mermaid traceability chain from a
  Vision & Scope goal through epic, story, acceptance criterion, and test case to the release.
- `templates/02-user-stories.md` for projects whose backlog outgrows the requirements document.
  Adopt it past roughly 20 active stories or more than one backlog owner; the roles, quality bar,
  lifecycle, story map, epic overview, priorities, and traceability stay in `02-requirements.md`.
- `templates/plan.md` and its `skills/plan-driven-build/plan-template.md` copy gain a `Delivers`
  field naming the story IDs a plan implements, a requirements row in “Context to read first”, a
  Definition of Done condition citing acceptance criteria by ID, and a closeout question that writes
  story status and traceability back before the plan is deleted. Plans cite story IDs and never copy
  acceptance criteria, because the plan is transient and the requirements document is authoritative.
- Role IDs in `templates/01-vision-scope.md` §3 so that stories name a role defined in scope.

### Fixed

- `skills/plan-driven-build/SKILL.md` looked for a plan field named `Grindprofil` with the profile
  values `interaktiv`, `halvautomatisk`, and `obevakad`, none of which the plan template has emitted
  since v2.0.0. The gate-profile table, the scope gate, and the commit gate now match the template's
  `Gate profile` field and its `interactive` / `semi-automatic` / `unattended` values.
- Swedish text left after the v2.0.0 translation: `Versionshistorik`, `Prioritet`, `Krav`,
  `Kort storytitel`, and `Komponent i SAD` in `templates/02-requirements.md`, and the performance
  NFR row in `templates/00-ai-context.md`.

## [2.0.5] – 2026-08-11

### Changed

- Restored detailed test-documentation guidance, including the test pyramid, traceability matrix,
  visual UX verification records, test data, execution evidence, and exception handling.
- Restored detailed runbook guidance, including operational ownership, lifecycle commands, release
  procedures, backup and restore, troubleshooting, incident response, and smoke tests.

## [2.0.4] – 2026-08-11 *(never tagged; shipped in v2.0.5)*

### Changed

- Restored the detailed deployment-view guidance, including infrastructure topology, service
  configuration, secrets, CI/CD stages, release traceability, observability, backups, recovery,
  rollback, and production UX verification.

## [2.0.3] – 2026-08-11 *(never tagged; shipped in v2.0.5)*

### Changed

- Restored the detailed data-model and API-contract guidance, including domain relationships,
  physical schema examples, migration strategy, endpoint examples, error registry, and security
  and compatibility rules.

## [2.0.2] – 2026-08-11 *(never tagged; shipped in v2.0.5)*

### Changed

- Expanded the README repository tree with descriptions for framework documents, templates, agent
  starters, skills, scripts, tests, and workflow support files.
- Restored the detailed architecture-template guidance, including context, component, data-flow,
  technology-choice, ADR, quality-attribute, and technical-debt sections.

## [2.0.1] – 2026-08-11 *(never tagged; shipped in v2.0.5)*

### Changed

- Replaced the AI runtime-model section in `AGENTS.md` with the normative release strategy.

## [2.0.0] – 2026-08-11 *(never tagged; shipped in v2.0.5)*

### Breaking changes

- All framework content and file names use English.
- The four-level runtime contract—Orchestrator, Reasoning, Review, and Implementation—is the only
  AI operating model. The former three-step model is removed; no migration mapping is required.
- `aimux` is documented as a multiplexer for separate subscriptions or accounts within one LLM
  provider. It does not create agent personas.
- `docs/.clarity-version` is no longer required. Updates read version markers already present in
  project documents.
- The optional `skills/clarity-bootstrap/agents/openai.yaml` metadata file is removed.
- Swedish framework file names are replaced with English names, including `framework-update`,
  `plan-driven-build`, `requirements`, `data-model-api`, `test-documentation`, `change-management`,
  and `visual-profile`.

### Added

- Required visual UX verification for UI changes, including rendered states, target viewports,
  responsive behavior, accessibility checks, screenshots, and human review.
- English run journals, plan templates, setup documentation, dispatch prompts, and project starters.
- Explicit account separation guidance for agent workflows.

## [1.5.1] – 2026-08-11

### Fixed

- Framework updates allow unrelated dirty source, build, test, and application-configuration paths.
- Update commits use an explicit path list and `git commit --only`.
- Dispatches use stable sentinels, bounded reports, and explicit approval policies.

## [1.5.0] – 2026-08-11

### Added

- `clarity-bootstrap` for need-driven project setup.
- Generic and stack-specific agent starters.
- Plan-driven build regression tests and bounded dispatch reporting.
- The Visual Profile and DTCG design-token guidance for projects with a UI.

### Changed

- Framework-owned files are replaced wholesale; project-owned documents preserve their content.
- Skills are installed identically for Codex and Claude Code.
- API contracts, deployment views, test documentation, runbooks, and change management are linked
  through a consistent numbered document set.

## [1.4.0] – 2026-08-10 *(never tagged; shipped in v1.5.0)*

### Added

- The plan-driven multi-agent workflow with planning, review, implementation, verification, human
  approval gates, run journals, and bounded orchestrator context.
- Dispatch scripts for sandbox, approval, account selection, background execution, and sentinels.

## [1.3.0] – 2026-08-09

### Added

- Deployment View guidance for environments, CI/CD, release traceability, health checks, monitoring,
  and rollback.
- Test Documentation guidance for unit, integration, end-to-end, and accessibility testing.
- Runbook guidance for deployment, operations, backup, restore, and incident response.

## [1.2.0] – 2026-08-08

### Added

- Data Model & API Contract template with contract-first OpenAPI guidance.
- Requirements template with NFRs, user stories, use cases, MoSCoW priorities, and traceability.
- System Architecture Document template with component, data-flow, quality-attribute, and ADR sections.

## [1.1.0] – 2026-08-07

### Added

- Vision & Scope template.
- AI Context Document template.
- Documentation guide and project instruction template.

## [1.0.0] – 2026-08-06

### Added

- Initial Clarity Framework release with the core principles: just enough documentation,
  documentation as code, and clarity over completeness.
