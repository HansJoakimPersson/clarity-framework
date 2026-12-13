# Framework development and local handover

This guide governs this repository, not downstream products. The canonical policy is
[AGENTS.md](../AGENTS.md); the [workflow execution guide](workflow-execution-guide.md)
defines operation domains for downstream projects.

## Branches and authority

- `main`: protected stable integration and signed release source. No direct AI writes.
- `feature/proportional-workflow-execution`: authoritative pending 4.8.0 development branch,
  reused by ChatGPT and local Codex until the owner completes signed integration.
- `dependabot/github_actions/actions/checkout-7.0.1`: separate dependency proposal with a unique
  commit. Assess compatibility before integration; retain until accounted for.
- Temporary isolation only for overlapping writers or safe recovery. No new branch per session.
  Inspect unmerged commits and open PRs before cleanup. No deletion, force push or history rewrite
  without explicit owner approval.

Owner instruction on 2026-12-12 authorizes coherent development and publication to the existing
4.8 development branch, including explicitly marked incomplete verification. It does not authorize
protected-main integration, release, destructive cleanup, permission changes or publication of
sensitive material. Use authorized Git identity and the AI-assisted trailer. This is a record of
the instruction, not a credential or blanket standing authorization beyond the stated scope.

## Local quick start

Reuse the existing checkout. Check its branch, dirty paths, local commits, stashes and worktrees
before switching. Ensure the configured origin is this repository without exposing credentials.
If the branch is not checked out, preserve work first, fetch it and switch explicitly. Proceed
only with a clean worktree. The initial fast-forward makes the new sync script available in an
older checkout; stop if any command fails, especially on divergent history.

```bash
git status --short --branch
git branch -vv
git worktree list
git stash list
git fetch --no-tags origin
git switch feature/proportional-workflow-execution
git merge --ff-only origin/feature/proportional-workflow-execution
bash framework/scripts/sync-local.sh
```

For subsequent iterations run just `bash framework/scripts/sync-local.sh`. It performs no
build, test, push, branch creation, reset or force operation. A local-ahead result means local
commits are retained, not published. Divergence, a dirty tree, wrong branch or failed fetch is a
stop for synchronization only: inspect both histories and reconcile without discarding changes.
Do not start overlapping work while a live owner is active.

The optional common entry point is `bash framework/scripts/clarity.sh help`. From this exact
trusted maintainer checkout, `sync` and `verify --framework` delegate to the existing commands;
consumer commands are described in the security guide. No separate CLI installer is required.

## Deterministic verification

```bash
bash framework/scripts/verify-local.sh
```

The same command is used by existing CI. It runs deterministic regressions, the sync fixture,
context/authority contract checks and exact plan-template parity, then reports aggregate command
success/failure. The current suite has 26 commands (including offline benchmark, continuity and candidate version checks). ShellCheck and GnuPG are
recommended/required respectively for lint/signature verification; a lint skip is not a lint pass.
Candidate version consistency runs in the suite; the default strict release mode still rejects
an undated heading. Before release, fetch historical tags and run the strict check with the
owner-approved dated changelog; no-tag history skips are not release evidence. For actual model behavior run the applicable [proportional workflow acceptance
suite](acceptance/proportional-workflow/README.md) and follow the synchronization matrix in the
[workflow execution guide](workflow-execution-guide.md). Model-service access, real client
authentication, native isolation and independent review cannot be inferred from shell tests.
The fixture-only acceptance harness can also be exercised with
`bash framework/acceptance/proportional-workflow/self-test.sh` (Python 3 and Perl required).
It does not start a model.

## Handover and publication

Use the read-only continuity checkpoint before resuming the existing development branch:

```bash
bash framework/scripts/clarity.sh resume --remote origin --ref refs/heads/feature/proportional-workflow-execution
bash framework/scripts/clarity.sh resume --remote origin --ref refs/heads/feature/proportional-workflow-execution --observe-remote
bash framework/scripts/clarity.sh verify --framework --evidence "$PRIVATE_EVIDENCE_FILE"
bash framework/scripts/clarity.sh resume --evidence "$PRIVATE_EVIDENCE_FILE"
```

The second command contacts the explicitly selected remote without fetching; it is optional.
The evidence path must be a new absolute file in a private owner-controlled directory outside the repository. The verification command
requires a clean baseline when recording evidence, distinguishes skipped lint from a pass,
and retains failures. Source changes detected at completion invalidate revision coverage.
The record contains fixed command names, outcomes, platform and exact
source SHA, not raw logs. It is self-reported, not a signature, and checks only pre/post tracked
and unignored state. Review its limitations and sanitize before any publication. A nonzero
verification exit still requires inspection; a skip is not full verification. The resume helper
never establishes ownership or publication authority. For this maintainer checkout read the
owner mandate in this guide rather than inferring it from a consumer AI Context.


Before editing, inspect current branch/revision, unmerged work, verification evidence and any
active owner. Read the changelog and relevant existing acceptance records. Use the existing
working tree for sequential work. At each coherent increment, update implementation, tests and
guides together; record limitations and source revision. Use the explicit publication scope.
After reviewing the diff, stage intended paths and commit under configured owner identity with
the required trailer. Publish only to the authorized development branch; verify remote revision.

```bash
git status --short --branch
git diff --check
git log --oneline origin/feature/proportional-workflow-execution..HEAD
git push origin HEAD:refs/heads/feature/proportional-workflow-execution
git fetch --no-tags origin
git rev-parse HEAD origin/feature/proportional-workflow-execution
```

The push is separate from sync and only for reviewed, authorized commits. Failed or unavailable
tests must be identified, not promoted to acceptance. Keep raw logs, credentials, personal data,
local configuration and generated artifacts out of Git. Put sanitized revision-bound evidence in
the relevant existing `framework/acceptance/` report or a scoped follow-up record there. Include
source revision, platform, client/version when relevant, command, status, counts and limitations.
No separate permanent evidence branch is required. Preserve historical records and do not silently
rewrite old test results. Close or explicitly retain plans, temporary worktrees, stashes and branches
with unique work; never delete another contributor's work. Repository hygiene is part of closeout.

## Current development baseline and open verification

Starting revision for the 2026-12-12 consolidation: `2864ecb2a7b224889dd5382661751bb0d097cf43`
on the existing 4.8 branch. The current source revision is always the Git commit, not a copied
version label. Existing reports predate this consolidation: the 17/17 regression result is historical;
AT-10–13 and the real-client synchronization matrix remain unverified. Run the deterministic suite
again on the actual integrated revision. The first consolidation commit (`9956fb9c8a6a6943c38b9610b084d1f3849091a0`)
passed all 21 deterministic commands on both Ubuntu and macOS CI
([run 398](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48966751516)).
Both logs report ShellCheck clean across 44 scripts and 14,707/16,384 bytes for the AI Context
template. The release-only consistency job was skipped, as intended.
The subsequent implementation revision (`476b718b940a68125d41feda2fd0fdbdae08758e`) adds
path-safe health checks and proportional worker-pool prerequisites. Its separate
[run 399](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48967120580)
passed all 21 deterministic commands on Ubuntu and completed successfully on macOS.
The subsequent documentation revisions also passed on both platforms ([run 400](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48967370326),
[run 401](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48967454085)).
Inspect the current revision's results rather than reusing an earlier pass.
The next context-consolidation increment starts from `cbddd627218a97d21990c1f1067b3acd1244e1d1`.
Static UTF-8 size comparison: AI Context 14724 -> 9915 bytes; Java starter
24519 -> 23900; Zotero starter 24366 -> 23332. These are byte counts,
not measured model tokens or end-to-end performance. Actual client acceptance remains open.
The follow-up consolidates the common authority/publication excerpt across standalone starters;
its parity check and plan-template comparison run in the same verification suite. Targeted Linux synthetic tests for skill ownership, paths with spaces/newlines and
fast-forward synchronization were observed in the chat environment; these do not substitute for
the full revision-specific regression suite.

The local checkout, stashes, worktrees, ignored artifacts and installed clients were inaccessible
from ChatGPT; inspect them with the commands above.

The distribution increment adds a trusted optional bundle cache and source provenance.
[Run 404](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48974140207)
passed on Ubuntu and macOS, including synthetic OpenPGP and offline cache fixtures. The subsequent
base-inspection revision passed its targeted Ubuntu regression but failed ShellCheck due to two
empty-variable assignments; [run 406](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48974763159)
passed on Ubuntu and macOS after correction, including local-only runtime fixtures. The cache does
not change stable-release enrollment or support unsigned candidates. A target-only bundle is not
an installed-release baseline: authenticate that separately for upgrade inspection, or reconcile
differing content before replacement. Embedded remains the default;
local-only and hybrid runtime placement have an experimental same-release verifier and
missing-copy materialization path. A reviewed same-release placement helper now previews and
stages explicit profile changes, and restores from a fresh checkout. Missing copies are staged
and compared before placement, with regression cases for copy failures, mode drift and links.
[Run 407](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48975595469)
passed on Ubuntu and macOS. [Run 408](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48975784335)
passed all 22 deterministic commands on both Ubuntu and macOS, including failed-copy recovery.
[Runs 409](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48976482460) and
[410](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48976628030) passed all
22 commands on both platforms, including the signed three-profile upgrade candidate fixtures.
Experimental cross-release preparation now supports a narrow version-compatible candidate path
with both release pins and an unchanged original checkout. Structural migration, promotion,
renames/retirements and live-client discovery remain open; the embedded updater still refuses
nonempty local-only markers.

[Runs 411](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48977062460) and
[412](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48977248413) passed all
23 commands on both platforms. The offline benchmark adds a 24th command. Initial Ubuntu run
[413](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48980178564) passed the
other 23 commands but found a reserved jq function name in the new parser; the follow-up fixes
that compile error. Check the latest CI rather than treating this correction as a verified pass.
[Run 415](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/48980552198)
passed all 24 commands on both platforms after the parser correction. Real comparative model
measurements remain open.

The 4.8 candidate is not a signed stable distribution. The framework repository itself does not
bootstrap from its own unreleased code. Do not weaken the authenticated stable installation path
to consume this branch in other projects.

## 4.8.0 release candidate gates

**Disposition: HOLD — development candidate, not an approved release.** The owner is the only
release decision-maker. Freeze expansion; prioritize correction, verification and consolidation.

| Gate | State at 2026-12-12 consolidation | Required evidence before release decision |
| --- | --- | --- |
| Deterministic framework suite | Runs 431–432: 25/25 both; run 435: Ubuntu 26/26, macOS 25/26 (ShellCheck SC2337) | Current exact candidate, all commands passed, zero skipped required checks |
| Proportional workflow | Historical nine dispositions; complementary AT-10–13 unverified | Rerun applicable cases on exact candidate; inspect artifacts, actual controls and independent review |
| Synchronization and continuity | Deterministic fixtures; CF-HANDOFF-01 assigned, not accepted; no real-client SYNC-AT pass | Actual GitHub/local/ChatGPT round trip, then applicable SYNC-AT01–16 in supported authenticated Codex and Claude Code sessions |
| Native permissions | Deployment-specific; no new boundary established | Positive and negative probes from actual orchestrator/worker paths per security guide |
| Embedded bootstrap and update | Default supported route; joined lifecycle fixture passed both platforms at 429 | Signed release-to-release synthetic consumer, explicit authenticated base, content preservation, scope, recovery and client discovery |
| Experimental CLI, External/Hybrid | Synthetic regressions; limited lifecycle | Keep explicitly experimental; do not promote before structural migration, candidate adoption, actual client discovery and recovery are verified |
| Efficiency | Static byte budgets and deterministic benchmark fixture pass | Controlled real-client comparison; no measured performance claim yet |
| Repository and integration | Single existing development branch; main untouched | Reconcile local/remote work, account for dependency proposal, clean relevant checkout, review exact diff and signing policy |
| Stable distribution | Unreleased, no release tag | Owner-approved dated changelog, protected integration and signed annotated stable tag; exact enrolled signer and tag-object ID, release consistency on tagged revision |

The historical acceptance reports retain the original findings. Passing current deterministic
regressions does not supersede real-client gaps. See the [security guide](security-runtime-guide.md),
[proportional acceptance](acceptance/proportional-workflow/ACCEPTANCE-REPORT.md) and
[synchronization acceptance](acceptance/development-synchronization/ACCEPTANCE-REPORT.md).
The separate dependency proposal changes only two checkout action pins in the CI workflow
(one unique commit relative to main). Keep it separate until runner compatibility, provenance and
policy are reviewed; do not merge or delete it as a side effect of release preparation.

### Consolidation findings and next local work

- **Update drift and ownership:** the old implicit historical-tag baseline and conflict-copy filename
  assumptions could allow loss of unique work. The inspector now needs an explicit separately
  authenticated snapshot to classify older differing payload; no-base cases stop affected replacement.
  It is a comparison helper, not a verifier of the snapshot's provenance. Retired and renamed
  payloads, executable modes, symbolic/special files and occupied rename targets need reconciliation.
- **Scope guard:** malformed duplicate placement markers and Git status errors must not be interpreted
  as a clean Embedded update. Check failed filesystem enumeration and ignore probes too.
  New managed names may not overwrite occupied runtime paths; preserve partial copies.
- **Candidate version check:** run the existing checker with `--candidate` on every deterministic
  verification. This permits exactly one versioned top-level Unreleased heading, checks structural
  markers, unique template footers and explicit version fields, and retains strict release mode.
  Narrative references to historical releases are not version markers.
- **Skill quality review:** reconcile full-diff verification with bounded orchestrator context,
  independent review with publication scope, closeout with unique-work preservation, and
  debugging with honest intermittent-failure containment. Keep the ten skills optional and
  purpose-specific; actual client interpretation remains part of acceptance.
- **Consumer onboarding:** the README now starts with a minimal decision path, separates
  ordinary use from experimental CLI and runtime setup, and points to canonical procedures.
  The skill catalog no longer recommends unverified copying into occupied destinations.
  CLI help groups inspection, recovery and maintainer commands; no new runtime was added.
- **Embedded lifecycle fixture:** the existing replacement test now joins scope/inspection,
  unknown-base and ignored-content blockers, documented exact replacement, installed smoke tests,
  version stamping, rendered literal-pathspec commit, staged/unstaged source preservation and
  fresh-checkout verification. It uses synthetic snapshots, not a live client or stable release.
  Separate signed-release tests exercise authentication and placement; real-client bootstrap and
  structural migration remain open. No new harness or required runtime was introduced.
- **Instruction ownership:** run 426 failed the new independent floor test on both platforms:
  the classifier's default namespace patterns contained a doubled dot. Correct the patterns rather
  than relax the expectation; test default provenance as well as classification. The execution guide
  now maps canonical rules to standalone projections.
  The starters share an explicit precedence rule, and the context regression exercises the actual
  shipped policy parser. Do not copy complete default action catalogs into every starter.
- **Avoid parallel lifecycle implementations:** the CLI delegates to existing helpers. Keep the
  restricted candidate updater experimental; reuse ordinary content-preserving migration rather
  than expand it into another general migration engine. Do not automate promotion until recovery
  and ownership are established.
- **Runtime hardening:** run 420 passed on both platforms; Ubuntu runs 421–423 found intermittent
  competing gate resolutions reporting success (macOS passed). Run 423 captured both success
  messages, not just wait status. A permanent per-gate resolution claim has been added in addition
  to the controller mutex; current CI must verify this correction before the gate is considered
  stable. Run 424 passed Ubuntu; run 425 passed macOS but failed three Ubuntu commands, and
  run 426 failed the floor test on both platforms plus two runtime smoke commands on Ubuntu.
  Add precise synthetic fixture diagnostics; no full current candidate pass is claimed.
  Run 427 passed the authority and context tests but Ubuntu's installed runtime replacement fixture
  rejected one race contender with an unexpected diagnostic (line 114); run 428 passed Ubuntu.
  Preserve the rejected contender output on future failures; do not broaden expected success or
  rejection criteria without explaining the underlying behavior.
  Runs 428 and 429 passed both platforms. Run 430 failed two Ubuntu installed-runtime commands:
  the rejected contender reported an inconsistent gate record, not a normal ownership rejection.
  Publish the complete per-gate decision using an exclusive hard link instead of truncating
  redirection, and verify both decision and gate record. A synthetic collision test checks that
  existing decision bytes survive. This requires a filesystem supporting hard links; failure
  retains the claim and stops. No change to acceptance criteria, no assertion of a root cause.
  Runs 431 and 432 passed both platforms after the no-replacement publication change.
  Run 433 Ubuntu rejected a contender because its hard link already existed; the installed
  runtime test failed on the unexpected diagnostic. Distinguish a valid existing decision
  from an unresolved I/O failure; test both cases. Continue to require exactly one successful
  resolver and matching retained and final decision bytes. No root cause has been established.
  In run 434, the direct Ubuntu mission-control test passed, but the same test, invoked again as
  an installed-runtime smoke check, failed at its contender diagnostic with `ln: ... Already
  exists` and `decision already exists or could not be published`; this is the prior attempt's
  CI output, not proof of a product defect or a resolved root cause. Fifty separate targeted
  runs of the pre-stress test passed locally on Darwin. The test now releases two resolvers from a
  barrier for 50 attempts per invocation and checks the winner, rejection, closed gate, exact
  retained decision bytes and absence of temporary decision files. The updated test passed 50/50
  locally; installed-runtime verification, runtime replacement and Mission Runner tests also
  passed. The next Ubuntu/macOS CI run is required to establish cross-platform stress results.
  Treat this as stronger containment/reproduction coverage only; the original timing cause remains
  unknown.
  Existing unresolved locks and claims are intentionally retained. The failure's underlying
  timing cause has not been independently reproduced outside CI.
- **Remaining security debt:** native enforcement, runtime integrity races, gate authentication,
  crash consistency across state files, private evidence review, and launcher hook/process
  isolation remain explicit limitations. See the security guide; do not represent classification
  or cooperative locking as a security boundary.

Local Codex should synchronize the existing branch, inspect unique work and run the canonical
suite with private revision-bound evidence. Then run the applicable real-client matrices in
synthetic repositories using the existing authorized environment. If model access, client
authentication or native controls cannot be demonstrated, record the blocker without weakening
permissions. Use the same acceptance records, attach sanitized revision-bound summaries,
and publish only within the recorded scope. Prioritize test findings and small corrections over
new features. Stop before protected-main integration, tagging or release; return the exact
candidate SHA, evidence, remaining blockers and owner decisions.

## Local handover acceptance — CF-HANDOFF-01

**Disposition: ASSIGNED / NOT ACCEPTED.** The owner has restored access to the local development
environment and requested a verified collaboration round trip before longer-term development.
Use this repository and the single existing development branch, not a new consumer installation.
The pre-handover source revision is `93a90d6c45a11d09d4a13d59f08ca6f24b11f048`.
The actual assignment revision is the commit adding this section; record the exact revision
downloaded locally (which may be a descendant). The owner authorizes the scoped local
verification, corrective development and sanitized source/evidence publication on
`refs/heads/feature/proportional-workflow-execution` in this repository. Do not infer credentials,
native permissions, protected-main integration, destructive cleanup or release authority.
Long-term implementation remains gated on a reviewed successful round trip; verification and
necessary repairs to the handoff itself are in scope now.

The single collaboration record is the existing
[synchronization acceptance report](acceptance/development-synchronization/ACCEPTANCE-REPORT.md).
No new permanent evidence branch, per-session branch, automatic verification-on-pull, daemon,
or separate reporting format is required. This is the Equinox on-demand Git exchange pattern
adapted to Clarity: separate lightweight synchronization from execution and explicitly publish
reviewed, revision-bound evidence on the existing source branch. Existing CI is retained.

### Local entry and preflight

Reuse the trusted checkout. Inspect local status, branch/upstream, local-only commits, stashes,
worktrees, ignored outputs, unresolved ownership and in-progress Git operations. Check both fetch
and push URLs privately against the intended repository (including any effective Git URL rewrite).
Preserve unique work and stop the affected synchronization if dirty, ahead, diverged, a live
overlapping owner exists, or trust/permissions are uncertain. A local-ahead result is not a
successful round trip. Fetch the exact target ref and inspect the downloaded diff. On a clean
existing development branch, use an explicit `git pull --no-rebase --ff-only --no-autostash origin feature/proportional-workflow-execution`
for the initial pull and then `bash framework/scripts/sync-local.sh`. Create a local tracking
branch only if absent; do not create another remote development ref. Confirm HEAD, the remote
tracking ref and the separately observed remote ref agree; the assignment revision must be an
ancestor. Synchronization must not invoke tests or install dependencies.

Verify Git, Bash (including macOS-compatible scripts), ShellCheck, GnuPG, jq, Perl and Python 3
(the existing acceptance harness uses it), and the actual Codex/Claude Code versions/availability.
Aimux is optional and only relevant to selected pools. There is no application build or npm
dependency install required for this framework. Report missing prerequisites, approved tool
installation/changes separately, and do not dump configuration, credentials or environment.
Review AGENTS.md, CLAUDE.md, this guide, the changelog and relevant source. Do not self-bootstrap
Clarity or weaken authenticated stable distribution to run an unsigned development candidate.

### Bounded real development task

Fix the known macOS ShellCheck SC2337 in `framework/scripts/check-version-consistency.sh`:
the candidate-heading condition pipes a scalar to `grep -Eq` under pipefail. Both
[run 434](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49007556894)
and [run 435](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49007829503)
reported this diagnostic on macOS; run 435 otherwise passed 25 of 26 commands there and all
26 on Ubuntu. Reproduce with the locally installed linter where possible; use a direct input
(e.g. a Bash here-string) or equivalent explicit match without suppressing the warning or
relaxing the candidate/release rules. Keep the edit narrow. Extend the existing
`framework/scripts/tests/check-version-consistency-test.sh` with valid ASCII-dash heading and
repeated/malformed Unreleased-heading negative cases as appropriate. Verify that strict release
mode still rejects an undated candidate. If the task was already corrected when fetched,
review the exact correction and add a useful missing regression instead of reverting it.
Record the observed failure or inability to reproduce honestly.

Run the existing version fixture, candidate check, lint, sync fixture and continuity fixture.
Run the canonical deterministic suite on the exact committed task revision with private evidence.
Run the proportional acceptance self-test without a model if available; keep this distinct from
actual client acceptance. No broad feature work or live model benchmark is required in this pilot.
Do not omit failure diagnostics or weaken tests to make the handoff pass. Record the historical
tag check separately if it was skipped in a shallow clone.

```bash
bash framework/scripts/tests/check-version-consistency-test.sh
bash framework/scripts/check-version-consistency.sh --candidate
bash framework/scripts/lint-shell.sh
bash framework/scripts/tests/sync-local-test.sh
bash framework/scripts/tests/continuity-test.sh
bash framework/acceptance/proportional-workflow/self-test.sh
```

Review the task diff and update the existing changelog. Commit the task under the configured,
authorized human identity with actual AI attribution and applicable signing rules. Then, on the
clean task commit, use a fresh private directory and record exact-source verification:

```bash
umask 077
PRIVATE_DIR=$(mktemp -d)
PRIVATE_DIR=$(CDPATH='' cd -- "$PRIVATE_DIR" && pwd -P)
TASK_SHA=$(git rev-parse HEAD)
bash framework/scripts/verify-local.sh --evidence "$PRIVATE_DIR/verification.json"
bash framework/scripts/clarity.sh resume --evidence "$PRIVATE_DIR/verification.json"
```

Inspect the report even if the suite returns nonzero. Record a sanitized summary in the existing
acceptance report under CF-HANDOFF-01. It must include the assignment, downloaded and task SHAs;
branch and before/after state; actual tool versions and platform (no host identifiers);
commands, result/exit status, pass/fail/skip counts, evidence revision and limitations; the
implemented change; status of unique work and outstanding blockers. Include a bounded digest
or approved JSON fields only, never raw traces, auth files, configuration, local paths or tokens.
The evidence report commit follows the tested source commit; do not pretend its own SHA is the
one originally tested. Review the intended paths and contents before committing the report.
Fetch/observe the branch immediately before the explicit authorized push; do not overwrite
concurrent history. Push only `HEAD:refs/heads/feature/proportional-workflow-execution` to the
verified origin, then observe the exact remote SHA and verify the source/evidence commits are
reachable there. Report actual source and evidence publication independently. No raw log paste
into chat is required.

### Round-trip completion gate

1. ChatGPT publishes this useful task and the acceptance record on the agreed branch.
2. Local agent fetches the assignment, verifies branch and revision, performs the bounded task,
   runs verification and publishes the task commit plus sanitized report commit.
3. ChatGPT independently fetches the published diff, report and exact CI results, records a
   review disposition and any corrections in the same acceptance record and publishes that
   follow-up on the agreed branch. No successful outcome is presumed before this review.
4. Local agent synchronizes the review commit without automatic tests, verifies its revision and
   contents, addresses any required corrections (with new revision-bound evidence), and records
   the final observed review SHA and disposition in the same report. Publish the acknowledgment;
   ChatGPT verifies its presence and resulting ref.

Only after all steps are observed and ChatGPT/owner records acceptance may the local agent
start the long-term objective below. Passing a fetch, push, synthetic sync fixture or CI alone
is insufficient. The targeted correction and relevant tests/lint must pass, the complete
deterministic suite must be attempted with truthful results, no new unresolved handoff failure
or loss of work is permitted, and both publication directions must be established. If unrelated
required release checks fail, record them as release blockers, not as a synchronization pass
substitute. If a necessary handoff control fails, correct and repeat the bounded cycle. Do not
poll in the background or start a new feature while waiting for the review. This real maintainer
round trip does not imply a pass of the entire synthetic real-client SYNC-AT matrix or a release.

## Long-term development objective

### Owner-authorized start — 2026-12-13

The owner approved the synchronization assignment and instructed long-term development to begin
while CF-HANDOFF-01 still had an outstanding independent ChatGPT review and final acknowledgment.
This authorization permits development to proceed but does not mark the handoff accepted or erase
its remaining acceptance steps. Keep the report status and missing review evidence explicit.

Consolidate Clarity into a lightweight, trustworthy framework for governed software development.
The desired end state is less mandatory agent context, fewer administrative operations, a simpler
maintainer and consumer experience, one authoritative rule for each concern, and demonstrated
continuity and verification in supported real environments. Prefer fewer components to more.

### Priorities and acceptance

1. **Stabilize 4.8.0 before proposing a release.** Start only after CF-HANDOFF-01 acceptance.
   Reproduce the canonical deterministic suite on the current revision (26 commands at handover;
   require all applicable commands passed, zero required skips, on macOS and Linux). Reproduce
   or instrument the historical concurrent gate/runner/dispatch failure: preserve original
   evidence; test exclusive publication, stale/partial claims, process interruption, repeated
   contention and recovery in disposable fixtures. As an engineering acceptance target exercise
   at least 50 competing-resolution attempts on each supported OS, with exactly one successful
   resolver, unchanged winning decision and no lost evidence; use a bounded test, not 50 full
   framework-suite reruns. If unreproduced, distinguish tested containment from unknown root cause.
   Verify current authority floors, malformed inputs and native effective controls; no claim of
   authenticated human authorization from file state. Complete real-client proportional and
   synchronization acceptance in supported authenticated Codex and Claude Code configurations,
   mapping existing AT-01–13, PW-AT01–14 and SYNC-AT01–16 without inventing duplicated tests.
   Cover Direct/Planned without dispatch, optional failure without widening, required independent
   review, bounded workers, persistent ownership and independent completion audit, revocation,
   divergence, privacy and cross-session resume. Record exact revisions, actual client versions,
   effective permissions, case outcomes and evidence; required unavailable controls remain blockers.
   Evaluate PR #11 separately for provenance and compatibility; do not merge/delete it implicitly.
   Prepare owner-reviewed signed integration only after mandatory release gates are satisfied.
2. **Reduce context and instruction drift.** Inventory duplicated rules, select their canonical
   owners, derive concise client-facing instructions, and remove redundant prose. Target at most
   12 KiB for the unfilled AI Context template without increasing its existing 16 KiB limit.
   Address starters closest to their existing size limit. Preserve ownership and authority
   markers, project fields, backward-compatible upgrade paths, stack-specific safety rules and
   offline access to required instructions. Add mechanical parity/consistency checks where useful.
3. **Make acceptance evidence complete, then measure efficiency.** The runner currently appends
   results only when an attempt finishes and the collector reads that result inventory; an
   interruption can omit intended attempts. Add a revision-bound planned-attempt inventory to the
   existing harness (not a new harness). Represent not-started, prepared, interrupted, failed,
   inconclusive and completed/reviewed outcomes distinctly. Reject duplicates, inconsistent
   identifiers/counters or mismatched review fingerprints; never turn unknown usage into zero.
   Verify aborted and missing attempts, stale review, mismatched environment and incomplete
   worker accounting with deterministic fixtures. Preserve original historical records.
   Use the [controlled benchmark](acceptance/proportional-workflow/README.md#controlled-efficiency-benchmark)
   with the existing acceptance harness and explicit runtime SHAs. Compare representative direct,
   planned, documentation
   migration and orchestrated tasks with a controlled baseline. Record model/client, task and
   acceptance criteria, token input/cache/output, elapsed time, calls, retries, human interventions
   and successful outcomes. Use at least three repetitions per comparable selected scenario on
   the same harness and explicit runtime SHAs; alternate ordering, record cache regime and
   effective environment, keep unknown counters null. Compare success rate and median elapsed/
   token metrics including failed-attempt cost. Demonstrate reduced overhead on comparable tasks
   without sacrificing correct completion or required independence; report inconclusive results
   honestly and do not introduce new paid execution without approval.
4. **Simplify integration and distribution.** Reuse the existing sync and verification tools;
   introduce a thin common CLI only when it replaces repeated mechanics. Evaluate embedded,
   externally installed and hybrid distribution using small reference repositories. Maintain exact
   version/provenance pins, authenticated release verification, name-scoped ownership, safe updates,
   offline and cloud-client usability. Demonstrate installation, upgrade, missing-copy recovery,
   third-party preservation and public-repository disclosure controls before offering new modes
   as supported. Use disposable representative consumers (e.g. generic documentation-only,
   Java application and Zotero plugin) with scoped fixtures, not production credentials or
   destructive changes in downstream repositories. Validate actual Codex and Claude discovery,
   clean clone, upgrade from older installed release, local/staged edits, retired/renamed skills,
   dirty/ignored/third-party data, corrupt/missing source, offline cache and rollback/recovery.
   Embedded is the default supported route; External/Hybrid/CLI remain experimental until their
   individual lifecycle gates pass. Do not silently relax stable release authentication for a candidate.
5. **Make continuity reliable.** Keep implementation, local commit, publication, verification and
   acceptance states distinct. Prefer the existing project-owned mandate and evidence records;
   introduce structured machine-readable state only where it removes repeated manual work.
   Demonstrate clean synchronization, local-ahead and divergence handling, failed/unrun checks,
   sanitized evidence, revocation and resumption after a fresh agent session without relying on
   conversation history. Preserve historical negative results and unique work.

### Operating boundaries and definition of done

Use Direct or Planned execution unless separate workers or persistence provide measurable value.
Do not add a dependency, service, workflow or permanent document merely to organize work that
existing mechanisms can handle. Preserve native security boundaries, release provenance and
project-owned content. Scope verification to the operation, keeping required independent review
and effective-permission checks. Make test fixtures disposable and reuse the canonical regression
command. No live-client scenario passes on the strength of a shell fixture alone.

Within the explicit development and publication scope, independently choose reversible changes,
tests, documentation consolidation and meaningful commit boundaries. Keep the existing branch and
checkout as the ordinary collaboration surface. Synchronize before starting and after coherent
increments; verify remote revisions. Review unmerged work, stashes, worktrees, ignored/generated
artifacts and open PRs at closeout; retain anything with unique work until accounted for. Update
the changelog, affected guides/templates, relevant acceptance records and this handover state
rather than creating competing status documents. Report completed, unverified, blocked and
remaining outcomes separately.

Owner approval is required for protected-main integration, official release, destructive cleanup,
history rewriting, credential or permission changes, external cost commitments, material product
or security-boundary changes, and exceptions to authenticated distribution. Preserve these
boundaries even if optional tooling is unavailable. The objective is reached when the above
acceptance criteria are demonstrated and repository state is reproducible and ready for the
owner's release decision; do not make a release part of autonomous completion.
