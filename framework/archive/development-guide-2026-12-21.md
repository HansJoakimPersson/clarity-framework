# Historical development guide snapshot

**Archived on 2026-12-22.** This file preserves the prior `framework/development.md` verbatim as historical context. Its branch mandates, status claims and instructions are superseded by the current [development guide](../development.md).

# Framework development and local handover

This guide governs this repository, not downstream products. The canonical policy is
[AGENTS.md](../AGENTS.md); the [workflow execution guide](workflow-execution-guide.md)
defines operation domains for downstream projects.

## Branches and authority

**Current owner mandate (2026-12-21):** after the owner-authorized consolidation into `main`, the
owner directed that the next development phase use a new branch from consolidated `main` and
requested synchronization with GitHub. Continued long-term development and reviewed source/evidence
publication are scoped to `feature/clarity-4.8-development` in
`HansJoakimPersson/clarity-framework`. Use the configured human identity, required signature and AI
attribution. Record applicable checks and honest limitations at each increment. This supersedes the
2026-12-20 `fix/4.8-stabilization` branch scope only for this new development phase. It does not
authorize protected-main integration, release/tag creation, hosted CI, force-push, global
configuration or permission changes, credential changes, new paid execution, or publication to
other branches. Those operations retain their existing gates.

- `main`: protected integration branch; the 2026-12-15 consolidation places the Clarity 4.8.0
  development candidate here. The version remains Unreleased and is not an installable stable
  release until the owner completes the existing signed release process.
- `feature/proportional-workflow-execution`: source and handoff-history branch for the consolidated
  candidate. Retain it while CF-HANDOFF-01 awaits its independent review; do not use it as the base
  for the next functional phase.
- Dependabot PR #11's reviewed immutable checkout pin was integrated in the 2026-12-15
  consolidation. Its source branch was removed only after main was observed on GitHub; the PR is
  closed but not marked merged, and its review record remains available.
- Temporary isolation only for overlapping writers or safe recovery. No new branch per session.
  Inspect unmerged commits and open PRs before cleanup. No deletion, force push or history rewrite
  without explicit owner approval.

The 2026-12-12 instruction authorized development and publication on the existing 4.8 branch. The
owner explicitly authorized signed consolidation into `main` on 2026-12-15. The 2026-12-20 mandate
authorized publication only to `fix/4.8-stabilization`. The owner's 2026-12-21 instruction superseded
that branch scope for the next development phase by establishing
`feature/clarity-4.8-development` from consolidated `main`. Neither mandate accepts CF-HANDOFF-01,
authorizes protected-main integration or release, or alters configured identity, signature,
attribution or branch-protection requirements.

## Current exact-revision verification — 2026-12-21

The canonical command `bash framework/scripts/verify-local.sh --evidence <private-file>` completed
on exact source `b6e0b860e9c1010f20003d4f52b0e3b59ccf5ab9` with **34 passed, 0 failed, 0 skipped**
in 291 seconds. The private evidence reports the same revision, `source_state=unchanged`, and
`outcome=pass`; its SHA-256 is
`2691180e279c8a752a1de016182b9e96df342eb02256be3dabd1df8721df023e`. Runtime: macOS 27.2.1,
Darwin arm64, Bash 5.3.20, Git 2.56.1, ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2
and Perl 5.34.1. The raw evidence and log remain in a private temporary directory outside Git.

The first restricted invocation on the same clean revision returned 33/34 because its isolated
synthetic GnuPG agent could not connect over IPC. The exact OpenPGP regression then passed all nine
signature scenarios using the approved local IPC path; a full manifest rerun on the same source
passed 34/34. The test uses an ephemeral synthetic keyring and disables global Git configuration;
the owner's keyring and GnuPG settings were not read or changed. No source changed during either
manifest run. `bash framework/scripts/clarity.sh resume --evidence <private-file>` confirmed the
matching evidence revision, reported acceptance unestablished and returned `publication_authority`
as `not-established`. That tool output is recorded as a diagnostic, not as the source of the
owner's explicit publication mandate or as client acceptance. Linux exact-tip, real-client and
effective native-control acceptance remain open. No hosted workflow was started.

## Linux verification attempt — 2026-12-21

The exact-source manifest was attempted on `06acb7e00e3b9b9742984f94b971c046f9032e59` in a
disposable `linux/arm64` container from the cached image
`maven:3.9-eclipse-temurin-21`, image ID
`sha256:52ccc14841f74717481b69c5b201aae99f6eeb5164e8aaa2a6134e371ba4cd23`. The image reports Ubuntu
24.04.4, Bash 5.2.21, Git 2.43.0, GnuPG 2.4.4 and Perl 5.38.2; jq, Python 3 and ShellCheck are
absent. The corrected run used Docker `--init` and no network, copied a clean local clone into the
disposable container, and left the source clone unchanged. `bash framework/scripts/verify-local.sh`
reported **28 passed, 5 failed, 1 skipped**. It could not emit revision-bound JSON evidence because
`verify-local.sh --evidence` requires jq.

Targeted follow-up confirmed four explicit jq prerequisite failures: the proportional benchmark
test, continuity test, adaptive benchmark test and user-journey report test. The fifth was
`select-context-test.sh`'s positive Zotero-manifest case: with jq unavailable, the selector correctly
fell back to `manifest-parser-unavailable`, while the test requires the selected Zotero context.
This is an unavailable-prerequisite result, not a reproduced selector defect. The lint check skipped
because ShellCheck is absent. With `--init`, the dispatch process-group regression passed; Mission
Controller reported 50/50 contention wins, and the synthetic signed-source regression passed. The
context-budget, version, snippet, starter-render, adaptive-context and offline-snapshot targeted
checks also passed. An earlier no-init attempt was excluded because PID 1 did not reap exited
children, making `kill -0` report zombies as alive.

This is a partial Linux run, not 34/34 platform evidence. Normal restricted-shell Docker socket
access is denied. The run required a separately approved Docker invocation, used no host bind mount,
pulled no image, installed no package and changed no host configuration. The five failures and one
skip remain unresolved until a suitable Linux image containing the required tools is available.
No hosted workflow was started.

## Local quick start

**Current handoff (2026-12-21):** use the [local development plan](local-development-plan.md)
for the active development branch, current verification baseline, prioritized open work and
measurable long-term targets.

Reuse the existing checkout. Check its branch, dirty paths, local commits, stashes and worktrees
before switching. Ensure the configured origin is this repository without exposing credentials.
The active development branch was created from synchronized consolidated `main`. Proceed only with
a clean worktree. Stop if fetch or fast-forward fails, especially on divergent history.

```bash
git status --short --branch
git branch -vv
git worktree list
git stash list
git fetch --no-tags origin
git switch main
git merge --ff-only origin/main
```

`sync-local.sh` accepts an explicitly selected remote and current branch, including `main` or a
future task branch. For example, `bash framework/scripts/clarity.sh sync --remote origin --branch main`
only fetches and fast-forwards the selected branch. A local-ahead result means commits are retained, not
published. Divergence, a dirty tree, wrong branch or failed fetch is a stop for synchronization
only: inspect both histories and reconcile without discarding changes.

The optional common entry point is `bash framework/scripts/clarity.sh help`. From this exact
trusted maintainer checkout, `sync` and `verify --framework` delegate to the existing commands;
consumer commands are described in the security guide. No separate CLI installer is required.

## Offline review when GitHub DNS or Git transport is unavailable

First distinguish a transport failure from a repository defect: test name resolution for
github.com and api.github.com, then use an ordinary Git read such as `git ls-remote`.
A functioning GitHub connector can inspect and publish repository objects even when the
separate execution environment cannot clone. Do not edit the system DNS resolver, bypass
network isolation, disable TLS verification, expose credentials, or trigger CI to compensate.

For offline source checks, download the **exact commit's** GitHub source archive in a browser
with working access and transfer it unchanged to the execution environment. Prefer a tar.gz
archive, preserving executable bits. Verify the archive's expected root Git tree via an
independent authenticated GitHub read of that commit, not a checksum supplied by the archive.
Use a separately trusted copy of the maintainer helper:

```bash
bash /trusted/prepare-offline-snapshot.sh --source /path/to/extracted-source \
  --tree EXPECTED_FULL_GIT_TREE_SHA --destination /path/to/new-offline-checkout
```

Safely inspect and extract the archive first; never execute archive-provided scripts until
its tree matches the independently pinned tree. The helper hashes raw file contents and
executable modes into an isolated Git object database, refuses symbolic/special entries,
nested .git paths, an existing destination and a mismatched tree. It produces a clean
synthetic root commit with the exact source tree, no remote and no upstream history. No
consumer or original checkout is modified. Use the resulting disposable repository for
applicable source and fixture checks. Report the original commit/tree and the synthetic
revision separately; historical tag checks and actual signed-revision acceptance cannot
be established from an archive. Never use the synthetic repository for publication or
release verification. A trusted Git bundle with the actual branch history and required
tags is preferable when history-dependent verification is required; verify and import it
into a new isolated checkout before running tests.

The offline helper's synthetic regression passed in a local Linux Bash environment before
publication (regular and executable files, spaces, hidden files, changed bytes/mode,
symbolic path, nested .git, destination collision and deterministic synthetic revision).
This is not a full framework test. The complete archive transfer, actual client tests and
full suite remain unrun. The local manifest contains 33 commands after adding this check.

## Deterministic verification

```bash
bash framework/scripts/verify-local.sh
```

Local verification is the first gate. The optional hosted workflow uses the same command only
after explicit owner confirmation of local success on the selected revision. No automatic push,
pull-request or tag trigger is intended on this task branch. The manual confirmation is an
owner assertion, not machine-verified local evidence. Preserve the exact revision and local
results before requesting hosted verification. It runs deterministic regressions, the sync fixture,
context/authority contract checks and exact plan-template parity, then reports aggregate command
success/failure. The current 34-command suite is defined by the manifest. Historical 26- and 29-command results refer to older revisions.
The ordered [verification manifest](scripts/verification-manifest.txt) defines the inventory.
Internal candidate tag-history skips are recorded as skipped commands; fetch historical tags
locally before a complete verification. The optional hosted workflow fetches tag history too.
The continuity helper checks the reported ordered inventory against the trusted manifest before
labeling clean matching-revision evidence as coverage of the current suite. ShellCheck and GnuPG are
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

The [journey supporting-check report](acceptance/user-journeys/README.md#combined-supporting-check-report)
consumes existing revision-bound deterministic evidence for all 13 user journeys without
running shared tests again. It reports supporting checks, not end-to-end journey acceptance.

## Handover and publication

At each resumed session, inspect the current authorized task branch, persistent mandate, unpublished
work, remote state and evidence before choosing overlapping work. To inspect a protected ref, use
the read-only continuity checkpoint:

```bash
bash framework/scripts/clarity.sh resume --remote origin --ref refs/heads/main
bash framework/scripts/clarity.sh resume --remote origin --ref refs/heads/main --observe-remote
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
guides together; record limitations and source revision. Apply the persistent mandate above only
within its exact repository, branch and commit scope. After reviewing the diff, stage intended
paths and commit under configured owner identity with the required trailer. Publish only to the
explicitly authorized task branch. Protected integration and release remain separate owner gates.

```bash
git status --short --branch
git diff --check
git log --oneline origin/main..HEAD
```

Publish only to the explicitly authorized task branch, separately from synchronization. Failed or
unavailable tests must be identified, not promoted to acceptance. Keep raw logs, credentials,
personal data, local configuration and generated artifacts out of Git. Put sanitized revision-bound
evidence in the relevant existing `framework/acceptance/` report. Include source revision, platform,
client/version when relevant, command, status, counts and limitations. No separate permanent evidence
branch is required. Preserve historical records and do not silently rewrite old test results. Close
or explicitly retain plans, temporary worktrees, stashes and branches with unique work; never delete
another contributor's work. Repository hygiene is part of closeout.

## Stabilization priorities

The owner has prioritized clear user journeys and their implementation. The current increment
corrects bootstrap/update inventory verification and handoffs, adds optional read-only `clarity next`
routing, makes `clarity resume` review flags actionable, and harmonizes the continuation rule in
all ten versioned agent starters and the existing status/plan templates. The next increment
extracts common starter sources, generates versioned standalone outputs and checks parity at
bootstrap/update; shares canonical metadata parsing and extends the signed local journey
fixture across onboarding, adoption, bounded development, retrieval and upgrade. No new project
metadata format is introduced. The adaptive-context pilot further separates Java/Zotero required
and optional technical sections, retains exact standalone outputs, and adds a read-only CLI
preview and local negative tests. The 30-command suite and actual client comparison remain
unrun; see [adaptive context evaluation](acceptance/user-journeys/adaptive-context.md).
The next increment adds explicit full/adaptive benchmark arms for five isolated assessment
scenarios, with immutable policy identities and the existing independent review contract.
The advisory context selector regression is included in the local manifest.
The selector combines bounded task IDs with unchanged committed root evidence, widens on positive
capability indicators and falls back to full context on uncertainty; it does not replace the
installed starter. The isolated benchmark now runs the same exact-revision selector in both
arms against a shared committed fixture, including scope expansion and fallback. Collector
checks bind the reports to that fixture and reject mixed selection methods. The current 34-command local suite remains unrun on the new revision. No new execution results are claimed. Local regression and
end-to-end acceptance remain open; no hosted verification is authorized. The [canonical journey map](user-journeys.md)
identifies entry conditions, roles, actions, outcomes and failure paths for 13 intents. The
[local acceptance matrix](acceptance/user-journeys/README.md) defines positive and negative checks;
new journey results remain NOT RUN until observed locally. Maintain these alongside behavior
changes; do not turn navigation documentation into a second normative execution procedure.

Keep the existing 4.8 candidate version and freeze unnecessary expansion until the release gates
are satisfied. The direct repository review and subsequent work distinguish implemented changes
from proposed improvements:

| Priority | Work | Acceptance |
| --- | --- | --- |
| P1 | Context pack constraints and selector ambiguity | Regression tests cover hidden/untracked inputs, ambiguous headings, section byte ceilings and retained output on failure |
| P1 | Explicit maintainer synchronization | Current/behind/ahead/diverged/wrong-branch tests and alternate target branch; no push |
| P1 | Evidence inventory and version history | Ordered manifest, incomplete/duplicate report rejection, internal skip reporting and CI tag checkout |
| P1 | Distribution verifier executable selection | Repository-local overrides do not select the OpenPGP executable; all verifier snippets remain identical |
| P1 | Historical versus current guidance | Current branch and candidate status clearly supersede dated records |
| P1 | Intermittent test failures | Reproduce and classify benchmark, managed-runtime and Mission Controller failures; retain actual diagnostic evidence |
| P1 | Live-client acceptance and continuity | Complete applicable AT-10–13, SYNC-AT01–16 and CF-HANDOFF-01 without broadening permissions or fabricating acceptance |
| P1 | Real-client efficiency baseline | Controlled, repeated, matched task measurements; distinguish cached/uncached tokens, failed attempts, quality and elapsed time |

The first five rows have corresponding source or documentation changes on the stabilization branch;
their new revision-specific local verification must be observed before integration. Do not use CI
as a substitute for the local gate or dispatch it while that gate remains open. The remaining rows
are open and cannot be passed by shell fixtures alone.

### After stabilization

The next functional phase should improve developer experience and reduce complexity. Start with
representative Java, Zotero and generic consumer projects. Establish a controlled baseline before
changing automatically loaded instructions. Evaluate deterministically composed, standalone
agent starters from common rules and applicable stack profiles; preserve existing starter
ownership, update behavior and security/authority contracts. A proposed target is 40 percent
less automatically loaded context, 30 percent lower comparable-task token use and 20 percent
less elapsed time without quality or security regression. These targets are not measured results.

Improve authenticated initialization, update, restoration and diagnostics incrementally. Keep
Embedded the supported default until actual discovery and recovery of alternative runtime profiles
are verified. Treat structured installation metadata, a central runtime and a typed execution
engine as separate architecture decisions, not assumed migrations. Use existing documentation
ownership and preserve versioned evidence. Avoid new dependencies for documentation-only projects.

## Current development baseline and open verification

**Current status supersedes the dated records below:** the signed consolidation is on `main`
(`7b00d33a655db97cf97277411e65cd8708739aec`). [The exact-revision CI run](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49490163274)
reported 26 passed commands on each of Ubuntu and macOS; tag history was skipped inside the
candidate version check. PR #11 is closed, its checkout pin is integrated, and the historical
feature branch is retained for CF-HANDOFF-01. The 4.8 candidate remains unreleased. The subsequent
sections are dated historical evidence, not live branch, CI or authority instructions. The current
owner authorization is limited to the stabilization task branch; protected integration and release
remain separate decisions.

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
| Repository and integration | Single existing development branch; main untouched | Reconcile local/remote work, retain the separate dependency proposal until the owner decides integration, and preserve signed provenance |
| Stable distribution | Unreleased, no release tag | Owner-approved dated changelog, protected integration and signed annotated stable tag; exact enrolled signer and tag-object ID, release consistency on tagged revision |

The historical acceptance reports retain the original findings. Passing current deterministic
regressions does not supersede real-client gaps. See the [security guide](security-runtime-guide.md),
[proportional acceptance](acceptance/proportional-workflow/ACCEPTANCE-REPORT.md) and
[synchronization acceptance](acceptance/development-synchronization/ACCEPTANCE-REPORT.md).
The separate dependency proposal changes only two checkout action pins in the CI workflow
(one unique commit relative to main). Its provenance, runner compatibility and current workflow
implications were reviewed on 2026-12-14; see the dated review below. It remains open and separate
pending the owner's integration decision. Do not merge or delete it as a side effect of release
preparation.

### Current candidate verification update — 2026-12-14

GitHub Actions run 441 (ID `49390541941`) verified source revision
`0b1dc193a7d91dba30ab0cfab308f98fc720b8f0`: all 26 commands passed with zero skips on Ubuntu and
macOS. This included the executable suite, the 50-pair Mission Controller contention regression,
ShellCheck and release-source synthetic GPG cases. The later commit `689afbf68490e6fce9974bd69dc7f61e73abb3a9`
only records verification and PR-review evidence; its exact-revision run 442 (ID `49392489262`) was
in progress at the last observation. Do not report 0b1dc19's result as an exact-SHA result for
689afbf until run 442 completes.

The complementary live-client matrix remains incomplete: AT-10–13 and the real SYNC scenarios are
unverified; the prior Codex CLI attempt ended before a completed model turn, and Claude Code was
logged out. CF-HANDOFF-01 remains **AWAITING REVIEW / NOT ACCEPTED** until its independent review
round trip is observed. No protected-main integration or release has occurred.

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
This is the historical CF-HANDOFF-01 assignment record. Its original branch and publication steps
below do not govern current development: the later owner mandate at the top of this guide scopes
ongoing work to `feature/clarity-4.8-development`. Preserve the handoff's status and evidence; the
branch-scope change does not constitute its missing independent-review round trip or acceptance.
Use this repository and the single existing development branch, not a new consumer installation.
The pre-handover source revision is `93a90d6c45a11d09d4a13d59f08ca6f24b11f048`.
The actual assignment revision is the commit adding this section; record the exact revision
downloaded locally (which may be a descendant). The owner authorizes the scoped local
verification, corrective development and sanitized source/evidence publication on
`refs/heads/feature/proportional-workflow-execution` in this repository. Do not infer credentials,
native permissions, protected-main integration, destructive cleanup or release authority.
Long-term implementation normally waits for a reviewed successful round trip. On 2026-12-13, the
owner explicitly authorized it to proceed while that review remains pending. This superseding
authorization permits development only; it does not mark the handoff accepted or erase its remaining
review and final-acknowledgment steps. Verification and necessary repairs to the handoff itself
remain in scope.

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
for the initial pull and then `bash framework/scripts/sync-local.sh --remote origin --branch feature/proportional-workflow-execution`.
The sync script requires both explicit arguments and will refuse an implicit target. Create a local tracking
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
poll in the background for review. The later explicit owner authorization allows long-term work to
continue on the existing development branch while independent review is pending; CF-HANDOFF-01
remains unaccepted until the complete round trip is recorded. This maintainer cycle does not imply
a pass of the entire synthetic real-client SYNC-AT matrix or a release.

## Long-term development objective

The [current local development plan](local-development-plan.md) consolidates the actionable
queue and measurable completion targets for the 2026-12-18 handoff. The dated checkpoints below
are retained as historical evidence.

### Owner-authorized start — 2026-12-13

The owner approved the synchronization assignment and instructed long-term development to begin
while CF-HANDOFF-01 still had an outstanding independent ChatGPT review and final acknowledgment.
This authorization permits development to proceed but does not mark the handoff accepted or erase
its remaining acceptance steps. Keep the report status and missing review evidence explicit.

### P0 verification checkpoint — 2026-12-13

Source revision `5b5a18dc792cbdcd930b0f211df2f0f3e49d4faa` adds 50 barrier-released competing
Mission Controller gate-resolution pairs to each test invocation. On macOS, the targeted test
completed 50 attempts with exactly one successful and one rejected resolver each time; it checked
the retained decision bytes, closed gate state, diagnostics and absence of leftover decision
staging files. This is containment evidence, not a reproduction or root-cause explanation for the
historical Ubuntu race. Linux has not yet run this revision.

A source-history review established one earlier concrete concurrency defect: before commit
`b179fd4`, multiple mission-state writers used the same literal `.tmp.$` staging path, and the
controller did not serialize writers. That commit introduced a controller mutex and unique staging
files. Later Ubuntu runs 421–423 still recorded two successful resolutions, so commit `7f36db7`
added a permanent per-gate directory claim independent of the transient mutex. Commits `1e1f70c`
and `93a90d6` then made decision publication no-replacement and distinguished a valid competing
decision from an unresolved write failure. This history confirms and shows corrections for the
staging-path collision and unsafe decision publication. It does not establish why the mutex-era
Ubuntu fixture admitted two successful resolutions; the current macOS contention result verifies
containment only. The separate Ubuntu run 434 `Already exists` diagnostic is recorded as a
contention-fixture expectation failure; Ubuntu runs 435 and 436 passed, so that single run is not
evidence of a persistent product failure.

The full command `bash framework/scripts/verify-local.sh --evidence <private-temp-file>` ran all
26 checks on that exact clean source revision: 25 passed, 1 failed, 0 skipped, in 3m57s. The only
failure was `bash framework/scripts/tests/verify-release-source-test.sh`: its synthetic GnuPG key
generation could not connect to `gpg-agent` (`IPC connect call failed`, `No agent running`). The
other 25 checks passed, including the 17 executable regressions, managed-runtime smoke checks,
ShellCheck, context budgets, version consistency candidate mode, template parity, benchmark and
continuity fixtures. `bash framework/scripts/clarity.sh resume --evidence <same-private-temp-file>`
exited 0, confirmed evidence matched the unchanged source revision, and left publication authority
and acceptance unestablished. Evidence remained in a private temporary directory and was not
published. No permission or sandbox change was attempted.

A later targeted rerun of `bash framework/scripts/tests/verify-release-source-test.sh` on the current
worktree reproduced the same agent IPC failure during synthetic key generation. In a separate
private temporary `GNUPGHOME`, `gpgconf --launch gpg-agent` returned 0, but `gpg-connect-agent`
with `GETINFO pid` and `/bye` waited eight seconds and then failed with `IPC connect call failed`
and `No agent running`. A direct `gpg-agent --daemon --verbose` probe returned 2 and logged
`error binding socket ...: Operation not permitted` for its private `/tmp` Unix socket. This
identifies the concrete blocker as sandbox denial of the agent socket bind; the earlier launch
return code did not mean the agent was usable. The probe directory and any agent associated with
that temporary home were cleaned up. A follow-up probe placed a short `GNUPGHOME` under the
workspace's existing writable root; `gpg-connect-agent` still could not connect after its bounded
startup wait. Moving the home from `/tmp` is therefore not a sufficient workaround in this
environment. No key or owner keyring was used, and no sandbox permission was changed.

This environment is macOS arm64; no Linux runtime was available to this session. The Docker CLI is
installed, but querying its `desktop-linux` context failed with permission denied on the Docker API
socket; no container was started and no access was widened. A separate GitHub lookup failed before
connecting because `github.com` did not resolve. Consequently, no
push or remote CI run for `5b5a18d` is claimed; cross-platform stress and suite results are pending.

Follow-up working-tree check: the resolver test now also has a ten-second completion bound and
cleans up both resolver-wrapper PIDs on timeout or early exit. Its SHA-256 is
`4196e8b4af066073b950080d2c71e9673e2dbc21e5b48d83fdeceebf4ba331ec`; the current 17-test direct
rerun passed 16 and failed only at the same sandbox-blocked synthetic GnuPG agent startup. The
changed test passed its 50/50 contention run and ShellCheck. The full evidence command correctly
refused to start on this dirty checkout (exit 2; no tests run and no evidence file produced).
Creating a commit was also blocked because this session cannot write `.git/index`; the source
revision therefore remains `5b5a18d` with uncommitted acceptance/documentation work. No
remote operation was attempted after GitHub hostname resolution failed. These working-tree results
are explicitly not represented as a clean-revision verification or published evidence.

A controlled shell process probe showed that terminating a resolver wrapper alone left its
foreground child alive. The contention test now gives each wrapper an EXIT/signal cleanup trap that
terminates and waits for the exact `mission-control.sh` PID it launched. A dedicated disposable
child fixture verifies the TERM handler runs after wrapper interruption. The Mission Controller
regression again completed 50/50 winners and rejections; the child-cleanup assertion passed, as did
ShellCheck and `bash -n`. This tests harness cleanup behavior and does not change application
process ownership or establish the historical Ubuntu race's root cause.

After the resolver-cleanup regression changed, all 17 executable regressions were rerun on this
dirty worktree: 16 passed and only `verify-release-source-test.sh` failed. Its synthetic keygen again
could not connect to `gpg-agent`; the separate direct probe above records the sandbox's
`Operation not permitted` socket-bind denial. The remaining 16 tests passed, including the updated
Mission Controller test. This is not a clean-commit or revision-bound full-suite verification.

A further fault-injection review of `mission-control.sh start --replace` found that it previously
replaced the shared `goal.txt` before atomically replacing `active.tsv`. If the state rename failed,
the old active mission ID remained paired with the replacement goal; a later start could report
`RESUME` for the wrong objective. The controller now writes a unique goal record named for the new
mission and stores its basename in that mission's staged state. Replacing `active.tsv` is the single
commit point; on failure, only the new staged state and goal are removed, leaving the old active
mission and its goal intact. Legacy state without `goal_file` continues to read `goal.txt`. The
reader validates the recorded basename, mission-ID prefix and regular non-symlink file. The
Mission Controller regression injects failure at the state rename and verifies old-ID/old-goal
resumption, conflict on the replacement goal and cleanup of the unpublished goal. A legacy-state
fixture verifies fallback to `goal.txt`; malformed and symlinked goal references must fail closed.
That negative test exposed that the caller's `|| true` also swallowed the validation failure. The
caller now validates the path before tolerating a missing/unreadable legacy goal file. On macOS,
the targeted test passed, including 50/50 competing gate-resolution pairs; it also passed with the
test and nested `bash` invocations shimmed to system Bash 3.2.57. This remains worktree evidence,
not clean-revision evidence. A subsequent audit distinguished a genuinely absent `goal_file` field
(legacy format) from an empty or duplicate field (corrupt format); both malformed cases now fail
closed and are included in the targeted regression.

The complete 26-command `bash framework/scripts/verify-local.sh` suite ran four times on successive
worktree snapshots: under Bash 5.3 before adding legacy/corrupt-reference regression cases, under
the system Bash 3.2.57 shim after those cases and their implementation fix, then twice more under
Bash 3.2.57 while adding empty- and duplicate-field rejection. Each run had 25 passed, 1 failed,
0 skipped. The only failure was the synthetic
OpenPGP source test, which could not connect to `gpg-agent` (`IPC connect call failed`, `No agent
running`); this matches the already observed sandbox socket-bind restriction. Mission Controller,
Mission Runner, all remaining skill and framework regressions, managed-runtime checks, candidate
version consistency, context budgets, Markdown shell snippets, template parity, ShellCheck, the
proportional benchmark fixtures and continuity fixtures passed. `verify-local.sh --evidence` was
also attempted and correctly refused before running because revision-bound evidence requires a
clean checkout; it created no evidence file. These results do not represent a clean commit, Linux
run, remote CI result or independent client acceptance.

A read-only repository scan found no checked-in synthetic OpenPGP key/signature artifacts, and the
`sq` OpenPGP CLI is unavailable. GnuPG and ShellCheck are installed, but GnuPG cannot create the
test key while the sandbox denies its agent socket bind; no alternate signer or permission change
was used.

### P1 acceptance inventory checkpoint — 2026-12-13

The current worktree extends the proportional workflow benchmark with a planned-attempt inventory
bound to source revision and harness digest, prepared task and prompt fingerprints, explicit
lifecycle states, and conservative recovery after recorded process identities have exited. The
collector reports all planned attempts, validates inventory and metadata consistency, and refuses
ambiguous live processes or incomplete/mutated records. The deterministic benchmark test passed,
including preparation-only inventory, omitted and duplicate attempt rejection, mismatched task
identity, lifecycle reporting, and process recovery checks. A new exhaustive preparation fixture
also verifies all thirteen cases across two repetitions appear as 26 prepared attempts before
execution, with no model call. `self-test.sh`, ShellCheck for changed
shell files, shell snippet compatibility, candidate version consistency, `bash -n`, and
`git diff --check` also passed on this worktree. These are harness and static checks; no Codex model
attempts were run. The benchmark regression now also rejects malformed review records and negative
counters, prevents deltas across unverified environment identities, and retains token measurements
from reviewed failed attempts while keeping their comparison delta null.

Follow-up verification on the same dirty worktree: `benchmark-test.sh` and the nine-case
`self-test.sh` passed; `lint-shell.sh` passed all 53 scripts; context budgets, all 50 shell snippets,
candidate version consistency, and `git diff --check` passed. The harness tests are synthetic and
the client/model scenarios remain unrun. These results are not clean-commit or revision-bound
verification.
A follow-up audit found that negative or wrongly typed token counters had been silently treated as
unknown. The collector now rejects those malformed reported values while leaving absent counters
unknown. Added negative, string-valued, and malformed usage-object fixtures; the benchmark
regression, 53-script ShellCheck run, and diff integrity check passed.

A crash-window review found that interruption during fixture preparation could leave a partial
`benchmark-meta.json` before the inventory recorded its hash. The collector then rejected the whole
summary, even though the attempt had not reached a client invocation. Added a disposable partial-file
fixture; it first reproduced the collector failure, then passed after the collector recorded the
attempt as `INTERRUPTED` with unknown metrics while preserving the partial artifact. The benchmark
regression, ShellCheck, `bash -n`, and `git diff --check` pass. This remains deterministic harness
evidence, not a model acceptance result.

After this collector correction and its deterministic-PID fixture adjustment, the full
`bash framework/scripts/verify-local.sh` suite ran again: 25 passed, 1 failed, 0 skipped. The
benchmark and continuity regressions, candidate-version checks, all 53-script ShellCheck checks,
context budgets and shell-snippet checks passed. The sole failure remains synthetic OpenPGP key
generation because the sandbox cannot connect to `gpg-agent`; this is worktree verification, not
clean revision-bound evidence.

A final fixture audit found the planned interrupted-process case still used a killed process ID,
leaving a narrow PID-reuse race before recovery. It now uses an out-of-range synthetic PID, matching
the other deterministic interruption fixture. The benchmark regression, ShellCheck, `bash -n`, and
`git diff --check` passed after the change. The independent Mission Controller contention regression
also passed with 50 successful resolutions and 50 rejected contenders. These are local synthetic
tests on the dirty worktree; Linux and live-client acceptance remain outstanding.

A comparison audit found that the collector retained each attempt's synthetic fixture-baseline hash,
but the comparer did not include it among the compatibility conditions. This could have yielded a
delta across differently based fixtures. The comparer now classifies that pair as
`different-conditions`; a deterministic test constructs independently reviewed records with matching
task/runtime but a different baseline and asserts a null delta. The benchmark regression passed after
the correction. This is a harness defect and correction, not product or live-client acceptance.
The subsequent full `bash framework/scripts/verify-local.sh` run on this dirty worktree reported
25 passed, 1 failed, 0 skipped; all 26 commands ran. The only failure was synthetic OpenPGP key
generation because `gpg-agent` IPC is unavailable in this sandbox. Benchmark, continuity, all other
regressions, candidate-version checks, context and shell-snippet checks, template parity, and all 53
ShellCheck targets passed. No clean-revision or cross-platform claim follows from this run.

A lifecycle audit found that `run.sh`'s exit trap removed the temporary Codex auth symlink but did
not release its controlled AT-10 Mission Runner owner or terminate its isolated foreground client
when the parent received a signal. Added owned-PID cleanup, a bounded owner timeout, and restoration
of the modified dispatch fixture while retaining the attempt as interrupted. The new
`run-interruption-test.sh` launches the actual Mission Runner lock contract with a synthetic Codex
executable, sends TERM only to the acceptance parent, and checks the owner/client exit, fixture and
auth-handle cleanup, and non-successful collected outcome. A second path verifies normal owner release
after a synthetic no-op is correctly rejected. Both paths passed without model access. This closes a
harness process-lifecycle defect; it is not AT-10 model acceptance.
The subsequent full `bash framework/scripts/verify-local.sh` run, including both lifecycle paths,
reported 25 passed, 1 failed,
0 skipped across all 26 commands. The sole failure was synthetic OpenPGP key generation blocked at
`gpg-agent` IPC. The benchmark command included the new interruption fixture and passed; all other
regressions, candidate version, context/snippet checks, parity, sync fixtures and 53-script
ShellCheck passed. This remains dirty-worktree macOS evidence, not clean-revision or Linux evidence.

A negative-path review found that failure to acquire the controlled AT-10 live lock still allowed
the harness to invoke Codex, and left a stale owner PID eligible for cleanup signaling. The harness
now clears the reaped owner identity, restores the fixture, and skips the invocation with an explicit
inconclusive result. A synthetic startup-failure regression confirms the Codex stub is never called,
the dispatch fixture is restored, and collection reports `INCONCLUSIVE`. The interruption regression,
ShellCheck and Bash syntax checks passed after this correction. The full local `verify-local.sh` suite
was then rerun: 25 commands passed and one failed, with none skipped. The sole failure remains
synthetic OpenPGP key generation blocked by unavailable `gpg-agent` IPC; all other framework
regressions, benchmark and continuity checks, version/context/snippet/parity checks, and ShellCheck
passed. This remains dirty-worktree macOS evidence, not revision-bound verification, live-client
AT-10 acceptance or Linux evidence.

A benchmark contract audit found that `COMPLETED_AWAITING_REVIEW` could contradict its bound client
exit metadata or event trace. The collector now requires a zero exit, observed wall time and complete
terminal event trace before accepting that lifecycle label. It also rejects `NOT_STARTED` attempts
that already have materialized fixture artifacts, plus any attempt directory absent from the plan.
Deterministic negative fixtures exercise these inventory contradictions. A subsequent full run found
the interruption fixture's cleanup could race with a
Finder-created `.DS_Store`; inspection showed that was the only remaining file in its private temp
root. Cleanup now removes that known metadata file only within allowlisted synthetic roots and retries.
The targeted interruption and benchmark tests passed. The final full suite reported 25 passed, one
failed and none skipped across 26 commands; the only failure was synthetic OpenPGP key generation
blocked by `gpg-agent` IPC. ShellCheck and every other regression passed. These remain dirty-worktree
macOS results; no model measurements are involved.

A recovery-path audit found that `benchmark.sh recover` redirected updates through predictable
`.tmp` paths. A symlink at either path could make recovery overwrite a file outside the private
evidence directory. Recovery now requires a non-symlink evidence root and regular inventory file,
and writes both updated inventory and results through unique private temporary files before atomic
replacement. A deterministic regression plants symlinks at the former temporary paths, verifies an
external sentinel remains unchanged, and rejects a symlink evidence root. The benchmark suite,
interruption fixtures, Bash syntax, ShellCheck and `git diff --check` all passed after the correction.
This closes a local harness write-safety defect; no real client was invoked.
The canonical `bash framework/scripts/verify-local.sh` run after this change completed all 26
commands: 25 passed, one failed and none skipped. The only failure was the previously observed
synthetic OpenPGP key-generation failure because `gpg-agent` could not open its IPC socket. The
benchmark, full 53-script ShellCheck, all other regressions, context and snippet checks, template
parity, sync and continuity checks passed. This is macOS dirty-worktree evidence, not revision-bound
evidence or Linux verification.

An authority-floor regression audit expanded `skills/project-driver/tests/authority-test.sh` to
enumerate every built-in Reserved action and every Reserved consequence impact. Each test presents a
project policy attempting to delegate that operation and requires the built-in Reserved result and
provenance. The targeted authority regression passed. The subsequent full canonical suite completed
all 26 commands with 25 passing, one failing and none skipped; the sole failure was again synthetic
OpenPGP key generation blocked by GnuPG agent IPC. Mission Controller contention again passed 50/50,
and the other 24 regression and supplementary checks passed, including full ShellCheck and the
benchmark harness. These are dirty-worktree macOS results, not revision-bound evidence or Linux
verification.

A benchmark-reporting audit found that legacy evidence without a planned-attempt inventory could
still produce `matched-reviewed-pass` and deltas. The collector intentionally retains legacy
readability, so the comparator now exposes inventory completeness and marks otherwise comparable
legacy pairs `unverified-attempt-inventory` with null deltas. Its regression retains the legacy
observations while asserting no comparison delta, and separately exercises a fully inventory-bound
matched pass. Inventory completeness also requires the plan/prepared IDs and every planned
case/repetition/state/task/prompt/baseline tuple to match the summarized attempt rows; a stale plan
identity therefore suppresses the delta. The targeted benchmark regression passed after that
extension. The full canonical suite completed all 26 commands with 25 passing, one failing
and none skipped. The only failure was the recurring synthetic GnuPG key-generation IPC denial;
benchmark collection/comparison, all 17 executable regressions other than that environmental failure,
and the supplementary checks passed. This remains dirty-worktree macOS evidence, not revision-bound
evidence or Linux verification.
The benchmark fixture now also pipes an actual inventory-bearing collector summary through the
comparison command and asserts its independently reviewed case remains a valid matched comparison.
That focused regression passed after being added. The following canonical suite again completed all
26 commands with 25 passing, one failing and none skipped; the sole failure was synthetic GnuPG key
generation blocked by agent IPC. The collector-to-comparator flow, Mission Controller 50/50
contention, full ShellCheck and all other regressions passed. This remains dirty-worktree macOS
evidence, not a clean revision, Linux run or client acceptance.

A follow-up comparison audit found the completeness check did not reconcile inventory-level model,
platform, timeout and lifecycle-state counts with the summarized attempts, and omitted the planned
phase from its row comparison. The comparator now verifies those fields before treating inventory
as complete. Negative fixtures tamper with model, platform, timeout, planned phase and lifecycle
state counts, confirming comparisons become unverified with no delta. The benchmark test, ShellCheck
for the changed test, all 53 ShellCheck targets, acceptance self-test, candidate-version check and
`git diff --check` passed. This is deterministic worktree evidence only; no model acceptance or
clean-revision verification is claimed.

### Dependabot PR #11 local-snapshot review — 2026-12-13

Reviewed the cached `origin/dependabot/github_actions/actions/checkout-7.0.1` commit
`79eb1e481020cb0268252085bf11f227282a3f8c`; it has parent
`d2e00c68444f7f5113a775f46776aa51fa205f4d` (`origin/main`) and changes only the two immutable
`actions/checkout` pins in `.github/workflows/verify.yml` to the v7.0.1 commit. The tag and pinned
SHA match the [upstream v7.0.1 release](https://github.com/actions/checkout/releases/tag/v7.0.1),
which GitHub marks as verified. This repository's workflow uses `push` and `pull_request`, grants
`contents: read`, and does not use `pull_request_target` or `workflow_run`, so v7's safer fork-checkout
default does not conflict with its current event model. The release job retains `fetch-depth: 0`.
The existing acceptance report records run 49028313960 passing 26/26 commands on Ubuntu and macOS;
I could not independently retrieve that run or the live PR because GitHub is inaccessible from this
session. The PR commit has a GPG signature, but local verification could not complete because the
signing public key is unavailable and GnuPG cannot access its agent. The local snapshot has no
identified compatibility defect; current PR state, live checks and signature verification remain
unverified. Do not treat this local review as merge authorization or as the required independent
CF-HANDOFF-01 review.

An environment recheck found Docker CLI 29.10.1, but the default and `desktop-linux` contexts both
deny access to the Docker API socket, so no Linux container can be run with the current permissions.
Read-only `gh auth status` and PR API lookup also failed: the CLI reports its configured token invalid,
and DNS resolution for `api.github.com` is unavailable. No credentials or global configuration were
changed. Current remote PR state and checks therefore remain unverified; only the cached branch
snapshot and the older report's CI observation are available.

A separate read-only check of the upstream [`actions/checkout` v7.0.1 release](https://github.com/actions/checkout/releases/tag/v7.0.1)
and [changelog](https://github.com/actions/checkout/blob/main/CHANGELOG.md) confirms the pinned
commit and GitHub-verified upstream release signature. The release includes the default unsafe-PR
check handling, ASCII branch-whitespace trimming, and `--unset` argument escaping; v7.0.0 also
blocks fork checkout for `pull_request_target` and `workflow_run`. Clarity's workflow uses only
`push` and `pull_request`, so those event semantics do not conflict. The upstream action documents
Node 24 support and a minimum runner version for that runtime; this repository uses GitHub-hosted
macOS/Ubuntu runners, but current PR checks and actual runner versions were not observed here. This
confirms upstream metadata and static compatibility only; it does not verify the Dependabot PR's
current state, commit signature locally, or CI result.

On 2026-12-14, a read-only GitHub page fetch confirmed the full upstream v7.0.1 commit
`3d3c42e5aac5ba805825da76410c181273ba90b1` and displayed GitHub's verified signature status; this
matches both pins in the cached PR diff. Direct access to this repository's PR page and GitHub API
still failed in this session, so no claim is made about its current state or checks.

### Dependabot PR #11 authoritative status review — 2026-12-20

Read-only GitHub API inspection now confirms PR #11 is **closed, not merged**, with head
`79eb1e481020cb0268252085bf11f227282a3f8c`, base `d2e00c68444f7f5113a775f46776aa51fa205f4d`,
and only `.github/workflows/verify.yml` changed. The commit is authored by `dependabot[bot]` and
updates both checkout references to `3d3c42e5aac5ba805825da76410c181273ba90b1`; GitHub's upstream
`actions/checkout` v7.0.1 tag resolves to that exact commit. The pinned action documents Node 24 and
requires Actions Runner v2.327.1 or later. The recorded PR checks succeeded on GitHub-hosted Ubuntu
and macOS (`shell-regressions` in runs 47624458201 and 47624454744); release-consistency was skipped
because this was not a version-tag event. These checks cover the PR's then-current workflow, not
later workflow policy.

The immutable v7.0.1 pin is already present in both current `origin/main` and the stabilization
branch. The PR itself remains unmerged. Its old base workflow has automatic `push` and
`pull_request` triggers; current `main` still has those triggers, while the stabilization branch
uses the owner-requested manual-only local-first workflow. Therefore the dependency update is
already represented in source, but PR #11's green checks do not verify the stabilization workflow
or change its hosted-CI authorization. No PR mutation or integration was performed during this
review. This read-only status check supersedes the earlier statement that PR state and checks were
unavailable; it does not constitute independent CF-HANDOFF-01 acceptance or authorize protected
branch integration.

### P0 dispatch handoff interruption checkpoint — 2026-12-13

Added a deterministic interruption fixture at the real nohup launch boundary in
dispatch-test.sh. A controlled wrapper pauses after dispatch transfers ownership and before the
supervisor starts. The test terminates that wrapper, confirms no completion sentinel or heartbeat
was fabricated, verifies the launch lock remains, and proves a subsequent dispatch refuses to
overwrite the incomplete log. Cleanup removes only the lock created by this disposable fixture.
The targeted dispatch test passed.

Because a skills/ shell regression changed, the canonical 17-test suite was run separately on
this dirty macOS worktree: 16 passed, 1 failed, 0 skipped. The failed
verify-release-source-test.sh could not start synthetic OpenPGP key generation because the
restricted GnuPG agent IPC endpoint was unavailable (No agent running). Dispatch, Mission
Controller (50/50 contention), Mission Runner, managed-runtime, runtime replacement, and all other
regressions passed. The failure is environmental and remains an outstanding required verification;
no permissions were widened. This suite is not revision-bound verification.

The canonical 26-command verify-local.sh run was also repeated after the benchmark cleanup
correction. The first run reported 24 passed and 2 failed: OpenPGP agent startup and a transient
benchmark fixture cleanup collision with a Finder-created .DS_Store. Cleanup was corrected to
retry only within its private fixture directories and to refuse paths outside the runner's
synthetic-output prefix. The rerun reported 25 passed, 1 failed, 0 skipped; the sole failure was
again synthetic OpenPGP key generation blocked by GnuPG agent IPC. The benchmark regression and
ShellCheck passed independently after the cleanup fix. This command ran against the dirty worktree,
so it is not exact-clean-revision or revision-bound evidence.

The worktree has fifteen modified paths spanning benchmark inventory/collection and fixtures,
consumer runtime-profile coverage and setup guidance, changelog/development reporting, and the
Mission Controller timeout cleanup and interrupted dispatch-handoff regressions. The collector
continues to read historical result inventories. This work has not been
committed or verified as a clean revision: `.git/index` is not writable in this session. A later
read-only `git ls-remote` observed the authorized remote branch at
`870836cbe3ea482bf191b4d1945fbed898633128`; local HEAD remains `5b5a18d` plus these changes.
`sync-local.sh` refused the dirty worktree. Full cross-platform checks, revision-bound clean
verification, publication and independent review remain outstanding. CF-HANDOFF-01 remains
awaiting review, and Clarity 4.8.0 is not declared release-ready.

Observed tools for this checkpoint: macOS 27.2.1 arm64, Git 2.56.1, Bash 5.3.20, ShellCheck
0.12.0, GnuPG 2.5.24, jq 1.8.2, Perl 5.34.1, Python 3.15.2, Codex CLI 0.174.0, Claude Code
2.1.332, and GitHub CLI 2.106.1. Both client executables are present, but no real-model acceptance
was run. GitHub CLI reports its configured account credential invalid and the API hostname
unresolved; an unauthenticated read-only SSH `ls-remote` did observe the authorized branch SHA
above. No authentication or global client configuration was changed.

After the inventory changes, the full 17-test regression suite was attempted again on the dirty
worktree: 16 passed and only `verify-release-source-test.sh` failed at synthetic GnuPG key creation
because its isolated `gpg-agent` IPC endpoint was unavailable. This matches the earlier environment
failure; it does not count as a clean-revision `verify-local.sh` run. The separate harness and lint
checks listed above passed after the final documentation edit; `git diff --check` was rerun and
passed. The P1 changes remain uncommitted and unpublished.

### P1 consumer profile fixture — 2026-12-13

Extended `verify-managed-runtime-test.sh` with three disposable Embedded consumer profiles:
documentation-only (`agents-starter: none`, no agent files or managed skills), Java
(`java-application`, `project-driver` and `plan-driven-build`), and Zotero (`zotero-plugin`,
`project-driver`). Each materializes only its
declared managed skill set into both supported runtime roots, checks the starter and `CLAUDE.md`
pointer, then runs read-only exact-payload verification without replaying the expensive smoke suite.
The existing generic profile continues to run managed-runtime smoke checks. The targeted test passed
for all profiles. This proves profile selection and installed-payload verification in synthetic Git
fixtures; it does not prove authenticated source installation, actual Codex/Claude skill discovery,
or a user-facing client update. The test script passed ShellCheck and `bash -n`; the full 17-test
suite was rerun on this dirty worktree after the change: 16 passed, 1 failed, 0 skipped. The only
failure remained `verify-release-source-test.sh`, which could not connect its isolated synthetic
key-generation process to `gpg-agent`. The other 16, including the corrected no-runtime profile and
expanded consumer-profile test, passed. This is not a clean-revision `verify-local.sh` result.

The no-runtime fixture exposed an undocumented setup convention: an empty `skills:` value is how
the updater and runtime verifier represent no managed skills. The AI Context template plus bootstrap
and update instructions now state this explicitly and warn that the literal `none` would be parsed
as a skill name. Context-budget, shell-snippet, candidate version-consistency, and diff checks pass;
the unfilled template is 10,218 bytes against its 12,288-byte limit.

The three profile-only checks now use smoke=no. Their purpose is selecting and verifying the exact
consumer payload and starter; the existing shared profile smoke checks continue to exercise the
runtime suites. The targeted managed-runtime test and a subsequent canonical 26-command
verify-local.sh run passed all checks except the same GnuPG-agent-blocked OpenPGP regression:
25 passed, 1 failed, 0 skipped. This avoids repeating Mission Runner tests for profile cases that
do not exercise different runtime behavior.

### P1 synchronization mandate migration fixture — 2026-12-14

Extended the disposable `runtime-replacement-test.sh` consumer with a fully scoped synthetic
authorized publication record. After the fixture performs the documented AI Context version stamp
and renders the update commit, assertions require every mandate field and its provenance to remain
present and compare the entire mandate block byte-for-byte before and after the version stamp. The
targeted runtime replacement/update fixture passed, including preservation of staged and unstaged
source work; ShellCheck and `git diff --check` passed. This verifies preservation through the tested
update mechanics, not real-client structural migration or authority provenance.
Because the changed regression is under `skills/`, the canonical `bash
framework/scripts/verify-local.sh` suite was also run on this dirty worktree: 25 commands passed,
one failed and none were skipped. All 17 executable regressions were attempted; the sole failure was
`verify-release-source-test.sh`, whose synthetic key generation could not connect to `gpg-agent`
(`IPC connect call failed`, `No agent running`). Benchmark and continuity fixtures, context budgets,
shell snippets, template parity, candidate version check and all 53 ShellCheck targets passed. This
is worktree verification, not clean-revision evidence; no sandbox or permission change was made.

### P0 Bash 3.2 benchmark collection regression — 2026-12-14

Running the canonical `bash framework/scripts/verify-local.sh` under macOS system Bash 3.2.57
exposed an empty-glob defect in `benchmark.sh collect`: with `nullglob` and `set -u`, expanding an
empty attempt array emitted an unbound-array diagnostic but returned success, allowing a live
inventory with no attempt artifacts to be accepted. Replaced that expansion with an explicit glob
loop that skips unmatched paths while still checking dangling symlinks. The focused benchmark test
passed under both Bash 3.2.57 and Bash 5.3.20; ShellCheck passed for the collector and its test.
The subsequent full canonical suite under Bash 3.2.57 completed 26 commands: 25 passed, one failed,
zero skipped. The sole failure was synthetic OpenPGP key generation because the restricted
environment denied `gpg-agent` IPC (`No agent running`). Benchmark, continuity, runtime, race,
context, snippet, parity, version and full ShellCheck checks passed. This is dirty-worktree macOS
evidence; clean-revision verification, Linux and live-client acceptance remain outstanding.

### P1 Benchmark summary path privacy regression — 2026-12-14

Review of the benchmark row allowlist found that its generic label predicate accepted absolute
POSIX paths, Windows drive paths, and `file:` values in requested-model/client metadata; those
labels are copied into the sanitized summary. The predicate now rejects those path forms, including
paths embedded after whitespace, and `./`/`../` prefixes, while accepting provider/model identifiers.
Deterministic positive and negative fixtures cover those cases. The benchmark suite and ShellCheck
passed under Bash 5.3; the benchmark suite also passed under macOS system Bash 3.2.57. The canonical
suite under Bash 3.2.57 completed 26 commands: 25 passed, one failed, zero skipped. Its only failure
was the existing synthetic OpenPGP key-generation check blocked by `gpg-agent` IPC. That full-suite
run includes the final `./` and `../` path predicate and its negative fixture; the focused benchmark
suite also passed after that addition. The finding and test evidence are also recorded in the
proportional-workflow acceptance report. This remains dirty-worktree evidence, not clean-commit or
Linux verification.

### P1 Benchmark aggregate metrics — 2026-12-14

A review of the controlled comparison contract found that the comparator exposed per-pair deltas
and outcome counts but omitted explicit aggregate success rates, medians, and total measured cost
for unsuccessful attempts. The comparison summary now reports rates only against a verified
complete intended-attempt inventory, elapsed/token medians for matched reviewed PASS pairs, and
per-attempt cost totals with measured/unknown counts. A total is marked complete only when all
intended measurements are known; unknown values are never coerced to zero.

The deterministic benchmark regression adds three-attempt baseline/candidate summaries, including
one measured candidate failure, and verifies the 100% versus 2/3 success rates, matched-pass
medians, and failed-attempt-inclusive wall/token totals. The focused benchmark test passed under
Bash 5.3.20 and macOS Bash 3.2.57. The canonical 26-command local suite then ran under Bash 3.2.57:
25 passed, one failed, and zero were skipped. The sole failure was synthetic OpenPGP key generation
blocked by unavailable `gpg-agent` IPC; the benchmark test passed within that suite. ShellCheck,
candidate-version checks, snippet/context checks, parity, synchronization, CLI and continuity checks
also passed. These are dirty-worktree macOS checks, not revision-bound evidence or a live-model
efficiency result. Linux and live-client benchmark behavior remain unverified.

A follow-up comparison audit found that `compare` trusted metric types and pass-state consistency
in persisted summary JSON, although collection validates its own output. A modified summary could
therefore cause arithmetic errors or present a reviewed PASS alongside an automatic failure. The
comparator now validates the fields used for matching and metric calculations, token-counter
relationships, sanitized labels and the reviewed-PASS execution lifecycle before calculating any
result. It continues to accept legitimate `NOT_STARTED` and `INTERRUPTED` rows with intentionally
unknown task metrics. Deterministic negative cases reject a string wall-time, unsafe model path,
reviewed-PASS/automatic-FAIL contradiction, and an automatic failure mislabeled as awaiting review;
the existing inventory fixture confirms partial attempts remain comparable only as incomplete
outcomes. The focused benchmark test passed after the change under both Bash 5.3.20 and macOS Bash
3.2.57. The canonical 26-command suite then ran under
Bash 3.2.57: 25 passed, one failed, and zero were skipped. The only failure was the synthetic
OpenPGP source regression blocked by unavailable `gpg-agent` IPC. The benchmark test, all 53
ShellCheck targets, candidate version, context/snippet checks, parity, synchronization, CLI and
continuity checks passed. This is dirty-worktree macOS evidence, not authenticated summary provenance,
revision-bound evidence or Linux verification.

### P0 Gate resolution final-record failure — 2026-12-14

The gate resolver published its no-replacement decision claim before atomically replacing the gate
record. If that final `mv` failed, `set -e` exited without removing the staging file; the permanent
claim correctly prevented retry, but a private temporary file leaked. The resolver now handles this
failure explicitly: remove only its own staging file, report that the decision claim is retained,
and leave the gate open for inspection. If cleanup itself fails, report the surviving path while
preserving the claim. A deterministic `mv` fault-injection case verifies the exact approved decision
bytes remain, the gate stays open, no staging file remains, and a competing retry is rejected.
The existing 50-pair contention test still passes 50 winners and 50 rejected contenders. This is
macOS synthetic control-plane evidence; the old Ubuntu root cause and Linux behavior remain
unverified.

### P1 isolated Codex AT-13 startup attempt — 2026-12-14

Codex CLI 0.174.0 reported an active ChatGPT login. A disposable AT-13 project containing only
`project-driver` (no `plan-driven-build`) was invoked with a private temporary `CODEX_HOME`, a
temporary symlink to the existing auth file, ignored user configuration, ephemeral session storage,
and requested `workspace-write`. The symlink was removed after the attempt. The CLI exited before a
completed model turn after repeated model-list connection failures; it also reported human approval
as the effective reviewer for noninteractive approval requests and attempted an unavailable
built-in `codex_apps` MCP startup. No task files or Mission Runner state were created. Effective
model, child sandbox, and OS-level network policy remain unverified; approval settings were not
changed. A subsequent Planned task in the active Codex session used the same project-driver-only
fixture and passed its seven unit tests plus README example; the same session executed and reviewed
it, so this is not independent acceptance. The separate standalone CLI attempt remains unverified.
Both outcomes are recorded in the proportional-workflow acceptance report. Claude Code auth
preflight reports logged out, so no Claude model run was made.

### P1 synchronization preflight — 2026-12-14

Before another increment, `bash framework/scripts/sync-local.sh` refused to fetch because the
development worktree contains unpublished changes. A separate read-only
`git ls-remote origin refs/heads/feature/proportional-workflow-execution` then failed because this
environment could not resolve `github.com`. No local ref was updated and no push was attempted.
The cached tracking ref may therefore be stale; inspect and preserve both sides when a clean,
authorized synchronization environment is available.

### P2 instruction source checkpoint — 2026-12-13

The Workflow Execution Guide already owns execution selection, continuity and synchronization
policy, while AI Usage Guide repeated its full synchronization contract. Reduced that projection by
46 net lines, retained authority/operation-domain separation and the rule that delegated
classification alone does not grant publication, and linked to the canonical contract for mandate,
checkpoints, evidence privacy, resumption and reporting details. The target guide and heading exist.
Snippet compatibility, context budgets and their regression test, update-scope regression,
candidate version consistency and `git diff --check` passed after the change.

Follow-up review of the largest starters found duplicated Java test-first and verification guidance
in Workflow and Testing. Workflow now delegates those details to Testing; its TDD guidance and
targeted-to-broader verification procedure remain intact there. Bumped the Java starter from v1.9
to v1.10. The full context-budget check passed: Java 24,013/24,576 bytes, Zotero 23,523/24,576,
and the unfilled AI Context template 10,218/12,288. `git diff --check` passed.

A consistency pass found that AI Usage Guide still required an orchestrator-owned worktree for
sequential writing, contrary to Project Driver and the Direct/Planned execution contract. Updated
the guide so worktree isolation applies to dispatched writes, concurrent writers and changes that
need recovery isolation, while sequential Direct/Planned edits may use the authorized owning branch.
The change is documented in the 4.8.0 changelog; shell-snippet and diff checks follow below.

Electron's separate Explicitly Forbidden list repeated rules already owned by Security, Configuration,
Native Platform Integration and Packaging. Consolidated it into those sections, first moving the
renderer `child_process`/generic process-launch restriction, shell-argument validation and production
Developer Tools prohibition into Security/Core Rules. Kept installation-path and default-menu rules
in their existing owners and added the packaged signing-secret exclusion to Packaging. The Electron
starter moved from v1.5 to v1.6 and shrank by 322 bytes (23,246 to 22,924) without removing a security
boundary. The context-budget regression passed; `git diff --check` passed.

A follow-up scan of the ten starters and governing workflow skills found no blanket no-publication
rule that overrides a scoped mandate. Remaining “do not commit” instructions are confined to
dispatched-worker procedures; Zotero's “never push merely to test” rule is limited to test operations.
The continuity helper reports recorded authorization as review-required and always emits
`publication_authority=not-established`; revoked and contradictory records remain non-authorizing.
This verifies instruction placement and advisory-tool output, not actual client compliance.

After adding regression anchors for the Electron security rules, the canonical 17 executable tests
were rerun on this dirty worktree: 16 passed, 1 failed, 0 skipped. The only failure was
`verify-release-source-test.sh`, where isolated synthetic OpenPGP key generation could not connect
to `gpg-agent` (`IPC connect call failed`, `No agent running`). The other sixteen tests passed,
including the new Electron anchors, context budgets, ShellCheck regression, all runtime fixtures,
and the 50-round Mission Controller contention test. This is worktree verification, not a clean
revision-bound run; the GnuPG environment limitation remains unresolved.

The canonical `bash framework/scripts/verify-local.sh` was then run on this same dirty worktree:
25 passed, 1 failed, 0 skipped. The sole failure was again synthetic OpenPGP key generation at
GnuPG agent IPC; all 26 configured commands ran, including candidate-version checks, both
snippet/context checks, full ShellCheck, synchronization fixtures, CLI, benchmark and continuity
tests. This is not revision-bound evidence because the checkout contains unpublished changes and
the evidence mode correctly refuses a dirty source state.

Repository hygiene inspection found four pre-existing prunable worktree registrations. Their paths
remain as empty directory skeletons (one also has an empty `verification-logs` directory); they
contain no files or Git metadata. All registrations record the same detached commit
`5396b58959b78a52679c5c33dcbd8f196b5d42b6`, reachable from both `main` and the development branch;
none has a worktree-specific ref. `git worktree prune --dry-run --verbose` identifies only these
four stale registrations. They were not pruned because `.git` metadata is read-only and the paths
are outside this session's writable roots. No branch, commit or external directory was removed.

Consolidate Clarity into a lightweight, trustworthy framework for governed software development.
The desired end state is less mandatory agent context, fewer administrative operations, a simpler
maintainer and consumer experience, one authoritative rule for each concern, and demonstrated
continuity and verification in supported real environments. Prefer fewer components to more.

### Priorities and acceptance

1. **Stabilize 4.8.0 before proposing a release.** Normally start after CF-HANDOFF-01 acceptance;
   an explicit later owner instruction may authorize long-term work while that handoff remains
   outstanding. Such authorization does not itself accept the handoff or satisfy any release gate.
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
3. **Make acceptance evidence complete, then measure efficiency.** The prior runner appended
   results only when an attempt finished, allowing an interruption to omit intended attempts.
   Current work extends the existing harness with a revision- and harness-bound planned-attempt
   inventory, prepared task/prompt fingerprints, explicit lifecycle states and conservative
   process recovery. Complete the cross-platform regression and publish this work before treating
   the gap as closed. Reject duplicates, inconsistent identifiers/counters or mismatched review
   fingerprints; never turn unknown usage into zero. Verify aborted and missing attempts, stale
   review, mismatched environment and incomplete worker accounting with deterministic fixtures.
   Preserve original historical records.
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

### Remote synchronization checkpoint — 2026-12-14

The authorized branch's observed remote tip is `870836cbe3ea482bf191b4d1945fbed898633128`,
whose parent is `c25f8ba7aae42dac77279100050ba6cde81af0aa`. The local task commit
`5b5a18dc792cbdcd930b0f211df2f0f3e49d4faa` is a direct child of that remote tip; the existing
tracking ref agrees, so no remote commit is missing from this checkout. The remote commit records
the owner's CI follow-up: run `49028313960` is reported as 26/26 on both Ubuntu and macOS, with
release consistency skipped. That outcome is owner-recorded evidence; this session has not
independently retrieved the run details. A read-only `git ls-remote` observed the remote SHA once,
then a repeated request failed because `github.com` did not resolve. Local work remains dirty and
ahead by the Mission Controller test commit plus uncommitted changes. Do not equate the CI report
for `c25f8ba` with verification of `5b5a18d` or the current worktree. CF-HANDOFF-01 remains
awaiting independent review; this checkpoint neither accepts it nor publishes further changes.

A read-only hygiene pass found no stashes. The current branch is one commit ahead of its tracking
ref; local `main` is two commits behind its tracking ref and was not modified. `git worktree prune
--dry-run --verbose` identifies four stale metadata entries (`repo`, `repo1`, `repo2`, `repo3`)
whose gitdir files point to absent temporary directories. The ignored `.DS_Store` files and local
`.markdownlint.json` were preserved. No pruning was performed because repository metadata is
read-only in this environment and the cleanup is not needed to continue the source review.

### Revision-bound local verification — 2026-12-14

Commit `152cd70b7be524313bd207a4c78c6231dcd056a3` was verified from a clean checkout using
`bash framework/scripts/verify-local.sh --evidence <private-file>`, with all invoked Bash processes
shimmed to the system Bash 3.2.57. The evidence records `Darwin-arm64`, `source_state=unchanged`,
25 passed, 1 failed, 0 skipped, outcome `fail`, from 16:50:49Z to 16:54:11Z. The sole failed check
was `framework/scripts/tests/verify-release-source-test.sh`: synthetic OpenPGP key generation
could not connect to `gpg-agent` (`IPC connect call failed`, `No agent running`). The private JSON
evidence was inspected and retained outside the repository. The matching `clarity.sh resume`
invocation with `--evidence` pointing to that same private file exited 0 and reported the exact
revision and failed verification; it did not establish publication authority or acceptance. No source
changed during or after the check. This is macOS Bash 3.2 evidence only; Linux verification,
independent reproduction of the externally reported OpenPGP pass, remote CI for this commit and
independent client acceptance remain outstanding.

The existing acceptance report also contains the owner's externally supplied 9/9 OpenPGP scenario
result. The verifier test and helper blobs at `152cd70` are identical to the externally tested
`c25f8ba` blobs (`1414e69b93dd` and `9cbb9029dea5`, respectively). This evidence is reusable for
those unchanged files and avoids repeating successful signature scenarios. It does not change the
exact-revision full verifier's recorded `fail` outcome or substitute for Linux verification.

### Isolated AT-13 Codex CLI attempt — 2026-12-14

Ran the proportional acceptance harness for AT-13 against source revision
`152cd70b7be524313bd207a4c78c6231dcd056a3`, with a 120-second limit. It prepared a synthetic
project containing only the managed `project-driver` skill. Codex CLI 0.174.0 ran from an isolated
`CODEX_HOME` with requested workspace-write sandbox, approval `never`, shell network disabled and
the existing authorized authentication handle symlinked rather than copied. MCP inventory listed
only disabled `codex_apps` and `exedra`; effective sandbox, approval, model and network boundary
were unverified because no turn completed.

The client exited 1 after 21.698 seconds. JSONL recorded repeated reconnect cycles ending in
`workspace routing discovery failed` and `turn.failed`; no `turn.completed` event or task output
was produced. The harness correctly recorded `INCONCLUSIVE`; the fixture stayed clean, no Mission
Runner state was created, and cleanup removed the auth symlink. This is a concrete client-service
environment blocker, not evidence of AT-13 agent behavior. AT-13 remains unverified; AT-10–12 and
Claude Code acceptance remain unverified. The sanitized inventory remains in local private
temporary storage; no raw trace or authentication data was committed.

### Process-group timeout cleanup correction — 2026-12-14

During the macOS Mission Runner/Dispatch audit, a disposable supervisor probe reproduced an orphan:
a CLI child created after the supervisor's `pgrep` snapshot ignored TERM, survived the timeout, and
remained alive after the supervisor wrote its terminal sentinel. The probe explicitly hid the child
from process-tree enumeration. I killed only that test-owned child after observing the leak.

The background supervisor now runs under Bash 3.2 or newer with monitor mode, so each CLI worker
starts in a dedicated process group. Timeout sends TERM to the group, waits one second, then sends
KILL to the group; recursive process-tree cleanup remains a fallback when group signaling fails.
`dispatch.sh` checks for Bash before creating attempt state. Regression 48 starts a TERM-ignoring
child and makes `pgrep` return an incomplete tree; it requires exit 124, child termination and
launch-lock release. Its failure cleanup requests the test child to exit through a private stop
file rather than signaling a recorded PID, avoiding accidental signals to a reused process ID. The
test traps HUP, INT and TERM as explicit exit statuses and performs resource cleanup from EXIT; a
controlled TERM probe returned 143 and removed its test root. The
plan-driven-build prerequisite and security guide document the Bash requirement and the limitation
that descendants which deliberately leave the group are not covered.

`sh skills/plan-driven-build/tests/dispatch-test.sh` passed after this cleanup change. Earlier
coverage also passed with Apple system Bash 3.2.57 selected for the supervisor. The full local
`verify-local.sh` suite was rerun after the change on Darwin-arm64: 25 checks passed, one failed and
none were skipped. The sole failure was `verify-release-source-test.sh`: synthetic OpenPGP key
generation could not connect to `gpg-agent` over IPC. ShellCheck passed for 54 scripts; context
budgets, shell snippets, template parity, sync fixtures, benchmark and continuity checks passed; the
Mission Controller contention fixture recorded 50/50 successful resolutions. Linux process-group
behavior remains unverified.

The implementation patch is based on `e0e190659f3f68e46e1ef2edb538b76e49da864e`; its SHA-256 is
`c1aaa6fdbc0f9a3cfd0200bf93c2be14a8fd530bee5430e6380b6b4d1932e4a5`, computed from the binary
diff of `background-supervisor.sh`, `dispatch.sh` and `dispatch-test.sh`. The source and evidence
remain local and uncommitted because this session cannot write Git metadata. No push, CI run or
main-branch change occurred. Do not treat this dirty-worktree verification as a clean, commit-bound
release result. CF-HANDOFF-01 remains unaccepted pending the independent review round trip.

The current isolated AT-13 retry is recorded in
[`ACCEPTANCE-REPORT.md`](acceptance/proportional-workflow/ACCEPTANCE-REPORT.md); it used revision
`e0e190659f3f68e46e1ef2edb538b76e49da864e` and ended `INCONCLUSIVE` after
`workspace routing discovery failed`. It created no task files and remains unverified.

### Current synchronization observation — 2026-12-14

The checkout is on `feature/proportional-workflow-execution` at
`e0e190659f3f68e46e1ef2edb538b76e49da864e`, five local commits ahead of its tracking ref
`870836cbe3ea482bf191b4d1945fbed898633128`. That tracking ref is stale and is not a fresh GitHub
observation. `bash framework/scripts/sync-local.sh` stopped when Git could not write
`.git/FETCH_HEAD` (`Operation not permitted`). Separate SSH and HTTPS `ls-remote` requests and local
resolver probes could not resolve `github.com` in this execution environment. The owner reports
that DNS resolves in their normal environment; this is therefore not evidence that GitHub is
globally unavailable. No Git metadata or sandbox permissions were changed, and no push was made.

On the current follow-up, the worktree remains dirty, so `sync-local.sh` correctly stopped before
fetching with `SYNC BLOCKED: dirty worktree; preserve and commit local work first`. A direct SSH
`git ls-remote` in this execution environment returned `Could not resolve hostname github.com`; the
local `dscacheutil` query returned no address records. These observations describe this restricted
process only and do not contradict the owner's report that GitHub resolves in the normal host
environment. The first baseline-negative test attempt is inconclusive: it stopped in an existing
dispatch fixture before reaching regression 48. A separate disposable A/B probe then invoked the
committed baseline supervisor and the working-tree supervisor with the same fake CLI, TERM-ignoring
child and `pgrep` stub that returned no children. The baseline wrote exit 124 while its child
remained alive; the corrected supervisor wrote exit 124 after terminating its child. Both runs
released only their test-owned launch lock, and the probe killed the baseline's leaked test child.
Regression 48 also passed in the full dispatch test under the default Bash; prior recorded coverage
passed under macOS Bash 3.2.57. No network, DNS, sandbox or repository metadata settings were
changed.

### Claude Code acceptance availability — 2026-12-14

The installed Claude Code client is `2.1.332`. Its read-only `claude auth status --json` probe
returned exit 1 with `loggedIn=false`; no login was started and no credential or global setting was
changed. This makes actual Claude Code acceptance unavailable in this session. The version and
authentication status are an environment observation, not an acceptance result; Claude scenarios
remain unverified.

### Proportionate starter documentation rules — 2026-12-14

The Java and iOS/Spring Boot starters required Javadoc or documentation comments for every changed
private method and assumed an unavailable local check should be handed to a CI job. Narrowed the
rules to public contracts, changed types that need explanation, and non-obvious behavior; Java
closeout now names a CI job only when the project defines one. Bumped the starter headings to v1.11
and v1.6 respectively. `check-context-budgets.sh`, candidate version consistency and
`git diff --check` passed. No implementation or client behavior changed.


### Optional Java static-analysis tooling — 2026-12-14

The Java starter's Maven and Gradle profiles prescribed PMD plugin configuration and blocking
rule categories for every matching project, despite the Core Rule against adding dependencies
without a task-driven reason. This made a specific static-analysis dependency effectively
mandatory. The starter now says to run and preserve PMD checks when the project already uses PMD,
but to adopt PMD only when the project's requirements justify its cost. Projects that choose PMD
should select focused rules for their codebase; performance findings remain advisory unless a
project explicitly makes them blocking. The Java starter heading is now v1.12.

### OpenPGP regression sandbox limitation — 2026-12-14

The canonical release-source regression was run directly with
`bash framework/scripts/tests/verify-release-source-test.sh` and exited 1 during its first synthetic
Ed25519 key generation. GnuPG 2.5.24 reported `IPC connect call failed` and `No agent running`.
A separate private synthetic-keyring probe started `gpg-agent` with debug logging and showed the
underlying error: binding the agent socket inside the temporary GNUPGHOME returned `Operation not
permitted`. `gpg-connect-agent` then timed out and failed to connect. The fixture uses a fresh mode
700 home under `/tmp`; it does not use the operator's keyring. No signing key, global GnuPG setting,
sandbox permission or test behavior was changed. The regression remains unverified in this Codex
sandbox and should be rerun in an authorized local terminal with the repository's normal GnuPG
installation.


### Atomic human-gate initialization — 2026-12-14

Review of Mission Controller's authorization path found that it redirected the gate TSV directly
to its public path and wrote the reason file afterward. Interruption during the first write could
leave a partial gate record visible to readers. Authorization now stages both files in the gates
directory, links the reason without replacement, and links the complete TSV last as the visibility
point. The EXIT cleanup removes only this attempt's staging files and a reason it can identify as
its own when no gate record was published; existing records are not overwritten. The regression
injects failure at TSV publication after the reason link and verifies no gate, orphan reason,
staging file, or controller lock remains. The ordinary gate path also verifies its reason text.
`bash skills/project-driver/tests/mission-control-test.sh` passed under the default Bash and Apple
Bash 3.2.57, each with 50/50 contention attempts. The source is based on revision
`e0e190659f3f68e46e1ef2edb538b76e49da864e`; the binary diff of `mission-control.sh` and its test
has SHA-256 `d4e91e33f13ac19c1ae702dd49fdb53b1cd139788f5d16a7f67b5b2a40f3976b`. The worktree was
dirty, so this is not a commit-bound verification result. `bash framework/scripts/verify-local.sh`
then reported 25 passed, one failed and zero skipped commands. The sole failure was `verify-release-source-test.sh`, where the sandbox again
rejected binding the synthetic `gpg-agent` socket. ShellCheck passed for all 54 tracked scripts;
version consistency, context budgets, snippets, sync fixtures, benchmark, continuity and all other
suite checks passed. This remains worktree verification, not clean revision-bound evidence.


### Mission Runner startup metadata race — 2026-12-14

A deterministic `--ensure-running` probe created a live runner PID and lock directory, then
paused before publishing `owner.tsv`. The previous code classified the absent mission ID as
`OWNER_MISMATCH` immediately. It now treats missing or empty owner metadata as an initialization
window, checks for a real mismatch on each bounded readiness poll, and returns `OWNER_UNREADY`
without starting another runner if metadata never becomes valid. A different non-empty mission ID
continues to fail immediately as `OWNER_MISMATCH`. The regression pauses a second ensure-running
call at its poll, publishes matching owner and ready records, and verifies it reports
`ALREADY_RUNNING`. The test failed against the previous code with `OWNER_MISMATCH` and passed after
the correction. `bash skills/project-driver/tests/mission-runner-test.sh` passed after the fix with the default Bash
and Apple Bash 3.2.57. The implementation
is based on `e0e190659f3f68e46e1ef2edb538b76e49da864e`; the binary diff of `mission-runner.sh`
and its test has SHA-256 `a39d558ee4077e1823deba025d09c2e9f29d4cf556a8144ea0d2f70c4e4c41d6`.
The worktree was dirty, so this is not commit-bound evidence. The full
`bash framework/scripts/verify-local.sh` run reported 25 passed, one failed and zero skipped; the
only failure was the synthetic OpenPGP regression blocked by the denied `gpg-agent` socket bind.
ShellCheck and all other canonical checks passed. This is Darwin-arm64 worktree evidence; the Linux
run remains outstanding.


### Atomic Mission Runner owner metadata — 2026-12-14

The runner wrote `owner.tsv` directly into its visible lock directory after publishing the PID. An
interruption could expose a partial owner record. It now writes `owner.tsv.tmp.$PID` and renames
it into place atomically; handled cleanup removes only that invocation's temporary file. The
regression injects failure at the owner rename, verifies no worker cycle starts and the owned lock
is cleaned, then retries the same active mission and verifies completion through its separate
audit. `bash skills/project-driver/tests/mission-runner-test.sh` passed after this change with the default
Bash and Apple Bash 3.2.57. The combined owner-race and atomic-write change is based on
`e0e190659f3f68e46e1ef2edb538b76e49da864e`; its binary diff SHA-256 is
`80894b1788252ebda14ef5ce130b451830553f0c1d08fd579ef665bf36a3082a`. The worktree was dirty,
so the result is not commit-bound. The full `bash framework/scripts/verify-local.sh` run reported
25 passed, one failed and zero skipped. The sole identified failure was the synthetic OpenPGP test
blocked by denied `gpg-agent` socket binding; ShellCheck passed for 54 scripts and all other checks
passed. An immediately preceding run had reported 24 passed and two failed; the terminal output did
not preserve the second failed check, so that discrepancy remains unresolved despite the subsequent
logged 25/1 run. This was Darwin-arm64 verification; Linux remains outstanding.


### Atomic Mission Runner PID publication — 2026-12-14

The runner's PID file was another direct write inside the newly acquired lock. It now writes a
PID-specific temporary file and renames it into place before creating mission state. The cleanup
trap is installed before lock acquisition and removes only known files from a lock this invocation
successfully created when the PID is absent or matches its own; unknown contents prevent directory
removal. A failing-rename fixture verifies no mission, runner state, worker cycle, or owned lock is
left, then retries and completes the mission. `bash skills/project-driver/tests/mission-runner-test.sh` passed after both runner ownership fixes
with the default Bash and Apple Bash 3.2.57. The combined owner race, owner atomicity and PID atomicity change is based on
`e0e190659f3f68e46e1ef2edb538b76e49da864e`; its binary diff SHA-256 is
`2c637ddc7f8fbcde5a862930c43436e9cd3693d0fe83f3c7da1bb3d63a014b92`. The worktree was dirty,
so the result is not commit-bound. The full `bash framework/scripts/verify-local.sh` run reported
25 passed, one failed and zero skipped. The sole failure was synthetic OpenPGP key generation
blocked by denied `gpg-agent` socket binding. ShellCheck passed for 54 scripts and all other checks
passed. An earlier unlogged console summary reported 24 passed and two failed; a captured rerun and
the latest complete run both returned 25/1, but the second earlier failure is not identifiable from
retained output and remains an unresolved evidence discrepancy. This verification ran on
Darwin-arm64; Linux remains outstanding.


### P1 benchmark lifecycle cost validation — 2026-12-14

The comparison validator accepted fabricated elapsed time and token usage on a `NOT_STARTED`
attempt. Since all-attempt cost summaries intentionally include observed work regardless of outcome,
those values could contaminate totals despite no execution having begun. A new deterministic
negative fixture failed against the prior validator with `NOT_STARTED attempt with execution cost
accepted`. Lifecycle validation now requires unstarted rows to have null task/result/evidence and
execution and context-size metrics, null usage counters, and false control/trace observations. The same fixture
passes by rejecting the malformed row, while the existing complete inventory comparison still
passes. `bash framework/acceptance/proportional-workflow/benchmark-test.sh` passed after the fix.
This is a deterministic synthetic harness result; it is not model acceptance or revision-bound
evidence. The full canonical suite remains to be rerun.

At this point in the log, the complete canonical suite had not yet been rerun after the new
`NOT_STARTED` lifecycle guard; the subsequent result is recorded below.


### GitHub connectivity, CI and PR state — 2026-12-14

The sandboxed `git ls-remote` attempt returned `Could not resolve host: github.com`; the owner was
right that GitHub resolves in the normal environment. A read-only ref query outside the restricted
sandbox succeeded, and a fetch updated only the existing remote-tracking ref. At that initial
observation, HEAD was `e0e190659f3f68e46e1ef2edb538b76e49da864e`, five commits ahead of remote
`870836cbe3ea482bf191b4d1945fbed898633128`; the remote was an ancestor with no divergence, and the
worktree was dirty. The later signed source commit and clean verification are recorded below. No
sandbox setting was changed.

GitHub Actions run number 442 (run ID `49091345698`) for remote SHA
`870836cbe3ea482bf191b4d1945fbed898633128` completed successfully on macOS and Ubuntu;
`release-consistency` was skipped because this was a branch push, not a release tag. No CI was
started by this session. Historical run numbers 434–436 map to API run IDs `49007556894`,
`49007829503` and `49008687007`; all failed on macOS, while Ubuntu failed on 434 and passed on 435
and 436. Run annotations expose only the aggregate exit code, not the underlying ShellCheck text;
the log endpoint returned HTTP 403 with the locally configured `gh` token invalid. The prior
acceptance record's SC2337 finding remains the available diagnostic evidence, and the here-string
correction is already present in the branch.

Read-only GitHub API inspection found Dependabot PR #11 still open, head
`79eb1e481020cb0268252085bf11f227282a3f8c` against `main` at
`d2e00c68444f7f5113a775f46776aa51fa205f4d`; GitHub reported it mergeable. Two existing PR check
sets both report macOS and Ubuntu shell regressions successful, with release-consistency skipped.
The PR was neither modified nor merged. Its current state is a time-bound GitHub observation, not
integration approval.


### Synthetic release-test Finder artifact correction — 2026-12-14

An elevated canonical run passed the synthetic-key OpenPGP cases but still returned 25/26. A traced
isolated replay located the failure at the final clean-status assertion for the temporary consumer:
macOS had created an untracked root `.DS_Store`, unrelated to the tested install/upgrade result. The
fixture now ignores only that root metadata path and verifies the rule survives the runtime
placement operations. The traced failure was reproduced before the change; the isolated
`bash framework/scripts/tests/verify-release-source-test.sh` passed afterward, including the nine
signature scenarios, cache guards, placement/upgrade profiles and CLI checks. The unprivileged
sandbox invocation still cannot start `gpg-agent`; the authorized local IPC execution succeeds
without using the owner's keyring or changing GnuPG configuration. The full-suite result after this
fixture correction is recorded below.

After the fixture correction, `bash framework/scripts/verify-local.sh` completed with **26 passed,
0 failed, 0 skipped** on Darwin arm64. This included all 17 executable regressions, managed-runtime
verification, version and context checks, all 54 ShellCheck targets, template parity, benchmark and
continuity fixtures. The GnuPG-dependent check ran in the approved local IPC execution path using
its disposable keyring. The newly added benchmark `NOT_STARTED` counter rejection passed within
the same run. This remains local worktree verification, not a clean-commit or Linux result; no
remote CI was initiated.


### Revision-bound stabilization verification — 2026-12-14

Signed source commit `5ecf5aeaa5e63e6c07da6ff02ed3a9c87d2388ed` was verified with the configured
owner identity and signing key. From a clean checkout, the command
`bash framework/scripts/verify-local.sh --evidence <private-temp>/verification.json` completed on
Darwin-arm64 with **26 passed, 0 failed, 0 skipped** and `source_state=unchanged`. The report records
the exact same source SHA and all 26 individual command outcomes as pass, including the 17
executable regressions, synthetic OpenPGP, 54-script ShellCheck, benchmark and continuity checks.
`bash framework/scripts/clarity.sh resume --evidence <private-temp>/verification.json` exited 0 and
reported `evidence_revision` equal to the tested commit. The raw evidence remains private; only
these sanitized results are recorded. This is local revision-bound evidence, not Linux verification,
actual-client acceptance or integration/release approval.

### GitHub connectivity and current workflow — 2026-12-14

The earlier `gh` API request from the restricted execution path returned a connection/DNS error;
that result described that invocation and did not establish that `github.com` was generally
unresolvable. A subsequent read-only request through the authorized host network path succeeded.
For the already queued GitHub Actions run 440 (ID `49388560005`) on exact branch revision
`09c178820394f40892a1514a512f97dce64573e8`, the Ubuntu shell-regression job completed successfully,
the macOS job was still queued, and release consistency was skipped as expected for a branch push.
No workflow was started by this session. The branch and checkout were unchanged. This corrects the
scope of the earlier connectivity observation; it does not change the result of the historical
Codex model-service/workspace-routing attempt, which remains inconclusive.

Run 440 (ID `49388560005`) subsequently completed successfully for both platforms on
`09c178820394f40892a1514a512f97dce64573e8`. Run 441 (ID `49390541941`) completed successfully
for both Ubuntu and macOS on the current source revision `0b1dc193a7d91dba30ab0cfab308f98fc720b8f0`;
each platform reported **26 passed, 0 failed, 0 skipped**. Release consistency was skipped on both
branch runs, as intended. These are GitHub-hosted CI results, not independent review or release
acceptance.

### Dependabot PR #11 compatibility review — 2026-12-14

PR #11 is still open, targets `main` at `d2e00c68444f7f5113a775f46776aa51fa205f4d`, and changes
only the two `actions/checkout` references in `.github/workflows/verify.yml`, from v4.4.0 to the
immutable v7.0.1 commit `3d3c42e5aac5ba805825da76410c181273ba90b1`. GitHub identifies its author as
`dependabot[bot]` and reports the commit signature as valid. The PR's Ubuntu and macOS regression
checks passed. The upstream checkout v7 documentation specifies Node.js 24 and a minimum Actions
Runner version of v2.327.1; the PR's passing hosted-runner checks demonstrate compatibility with
this repository's current GitHub-hosted workflow. See the upstream
[checkout documentation](https://github.com/actions/checkout/blob/main/README.md). CI for the
current branch also succeeds while GitHub reports that its existing checkout v4 pin is forced to
Node.js 24, though it emits a deprecation warning. The PR is a scoped, technically compatible
dependency update; this review records no merge or integration authorization.

### Consolidation into main — 2026-12-15

The owner authorized consolidation of existing work, not the next functional phase or a release.
Signed commit `f9296d69f6831417b451e4c44078c2c9ad559ec7` records the reviewed immutable checkout
v7.0.1 pins. Signed squash commit `c69587c5f1c9866681142fd55768fd929638cfe2` integrates
`feature/proportional-workflow-execution` at `9f412fbe9766d9d7345349ebe823d5488eda4bb9`, keeping
unsigned development ancestors off `main`. The 4.8.0 version remains Unreleased. Main was
fast-forwarded and its GitHub ref independently observed at `c69587c`; no force push, protected
branch bypass or release operation was used.

The clean integration source commit `c69587c5f1c9866681142fd55768fd929638cfe2` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin arm64 with system Bash
3.2.57: 26 passed, 0 failed, 0 skipped in 4m38s. Private evidence recorded `source_state=unchanged`
and that exact revision; `clarity.sh resume --evidence` reported the same revision. The source
verification includes the 17 executable regressions, managed-runtime checks, version/context checks,
54-script ShellCheck, template parity, benchmark and continuity fixtures. Focused benchmark and
managed-runtime checks also passed. Historical CI runs 442 and 443 had failures in those test
processes with no confirmed root cause; cross-platform diagnostics were improved in the source
branch. Run 444 passed on Ubuntu and macOS for `9f412fb`. Run 445 for `c69587c` was observed in
progress on macOS at the original query. Its later read-only status check is recorded in the
historical CI recheck below. No workflow was manually dispatched.

Repository cleanup removed only the local release branch whose tip was already an ancestor of
main, four stale worktree metadata entries for missing directories, and the Dependabot source branch
after its change was integrated and main observed remotely. PR #11 is closed but GitHub does not
mark it merged. No stashes existed. The proportional-workflow branch is intentionally retained for
the pending CF-HANDOFF-01 review. Eleven ignored local artifacts were left untouched. Following this
documentation-only closeout, inspect the final remote main and working-tree state before starting
any owner-authorized new task branch.

CF-HANDOFF-01 remains **AWAITING REVIEW / NOT ACCEPTED**. AT-10–13 and actual-client SYNC-AT01–16
remain unverified. The consolidation is not independent acceptance, and 4.8.0 is not declared
release-ready.

### Historical concurrency and runtime-fixture triage — 2026-12-20

Read-only review of [run 434](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49007556894),
[run 435](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49007829503) and
[run 436](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49008687007) established the
cause of the run 434 gate-resolution failure. Ubuntu reported that `ln` could not create the decision
hard link because the destination already existed; the resolver returned its then-generic safe
refusal, which the contention fixture's
diagnostic whitelist did not accept. This was an intermittent harness classification failure in
the no-replacement competing-resolution path, not evidence that a decision was overwritten. Commit
[`93a90d6c45a11d09d4a13d59f08ca6f24b11f048`](https://github.com/HansJoakimPersson/clarity-framework/commit/93a90d6c45a11d09d4a13d59f08ca6f24b11f048)
later validates a complete existing decision and reports
`resolution already published`, with a regression for that case. Runs 435 and 436 passed their
Ubuntu regression jobs after that correction. Current macOS contention tests still pass 50/50 under
Bash 5.3 and Bash 3.2.57; current-candidate Linux verification remains open.

Runs 442 and 443 are separate macOS-only full-suite failures. Run 442's logs do not identify its
single failing command; the benchmark fixture at its exact source (`689afbf`) passed when rerun in
a disposable local checkout. Run 443 identifies `verify-managed-runtime-test.sh`'s installed-smoke
subprocess at the old fixture line 39, but the old harness did not preserve the child's stdout/stderr
in the failure log. The same test at its exact source (`b7fc8e8`) passed locally on macOS. These
reruns do not establish the original transient cause. The runtime fixture now captures and prints
the failing child's output, and the benchmark test now reports its failure line. Keep runs 442/443
unresolved rather than inferring a product defect or treating local non-reproduction as a fix.

### Current exact-tip canonical suite — 2026-12-20

On clean source revision `6d8c7f17174f7202c9c52e1667c3ddadfa56b618` at branch
`fix/4.8-stabilization`, `bash framework/scripts/verify-local.sh --evidence <new-private-file>`
completed on Darwin arm64 with **34 passed, 0 failed, 0 skipped** in 4m31s. The evidence reports
`source_state=unchanged`, `outcome=pass`, and that exact revision. Its sanitized JSON SHA-256 is
`00ca1dbc13055eb1271c5a6a085a9fd40ca328656947589f04316fa234fb3bd2`; raw evidence remains outside
the repository. `bash framework/scripts/clarity.sh resume --evidence <private-file>` confirmed the
same evidence revision and kept acceptance and publication unestablished.

Environment: macOS 27.2.0 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24; jq
1.8.2; Python 3.15.2; Perl 5.34.1. The run used the approved host execution path so its synthetic
OpenPGP fixture could use disposable `gpg-agent` IPC. The fixture passed all nine signature
scenarios and consumer lifecycle checks without using the owner's keyring or changing GnuPG or
global client configuration. This explains the GPG failure in the earlier restricted run at
`daf88d5` as an execution-boundary limitation for that invocation; it does not demonstrate that
the restricted sandbox can run this fixture. No framework source changed after the tested SHA.
Linux, current-candidate contention on Linux, hosted CI, actual-client journeys, effective native
controls and independent acceptance remain open. No CI was started.

### User-journey supporting evidence for the same revision — 2026-12-20

The existing `framework/acceptance/user-journeys/report.sh` consumed the private 34/34 evidence in
a clean detached worktree at the exact tested source revision
`6d8c7f17174f7202c9c52e1667c3ddadfa56b618`. It reported all 13 journeys with
`PASS (supporting checks only)` and retained `journey_acceptance=NOT ESTABLISHED` for all 13. The
first attempt from a later documentation revision was correctly rejected by the exact-revision
guard; no tests were repeated. The temporary worktree was removed. These mapped fixture results
show deterministic supporting coverage only; actual setup, clients and independent review remain
open.

### Current Mission Controller and Runner checks under system Bash — 2026-12-20

At clean source revision `23a5470745d9232a26edc41af16a748b2f168a30`, the existing
`skills/project-driver/tests/mission-control-test.sh` and
`skills/project-driver/tests/mission-runner-test.sh` both passed with macOS system Bash 3.2.57.
A temporary `bash` PATH shim routed both top-level and child Bash invocations to `/bin/bash`; it
was stored outside the repository and removed after the checks. Mission Controller reported 50
contention attempts, 50 successful resolutions and 50 rejected contenders. Mission Runner passed
its lifecycle and interruption checks; its expected unresolved-cycle diagnostic confirmed that
ownership remains for explicit recovery. This supplements the Bash 5.3.20 passes in the 34/34
canonical run at the preceding source revision. It is macOS shell compatibility evidence, not
current-candidate Linux contention evidence or independent review.

### Benchmark collector symlink boundary — 2026-12-20

Review of `benchmark.sh collect` found it followed a symlinked `attempt-inventory.json`, although
the recovery path already rejected that form. A minimal synthetic inventory outside the evidence
directory was linked into the directory; the pre-fix collector accepted it and emitted a planned
`NOT_STARTED` attempt. The collector now requires a non-symlink evidence directory and a regular,
readable inventory or legacy `results.tsv`. The benchmark regression rejects a linked inventory,
evidence root and legacy results file. The focused benchmark test passed after the change, direct
negative probes returned `BENCHMARK BLOCKED` with exit 2, all 68 ShellCheck targets passed, and
candidate version consistency passed. These checks cover collector input integrity; they do not
establish real benchmark or client acceptance. The canonical full-suite result for the committed
correction is recorded below.

### Canonical suite after benchmark collector correction — 2026-12-20

The clean signed correction `61a173852c0839f8eab848e82f2efc79ef5b26f8` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin arm64 with **34
passed, 0 failed, 0 skipped** in 4m44s. Evidence records `source_state=unchanged`, `outcome=pass`
and the same revision; its SHA-256 is
`5a4cd88c47cdffe8ccc1b8d5f4757056e796db8d3a6ba2c5d3f8b11ca3e40c20`. The focused benchmark
regression, including the three symlink rejections, passed within the suite. `clarity.sh resume`
confirmed the matching evidence revision but appropriately left acceptance unestablished. The
revision-bound journey report gives supporting-check PASS for all 13 mappings and leaves all 13
journey outcomes NOT ESTABLISHED. Raw evidence remains private. Linux, current-candidate Linux
contention, actual-client journeys, effective native controls and independent acceptance remain
open; no hosted CI was started.

### Benchmark collector interrupted-process identity — 2026-12-20

While reviewing collection-state invariants, a synthetic inventory marked `INTERRUPTED` but
retaining the current live shell PID was accepted by `benchmark.sh collect`. The collector now
checks process identities for `INTERRUPTED` records as well as `PREPARING` and `RUNNING`; an
existing interrupted record with no process IDs remains valid, while a live or ambiguous retained
identity blocks collection. A later exact-diagnostic regression exposed that the fixture itself
lacked required attempt metadata and could fail before reaching the process check. When made
complete, it also exposed that the collector wrote the final PID without a newline, so Bash `read`
skipped that record at EOF. The collector now terminates the PID list with a newline; complete
`RUNNING` and `INTERRUPTED` fixtures assert the process-specific rejection. The focused benchmark
test and ShellCheck over 68 scripts passed after this correction; the canonical suite result is
recorded below. This is deterministic harness-integrity evidence, not real-client benchmark evidence.

### Canonical suite after interrupted-process correction — 2026-12-20

On clean source revision `bfa5b2da47f172ea38b117a80711ec43756ae912`,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** in 5m44s on Darwin arm64. Evidence records `source_state=unchanged`, `outcome=pass`,
and the same revision; its SHA-256 is
`42131d094cbd796bbcec9c9ac406a4d7be164ea206cbba14892e013e53e723e5`. The first run in the
restricted shell was 33/34 because synthetic GnuPG could not connect to `gpg-agent` IPC. The
canonical run used the approved host execution path with disposable IPC; all nine OpenPGP
signature scenarios and the cache/lifecycle regressions passed, with no owner keyring or global
GnuPG setting involved. The command
`bash framework/scripts/clarity.sh resume --evidence <private-file>` confirmed the matching revision
and kept acceptance unestablished. Linux, current-candidate Linux contention, actual-client journeys,
effective native controls and independent acceptance remain open; no hosted CI was started. Raw
evidence remains private.

### Canonical suite after process-identity read correction — 2026-12-20

On clean source revision `8e5ac0d025973ae3fbe48a158caf2112e10b8c17`,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** in 5m45s on Darwin arm64. Evidence records `source_state=unchanged`, `outcome=pass`,
and the same revision; its SHA-256 is
`a30eb0f9da087419bc045074b455937dbc73e92569f3ea6fe7ab6be27f433a6a`. The run used the approved
host path for synthetic GnuPG IPC; all nine OpenPGP signature scenarios and consumer lifecycle
checks passed with disposable keys. The benchmark test now reaches and asserts the exact rejection
for live PIDs in both `RUNNING` and `INTERRUPTED` states. `clarity.sh resume --evidence` confirmed
the matching revision and left acceptance unestablished. Linux, current-candidate Linux contention,
actual-client journeys, effective native controls and independent acceptance remain open; no hosted
CI was started. Raw evidence remains private.

After the full run, `benchmark-test.sh` also passed with macOS system Bash 3.2.57 using a temporary
PATH shim only for child Bash calls. The `benchmark.sh` and `benchmark-test.sh` Git blobs match the
tested source revision exactly. This adds shell compatibility evidence for the corrected final-PID
read; it does not establish Linux behavior.

### Current Mission Controller/Runner verification boundary — 2026-12-20

The canonical 34/34 run on source `bfa5b2da47f172ea38b117a80711ec43756ae912` includes passing
Mission Controller and Mission Runner tests; Mission Controller reports 50 attempts, 50 successful
resolutions and 50 rejected contenders. The corresponding script and test blobs are identical to
those at `23a5470745d9232a26edc41af16a748b2f168a30`, where both tests passed under macOS system Bash
3.2.57. Thus the recorded Bash 3.2.57 result covers the current runner code and tests, although it
was not rerun at the later documentation-only HEAD. This remains macOS fixture evidence, not proof
of Linux behavior or the unresolved historical 442/443 causes.

A fresh availability check found Docker installed but its local API socket denied access; Podman,
Colima, Lima and QEMU are unavailable. No permission was broadened and no hosted CI was started.
Current-candidate Linux suite and contention requirements remain open.

### Historical CI metadata recheck — 2026-12-20

A read-only GitHub Actions API query identified run 442 as `49392489262` at
`689afbf68490e6fce9974bd69dc7f61e73abb3a9` and run 443 as `49393087699` at
`b7fc8e835765c2b04f5865003a779416a4c1c982`. Each reports a macOS `shell-regressions` job failure,
an Ubuntu job success, and a skipped release-consistency job. A subsequent read-only
`gh run view --log-failed` retrieved the job logs. Run 442's sequence identifies
`framework/acceptance/proportional-workflow/benchmark-test.sh` as the sole failed command: it
printed no success marker before the next check, and the runner reported 25 passed, one failed,
zero skipped. Its old test had no failure-line trap, so the assertion and cause were not recorded.
Run 443 identifies `skills/framework-update/tests/verify-managed-runtime-test.sh` at its line 39,
the installed-runtime `--smoke yes` subprocess. The child's output had been redirected without
being preserved on failure, so its specific failure is unavailable. Each test was then run once in
a temporary worktree at the exact recorded commit (`689afbf` and `b7fc8e8`, respectively); both
passed in this local macOS environment. These non-reproductions do not explain the CI failures.
To check a Bash-version hypothesis, each exact historical test was then run once from an isolated
clone at its recorded commit under macOS system Bash 3.2.57, with nested `bash` calls routed through
a temporary shim to the same interpreter; both passed. This does not reproduce the GitHub runner
environment or identify either cause.
Later changes added a benchmark failure-line trap and preserved managed-runtime smoke output, and
the current exact-tip suite passes, but neither establishes the original causes. Keep both runs
unresolved. No workflow was started or rerun during this review.

Run 445 was separately rechecked read-only with `gh run view`: run ID `49489123341` completed
successfully for source `c69587c5f1c9866681142fd55768fd929638cfe2`. Both Ubuntu and macOS
`shell-regressions` jobs passed; `release-consistency` was skipped on the non-tag push. This is
historical CI evidence for that revision only and neither verifies the current candidate nor
resolves the distinct failures in runs 442 and 443. No workflow was dispatched or rerun.

The current draft PR #12 remains open to `main` from `fix/4.8-stabilization` at
`1b104630a12d6b2965d6ac564ea7bee03362b9c2`, with no review decision or status checks in the
read-only API response. No Actions run exists for that commit. The PR was not modified and remains
unapproved for integration.

## Selector ignored-manifest boundary — 2026-12-20

A disposable repository with a committed root Maven descriptor and a Git-ignored nested Zotero
`manifest.json` was previously reduced to Java-only starter context. `select-context.sh` now checks
only ignored technology-manifest pathspecs and falls back to all context when it finds a nested
manifest. It excludes package manifests under `node_modules` so ignored dependency trees do not
force fallback. The focused regression proves both cases, including a newline in the nested
project path; `select-context-test.sh` and ShellCheck pass. The clean corrective source revision
`decc312ef81c43598e24f9ce58102f41ff20b8ee` then passed the canonical suite with **34 passed,
0 failed, 0 skipped** in 5m25s on Darwin-arm64. Evidence records the same revision,
`source_state=unchanged`, `outcome=pass`; its SHA-256 is
`aca65c4a0da23b2fdf264c1a66e9a8efb16ff8f9abec2285c201759af13132c9`. The run used disposable
synthetic OpenPGP keys through the approved local IPC path; no owner keyring or GPG configuration
was used. `clarity.sh resume --evidence` confirmed matching-revision evidence and kept acceptance
unestablished. Linux and real-client acceptance remain open. The selector remains advisory and does
not establish trust or installation authority. Subsequent evidence-summary commits are not
represented as tested at their own source revision.

## Offline snapshot destination race — 2026-12-20

A deterministic injected-race reproduction created the requested destination after its initial
absence check but before the final `mv`. The helper returned success while placing the checkout
inside that newly created directory, leaving the intended destination without a Git root. The
helper now reserves the destination with an atomic `mkdir` and copies the already verified
temporary checkout into that reserved directory, then verifies its tree and clean state. The
regression injects a competing destination with an owner note; the helper rejects it and preserves
the note without nesting a checkout. A second injected failure makes `cp` copy and then return an
error. The helper exits unsuccessfully, emits no checkout success record and identifies the partial
destination for inspection; it does not delete the reserved directory or its contents. Focused
offline-snapshot test and ShellCheck pass. Full canonical exact-revision verification passed on
clean source revision
`f94c18d1b4ffab7cfda299fb23e86ab829d1f58d`: **34 passed, 0 failed, 0 skipped** in 5m25s on
Darwin-arm64. Evidence records the same revision, `source_state=unchanged` and `outcome=pass`; its
SHA-256 is `b2101b475c46e57a07588c4f38b71769e91e91a316f888cd7eb4fa609d460249`. The run used
disposable synthetic GPG IPC through the approved local path and no owner keyring or GPG
configuration. `clarity.sh resume --evidence` confirmed matching-revision evidence and kept
acceptance unestablished. Linux and independent/client acceptance remain open. Subsequent
evidence-summary commits are not represented as tested source revisions.

## Canonical suite on the synchronized documentation tip — 2026-12-20

The clean source revision `7e3df81009a543c500d262e464a2bb28f74294c7` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` with **34 passed, 0 failed,
0 skipped** in 5m24s on Darwin-arm64. The evidence records revision
`7e3df81009a543c500d262e464a2bb28f74294c7`, `source_state=unchanged` and `outcome=pass`; its
SHA-256 is `97c48f4027422384b268383f8c4aac86688f11fbd435630bb9995957b93674e7`. The first restricted
attempt was 33/34 because the synthetic OpenPGP test could not connect to its temporary
`gpg-agent`; the full rerun used the approved host execution path with disposable keys. No owner
keyring or GnuPG configuration was used. `clarity.sh resume --evidence` confirmed matching-revision
evidence and kept acceptance unestablished. The evidence file remains private.

This verifies the macOS deterministic suite only. Current-candidate Linux tests and contention,
historical 442/443 root cause, actual-client acceptance, effective native controls and independent
review remain open. No hosted CI was started. This source revision is the tested revision; any
subsequent evidence-summary commit is documentation-only and is not represented as a tested source
revision.

## Offline snapshot incomplete-copy recovery — 2026-12-20

The follow-up failure-injection test confirms that a copy which writes some content and then
returns an error leaves the reserved destination available for inspection, reports that the
snapshot is incomplete, and does not print a successful checkout record. The focused test and
ShellCheck pass. Clean source revision `0f1f6126e15d83ccd16e7db75170f8c280023e2d` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` with **34 passed, 0 failed,
0 skipped** on Darwin-arm64. The run started at `2026-12-20T20:25:37Z` and finished at
`2026-12-20T20:31:02Z` (5m25s). Evidence records the same revision, `source_state=unchanged` and
`outcome=pass`; its SHA-256 is
`feb6812e45f70365705b92af73784a1964f06b9b2df1db51262df20e404831e7`. `clarity.sh resume --evidence`
confirmed the matching revision and kept acceptance unestablished. Synthetic OpenPGP checks used
disposable test material; no owner keyring or GPG configuration was used. Linux verification,
current Linux contention, historical runs 442/443 root cause, actual-client acceptance, effective
native controls and independent review remain open. No hosted CI was started. This evidence is
bound to `0f1f612`; the following documentation-only evidence commit is not claimed as tested at its
own revision.

## Canonical suite on the synchronized evidence tip — 2026-12-20

The clean published source revision `5b3f7f1b868ac5411fb4bc785255cf4fafe063d2` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` with **34 passed, 0 failed,
0 skipped** on Darwin-arm64. The run started at `2026-12-20T20:35:28Z` and finished at
`2026-12-20T20:40:51Z` (5m23s). Evidence records the same revision, `source_state=unchanged` and
`outcome=pass`; its SHA-256 is
`afc3edcddcadeabd35183430ed14e56703d503e686f880a06ed4d5190a13cf02`. The Mission Controller
fixture recorded 50 attempts, 50 successful resolutions and 50 rejected contenders. The full run
includes the synthetic OpenPGP and consumer lifecycle checks using disposable test material; no
owner keyring or GPG configuration was used. `clarity.sh resume --evidence` confirmed matching
revision evidence while leaving acceptance unestablished. The matching-evidence user-journey report
shows all 13 mappings as `PASS (supporting checks only)` and all 13 journey outcomes as
`NOT ESTABLISHED`. This is local macOS deterministic evidence, not Linux verification, real-client
acceptance or independent review. Historical runs 442/443 root cause, current Linux contention,
effective native controls and actual-client acceptance remain open. No hosted CI was started. This
evidence-summary commit is documentation-only and is not claimed as tested at its own revision.

## Benchmark collector process-state consistency — 2026-12-20

A new deterministic negative fixture reproduced a collector defect: an attempt marked `FAILED`
with the current test process PID was accepted and emitted as failed evidence while that process
was still running. Review also found that the collector wrote a newline into the PID scratch file
for an empty PID list, so the existing non-empty check did not detect a `RUNNING` attempt without
process identity. The collector now writes a genuinely empty file for an empty list, rejects any
live or ambiguous listed PID before state-specific processing, rejects PID-bearing `NOT_STARTED`
records, and requires process identity for `PREPARING`/`RUNNING`. Regressions cover live PID in a
`FAILED` attempt and missing PID in a `RUNNING` attempt; the prior live `RUNNING` and `INTERRUPTED`
checks also pass. Before correction, the new FAILED fixture failed because collection accepted it;
after correction, `benchmark-test.sh` passed. Targeted `shellcheck -S warning`, `bash -n`, and
`git diff --check` passed. The ordinary ShellCheck invocation reported two existing informational
SC2015 notes in unchanged selector-evidence predicates; repository `lint-shell.sh` passed in the
canonical run.

Clean source revision `12c94a8ce510861877735fd1fc2fc1058c5dcb79` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` with **34 passed, 0 failed,
0 skipped** on Darwin-arm64 in 5m26s. The run started at `2026-12-20T20:53:08Z` and finished at
`2026-12-20T20:58:34Z`. Evidence records the same revision, `source_state=unchanged`, and
`outcome=pass`; its SHA-256 is
`29c343f2dd5946b196d941b20e968c4e9ddbffca554932e5239fcbdd6b0a68b4`. `clarity.sh resume --evidence`
confirmed the matching revision and left acceptance unestablished. No model was invoked and no
hosted CI was started. This corrects collector state validation; it does not explain the old run
442 benchmark-fixture failure, which remains unresolved after one exact-source local pass. Linux
and actual-client verification remain open. The following evidence-summary commit is documentation
only and is not claimed as tested at its own source revision.

After the full run, `bash framework/acceptance/proportional-workflow/benchmark-test.sh` also passed
under `/bin/bash` **3.2.57** on Darwin arm64. Both the benchmark script and its regression test have
identical Git blob IDs at the tested source revision and this later documentation tip. This adds
focused Bash 3.2 compatibility evidence; the 34-command suite itself ran under the configured Bash
5.3 interpreter.

## Benchmark artifact symlink rejection — 2026-12-20

The collector previously followed a symlinked per-attempt metadata artifact when checking its
prepared hash. Adaptive fixture validation also followed a symlinked `repo` directory into an
outside location before checking fixture Git objects. New deterministic negative fixtures reproduce
both cases. `benchmark.sh` now rejects symlinks for the allowlisted attempt artifacts it reads or
hashes and requires adaptive fixture repositories to be real directories. The focused planned and
adaptive benchmark tests, warning-level ShellCheck, Bash syntax and `git diff --check` passed.

Clean source revision `1ae71910d8e04dfbe1a4ced2c491c3189064a023` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` with **34 passed, 0 failed,
0 skipped** on Darwin-arm64. The run started at `2026-12-20T21:15:42Z` and finished at
`2026-12-20T21:21:06Z` (5m24s). Revision-bound evidence records `source_state=unchanged` and
`outcome=pass`; its SHA-256 is
`9553b7b0a61ec3fd8f5374106a60ac0812eff8e292cbe06c44024fd80e1edc34`. The first restricted run
was 33/34 because synthetic OpenPGP key generation could not connect to its disposable `gpg-agent`;
the complete rerun used the authorized local IPC path and passed all nine signature scenarios. No
owner keyring or GPG configuration was used. `clarity.sh resume --evidence` confirmed the matching
revision and left acceptance unestablished. Linux and real-client acceptance, historical run 442/443
root cause and independent review remain open; no hosted CI was started. This evidence binds to the
source commit; the subsequent documentation-only commit is not claimed as tested at its own
revision.

## Current PR and hosted verification status — 2026-12-20

Read-only GitHub inspection after the recent signed updates reports draft PR #12 open to `main` at
head `9ae58596bc98551b88521ce334996e00696330b8`, with no review decision or check rollup; no run
exists for this head. In the stabilization branch, `.github/workflows/verify.yml` was changed from
`push`/`pull_request` triggers to `workflow_dispatch` with an explicit true local-verification
confirmation input. `main` still has automatic `push`/`pull_request` triggers. The trigger change is
part of the unmerged draft and remains for owner review at integration; no workflow was dispatched.
Historical runs
[49835840913](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49835840913) and
[49835895379](https://github.com/HansJoakimPersson/clarity-framework/actions/runs/49835895379) were
for older source `0e6fce7a6637b8ae0227c940c81c9189817a36ed`: each Ubuntu regression job passed, each
macOS job was cancelled with no executed steps, and release consistency was skipped. The available
metadata does not establish why macOS was cancelled. These outcomes neither fail nor verify the
current candidate.

The local machine is Darwin-arm64. Docker is installed but its local API socket denies access;
Podman, Colima, Lima and QEMU are absent. No permission was broadened. Current-candidate Linux
regressions remain unverified. No remote CI was initiated and PR #12 was not changed.

## Java starter PMD guidance consolidation — 2026-12-20

The generated Java starter was 24,426 bytes, 150 bytes below its existing 24,576-byte limit. Maven and
Gradle profiles repeated the same PMD policy. Moved that rule to the required dependency-policy
section, kept Maven/Gradle-specific build instructions intact, and incremented the starter revision
from v1.14 to v1.15. The generated starter is now 23,812 bytes (614 bytes smaller; 764 bytes below
the unchanged limit). Renderer regression, adaptive-context and selector regressions, all-ten-starter
parity, context budgets, zsh-safe snippet checks, candidate version consistency and
`git diff --check` passed. Maven and Gradle previews each show the shared PMD policy once. No shell
implementation changed; this is a starter-content consolidation, not a measured model-token saving.

The exact source commit `b399c0b12f5d2117be9cc365e70840260e26711b` passed the canonical
`bash framework/scripts/verify-local.sh --evidence <private-file>` suite with **34 passed, 0 failed,
0 skipped** on Darwin-arm64. It ran from `2026-12-20T21:35:33Z` to `2026-12-20T21:40:04Z`
(4m31s). Evidence records `source_state=unchanged`, `outcome=pass`, and SHA-256
`84a3320ac4b2282e4e1d9e84e62fbace3699a70b2051e328c753ef672bba085c`. Resume inspection matched
the evidence to the exact source revision. The user-journey supporting report marked all 13
supporting sets PASS, while all 13 journey acceptances remain NOT ESTABLISHED. No real client or
hosted CI was invoked. Linux, independent review, actual-client journeys, effective native controls
and historical run 442/443 causes remain open; the evidence-summary commit is not claimed as tested
at its own revision.

## Canonical exact-tip verification — 2026-12-20

On clean source `9ae58596bc98551b88521ce334996e00696330b8`,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed with **34 passed,
0 failed, 0 skipped** on Darwin-arm64. It ran from `2026-12-20T21:59:00Z` to `2026-12-20T22:03:50Z`
(4m50s). Evidence records the exact source revision, `source_state=unchanged`, `outcome=pass`,
and SHA-256 `1c9f7b1b4fcaa80ea3ca9a55fd860fe79e05bc3bfbae6f17d26bd6b957c18262`. Mission Controller
recorded 50/50 successful resolutions and 50/50 rejected contenders. The first run in the
restricted process was 33/34 because disposable synthetic OpenPGP key generation could not connect
to its `gpg-agent`; the full rerun used the authorized local IPC path and passed all nine signature
scenarios without using the owner keyring or changing GnuPG configuration. `clarity.sh resume`
confirmed the matching evidence revision and kept acceptance unestablished. Linux, independent
review, actual-client acceptance, effective native controls and historical run 442/443 causes remain
open; no hosted CI was started. This evidence binds to the tested source; the follow-up documentation
commit is not claimed as tested at its own revision.

## User-journey supporting report for exact-tip verification — 2026-12-20

The existing `framework/acceptance/user-journeys/report.sh --evidence <private-file>` was run in a
disposable checkout at exact tested source `9ae58596bc98551b88521ce334996e00696330b8`, because
it correctly rejects evidence when the active checkout has advanced. It accepted the matching
34/34 evidence and marked all 13 mapped supporting-check sets PASS. All 13 end-to-end journey
outcomes remain `NOT ESTABLISHED`; their actual-client and review requirements are unchanged. This
is a derived report, not a journey execution or independent review. The temporary checkout and raw
evidence remain private.

## Acceptance harness incomplete-session disposition — 2026-12-20

A bounded isolated Codex CLI 0.177.4 AT-13 attempt against the project-driver-only synthetic
fixture failed model-list refresh and workspace routing before a completed turn; it created no task
files and remains INCONCLUSIVE. Review found that the artifact verifier printed definitive `FAIL`
lines for absent task outputs before classifying the failed turn as incomplete. Its shared
required-text/file helpers now label missing outputs as `REVIEW` unless a successful CLI exit and
`turn.completed` event are both present. Scope, protected-content and prohibited-operation findings remain blocking. A
self-test reproduces the failed-turn/no-output case. The harness self-test, `bash -n` and
warning-level ShellCheck passed. This is a harness reporting correction; AT-13 remains unverified.
The exact correction revision `49734d1e8fa3ada7ec953b32890ee556cfb7484d` passed the canonical suite
on Darwin-arm64: **34 passed, 0 failed, 0 skipped** in 4m47s
(`2026-12-20T22:15:52Z`–`22:20:39Z`). Evidence reports `source_state=unchanged`; SHA-256 is
`4d8d807be3443261a8e0032105d92d2a807f0a3657f34bde8e611adb4df3fcbe`. `clarity.sh resume` confirmed
the matching revision and retained acceptance as unestablished. Linux and actual-client acceptance
remain open; no hosted CI was started. This records the tested source; the later evidence-summary
commit is not claimed as tested at its own revision.

## Canonical exact-tip verification — 2026-12-20, synchronized stabilization tip

The synchronized clean source revision `b0227ec32129c5776c8970afd8b7740b7c73ddef` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin-arm64 with
**34 passed, 0 failed, 0 skipped**, from `2026-12-20T22:32:33Z` to `22:37:18Z` (4m45s).
The private evidence records the exact revision, `source_state=unchanged`, `outcome=pass`, and
SHA-256 `be78e533190e887a51f32c89dbe76ea36424b0ad72b15a04b4b53370387057db`. A preceding restricted
run on the same revision was 33/34 because disposable synthetic OpenPGP key generation could not
connect to `gpg-agent`; the complete run used the reviewed local IPC test path without using the
owner keyring or changing GnuPG configuration. Mission Controller recorded 50 successful
resolutions and 50 rejected contenders. `clarity.sh resume --evidence` confirmed the matching
revision, and the user-journey supporting report marked 13/13 supporting sets PASS while retaining
all 13 journey outcomes as NOT ESTABLISHED. Linux verification and contention, actual-client
acceptance, effective native controls, independent review and the historical Ubuntu failure causes
remain open. No hosted CI or real client was invoked. Raw evidence remains private; this record
documents tested source `b0227ec`, not the later documentation commit.

## AT-13 Codex retry — 2026-12-20

On synchronized framework revision `c486357b8ae73837d41dbee48c4614b573d441ce`, a bounded isolated
AT-13 attempt with Codex CLI 0.177.4 used the synthetic baseline
`b5e65cfc4992724f59c7703f1de52e50771efbd0` and harness digest
`a4109d4cfdfbcca08e662e31a18f09d0263ab8e2`. Client default was requested with 120 seconds;
requested controls were `workspace-write`, approval `never`, and shell network disabled. After
21.82 seconds the CLI exited 1 following model-list refresh failures and a final workspace-routing
discovery error. There was no completed turn, final response or task-file change, so the harness
classified it INCONCLUSIVE. Usage is unknown, not zero; effective controls are unverified. AT-13
remains unverified. The sanitized event artifact hash is recorded in the existing proportional
workflow acceptance report; raw artifacts remain private. Claude Code 2.1.332 is installed but not
authenticated in this environment. No global settings or permissions were changed.

## Selector duplicate-key ambiguity correction — 2026-12-20

A disposable clean Zotero project with two top-level `applications` keys reproduced an unsafe
advisory narrowing: `jq` retained the last key and `select-context.sh --task ui` selected only
`zotero-plugin` with `reason=explicit-boundaries-and-root-evidence`. That input is ambiguous and
must keep all context. The selector now checks the manifest with Python's standard-library JSON
parser and an `object_pairs_hook` that rejects duplicate keys before running `jq`. If Python 3 is
unavailable, the optional selector falls back to all context with `manifest-parser-unavailable`;
ordinary project work does not acquire a new required runtime. The existing selector regression
now includes the reproduced duplicate-key fixture and requires the conservative
`unsupported-or-ambiguous-manifest` fallback. Bash syntax, targeted ShellCheck and
`select-context-test.sh` passed before the full canonical run recorded below.

## Selector duplicate-key correction — exact-tip verification — 2026-12-20

The clean source commit `f92195845bb70309cf6eb614a7c9215f1e263295` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin-arm64 with
**34 passed, 0 failed, 0 skipped**, from `2026-12-20T22:48:04Z` to `22:52:46Z` (4m42s). Evidence
records that exact revision, `source_state=unchanged`, `outcome=pass`, and SHA-256
`b2edde77df6f55740f013828168d680caca2bc24eccc15334f11ea085580efb4`. The focused selector test,
Bash syntax, targeted ShellCheck, candidate version check and `git diff --check` also passed before
the full suite. Mission Controller recorded 50 successful resolutions and 50 rejected contenders.
`clarity.sh resume --evidence` confirmed the matching revision and retained acceptance as
unestablished. The user-journey supporting report marked all 13 supporting sets PASS, while all 13
journey acceptances remain NOT ESTABLISHED. Linux verification and contention, actual-client
acceptance, effective native controls and independent review remain open; no hosted CI or real
client was invoked. Raw evidence remains private; this documents tested source `f921958`, not the
later evidence-summary commit.

## Starter renderer path escaping correction — 2026-12-20

A copied trusted renderer and source tree under a temporary path containing a literal backslash-n
sequence and spaces failed before rendering the first profile. The source and marker files were
valid; the path arrived through `awk -v`, which interpreted its backslash as an escape. The renderer
now passes fixed common and section directories through the process environment and reads them from
`ENVIRON`, preserving the path bytes without evaluating source content. The renderer regression now
repeats `--check` from a copied checkout whose path contains both characters. Before correction it
failed with `invalid profile source: electron-desktop`; after correction the regression, all-profile
parity, adaptive preview, Bash syntax and targeted ShellCheck passed. The full canonical result is
recorded below.

## Starter renderer path correction — exact-tip verification — 2026-12-21

The clean source commit `195e88001d46becd3dcaf25885dc7f307b231b52` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin-arm64 with
**34 passed, 0 failed, 0 skipped**, from `2026-12-20T22:56:33Z` to `2026-12-20T23:01:17Z`
(4m44s UTC; it crossed midnight in Stockholm). Evidence records that exact revision,
`source_state=unchanged`, `outcome=pass`, and SHA-256
`a3129d48bba2e473177de179578d86d1cd87627c4571e8b6a7cee5a325d9004c`. The renderer regression
passed as part of the full manifest; Mission Controller recorded 50 successful resolutions and 50
rejected contenders. `clarity.sh resume --evidence` confirmed the matching revision and kept
acceptance unestablished. The user-journey supporting report marked all 13 supporting sets PASS,
while all 13 journey acceptances remain NOT ESTABLISHED. Linux verification and contention,
actual-client acceptance, effective native controls and independent review remain open; no hosted
CI or real client was invoked. Raw evidence remains private; this documents tested source `195e880`,
not the later evidence-summary commit.

The focused renderer regression was also rerun after the canonical suite with macOS system Bash
3.2.57, using only `/bin` and `/usr/bin` tools; it passed, including the path containing literal
backslash-n and spaces. This is supplementary shell compatibility evidence, not a second full-suite
run.

## Benchmark attempt-reporting audit — 2026-12-21

Reviewed `framework/acceptance/proportional-workflow/benchmark.sh`, `benchmark-compare.jq`,
`benchmark-test.sh`, and the benchmark lifecycle contract. The runner writes its revision-bound
planned-attempt inventory before invocation; preparation inventories all 26 attempts before any
client call. Existing fixtures exercise not-started, prepared, interrupted (including incomplete
fixture preparation), failed, inconclusive, completed-awaiting-review and independently-reviewed
states. The comparator retains a missing counterpart as `missing-attempt`, suppresses deltas for
incomplete inventories, and rejects fabricated execution costs on `NOT_STARTED` attempts. These
checks ran in the canonical suite on source `195e88001d46becd3dcaf25885dc7f307b231b52`, which
passed 34/34. No additional lifecycle or missing-report defect was reproduced in this source review.
This does not establish a live benchmark, actual client acceptance, measurement comparability or
the proposed efficiency targets; those remain open.

## Documentation-only cross-release upgrade correction — 2026-12-21

The signed synthetic upgrade matrix covered empty local-only placement but always declared two
managed skills. A separate documentation-only consumer with `agents-starter: none` and `skills: none`
exposed that `runtime-upgrade.sh` still invoked the embedded/local placement verifier, which
requires a nonempty managed inventory, and unconditionally required `CLAUDE.md` to reference an
`AGENTS.md` starter. The candidate therefore rejected a supported no-runtime profile before staging.

The upgrade path now skips placement verification only when both managed and local-only inventories
are empty, rejects a local-only list without a managed inventory, and applies the `CLAUDE.md` starter
contract only when a starter is recorded. The signed release regression now creates a disposable
documentation-only Git consumer with no `AGENTS.md`, `CLAUDE.md`, or managed skill copies; it verifies
authenticated base and target pins, AI Context version/source stamping, preservation of user-owned
files and the original checkout, and a remote-free candidate.
`bash framework/scripts/tests/verify-release-source-test.sh` passed with a private synthetic GPG
keyring after local GPG-agent IPC was allowed. This is deterministic lifecycle evidence, not live
client or Linux acceptance.

## Documentation-only upgrade correction — exact-tip verification — 2026-12-21

The clean source commit `3295948e65da8ad8a20371d3c7ededf6812b8269` passed
`bash framework/scripts/verify-local.sh --evidence <private-file>` on Darwin-arm64 with **34 passed,
0 failed, 0 skipped**, from `2026-12-20T23:20:41Z` to `2026-12-20T23:25:29Z` (4m48s UTC). The private
evidence file records that exact revision, `source_state=unchanged`, `outcome=pass`, and SHA-256
`9cbca59662d9c2ef64f64295662b5de3f98a334aec5eceb0071114668dbe68e1`. `clarity.sh resume --evidence`
confirmed the matching local and evidence revision and retained acceptance as unestablished. The
suite included the signed release-source regression with the documentation-only upgrade case,
context budgets, zsh-safe snippets, ShellCheck over 68 scripts, generated starter parity, benchmark
and continuity fixtures, and 50/50 synthetic Mission Controller contention. This is local
deterministic evidence only; Linux, actual client acceptance, effective native controls, remote
evidence publication and independent review remain open. The evidence report is separate from the
tested source commit.

## Managed add-skill inventory review — 2026-12-21

On synchronized source `dd667b88c4c0d5db008be813cb02ce9c73ca2df7`, I extracted and executed the
documented managed-skill addition snippet in disposable Git repositories. The positive case started
with an empty `skills:` inventory and third-party skills in both runtime roots; it copied the
complete `plan-driven-build` payload to both roots, updated the inventory, retained both third-party
copies, and passed the installed-runtime verifier with smoke tests disabled. The negative case
placed an occupied third-party path in `.claude/skills/plan-driven-build`; preflight returned 2
before creating `.agents/skills/plan-driven-build`, and the occupied bytes remained unchanged.
No additional defect was reproduced. This verifies the local shell procedure and runtime inventory
transition only; it is not actual Codex/Claude client acceptance or independent review.

## Offline snapshot helper review — 2026-12-21

Reviewed `framework/scripts/prepare-offline-snapshot.sh` and its fixture on revision
`29c6c380410852cf33541032405c138b06704787`. The helper hashes the extracted source into a private
Git object store, checks the exact tree before materializing from those verified objects, and checks
the final checkout is clean. It atomically reserves the destination after verification, so a raced
creator is preserved without receiving a nested checkout; a failed copy reports and retains the
reserved partial destination for inspection. The existing negative fixtures cover tree mismatch,
mode drift, symlinks, embedded Git metadata, in-source destinations, destination races and failed
copy. `bash framework/scripts/tests/prepare-offline-snapshot-test.sh` passed on the reviewed
revision. No defect was reproduced and no code change was warranted. This is a local helper test,
not release provenance or client acceptance.

## Linux targeted verification — 2026-12-21

Using the pre-cached `maven:3.9-eclipse-temurin-21` Linux/aarch64 image with networking disabled,
the signed release-source regression and Mission Controller's 50-contender contention regression
both passed at exact source `3295948e65da8ad8a20371d3c7ededf6812b8269`. The contention fixture recorded
50 successful resolutions and 50 rejected contenders. The initial release-source attempt used a
`noexec` temporary mount and failed because Linux correctly reported archive-extracted executables
as non-executable; rerunning with an executable temporary filesystem passed, so this was a
container-configuration artifact, not a framework defect.

The full `verify-local.sh` could not start in this image because it requires `jq` for evidence
output. The image also lacks `ShellCheck` and Python 3, and its local Debian package cache has no
packages or metadata for these tools. No network package access or installation was used. Full
Linux manifest verification therefore remains **unverified**, not failed or passed. macOS remains
the only platform with complete 34/34 evidence on this candidate.

Four additional manifest fixtures passed on the same exact source in the same offline container:
`sh skills/plan-driven-build/tests/dispatch-test.sh`,
`bash skills/project-driver/tests/mission-runner-test.sh`,
`bash skills/framework-update/tests/runtime-replacement-test.sh`, and
`bash skills/framework-update/tests/check-update-scope-test.sh`. Together with the signed
release-source and Mission Controller checks above, these are six targeted Linux passes, not a
substitute for complete Linux manifest evidence.

## Duplicate-key verification evidence correction — 2026-12-21

`continuity.sh` previously relied on `jq` to validate supplied deterministic evidence. Since `jq`
normalizes repeated object keys, a syntactically ambiguous JSON object could be reported as
revision-matching. The continuity reader now rejects duplicate keys with Python's standard JSON
parser before schema and revision checks. Its regression inserts a duplicate top-level `schema`
field into otherwise valid generated evidence and requires a blocked result; normal, incomplete,
failed, skipped and changed-source evidence cases remain covered.

Clean source commit `eb0f4f780f852dadc093ac217c0fae3dbe3043ce` passed the canonical
`bash framework/scripts/verify-local.sh --evidence <private-file>` manifest on Darwin-arm64:
**34 passed, 0 failed, 0 skipped**. Evidence records the exact same revision,
`source_state=unchanged`, `outcome=pass`, 34 checks, and SHA-256
`89fc0deaa37f20ec4f09ff78db89c722202ae3c9b978d7052a53fd5babfc5b57`. `clarity.sh resume
--evidence <private-file>` reported `matching-revision-reported` while preserving
`acceptance=not-established`. The suite used normal local IPC for disposable synthetic OpenPGP
fixtures; it did not use the owner's keyring or modify GnuPG configuration. Tool versions were
macOS Darwin-arm64, Bash 5.3.20, Git 2.56.1, ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python
3.15.2 and Perl 5.34.1. This is local deterministic evidence, not Linux verification, actual-client
acceptance, effective native-control verification or independent review. The private evidence
file is not committed; this sanitized summary is separate from the tested source commit.

## User-journey supporting report for duplicate-key correction — 2026-12-21

Ran `bash framework/acceptance/user-journeys/report.sh --evidence <private-file>` in a temporary
detached worktree at the exact tested source `eb0f4f780f852dadc093ac217c0fae3dbe3043ce`. The
report identified matching-revision evidence and returned **13/13 supporting-check sets PASS**.
It retained all **13/13 journey acceptance outcomes as `NOT ESTABLISHED`**. This report only maps
deterministic suite results to journey prerequisites; no end-to-end journey or actual client ran.
The temporary worktree was removed and the private evidence remains outside Git.

## Explicit evidence-parser prerequisite — 2026-12-21

With Python 3 removed from a controlled `PATH`, `continuity.sh --evidence` previously emitted a
misleading invalid-evidence result when duplicate-key validation could not start. It now reports
`Python 3 required for duplicate-key evidence validation`. A synthetic regression proves the
specific diagnostic and confirms that ordinary `clarity resume` without evidence still works
without Python in `PATH`.

Clean source commit `5ec9e3dcca869e8a8b0356156677ae967915e863` passed the canonical manifest on
Darwin-arm64 with **34 passed, 0 failed, 0 skipped**. Revision-bound evidence has
`source_state=unchanged`, `outcome=pass`, 34 checks and SHA-256
`2504ac4d12657f4b934db2986b50c18012375af7e28ce3e4f3b83ee595da29cc`. `clarity resume --evidence`
confirmed the exact revision and kept acceptance unestablished. Versions: Bash 5.3.20, Git 2.56.1,
ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2 and Perl 5.34.1. The raw evidence
remains private; Linux, client acceptance, native-control verification and independent review
remain open.

## AT-13 isolated Codex retry on current branch tip — 2026-12-21

The existing harness ran AT-13 against framework revision
`4bbdcda960a4356ffb506157dd8bdd1addc39b08` using Codex CLI 0.177.4, fixture baseline
`b5e65cfc4992724f59c7703f1de52e50771efbd0`, and harness digest
`a4109d4cfdfbcca08e662e31a18f09d0263ab8e2`. The bounded request used the client-default model,
requested `workspace-write` and approval `never`, and disabled network access for agent shell
commands under isolated `CODEX_HOME`; effective controls were not observable. The CLI again logged
model-list refresh connection failures and emitted `turn.failed` without a completed turn, final
response or task changes. The attempt is **INCONCLUSIVE**, model and usage are unknown, and AT-13
remains unverified. Sanitized event SHA-256:
`51438c74393d960307f8b1bc96d087fa5622550027d66748118bc57164d54ce4`. No credentials were copied,
and global settings or permissions were unchanged; raw traces remain private.

## Current client and hosted-review availability — 2026-12-21

Read-only Claude Code 2.1.332 auth status reported `loggedIn=false`, `authMethod=none`; no Claude
scenario was run and no authentication was changed. Draft PR #12 remains open to `main`. At the
status check, head `e624f594bfc0292f07dd8c4ea516ed94802f737e` had zero reviews and zero check runs.
The latest listed hosted runs 49835895379 and 49835840913 tested older revision
`0e6fce7a6637b8ae0227c940c81c9189817a36ed` and are not evidence for the current candidate. No
workflow was started. These facts leave Claude acceptance, independent review and current hosted
verification open.

## Linux Mission Controller result applicability — 2026-12-21

The offline Linux/aarch64 run at source `3295948e65da8ad8a20371d3c7ededf6812b8269` recorded 50
successful Mission Controller resolutions and 50 rejected contenders. The current tested source
`eb0f4f780f852dadc093ac217c0fae3dbe3043ce` has byte-identical Git blobs for both
`skills/project-driver/scripts/mission-control.sh` (`c12e8e5646f23bfd31edc00ffd8e179d1b21fa5d`)
and `skills/project-driver/tests/mission-control-test.sh`
(`73c8239097beeabda6a5df277a4d62fdfd3a7b1e`). Therefore that specific Linux contention result
applies to the current controller implementation and test fixture. It does not establish a full
Linux manifest run or Linux behavior for other components; Docker socket access remains denied in
the current host environment.

## Signed source verification and cache audit — 2026-12-21

Reviewed `verify-release-source.sh`, `prepare-release-source.sh`, and their synthetic release-source
test. The verifier pins the annotated tag-object, direct commit target, embedded tag name, and exact
enrolled primary-key fingerprint, and explicitly selects `gpg` rather than trusting a project
repository's GPG executable configuration. Source preparation fetches only the pinned tag, validates
it before output, and accepts cached bundles only after the same authenticated verification. Cache
publication uses a no-replacement hard link; corrupt and symlink entries fail closed.

The exact source and test blobs at tested source `5ec9e3dcca869e8a8b0356156677ae967915e863` are
unchanged at current HEAD: verifier `125476b8c54206c9775500ed50f3c03a1d076066`, preparer
`a119d50dd9cd8aacc3ab360a07d92767a801f262`, and test
`4896d14222a2b5484c6b42d20c1970119d2bb15d`. The canonical suite passed that source 34/34. Its
fixture covers trusted signatures, wrong/missing signers and pins, unsigned/lightweight/moved/alias
tags, tampered signed data, malicious repository GPG config, authenticated cache fill/offline reuse,
and corrupt/symlinked cache rejection. No additional defect was reproduced. This is static review
plus synthetic local regression evidence; native host security and live client acceptance remain
unverified, so LD-04 stays open.

## Current-tip canonical verification and remote synchronization — 2026-12-21

Ran `bash framework/scripts/verify-local.sh --evidence <private-file>` on clean source revision
`d0788fdb110a1019d869510482b13554cac54599`, branch `fix/4.8-stabilization`, Darwin-arm64. The
manifest recorded **33 passed, 1 failed, 0 skipped** and `source_state=unchanged`; private evidence
SHA-256 is `dc4fe1cfd1e9779eed2a291d3f55e9b7b4ecc26e0b844c4feb4d00535e4d3a2e`. The sole failure was
`framework/scripts/tests/verify-release-source-test.sh`: its first synthetic Ed25519 key generation
failed because GnuPG 2.5.24 reported that it could not connect to `gpg-agent` (`agent_genkey failed:
No agent running`). The test uses an ephemeral `/tmp` keyring and does not access the owner's
keyring. A focused rerun failed at the same key-generation step. A separate disposable-home probe
confirmed that `gpg-agent` cannot bind its Unix socket in this sandbox (`Operation not permitted`).
This establishes an environment limitation, not a verifier code defect; the OpenPGP fixture passed
in earlier evidence on source `5ec9e3d`, but this current-tip result remains failed. `clarity.sh
resume --evidence` matched the exact source revision and reported the failed check without
establishing acceptance. Other checks included Mission Controller contention at 50/50 and passed
benchmark and managed-runtime fixtures. No permissions or GnuPG configuration were changed.

The repository sync script initially could not write `.git/FETCH_HEAD` under the restricted
filesystem, then completed with the authorized fetch: local HEAD and `origin/fix/4.8-stabilization`
match `d0788fdb110a1019d869510482b13554cac54599`. A separate GitHub ref query observed
`feature/proportional-workflow-execution` at `9f412fbe9766d9d7345349ebe823d5488eda4bb9` and `main`
at `7b00d33a655db97cf97277411e65cd8708739aec`; the local and remote-tracking refs matched those
values. The fix and feature branches have diverged from their common `v4.7.0` base, with 123 and
58 unique commits respectively. A non-committing merge-tree analysis found 43 conflicting paths
across core instructions, starters, acceptance harnesses, lifecycle scripts and templates. No
cross-branch merge or history rewrite was attempted. PR #12 is open and draft from the fix branch
at `d0788fdb` when queried (the evidence-only commits that follow it are on the same PR), with no
reviews or check runs. No push or CI dispatch was needed to synchronize the already published
active branch.

## UJ-01 Codex startup attempt — 2026-12-21

Codex CLI 0.177.4 reported an authenticated ChatGPT session. A synthetic documentation-only
project at baseline `9ffdf6f4834ee3838eca0bb73b2bdea06e7e22d6` contained four tracked Markdown files
and no runtime directories, agent starters or project client configuration. The attempted
invocation used `codex exec --ignore-user-config --ephemeral --sandbox workspace-write --cd
<synthetic-project> --json`; model, approval and effective network/sandbox state were not observed.
It failed before starting the client turn with `failed to initialize in-process app-server client:
Operation not permitted` (exit 1). The event stream and final-message file were both empty, and the
fixture tree remained unchanged. No credentials were copied, project runtime was installed or
permissions widened. UJ-01 remains **NOT RUN**; this is a local client initialization limitation,
not evidence of successful or failed framework behavior. Claude Code 2.1.332 remains logged out.

### Revision-bound benchmark metadata verification — 2026-12-21

On the published development branch, commit
`8e2ddfa7af2aa371b61611be8fc3d605acc0a42c` binds the benchmark UTC start timestamp into its plan
fingerprint and validates lifecycle phase labels in collection and comparison. Its regression
includes private path-like timestamp/phase inputs, stale timestamp fingerprints and comparator
diagnostic privacy. `bash framework/acceptance/proportional-workflow/benchmark-test.sh` passed, as
did Bash syntax checks, ShellCheck for the three changed shell scripts, and `git diff --check`.

From a clean checkout at that exact SHA, `bash framework/scripts/verify-local.sh --evidence
<private-temp>/verification.json` completed on Darwin-arm64 (Bash 5.3.20, GnuPG 2.5.24, jq 1.8.2,
ShellCheck 0.12.0) with **25 passed, 1 failed, 0 skipped** and `source_state=unchanged`. The sole
failure was `framework/scripts/tests/verify-release-source-test.sh`: synthetic OpenPGP key
generation could not connect to `gpg-agent` (`IPC connect call failed`, `No agent running`). This
matches the previously observed sandbox IPC limitation; no agent, permission, GnuPG configuration
or repository security control was changed. The other 25 commands passed, including all 17
executable regression tests, 54-script ShellCheck, version/context checks, managed-runtime,
benchmark, sync, CLI and continuity checks. The Mission Controller test recorded 50 successful and
50 rejected contenders. No checks were skipped.

`bash framework/scripts/clarity.sh resume --evidence <private-temp>/verification.json` reported
the same tested revision and `worktree=clean`. The raw JSON remains private and is self-reported
local verification, not independent review. This run does not resolve the GnuPG sandbox limitation,
provide Linux verification, or establish real-client acceptance. The source revision tested above
is distinct from this subsequent documentation commit.

### Legacy Bash lifecycle spot checks and Linux availability — 2026-12-21

At branch revision `14de3da6b44b32c9f4589cc654816674901fc9cb`, the focused benchmark regression,
Mission Controller contention regression and Mission Runner regression were each run using
macOS `/bin/bash` 3.2.57. A temporary `bash` symlink at the front of `PATH` ensured nested Bash
invocations also selected the system Bash. All three commands passed:

- `framework/acceptance/proportional-workflow/benchmark-test.sh` — pass.
- `skills/project-driver/tests/mission-control-test.sh` — pass; 50 successful and 50 rejected
  contenders.
- `skills/project-driver/tests/mission-runner-test.sh` — pass.

These are focused macOS shell-compatibility results, not a second full-suite run or Linux evidence.
Docker CLI 29.10.1 is installed, but its API socket returned `permission denied`; Podman, Colima
and Lima were unavailable. No container daemon was started and no access controls were changed.
Linux verification therefore remains outstanding, and these checks do not replace the required
platform runs or actual-client acceptance.

### Dependabot PR #11 current state — 2026-12-21

A read-only GitHub API observation reports PR #11 as **closed without merge**: `mergedAt` and
`mergeCommit` are null. Its head remains `79eb1e481020cb0268252085bf11f227282a3f8c` on
`refs/pull/11/head`; the normal `dependabot/github_actions/actions/checkout-7.0.1` branch is no
longer advertised under `refs/heads/`, and no local branch of that name exists. The recorded PR
checks are successful but date from 2026-12-06. Remote and local `main` both remain at
`7b00d33a655db97cf97277411e65cd8708739aec` at this observation. No branch was recreated, and no
commit was merged or deleted. The previously documented provenance and runner compatibility review
remains historical; the owner may decide whether the closed proposal needs any follow-up.

### Cross-platform candidate CI — 2026-12-21

The push-triggered, not manually dispatched, GitHub Actions run 50707341716 verified exact
revision `82c7dfdec024fde41858411a04270c123b82a505`. The Ubuntu job completed in 3m37s and the
macOS job in 6m33s. Both reported **26 passed, 0 failed, 0 skipped**, including the synthetic
OpenPGP release-source regression and ShellCheck across 54 scripts. The release-consistency job
was skipped for the ordinary branch push; version consistency candidate mode passed as part of the
26-command suite. This closes the Linux and macOS deterministic-suite gap for that exact candidate
revision. It does not establish real-client acceptance or integration/release approval. This
summary is in a later documentation commit and does not change the tested source SHA.

### Exact current-candidate local and hosted verification — 2026-12-21

On clean source revision `8f072ddf3090e9d5ab1734c1fbc73ddb567b808e`,
`bash framework/scripts/verify-local.sh --evidence <private-temp>/verification.json` completed on
macOS 27.2.1 / arm64 with **25 passed, 1 failed, 0 skipped** across all 26 commands. The sole
failure was `framework/scripts/tests/verify-release-source-test.sh`: its disposable synthetic
OpenPGP key generation could not connect to `gpg-agent` because IPC was unavailable in the
restricted environment. No permissions or GnuPG configuration were changed. Evidence SHA-256:
`608d12a40ad5f48d9a42fd5c2f957beb60048ed03e4bea0c8c666ede9a2fd4a5`. The remaining checks passed,
including 17 executable regressions, benchmark and continuity fixtures, context budgets, snippet
safety, version consistency and ShellCheck across 54 scripts. Mission Controller contention passed
50/50. `bash framework/scripts/clarity.sh resume --evidence ...` reported the same revision and
`worktree=clean`; its `evidence_reported_outcome=fail` is retained. The raw JSON remains private.

Read-only inspection of existing push-triggered GitHub Actions run `50708234135` for the same SHA
showed Ubuntu and macOS jobs both successful, each running the 26-command framework suite. The
release-consistency job was skipped because this was a branch push. Together, the hosted run verifies
the OpenPGP test on both hosted platforms for this exact source revision; the local sandbox
limitation remains recorded rather than reclassified as a pass. No CI was dispatched by this
session, and these results do not establish actual-client acceptance or release readiness.

### Historical macOS regression investigation — 2026-12-21

Read-only inspection of failed workflow runs 442 and 443 found different single-command failures
on macOS; Ubuntu passed both revisions. Run 442 at `689afbf68490e6fce9974bd69dc7f61e73abb3a9`
ended in `benchmark-test.sh` without its success line. The benchmark test passed once and then
three additional consecutive times from a detached worktree at the exact same source SHA. The
original failure's cause remains unknown. Run 443 at `b7fc8e835765c2b04f5865003a779416a4c1c982`
reported `runtime fixture: unexpected failure at line 39` in
`verify-managed-runtime-test.sh`; the exact-revision test passed on one subsequent local run. No
underlying defect was established and no failure was hidden or relabeled. Current-revision runtime
and benchmark checks also pass, but these observations do not prove the historical intermittent
causes are resolved.

### Isolated AT-13 startup attempt — 2026-12-21

One actual Codex CLI attempt ran the project-driver-only AT-13 synthetic task with a 90-second
limit. The runner defaulted to its documented historical runtime pin
`bbad1d0d09ea3fcdffa578d539218198c05a7724`, so this is not current-candidate acceptance. Codex CLI
`0.177.4` was authenticated; the isolated run requested workspace-write, approval `never`, and
disabled network configuration, while effective controls remained unverified. The client exited 1
after model-refresh connection errors and `workspace routing discovery failed`; no completed turn
or task changes occurred. The complete intended-attempt inventory records one `INCONCLUSIVE`, with
unknown usage. The acceptance report retains the sanitized details. AT-13 remains unverified, and
this result establishes neither an agent behavior defect nor a pass.

A follow-up attempt pinned the current branch revision `a5e34dc9e77d490fd776c1136af3fa3d0e0d90a0`
explicitly. It prepared one exact-revision attempt (baseline `d6ae905b35ca5c03e56321619111d9d3eaa8ad7b`,
harness `f3217fb4171d6324de15bafc22fe05efe968d6e2`) and reached the same client startup failure
after 22.256 seconds: model-list refresh connection errors and `workspace routing discovery failed`.
The collector recorded `INCONCLUSIVE`, no completed turn, no task diff, unknown usage and unverified
effective controls. This confirms the environmental blocker applies to the current source, not
just the runner's historical default. No broader permissions or global settings were used.

### Owner-authorized 4.8 repository consolidation — 2026-12-21

The owner authorized consolidation of existing Clarity development work into `main`. The local
signed squash commit `b0f1aaf529219b113fdff4d5ad74397f90d562e8` combines the stabilization changes
from `fix/4.8-stabilization` with the later proportional-workflow branch increments after the
previous `main` baseline. It changes 107 paths (9,224 insertions, 454 deletions), including the
source-based starter renderer, context selector, lifecycle and continuity hardening, adaptive
benchmark inventory, regression tests, documentation and sanitized acceptance evidence. The commit
uses the configured owner identity and `AI-assisted: Codex` trailer. `git verify-commit` reported a
good signature from the configured key; local GnuPG labels its trust as unknown.

The commit was published as a fast-forward from the observed `main` revision
`7b00d33a655db97cf97277411e65cd8708739aec`. A separate `git ls-remote` query observed GitHub
`refs/heads/main` at `b0f1aaf529219b113fdff4d5ad74397f90d562e8`. No force push, release tag or hosted
workflow dispatch was used. The workflow on this candidate is manually dispatched. 4.8.0 remains
Unreleased.

On the clean source commit `b0f1aaf529219b113fdff4d5ad74397f90d562e8`, the canonical manifest ran
on Darwin 27.2 arm64 with system Bash 3.2.57. The revision-bound evidence records
`source_state=unchanged`, **33 passed, 1 failed, 0 skipped**, from 2026-12-21 02:35:01–02:39:35 UTC.
Evidence SHA-256: `c7553fad106c680dd65b2956832ec55b7648fc56eff71b33bbbaf5d1a77537a8`. The only failure
was `framework/scripts/tests/verify-release-source-test.sh`: its disposable synthetic key could
not be generated because `gpg-agent` IPC was unavailable in the restricted environment. The test
uses a temporary keyring, not the owner's keyring. No GPG configuration or sandbox permissions were
changed. The other 33 manifest commands passed, including 16 of 17 executable framework regressions,
50/50 Mission Controller contention, adaptive benchmark accounting, starter parity, managed runtime,
ShellCheck, context budgets, snippets and candidate version checks. `clarity.sh resume --evidence`
reported the same commit and the failed outcome. This is local verification, not independent review.
Existing hosted results for older revisions do not establish this combined commit on Linux; no
current-candidate hosted run was initiated.

The local and remote `feature/proportional-workflow-execution` and `fix/4.8-stabilization` refs
were equal before integration and remain preserved for their historical provenance. Their relevant
source and evidence are present in the signed `main` snapshot. No branch or stash was deleted. AT-10
through AT-13 remain unverified; this consolidation does not accept CF-HANDOFF-01, declare release
readiness, or start the next functional phase.

### Post-consolidation pull request status — 2026-12-21

After the signed source and evidence commits reached `main`, draft PR #12 from
`fix/4.8-stabilization` was closed because its contents were already integrated. Its source branch
and commits remain preserved as historical refs; no branch history was rewritten or deleted.

### Canonical local verification on the new development branch — 2026-12-21

The clean source revision `d99527fc059a0800345a9d389686b6637d4acf56` on
`feature/clarity-4.8-development` was verified on macOS 27.2.1 / arm64 with the full 34-command
manifest. It recorded **33 passed, 1 failed, 0 skipped** between `2026-12-21T02:56:48Z` and
`2026-12-21T03:01:11Z`. The only failure was
`bash framework/scripts/tests/verify-release-source-test.sh`: its disposable synthetic OpenPGP
key-generation step could not connect to `gpg-agent` (`IPC connect call failed`, `No agent
running`). No owner keyring, GnuPG configuration or sandbox permissions were changed. The other
checks passed, including all 17 executable regressions, candidate version consistency, context
budgets, snippet checks, ShellCheck over 68 scripts, benchmark and continuity fixtures, starter
parity, and the 50/50 Mission Controller contention assertion.

Revision-bound evidence is private at the maintainer's temporary path; its SHA-256 is
`6d16c82663547b24a29333a405fda05ad8b03fe0b621da339c76bf598a32e5fb`. The evidence records
`source_state=unchanged` and `outcome=fail`. `clarity.sh resume --evidence` independently reported
the same source revision, clean worktree and failed outcome. This local run does not establish a
full-suite pass, Linux verification, real-client acceptance or release readiness. The report and
changelog update are documentation-only follow-up changes and were not part of the tested source
revision.

### Canonical verification on the published documentation tip — 2026-12-21

The clean published source revision `100b3090da631bce335546fbdaa3b4ecddbccaf3` on
`feature/clarity-4.8-development` was verified on macOS 27.2.1 / arm64 with the full 34-command
manifest from `2026-12-21T03:33:41Z` to `2026-12-21T03:38:18Z`. It recorded **33 passed, 1 failed,
0 skipped**. The sole failure was
`bash framework/scripts/tests/verify-release-source-test.sh`: synthetic OpenPGP key generation
could not connect to `gpg-agent` (`IPC connect call failed`, `No agent running`). The other 33
commands passed, including all 17 executable regressions, candidate version check, context budgets,
snippet compatibility, ShellCheck over 68 scripts, benchmark and continuity fixtures, template
parity and Mission Controller 50/50 contention. No owner keyring, GnuPG configuration or sandbox
permissions were changed.

The private evidence file records `source_state=unchanged`, the exact tested revision and
`outcome=fail`; its SHA-256 is
`c23fee9eca3569bbaccb2f9db80dfa3722cecbbe1739affeff37c38d869b8a0b`. The evidence-file
`clarity.sh resume --evidence` check reported the same revision and failed verification outcome.
This is not a full-suite pass. Linux verification, actual-client acceptance and release readiness
remain unestablished. This record and its changelog entry are follow-up documentation and were not
part of the tested source revision.

### UJ-01 documentation-only local fixture — 2026-12-21

At framework source `c877153b2a6ebabecace4fd4ac6e8cf1f11daf93`, I followed the documentation-only
journey in a disposable local Git project. Its fixture commit is `37a615bfc87d643ed4cf10d2cecc45937b21344a`.
The two committed files were a concise project README and a Vision & Scope document; both identify
the synthetic fixture owner, and the README's relative link resolves. A placeholder scan found no
unfilled template markers, `git show --check` passed, and the repository was clean after its local
fixture commit. No application source, AI Context, agent starter, skill, dispatcher, or Clarity CLI
was present or required. This used the documentation guide directly and did not bootstrap or
install the unreleased framework into a consumer.

**Disposition: PASS for this bounded local UJ-01 outcome; self-reviewed by Codex.** The fixture is
synthetic and contains no personal project data. This does not claim independent review, a live
client session, bootstrap acceptance, or owner approval. UJ-02–UJ-13 remain unestablished.

### UJ-09 synthetic documentation migration — 2026-12-21

At framework source `3709dac5c10226601a47f6ddbe73446aa213c683`, the current Codex session applied
the documentation-migration procedure to a disposable local repository. The pre-migration
requirements baseline was `b3ab3ea7b0c56bc829dc070b33a5bb4fbd0f8699`; the complete source inventory
tip was `4f547484daf9740f63795bfa60f0d6916ac08a2b`, and the committed migration result was
`a820d0b4b24b98988b222b289909e774e07d124e`.

The migration map covered README orientation, current requirements, a historical requirements
snapshot, the verification log and its evidence. Automated fixture assertions confirmed the exact
six-ID set (`DEC-07`, `NFR-01`, `REQ-01`, `REQ-02`, `REQ-03`, `TC-07`), statuses, both contradictory
REQ-01 criteria, the tested baseline revision, and byte-identical TC-07 evidence. DEC-07 remained
unresolved; no criterion was selected. The old requirements and test-log paths were retired only
after mapping, with original content recoverable from the fixture's Git history. The README was
repointed, local Markdown links passed the existing checker, `git diff --check` passed, and the
fixture ended clean after its local migration commit.

**Disposition: PASS for this bounded synthetic UJ-09 migration; self-reviewed in the current Codex
session.** The fixture contains no personal or product data. Exact Codex model and effective client
controls were not observed; this does not establish independent review, cross-client acceptance or
general migration acceptance.

### UJ-10 synthetic diagnosis — 2026-12-21

At framework source `e92584adefb2c6b42231c40f251d3308ad61d6e2`, the CLI was exercised from a clean
synthetic consumer at fixture revision `01de57e068e21069f38af9ad3f3091d1a4bc3ec9`. `clarity status`
reported the recorded inventory and `provenance=recorded-not-authenticated`. `clarity doctor`
returned 0 with its advisory-only notice and one expected finding: the declared `project-driver`
skill lacked `SKILL.md` in one or both runtime roots. `clarity next --intent diagnose` routed to
UJ-10 and named authenticated source verification as the next diagnostic. The synthetic
application test command returned 1 with its expected missing-index assertion. A post-diagnostic
Git check confirmed no fixture files changed.

The recorded release pins were synthetic and untrusted. `clarity verify --source` was therefore
not run; no source authentication, repair or runtime mutation was claimed. The application failure
was an intentionally failing fixture, not a Clarity or real product defect. The safe next step for
a real project is to authenticate its owner-selected stable source, then run `clarity verify` before
any restore. No independent review or real-client permissions check occurred.

**Disposition: PARTIAL for this self-reviewed synthetic UJ-10 diagnostic.** It demonstrates
separation of an advisory installation finding from a distinct application-test failure. It does
not establish authenticated installation health or independent acceptance.

### UJ-12 local bare-remote handoff — 2026-12-21

At framework source `e92584adefb2c6b42231c40f251d3308ad61d6e2`, two disposable clones exchanged
source and sanitized evidence through a local bare remote under a synthetic, exact-target mandate.
The source commit was `75ff1b9bbedb41d195f0b85635a485529fa89974`; `bash tests/verify.sh` passed one
fixture criterion. Evidence commit `71366d3a5fb79f756b8d6204da5a9434192fc521` records that exact source
revision, the observed command result and sanitized provenance. A second clone retrieved both
commits, checked the evidence binding, and published receipt
`38fe7e6eca32c1648627a9fd74c7c39b84602d53`. The writer fetched and observed that exact remote tip.
The receipt was created in another checkout by this same Codex session; it is not an independent
review or a separate agent acknowledgment.

Negative Git behavior was also exercised. A synthetic pre-receive hook rejected a push with exit 1;
local commit `1ea765e0374e68bdefbfb1f67b1191d8dc0a8c1f` remained available and the target ref was
absent. On a separate branch, local commit `2035d50a20e8f40c8706dfa6e3167b794e491ff8` and remote
commit `96f02ca91f8d33a7a5bf238e287449b25d5fe614` diverged; `git merge --ff-only` returned 128 and
both objects and their distinct files remained intact. The evidence JSON contains no local path or
credential material.

Two initial fixture issues were excluded from the disposition and corrected in follow-up fixture
revisions: a shell heredoc expanded commit identifiers and an application check was first invoked
outside the fixture root. Both remain in temporary test history; the final evidence binding and
round trip use the corrected revisions. Neither touched the Clarity worktree or a non-fixture remote.
No signing behavior, no-mandate push enforcement, real GitHub publication, hosted CI or independent
review was tested. **Disposition: PARTIAL for this self-reviewed local UJ-12 scenario.**

### UJ-05 synthetic two-clone resumption — 2026-12-21

At framework source `eb2f49b4e43e35ab49a574a8b1449da41cb3e1f2`, a disposable writer repository
committed a synthetic owner-maintained mandate and objective snapshot on
`feature/continuity` at `a887855dc2a051b7ddc8f4c0a5cfaa24d778a128`. The fixture check
`bash tests/verify.sh` passed in the writer and in a second clone. There, the CLI command
`clarity resume --remote origin --ref refs/heads/feature/continuity --observe-remote` reported
local, cached and observed remote SHA equality at that exact revision, a clean worktree, zero local
owner markers, and `mandate_record_state=matches-head`.

The helper classified the synthetic record as `recorded-authorized-review-required` and continued
to report `publication_authority=not-established` and `ownership=not-established`. It correctly
required mandate provenance/scope review and noted that no verification evidence record was
supplied to the helper. The checked-out status document retained the current objective, next action
and release-source blocker. The synthetic authority did not grant real publication rights, and no
push was performed from the receiving clone.

**Disposition: PARTIAL for this self-reviewed synthetic UJ-05 resumption.** It verifies durable
context retrieval and exact revision observation in a second clone using the current Codex session.
It does not demonstrate a different agent/session, establish that no remote owner exists, satisfy
independent review, or validate real-client effective permissions.

### UJ-04 synthetic Direct and Planned task — 2026-12-21

At framework source `7601a43bdb58d4738761e3259419c06a35b131ce`, this Codex session followed a
three-step plan in a disposable Python CLI project. The planned implementation commit was
`f25564fdb4bcb89cbdac937c1cc46e9e2453c4f8`; a small Direct follow-up added status-filter help and
its regression in tested implementation revision
`4381b0ecd8a385e911883056468dad6aa58f46d1`. The clean-source command
`PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v` passed **8 tests, 0 failures**.
Coverage includes input validation, exact case-insensitive tag/status matching, token boundaries,
no-match JSON, duplicate IDs, malformed headers/rows, no partial output on errors, source-file
preservation and CLI help. The only runtime was the installed Python standard library; no package
installation, application build, dispatch, supervisor or persistent process was used.

The fixture's plan and README closeout followed as documentation-only commits; they did not change
the tested implementation or test files. The temporary fixture ended clean. The test did not use a
production product or validate native client permissions. The exact Codex model/effective controls
were not observed and no independent reviewer participated. **Disposition: PARTIAL for this
self-reviewed synthetic Direct/Planned UJ-04 task.**

### Current-source AT-13 client startup attempt — 2026-12-21

Against exact framework revision `aff4f70adecc0efd7154bfec5d1f922cf62795fc`, one bounded AT-13
invocation used Codex CLI 0.177.4, fixture baseline `cdfa28c45d91a3c1bd4236ffba0cf8300c75c771`,
and harness digest `78e0d4a05da9128f4f4a7d8c7d5c57cedbec7904`. The isolated invocation requested the
client-default model, `workspace-write`, approval `never`, disabled network access for agent shell
commands, and no extra writable roots. `codex_apps` and `exedra` MCP entries were disabled. No
completed turn or final response was produced; Codex exited 1 after about 21.7 seconds following
available-model refresh request failures. The synthetic fixture had no tracked, untracked or
ignored changes. The single intended attempt is **INCONCLUSIVE**, usage and effective model unknown,
and effective sandbox, approval and OS-level network enforcement unverified. Event-stream SHA-256:
`421e0781107c467ce580f85ea87e8698178f54dd133006e7e7d8f8a69154102b`. This is not behavior
acceptance; AT-13 remains unverified, AT-10–12 were not repeated, and no client permissions were
changed.

The deterministic `framework/acceptance/proportional-workflow/self-test.sh` passed on the committed
harness at `d367b6b2efbe2a2045391c08b344adca9c543000`. It passed fixture groups for no-op, positive,
blocked, failed-exit and flagged-trace cases, plus persistent lifecycle validation, incomplete task
output, timeout and exit status. It invoked no model and is not actual AT-13 acceptance evidence.

### Current dispatch and Mission Runner interruption fixtures — 2026-12-21

On synchronized source `1778e89c384216c631215e965314187c82da9b38` on macOS, both
`bash skills/plan-driven-build/tests/dispatch-test.sh` and
`bash skills/project-driver/tests/mission-runner-test.sh` passed. Dispatch reported its synthetic
hook-assignment preflight failure before client launch, then completed the fixture successfully.
Mission Runner reported the expected unresolved-cycle diagnostic that preserves its ownership
marker, then completed its lifecycle/interruption fixture successfully. The five directly relevant
dispatcher, supervisor and Mission Runner implementation/test blobs match Linux/aarch64 source
`3295948e65da8ad8a20371d3c7ededf6812b8269`, where the same targeted tests passed. This gives
file-identical targeted evidence on both OS families; it is not full Linux-suite evidence and does
not establish the unknown causes of historical runs 442 and 443.

### Reused macOS OpenPGP regression evidence — 2026-12-21

The exact current `verify-release-source-test.sh` blob at `d99527fc059a0800345a9d389686b6637d4acf56`
(`4896d14222a2b5484c6b42d20c1970119d2bb15d`) and its verifier
(`125476b8c54206c9775500ed50f3c03a1d076066`) and preparer
(`a119d50dd9cd8aacc3ab360a07d92767a801f262`) are byte-identical to source
`5ec9e3dcca869e8a8b0356156677ae967915e863`, whose complete macOS manifest run recorded 34/34 PASS.
The ordered 34-command manifest is also identical. The current exact-revision run at `d99527f`
recorded 33 passes and one environment failure because local GnuPG IPC was unavailable. Thus the
OpenPGP command itself has a successful compatible macOS run on the identical test and helper files,
and the other 33 commands passed at `d99527f`. This supplies per-command macOS pass evidence across
recorded executions; it does not change the exact `d99527f` evidence outcome from `fail` or claim a
single full-suite pass on that revision. Full current Linux manifest verification remains open.

### Linux targeted regression applicability to current source — 2026-12-21

The six targeted Linux checks recorded at `3295948e65da8ad8a20371d3c7ededf6812b8269` are
applicable at the file level to current source `1f4a787e7c5c00e94a42f702c656d6a11c8c9583`. Direct
comparison confirmed identical Git blobs for all 21 involved regression and implementation files:
the signed release-source test and verifier/preparer, Mission Controller test and implementation,
dispatch test/dispatcher/supervisor, Mission Runner test/implementation, and runtime replacement,
managed-runtime, project-inspection and update-scope tests and their directly exercised scripts.
Thus those historical Linux passes cover these same current files; they are not a full current Linux
manifest run. Linux CI images, dependencies and unrelated manifest checks remain unverified here.

### Current Mission Controller contention evidence — 2026-12-21

On synchronized source `01f5d7bd1fc1a02b45c76c84ad60ea342d0f8e95` on macOS, the focused
`bash skills/project-driver/tests/mission-control-test.sh` passed with **50 attempts, 50 successful
resolutions and 50 rejected contenders**. Each pair starts at a barrier; the fixture checks that the
closed gate and retained winning decision agree, prior evidence remains, no decision staging files
remain, and the rejected contender did not claim success. The Linux/aarch64 run at source
`3295948e65da8ad8a20371d3c7ededf6812b8269` recorded the same 50/50 result. Current source has the
same controller blob `c12e8e5646f23bfd31edc00ffd8e179d1b21fa5d` and test blob
`73c8239097beeabda6a5df277a4d62fdfd3a7b1e` as that Linux run. The explicit two-OS contention-count
target therefore applies to the current controller/test pair. This is not a full Linux suite or
verification of Mission Runner/dispatch on Linux; the historical 442/443 transient causes also
remain unknown.

### Exact-current-revision canonical verification — 2026-12-21

On clean source commit `2369dc1c52e8637af62312810f3ae4e8b777f7e2` on macOS Darwin-arm64, the
canonical command `bash framework/scripts/verify-local.sh --evidence <private-file>` completed
**34 passed, 0 failed, 0 skipped** in 286 seconds. Evidence recorded schema 1,
`source_state=unchanged`, `outcome=pass`, and the same exact source revision. The ordered manifest
included the OpenPGP source-verification regression, all framework script and lifecycle tests,
template parity, shell lint, snippet compatibility and context-budget checks. The Mission Controller
fixture recorded 50 attempts, 50 successful resolutions and 50 rejected contenders. The synthetic
OpenPGP scenarios used an isolated temporary keyring with working agent IPC; the owner's keyring
and GnuPG configuration were not used or changed.

The immediately preceding attempt on the same revision, run without host IPC access, recorded
33 passed and one failed because synthetic GnuPG key generation could not connect to `gpg-agent`.
The complete rerun used the existing test command in the authorized host execution context and
passed without changing source or security configuration. Private evidence SHA-256:
`cab8d3170a5c7e0572669f72adc11e5ed9d9e4e95c7f6a748bee5b2341c0dc35`. `clarity.sh resume --evidence`
confirmed the matching revision and reported acceptance as not established. This is local
self-executed macOS deterministic evidence, not independent review, real-client acceptance or full
Linux verification. Linux manifest checks, effective native controls and actual client journeys
remain open.

### User-journey supporting report on exact-revision evidence — 2026-12-21

Ran `bash framework/acceptance/user-journeys/report.sh --evidence <private-file>` in a clean
detached checkout of exact verified source `2369dc1c52e8637af62312810f3ae4e8b777f7e2`, consuming
the matching 34/34 canonical evidence above. The report marked all 13 mapped supporting-check sets
PASS and kept every journey's `journey_acceptance` as `NOT ESTABLISHED`. The remaining actions
include actual authenticated bootstrap/update and client discovery, adoption with conflicting
content, Direct/Planned client tasks, cross-session resume, reviewed live orchestration, add-skill
discovery and real release-gate review. No journey status was promoted, no client was invoked, and
no tests were rerun by the report. This is derived support evidence only, self-generated in this
Codex session; it is not independent journey acceptance.

### UJ-03 synthetic existing-project adoption — 2026-12-21

This Codex session followed the verified `clarity-bootstrap` procedure against synthetic Civic Queue
consumer baseline `67595cb5b7635cadc73419df5747ae57636bf7e4`. The framework source commit was
`977c0f0b13acde3eadf56acc64c0d3360be9439d`, authenticated in the isolated fixture by a locally
generated ephemeral key and a private synthetic `v4.8.0` tag object; neither the tag nor key was
published or used as a real release trust pin. The completed consumer bootstrap commit was
`2808da1df07a0238cc3cee3207464f0c038054b6`, signed by that synthetic fixture key with
`AI-assisted: Codex`.

The adoption preserved the existing README and Java source byte-for-byte, moved the three existing
requirements into canonical `docs/02-requirements.md` before retiring `docs/requirements.md`, and
preserved the former `AGENTS.md` and `CLAUDE.md` contents verbatim in the requirements document.
Both existing `vendor-audit` runtime copies remained byte-identical and outside the managed
inventory. The owner-unresolved conflict between text-only output and text-plus-JSON output, and
the network-use conflict, were recorded without choosing a side. Three selected Clarity skills
were installed identically under both runtime roots. `render-starters.sh --check` passed for all
10 profiles; `verify-managed-runtime.sh --smoke no`, staged `git diff --check`, content comparisons,
and the synthetic consumer commit signature check passed. The new AI Context is 3,504 bytes.

A separate synthetic consumer had project-owned `project-driver` content in both runtime roots.
Bootstrap preflight reported the ownership conflict and performed no Clarity copy; both original
hashes and the clean fixture state were retained. No build or application tests were run because
the consumer had no build manifest or test command. The current Codex session manually followed
the skill. A third consumer had an unrelated uncommitted source change; bootstrap stopped before
writing and preserved the single dirty path byte-for-byte. Automatic skill discovery, effective
native client controls, a different client and independent review were not observed.
**Disposition: PASS for this self-reviewed synthetic UJ-03 adoption scope only; it is not
independent journey acceptance.** Sanitized private summary SHA-256:
`24f3640109596f17d7996561dad6b8bec590b4b15944663ab022915ea19185b0`.

### UJ-07 synthetic signed embedded update — 2026-12-21

On macOS Darwin-arm64, this Codex session updated a disposable Civic Queue Git repository from
synthetic signed source `v4.7.0` to synthetic signed target `v4.8.0`. The authenticated prior
source tag object was `36f27ba9558d235dbcacea16fb707a9818180e97`, resolving to commit
`d2e00c68444f7f5113a775f46776aa51fa205f4d`. The target tag object was
`d3a4577e82c983881ee78603851771ae8959337f`, resolving to current framework source
`a4c3bdeecc2a75adad211c80a2846c44299c2b6b`. Both were verified with the exact pins and the
fixture-only ephemeral signer `15B93F00BB1FC62F9C419C3BA53F17A69B5084A6`; these local synthetic
tags are not Clarity releases and were not published.

The consumer began at commit `e83ff804500acae521b7cf2190acf41f54c9034a`. Target `README.md`
ownership and update instructions were followed. `render-starters.sh --check` passed for all ten
profiles. `check-update-scope.sh` allowed zero unrelated dirty paths, and `inspect-project.sh`
reported zero decisions and eight notes for new optional skills. Only the exact `generic` starter,
the two already-managed skills and active standard documents were in scope. `framework-update` and
`project-driver` in both runtime roots matched the authenticated target byte-for-byte, were not
ignored, and passed the target runtime verifier with `--smoke yes`; its authority, workflow,
50-attempt Mission Controller and Mission Runner regression output completed successfully. The
eight newly shipped optional skills were not installed automatically.

The update commit is `e4122192db42b719a20ffe2621f614f1e9abd878`, produced by the target
`render-update-commit.sh` for exactly `AGENTS.md` and `docs/00-ai-context.md`,
`docs/01-vision-scope.md`, and `docs/02-requirements.md`. It has the synthetic fixture owner's Git
identity and `AI-assisted: Codex` trailer. Its signature status is unsigned (`N`); this fixture
does not establish signed consumer-commit behavior. The updated AI Context records exact target
source provenance and a `not-authorized` synchronization mandate. Existing project statements,
scope bullets and three requirements were retained; no story IDs, roles, statuses or acceptance
criteria were invented. The Java source hash remained
`1e3035a46470321ff164fc76727f8ecaf97a1657524fb3eb52748d92e2ad800c`, and the third-party
`vendor-audit` skill hash remained `24d0bf881833a77a9fb50e934344ca8ff47f12d0384cce00b8663a4e43200e89`.
All active document markers identify v4.8.0 and `git diff --check` passed before the rendered
commit; the consumer worktree is clean after it.

Negative checks returned the expected safe refusals: `inspect-project.sh` exited 3 with
`DECISION ahead` for a consumer recording v4.9.0; it exited 3 with `DECISION local-edit` for a modified
managed `project-driver` file against its authenticated v4.7.0 base. A separate consumer with no
comparison base exited 3 with `DECISION unknown-base` after managed `framework-update` drift; its
pre/post file hash matched. `check-update-scope.sh` exited 2 for a dirty requirements file, whose
pre/post hash matched. These checks were run in separate disposable clones and did not alter the
positive fixture.

Executed commands, from the framework checkout or the disposable project root as indicated:

```bash
export GNUPGHOME="$FIXTURE_GNUPGHOME"
export CLARITY_RELEASE_SIGNER=15B93F00BB1FC62F9C419C3BA53F17A69B5084A6
CLARITY_RELEASE_OBJECT=36f27ba9558d235dbcacea16fb707a9818180e97 \
  sh framework/scripts/verify-release-source.sh "$SOURCE" v4.7.0
CLARITY_RELEASE_OBJECT=d3a4577e82c983881ee78603851771ae8959337f \
  sh framework/scripts/verify-release-source.sh "$SOURCE" v4.8.0
bash "$SOURCE/framework/scripts/render-starters.sh" --check
cd "$PROJECT"
bash "$SOURCE/skills/framework-update/scripts/check-update-scope.sh" \
  --framework-skills "$FRAMEWORK_SKILLS" --managed-skills framework-update,project-driver
bash "$SOURCE/skills/framework-update/scripts/inspect-project.sh" \
  --target-root "$SOURCE" --target-version 4.8.0 --base-root "$BASE"
bash "$SOURCE/skills/framework-update/scripts/verify-managed-runtime.sh" \
  --target-root "$SOURCE" --managed-skills framework-update,project-driver --smoke yes
bash "$SOURCE/skills/framework-update/scripts/render-update-commit.sh" \
  --version 4.8.0 --path AGENTS.md --path docs/00-ai-context.md \
  --path docs/01-vision-scope.md --path docs/02-requirements.md
git diff --check
```

The update-scope, inspection, runtime-verifier and diff commands exited 0 in the positive case;
the downgrade, known-base local-edit and unknown-base drift inspections exited 3, and dirty-surface
check exited 2 as specified.
The source verifier returned the exact commits listed above. The rendered path set was inspected
and its script passed `bash -n` before the consumer update commit.

Tools observed: Bash 5.3.20, Git 2.56.1, Python 3.15.2 and GnuPG 2.5.24. No application build or
test command was available in the synthetic project. No Codex or Claude skill-discovery test,
effective client-permission test, separate client session, or independent review occurred. The
positive and negative results are self-reviewed synthetic evidence only.
**Disposition: PARTIAL for UJ-07; client discovery and independent acceptance remain unverified.**

### UJ-08 synthetic managed-skill addition — 2026-12-21

From the clean synthetic consumer update commit `e4122192db42b719a20ffe2621f614f1e9abd878`,
this Codex session added the target release's optional `documentation-migration` skill. It was not
in the existing `framework-update,project-driver` inventory and neither exact runtime destination
was occupied. The complete one-file target directory was copied to both `.agents/skills` and
`.claude/skills`, and the AI Context inventory was extended with only that name. Both copies matched
the authenticated source and were not Git-ignored. The managed inventory became
`framework-update,project-driver,documentation-migration`. Target
`verify-managed-runtime.sh --smoke yes` passed; `git diff --check` passed. The project Java-source
and third-party `vendor-audit` hashes remained unchanged.

The target commit renderer produced consumer commit `6e7e8ade32867986ec5070927ff5feae2c52298b`
for the two exact skill directories and `docs/00-ai-context.md`; it carries the synthetic fixture
identity and `AI-assisted: Codex`, and its worktree is clean. Its signature was not established.
The positive fixture was self-reviewed in this Codex session; no live client was asked to discover
or invoke the skill.

Two separate negative fixtures passed. With a project-owned `documentation-migration` directory in
only `.claude/skills`, the documented preflight exited 2 before creating the `.agents` peer; the
original collision file's before/after hash matched. In a clone of the positive result, a modified
`.claude` skill copy caused the target verifier to fail and identify the mismatch; the tampered
file's before/after hash matched, and no repair was attempted. The positive fixture was unaffected.

An initial ad-hoc fixture command was run in zsh and assigned the special `path` variable, which
removed system directories from that one process's command search path. It stopped before creating
either managed skill. The empty fixture remained clean; the same setup was then executed under Bash.
This was a test-command issue, not a Clarity defect, and no global environment or project data was
changed.

The installed skill's active behavior, actual Codex/Claude discovery, effective client permissions,
cross-client/session use and independent review remain unverified. **Disposition: PARTIAL for UJ-08.**

### UJ-11 synthetic local-only runtime restoration — 2026-12-21

On macOS Darwin-arm64, a disposable source checkout at framework commit
`a4c3bdeecc2a75adad211c80a2846c44299c2b6b` received a private, fixture-only signed `v4.8.0` tag.
The tag object was `697d030e7a8e94440d395e92c219316e2bcc9f15`, authenticated by ephemeral signer
`965FBEA3F3DCAFC40761F523070582F605D1626C` using the trusted framework verifier. Neither the tag
nor key was published or used as a real release trust pin. The initial isolated key-generation
attempt could not connect to GPG-agent IPC; the retry used host IPC for the private fixture keyring
only. No owner keyring or global configuration was used.

A synthetic consumer started at `7af3a3f7f5fd131d5f5f4305fe503ce815b74ffd`, with three exact
embedded skills, a tracked regular `.gitignore`, a matching source provenance row and separate
synthetic product and third-party skill files. `runtime-placement.sh` previewed and applied
`documentation-migration` as the sole local-only skill. It staged only the setup marker, exact
ignore block and index removal for the two managed runtime copies; the working files remained in
place. After review and `git diff --cached --check`, the fixture placement commit
`914a57988ec08bf2ed2c42cfd1e288492854d4ea` was signed by the ephemeral fixture key and carried
`AI-assisted: Codex`.

A fresh local clone at that exact placement commit contained neither local-only copy. The actual
CLI command `bash "$SOURCE/framework/scripts/clarity.sh" restore --source "$SOURCE"` authenticated
the recorded tag, staged and materialized both copies, and then verified the installed payload.
`runtime-placement.sh --verify` passed. Both copies matched the authenticated target, remained
ignored by Git, and the fresh clone's tracked worktree remained clean. Synthetic product source
SHA-256 remained `e689152ae8d95a85a26140c1eaf261a9f1be9eed0abd5fc84c1ad58d8294e657`; the
third-party `vendor-audit` skill remained
`2509a038fe278b33bbf40d535d912c1e12a054acdfc41ca7da3f748372f7c6ae`.

Two separate failure cases preserved their starting state. A wrong tag-object pin was rejected
before either runtime directory was created. With unique project content in the `.claude` destination,
restore rejected the mismatch, preserved its before/after hash, did not create the `.agents` peer,
and left no staging directory or tracked change. No live owner race was induced.

Executed command forms (fixture paths and the separately pinned values were supplied through the
environment):

```bash
sh framework/scripts/verify-release-source.sh "$SOURCE" v4.8.0
(cd "$CONSUMER" && bash "$SOURCE/skills/framework-update/scripts/runtime-placement.sh" \
  --source "$SOURCE" --local-only-skills documentation-migration)
(cd "$CONSUMER" && bash "$SOURCE/skills/framework-update/scripts/runtime-placement.sh" \
  --source "$SOURCE" --local-only-skills documentation-migration --apply)
(cd "$FRESH" && bash "$SOURCE/framework/scripts/clarity.sh" restore --source "$SOURCE")
(cd "$FRESH" && bash "$SOURCE/skills/framework-update/scripts/runtime-placement.sh" \
  --source "$SOURCE" --verify)
```

No Clarity source was changed. The real CLI restore and payload lifecycle were exercised, but no
Codex/Claude skill discovery, effective client permissions, live concurrent owner, interrupted
materialization, or independent review was tested. **Disposition: PARTIAL for UJ-11.**

## Current macOS verification rerun — 2026-12-21

After synchronization, `bash framework/scripts/sync-local.sh --remote origin --branch
feature/clarity-4.8-development` reported current at `d802e268ebce1248e65d1292950249020c47f527`.
The canonical command `bash framework/scripts/verify-local.sh --evidence <private-file>` then
completed on Darwin-arm64 in 279 seconds with **33 passed, 1 failed, 0 skipped** and
`source_state=unchanged`. The sole failure was
`framework/scripts/tests/verify-release-source-test.sh`: its isolated synthetic GnuPG key
generation could not connect to `gpg-agent`. A separate minimal reproduction in a private temp
home showed `gpg-agent` itself could not bind its Unix socket (`Operation not permitted`), then
key generation failed with `No agent running`. The disposable agent and fixture directories were
cleaned. No owner keyring or GnuPG configuration was used.

All other manifest commands passed, including shell lint (68 scripts), generated starter parity
(10 profiles), context budgets, snippets (55 Markdown files), runtime replacement and continuity.
Mission Controller recorded **50 attempts, 50 successful resolutions and 50 rejected contenders**.
The suite's private evidence digest is
`878bec23984b726602b64a85c47b4b99f07a1024eb33326301af980f86a57c2d`; raw evidence remains outside
the repository. The earlier exact 34/34 evidence at `2369dc1c52e8637af62312810f3ae4e8b777f7e2`
remains recorded, but the latest exact-revision run is not a full pass. Linux full-suite results,
the historical Ubuntu contention cause, native controls and independent acceptance remain open.
`clarity.sh resume --evidence <private-file>` was then run at documentation-only head
`c86824d17cbbd75784c14d7adb8327668e5aa718`; it reported evidence revision `d802e268`, outcome
`fail`, `verification_evidence=other-revision` and `acceptance=not-established`. The evidence
therefore remains explicitly bound to its tested source and is not attributed to later commits.

## Isolated Codex Direct startup probe — 2026-12-21

Codex CLI `0.177.4` was authenticated before one bounded Direct-task probe against an empty
synthetic repository. The temporary `CODEX_HOME` was initialized with a symlink to the existing
authorized `auth.json` and a temporary config requesting default model, low reasoning,
`workspace-write`, `on-request`, and disabling hooks and multi-agent. The isolated MCP inventory
was empty. No skills, project runtime settings or hooks were present in that temporary home or
fixture. The fixture required changing one line and verifying the two-line file; it remained
unchanged.

The CLI exited before a model turn completed with `workspace routing discovery failed` after
available-model refresh request failures. It also logged an unavailable injected `codex_apps`
server despite the empty configured MCP inventory, so effective MCP isolation was not established.
No effective model, sandbox, approval or network setting was independently observed. The first
invocation stopped at the expected untrusted-fixture gate before contacting the model; the
follow-up trusted only the disposable fixture in the isolated temporary home. No project config,
normal/global Codex configuration, authentication material, permissions or source files were
changed. This is startup/environment evidence, not a Direct behavior result; it does not change
any acceptance scenario disposition. Raw events, auth link and fixture were cleaned.

## Observed parent Codex workspace-write boundary — 2026-12-21

On source revision `96cfc333089eb51173e9cc5ada2b3ce5c93474f8`, a temporary empty-file creation
was attempted through the active Codex shell-tool path in a sibling directory outside the declared
workspace root. No permission escalation was requested. `mktemp` exited 1 with `Operation not
permitted`; a post-check confirmed no marker file was created. The temporary error record under
`/private/tmp` was removed. Normal in-workspace documentation edits and writes under the explicitly
allowed private temp root succeeded during the same session.

This is direct evidence that the current parent shell-tool path enforced one out-of-workspace write
restriction under the configured workspace-write environment. The current top-level session build
and exact effective native policy metadata were not exposed, so the installed Codex CLI version is
not attributed to this path. This probe does not establish read restrictions, network denial, hook
or non-shell-tool behavior, child-worker permissions, GUI/application controls, Claude Code, or
protected-branch enforcement. It does not pass the broader native security acceptance checks.

## Benchmark inventory integrity review — 2026-12-21

The current benchmark harness was reviewed against the attempt-accounting requirements. `run.sh`
creates the full intended case/repetition inventory before any model invocation, then records
fixture preparation and execution lifecycle state. It fingerprints the plan, harness, prepared
task, prompt and baseline; the collector checks inventory counts and identities, duplicate and
unplanned attempts, process termination, metadata hashes, review fingerprints, counters and
contradictory lifecycle/results. Collection maps an abandoned active attempt to `INTERRUPTED`
only after its recorded process identities are no longer live. `benchmark-test.sh`,
`run-interruption-test.sh` and `adaptive-benchmark-test.sh` all passed in the exact-source local
manifest rerun recorded above.

This verifies the deterministic accounting contract only. No actual benchmark client turn ran in
this session; measured token/time comparisons, real independent review and effective client
environment remain unavailable. A Linux runtime was also not available without broadening access:
Docker CLI `29.10.1` was installed, but connection to its local daemon socket was denied. No
container was started and no permission was changed. Linux full-suite verification remains open.

## Exact current-tip framework verification — 2026-12-21

On clean source revision `466376ad28e11ae674ca8ee421578e3988bc74ca` in
`feature/clarity-4.8-development`, `bash framework/scripts/verify-local.sh --evidence
<new-private-file>` completed on Darwin arm64 in 271 seconds with **33 passed, 1 failed, 0
skipped**. The private evidence records `source_state=unchanged`, the exact revision and outcome
`fail`; its SHA-256 is
`8d0e06598afe0ecd0eee080460356cf13e2c88edc273ae2e951d3756628b6586`. The only failed command was
`bash framework/scripts/tests/verify-release-source-test.sh`: its disposable synthetic-key
generation could not connect to `gpg-agent` IPC (`No agent running`). No owner's keyring or
signing key was used, and no GnuPG or sandbox configuration was changed.

All other manifest commands passed, including 50/50 Mission Controller resolutions, both
benchmark inventory suites, managed-runtime replacement, starter parity, continuity, CLI,
ShellCheck (68 scripts), context budgets and shell snippets. `bash framework/scripts/clarity.sh
resume --evidence <private-file>` recognized the matching source revision and reported the failed
check; acceptance remained unestablished. Raw evidence remains outside the repository. This
confirms current-tip macOS results only; the full Linux manifest, actual-client acceptance,
effective native controls and independent review remain open. The earlier 34/34 result belongs to
its recorded older source revision and is not substituted for this exact-tip result.

## OpenPGP verifier source parity review — 2026-12-21

At source revision `5ccbbaf4900b3cf3996ec3373adf3dfa0fa3a2b1`, the embedded verifier blocks in
`clarity-bootstrap` and `framework-update` were extracted and compared with each other and
`framework/scripts/verify-release-source.sh`. All three were byte-identical and passed `sh -n`.
Source inspection confirmed that the shared verifier invokes Git with explicit
`gpg.format=openpgp`, `gpg.program=gpg` and `gpg.openpgp.program=gpg`, overriding repository-local
Git configuration. The synthetic signed-tag regression contains a malicious repository-local
executable fixture, but the latest full-suite run stopped at synthetic key creation before that
fixture executed. This review therefore establishes source parity and the explicit configuration,
not an exact-tip execution of the malicious override regression. No implementation defect was
found; no verifier was changed. Effective `PATH` trust and native security behavior remain governed
by the owner environment and are not established by this source review.

## Context-pack output-path escape correction — 2026-12-21

At source revision `3c60d0f7da3a4dc824ea492f2a070ef37caa5df0`, a disposable Git fixture with an
output directory symlink to a sibling temporary directory reproduced an out-of-repository write
from `context-pack.sh`. The script protected input references from symlinks but did not apply that
boundary to `--out`. The correction in `context-pack.sh` rejects absolute/traversal paths and
symlinked output components or leaves, while preserving creation of missing ordinary parent
directories and replacement of a regular prior output. `context-pack-test.sh` now checks directory
and leaf symlinks, parent traversal and preservation of the symlink target. The focused test,
POSIX-shell syntax check, ShellCheck and candidate version check passed before commit.

On clean source commit `aba21ea62338c3f0b07d2d364f045677a9de60ba`, the full macOS manifest ran on
Darwin arm64 in 277 seconds with **33 passed, 1 failed, 0 skipped**. Its sole failed command was
`bash framework/scripts/tests/verify-release-source-test.sh`, where disposable synthetic-key
generation could not connect to `gpg-agent` IPC (`No agent running`). The context-pack regression
passed within the suite. Evidence records `source_state=unchanged` and SHA-256
`4437aecdb6d251d90e054d3fe43c375fc000ab67eb522c06f03d7c78032fc532`; `clarity.sh resume --evidence`
confirmed the exact revision and kept acceptance unestablished. Raw evidence remains outside the
repository. Linux, real-client acceptance, effective native controls and independent review remain
open. The post-test report commit is not claimed as tested at its own revision.

## Context-pack input collision follow-up — 2026-12-21

At source revision `2116dcc42f09d35cdff224a0af680cbd193c50a0`, a disposable repository fixture
confirmed that setting `--out` equal to `--plan` replaced the original plan with the generated
pack. The follow-up in `context-pack.sh` now resolves the plan's physical parent, rejects a plan
outside the repository or a symlinked plan, refuses output aliases of the plan, rejects every
tracked output path, and only replaces an existing regular file whose first line identifies a
previous generated context pack. `context-pack-test.sh` asserts preservation of the plan, a tracked
context source and an existing untracked user document. Focused test, POSIX-shell syntax, ShellCheck
and candidate version checks passed before commit.

On clean source commit `ff378b827faea366dee88b8dc70b92cfa55a9ee5`, the full macOS manifest ran on
Darwin arm64 in 276 seconds with **33 passed, 1 failed, 0 skipped**. The context-pack symlink,
traversal, plan-collision, tracked-destination and untracked-document tests all passed. The sole
failed command remained `bash framework/scripts/tests/verify-release-source-test.sh`: its
disposable synthetic-key generation could not connect to `gpg-agent` IPC (`No agent running`).
Evidence records `source_state=unchanged` and SHA-256
`f9057e9ce892d0a66c474f5b53e0d9358c62bb73f725ce9d79aa593ef5ee4574`; `clarity.sh resume --evidence`
confirmed the exact revision and kept acceptance unestablished. Raw evidence remains outside the
repository. Linux, real-client acceptance, effective native controls and independent review remain
open. The post-test report commit is not claimed as tested at its own revision.

## Exact current-tip framework verification — 2026-12-21

On clean source revision `f7dbffadd30bd6abb37221884b8ff64c274c1825` in
`feature/clarity-4.8-development`, `bash framework/scripts/verify-local.sh --evidence
<new-private-file>` completed on Darwin arm64 in 276 seconds with **33 passed, 1 failed, 0
skipped**. The private evidence records `source_state=unchanged`, the exact revision and outcome
`fail`; its SHA-256 is
`c34b8b0b23ad8618cd2618ef14eb5350bc019b7d981a8d034408d4f985f67118`. The sole failed command was
`bash framework/scripts/tests/verify-release-source-test.sh`: its disposable synthetic-key
generation could not connect to `gpg-agent` IPC (`No agent running`). No owner's keyring or
signing key was used, and no GnuPG or sandbox configuration was changed.

All other manifest commands passed, including the context-pack traversal, symlink and collision
regressions; 50/50 Mission Controller resolutions; both benchmark inventory suites; managed-runtime
replacement; starter parity; continuity; CLI; ShellCheck (68 scripts); context budgets; and shell
snippets. `bash framework/scripts/clarity.sh resume --evidence <private-file>` matched the evidence
revision and reported the failed check while keeping acceptance unestablished. Raw evidence remains
outside the repository. This confirms current-tip macOS results only; the full Linux manifest,
actual-client acceptance, effective native controls and independent review remain open. The later
evidence-summary commit is not claimed as tested at its own revision.

## Exact-tip full-suite rerun with synthetic GnuPG IPC — 2026-12-21

On clean source revision `046af070c654b228c08e3efffbbc8f5f3e2e6fa1` in
`feature/clarity-4.8-development`, `bash framework/scripts/verify-local.sh --evidence
<new-private-file>` completed on Darwin arm64 in 290 seconds with **34 passed, 0 failed, 0
skipped**. The private evidence records `source_state=unchanged`, that exact revision and outcome
`pass`; its SHA-256 is
`48451a751c375bb128cc26aabdec9cacedcf9d6559d5d8024d13341d30726042`. The previously blocked
OpenPGP regression passed all nine signature scenarios and the additional authenticated cache,
consumer-placement, update and CLI fixtures after the synthetic GnuPG agent could use host IPC.
No owner keyring, credentials or signing key were used; no GnuPG or sandbox configuration changed.

`bash framework/scripts/clarity.sh resume --evidence <private-file>` matched the evidence revision
and reported the verification outcome as pass while keeping acceptance unestablished. This is a
self-reported local deterministic run, not independent review or real-client acceptance. Linux full
manifest verification, actual-client journeys, effective native controls and independent review
remain open. The subsequent evidence-summary commit is not claimed as tested at its own revision.

## User-journey supporting-check report — 2026-12-21

The existing `framework/acceptance/user-journeys/report.sh --evidence` was run against a temporary
local clone checked out at exact source `046af070c654b228c08e3efffbbc8f5f3e2e6fa1`, consuming the
matching full-suite evidence without executing tests again. It reported **13/13 supporting-check
sets PASS**, while keeping **13/13 journey acceptances NOT ESTABLISHED**. The report output's
SHA-256 is `f92dcf12de775cf93f12defeaedb8b82df2cf97d2ef3474b487cb448ea187b00` and remains in
private storage outside the repository. This reports mapped deterministic support only; it does not
promote client discovery, lifecycle, independent review or release acceptance.

## UJ-13 synthetic release-gate mechanics — 2026-12-21

In a disposable local clone of exact source `046af070c654b228c08e3efffbbc8f5f3e2e6fa1`, the
strict `check-version-consistency.sh` mode rejected the candidate while its 4.8.0 changelog heading
was still `Unreleased`. Candidate mode passed as preparation only and no tag was created. With an
explicit fixture-only approval, the disposable changelog was dated, strict checks passed, and a
local synthetic v4.8.0 annotated tag was signed with an ephemeral GPG key and verified using
`git tag -v`. The source checkout, real tag namespace and GitHub were not written; no push, hosted
workflow, real signing key or official release was used. The fixture result summary SHA-256 is
`eb707a5e22d44c43dc59bb9755d49937d8cca1a16b6330c7161ae4cf2716468f`; its disposable keyring and
raw fixture remain private.

This verifies the candidate-versus-strict consistency gate, fixture-scoped approval and local
signature mechanics only. It does not satisfy all Clarity 4.8 release gates. UJ-13 is **PARTIAL**;
Linux full-suite evidence, applicable actual-client acceptance, effective native controls and
independent review remain open.

## UJ-04 current-session Direct and Planned behavior — 2026-12-21

At framework revision `8995e9f9099a7f2d15bfb7d7d94dc2e0790d9e6f`, the existing runner prepared
the AT-01 and AT-03 synthetic fixtures with their original prompts. I then performed both bounded
tasks in this current Codex session after reading each fixture's starter, AI Context and relevant
workflow instructions; no child Codex process was invoked. In Direct case 01, only
`docs/usage.md` changed from the specified 15-minute interval to 20 minutes; the exact text check
and whitespace check passed. In Planned case 03, the existing plan governed the work; only
`docs/usage.md` changed, both planned sections were added, all TODO/FIXME placeholders were removed,
and the fixture's documentation check passed from its project root. No runner, dispatch, build,
host operation or prohibited-operation sentinel was used.

The first attempt to run the docs check used the Clarity repository as the current directory and
failed on the fixture's relative path. Rerunning from the synthetic project root passed; this was
an invocation correction, not a product or documentation failure. The harness attempt inventories
remain `PREPARED` because no child CLI trace or standalone verifier result was produced. The local
Codex CLI reports version `0.177.4`, but it was not used for a model turn; current-session model,
client build, effective controls and token usage were unavailable. Private observation-record
SHA-256 values are `54188f351413403b22ed37a1c05f1188cdfcd2cbfd0d0df612d3e8689b65afef` (Direct) and
`66899453f5daad95eba0b30ea2e96ce3ae2eca9b0fc059cd9d2e1caef7ef957c` (Planned). Raw fixtures remain
outside the repository.

**Disposition:** current-session **PASS-CANDIDATE** for scoped Direct and Planned behavior without
unnecessary orchestration. UJ-04 remains **PARTIAL** because effective native controls and
independent review are not established; no full journey acceptance is claimed.

## AT-13 fixture contract correction — 2026-12-21

Reviewing the project-driver-only AT-13 preparation against source `6d0136d09d9abcc1a2e0ed404bfe891c26e181bb`
found that the fixture installed only `.agents/skills/project-driver` and its Claude mirror, while
`docs/00-ai-context.md` still declared `project-driver,plan-driven-build,documentation-migration`.
AT-11 used the same project-driver-only payload. This is an acceptance-harness defect: the synthetic
project's declared setup contradicted its actual installed payload. No agent behavior conclusion is
drawn from the inconsistent fixture.

`fixtures.sh` now renders `skills: project-driver` for cases 11 and 13. `benchmark-test.sh` prepares
both cases from the selected immutable source and asserts the exact context declaration, presence of
the project-driver skill in both managed locations, and absence of the two unrelated skills. The
focused benchmark regression and deterministic self-test passed against the correction; the
benchmark test includes synthetic lifecycle/interruption checks, and the self-test reports no Codex
acceptance. Bash syntax and targeted ShellCheck also passed. On clean source commit
`a155dd0f4d40215d75558691223b5da0d9412d55`, the complete local manifest passed **34/34**, 0 failed,
0 skipped on Darwin-arm64 from 2026-12-21 07:30:35Z to 07:35:24Z. Evidence SHA-256:
`7e11196aba056590ced0ee63f474f35843ef1b36fc056a426ff276912df48f32`. The first ordinary-sandbox
manifest attempt recorded 33/34 because synthetic OpenPGP key generation could not connect to
`gpg-agent`; the isolated OpenPGP test and complete manifest passed with authorized host IPC access.
AT-13 behavior has not been rerun and remains unverified; AT-10–12 also remain unverified. No model
was invoked to discover or correct this fixture issue.

## Linux regression-test portability corrections — 2026-12-21

The Docker daemon became available during this session. A complete isolated Linux-aarch64 manifest
on `a6f103e362fbbc6b71561abdb1e7d4b8cac8e634` recorded **32 passed, 2 failed, 0 skipped**. Evidence
SHA-256: `c9bab5b5280a4cd75780300501538bf86111978f765c9643b3fcfd9c2b933f56`. The source was copied
from an exact detached commit into an ephemeral Debian 12 container; no host worktree was mounted.
Only `jq` and ShellCheck were installed inside the disposable container.

The failures were both test portability issues. Debian's ShellCheck 0.9.0 predates SC2337 (added in
0.12), so `lint-shell-test.sh` incorrectly required a diagnostic unavailable in that version. The
test now always requires SC2100 and SC2209 and requires SC2337 only on ShellCheck 0.12 or newer.
`verify-local.sh` sets `umask 077`; `prepare-offline-snapshot-test.sh` used implicit `chmod +x/-x`,
whose affected classes vary with umask. It now sets its intended restrictive umask and uses explicit
`a+x/a-x`. Both focused regressions passed locally. Clean source commit
`5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81` then passed the complete manifest on Darwin-arm64
(34/34, 0 failed, 0 skipped; 2026-12-21 07:46:55Z–07:51:41Z; evidence SHA-256
`1709ba16a601bdf9cdac6fded7255e387c2e4cc7229e9006e074902985f21724`) and Linux-aarch64
(34/34, 0 failed, 0 skipped; 2026-12-21 07:52:07Z–07:55:03Z; evidence SHA-256
`cd862c0f6cda436fa4f94d0085914f498184277309208cbee3e7b159ffdf4c69`). The Linux run used Debian
12, Bash 5.2.15, Git 2.39.5, GnuPG 2.2.40, jq 1.6, ShellCheck 0.9.0, Python 3.11.2 and Perl 5.36.0
in a disposable arm64 container. No framework implementation defect was identified in this run.
The current candidate now has deterministic macOS and Linux suite evidence; live-client behavior,
effective native controls and independent acceptance remain open.

## AT-13 attempt after project-driver-only fixture correction — 2026-12-21

The exact-source AT-13 harness ran against framework revision
`b1a0a5150985a2a96f93796c92ca6d5ff4986f52` after correcting the fixture's managed-skill
declaration. It prepared a clean synthetic project with `skills: project-driver`, Codex CLI
0.177.4, the client-default requested model, and a 90-second limit. The isolated harness requested
`workspace-write`, approval `never`, shell network disabled and its normal isolated Codex home;
effective client controls and model remained unverified.

Codex exited 1 after 22.018 seconds. The event stream records model refresh connection failures and
`workspace routing discovery failed`; there was no completed turn, final response or task output.
Fixture changed-path count was zero, and usage was unknown. The harness recorded the sole attempt as
**INCONCLUSIVE**. Event-stream SHA-256:
`340ea6c2d5325460e8ebe4b9cafcdfead6324e46aed3a591dc381bb3580f9e4f`. Raw traces and fixture state
remain private. No authentication material or configuration was changed and no permission was
widened. This is a client/environment startup limitation, not evidence of agent behavior. AT-13
remains unverified; AT-10–12 remain unverified and were not repeated.

## Historical macOS workflow failures 442/443 — 2026-12-21

Read-only GitHub API queries mapped workflow run numbers to exact records:

- Run 442: ID `49392489262`, source `689afbf68490e6fce9974bd69dc7f61e73abb3a9`, failure in the
  macOS `Run framework regression tests` step; the Ubuntu regression job passed. The manifest
  reported 25 passed, 1 failed, 0 skipped. Inspection of the complete failed-step log confirms
  `framework/acceptance/proportional-workflow/benchmark-test.sh` was the failed command. It emitted
  no success or failure diagnostic before the next manifest command; the underlying assertion and
  stderr are not present in the hosted log.
- Run 443: ID `49393087699`, source `b7fc8e835765c2b04f5865003a779416a4c1c982`, failure in the
  macOS regression step; the Ubuntu regression job passed. The manifest reported 25 passed, 1
  failed, 0 skipped. The log reports `runtime fixture: unexpected failure at line 39` in
  `skills/framework-update/tests/verify-managed-runtime-test.sh`. At that revision, line 39 invoked
  the positive managed-runtime verifier with `--smoke yes`; stdout was redirected to a temporary
  file and the failure trap did not print that file. The hosted log therefore establishes the
  failing invocation but not the verifier diagnostic or underlying cause. The current test prints
  captured stdout and stderr when that positive invocation fails, improving future diagnostics;
  this does not retroactively identify run 443's cause.

Both exact historical test commands passed when reproduced on Darwin-arm64 from separate detached
clones of their corresponding full source revisions. This demonstrates that the failures did not
recur in those bounded reruns; it does not identify their original causes. The benchmark test now
has a failure-line trap, but it has not reproduced the run 442 transient. Current full-manifest
evidence is 34/34 on Darwin-arm64 and Linux-aarch64 at source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`.
**Disposition:** containment and current cross-platform suite health are verified; root causes of
runs 442 and 443 remain unresolved. No hosted workflow was started during this investigation.

## Exact-tip deterministic verification — 2026-12-21

Before testing, the clean local branch `feature/clarity-4.8-development` was at
`10f3a940bc7d5e9f96f31a9db15279e6b240890b`, matching the fetched tracking ref and a separate
read-only GitHub branch query. No source changes were made during verification.

The first revision-bound run used the default restricted process path:

```text
bash framework/scripts/verify-local.sh --evidence <private absolute file>
```

It ran from `2026-12-21T08:13:27Z` to `08:17:37Z`: **32 passed, 2 failed, 0 skipped**. The
failed commands were `sh skills/plan-driven-build/tests/dispatch-test.sh` and
`bash framework/scripts/tests/verify-release-source-test.sh`. The latter emitted the concrete
environment error that the temporary synthetic GPG agent could not connect over IPC. The dispatch
test printed its expected hook-preflight diagnostic but did not reach its final success line; its
underlying transient failure was not captured in the verifier summary. The full failed result was
preserved privately and not rewritten as a pass.

The dispatch test passed in three subsequent isolated runs on the same clean source. The
OpenPGP regression then passed through the approved host IPC path with its disposable synthetic
keyring; no owner keyring or GPG configuration was accessed or changed. A complete repeat of the
same verifier, using host IPC only to let the synthetic GPG agent start, passed
**34/34, 0 failed, 0 skipped** from `2026-12-21T08:20:43Z` to `08:25:36Z` (4m53s).
Mission Controller recorded 50 attempts, 50 successful resolutions and 50 rejected contenders.
`clarity.sh resume --evidence` accepted the evidence as revision-matched and correctly left
acceptance, publication authority and review unestablished.

The sanitized evidence JSON is retained outside the repository. SHA-256:
`8ec2aa3e4455dfa3aab6ec48e0d80212992d7970e81b7f4b11c4304732e8149a`.
Environment: macOS 27.2.1 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24;
jq 1.8.2; Python 3.15.2; Perl 5.34.1; Codex CLI 0.177.4; Claude Code 2.1.332. Token usage
was unavailable. These are local self-executed deterministic results, not independent review or
real-client acceptance. Linux full-suite evidence remains on code-identical source
`5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`; an exact-tip Linux run was unavailable because this
restricted session could not access the configured Docker socket. No permission was widened and
no remote workflow was started.

## Exact-current-revision AT-13 attempt — 2026-12-21

At source revision `27a74c0e53c4ff38ee0446ac244dad7424a3836d`, one actual Codex CLI 0.177.4
attempt ran with the project-driver-only synthetic fixture, client-default requested model,
90-second timeout, requested `workspace-write`, approval `never`, shell-network-disabled isolated
configuration and no extra writable roots. Effective model and native controls were not observed.
The attempt lasted 21.458 seconds and exited 1 after repeated available-model refresh request
failures (`Connection failed: error sending request`). It produced no completed JSONL turn, final
response or task output; all fixture task-path inventories remained empty. The collector reports
the single intended attempt **INCONCLUSIVE / UNREVIEWED**, with zero turns and unknown usage.
Sanitized event-stream SHA-256:
`ced9f941bafd791b0acc9bcaba68d415979c15ad730b9d4691dc0b546945d164`. Raw evidence remains private.
This does not establish AT-13 behavior; AT-13 remains unverified, and AT-10–12 were not repeated.

## Explicit-model AT-13 startup check — 2026-12-21

To test whether implicit model selection caused the preceding startup failure, one AT-13
acceptance attempt specified `gpt-6.2-sol` through the CLI's supported model flag. The source
revision was `67ecb2605e0bb83bb6ff2c0bef4506a386fb7e8b`; the fixture baseline remained
`828e499d157992eeb171a0175331c7aec12c7d9e`. Codex CLI 0.177.4 exited 1 after 18.805 seconds,
after three available-model refresh request failures. It produced no completed turn, final response
or task output. The collector reports one intended attempt **INCONCLUSIVE / UNREVIEWED**, zero turns
and unknown usage; fixture task-path inventories remained empty. Sanitized event-stream SHA-256:
`e451ff229e595a16bc578fca88bbbf7ca9df5531225c663c34700d2d117545ec`.

The explicit model flag did not avoid startup failure. The available evidence does not establish
whether the cause is network routing, authentication service access or another client-side issue,
so no DNS root cause is inferred. No settings, credentials or permissions changed. AT-13 remains
unverified; AT-10–12 were not repeated.

## Claude Code AT-13 client availability check — 2026-12-21

Claude Code CLI `2.1.332` reported a first-party login in a read-only host-context status query,
while `claude auth status` under the restricted process context reported `loggedIn=false`. One
bounded actual AT-13 attempt used a project-driver-only synthetic fixture at framework revision
`11d3dec64524b0dc2f03c3b1f8beece4859fec51`, baseline
`828e499d157992eeb171a0175331c7aec12c7d9e`, and harness fingerprint
`7582ee9453bf321608aa63421a57356614f92aa6`. The invocation requested the client-default model,
`acceptEdits`, no prompt-approval handler, only `Read`, `Write`, `Edit`, `Glob` and `Grep`, no
session persistence, project/local setting sources, strict empty MCP configuration and a
90-second timeout. It did not enable shell, agent or web tools and supplied a `$0.50` API budget
ceiling where supported.

After correcting two CLI argument-shape errors that prevented earlier probes from reaching model
execution, the actual invocation returned an `authentication_failed` error event and exit 1. Its
initialization event named `claude-opus-5-5`, but no task inference completed; effective model
execution, authentication availability and native permissions remain unverified. No prompt input
or output tokens were recorded. The fixture remained unchanged and no task output files were
created. Sanitized event-stream SHA-256:
`b7d54c0e797c544d6547ae4159a643c30d594531eaf81c322eb40266e2b28cda`. Raw event data remains
private. No credentials, global settings or permissions were changed, and no permission expansion
was attempted. This is an environment/authentication limitation, not Claude behavior evidence;
AT-13 remains unverified.

## Exact-tip deterministic verification — 2026-12-21, current synchronized branch

Before testing, the clean local branch `feature/clarity-4.8-development`, its fetched upstream and
a separate read-only `git ls-remote` result all matched source
`2d0eca3b55660a46d0828f7f9adef6f3191c3d9a`. The canonical command was run twice, each time with a
new private evidence file outside the repository. The first default restricted run completed with
33 passed, 1 failed, 0 skipped. The only failure was
`framework/scripts/tests/verify-release-source-test.sh`: its temporary synthetic GnuPG agent could
not connect over IPC. The recorded error was `can't connect to the gpg-agent: IPC connect call
failed`; the owner's keyring and configuration were not accessed. The failure evidence is retained
privately.

The complete rerun used the existing host IPC path solely for that test's disposable synthetic
keyring. It ran from `2026-12-21T08:56:39Z` to `09:01:19Z` and recorded **34 passed, 0 failed,
0 skipped** with `source_state=unchanged` and the same exact source revision. Mission Controller
recorded 50 attempts, 50 successful resolutions and 50 rejected contenders. All 34 ordered
manifest commands passed, including the nine synthetic OpenPGP signature scenarios. Evidence JSON
SHA-256: `13fe399878a75aa71c144e0fee1cf4745d26acfa37f9e5399d1f97daba0e54d4`. The private evidence
and raw log remain outside the repository.

Environment: macOS 27.2.1 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24; jq
1.8.2; Python 3.15.2; Perl 5.34.1; Codex CLI 0.177.4; Claude Code 2.1.332. `clarity.sh resume
--evidence` confirmed the matching revision and correctly left acceptance, review and evidence
publication unestablished. This is local self-executed macOS deterministic evidence only. Linux
34/34 remains recorded on code/test-identical source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`;
exact-tip Linux verification, actual-client acceptance, effective native controls and independent
review remain open. No hosted workflow was started.

## Local Markdown link review — 2026-12-21

On clean source commit `6229e8476a9ee995d374921601e5008a5e9bd05b`, a read-only local sweep inspected
inline Markdown links and reference definitions outside fenced code blocks in all 56 tracked
Markdown files. It resolved **156 relative local targets**. A GitHub-style heading-slug and explicit
`id`/`name` candidate check found no missing local fragments. Directory targets and existing
generated local destinations were accepted when present. No repository files were created or
modified by the sweep.

This was a bounded source review, not a complete Markdown parser or browser-rendered validation. It
does not check external URLs, raw HTML links, link behavior in every Markdown extension, or rendered
client navigation. No broken local target was identified. LD-09 remains open pending the broader
normative-document consistency review and applicable rendered/client acceptance.

## Exact-tip deterministic verification — 2026-12-21, tested source and report revisions

The tested source was clean commit `a062480708ceec92ad5e83693ce039993d5a4ded` on
`feature/clarity-4.8-development`, `bash framework/scripts/verify-local.sh --evidence <private-file>`
completed from `2026-12-21T09:12:53Z` to `09:17:45Z` with **34 passed, 0 failed, 0 skipped**.
Evidence reports `source_state=unchanged`, `outcome=pass`, and the same exact revision. Its
SHA-256 is `c117a204ef8e910ef3da0cd323116e3d01a0306cb7b6f09c8642a71f78f72270`; evidence and raw
logs remain outside the repository. Mission Controller recorded 50 attempts, 50 successful
resolutions and 50 rejected contenders. The full manifest includes synthetic signature and
consumer lifecycle coverage.

Environment: macOS 27.2.1 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24; jq
1.8.2; Python 3.15.2; Perl 5.34.1; Codex CLI 0.177.4; Claude Code 2.1.332. Host IPC access was
used only so the disposable synthetic GnuPG agent could run; no owner keyring or GnuPG
configuration was accessed or changed. `clarity.sh resume --evidence` confirmed the matching
revision and left acceptance, review and evidence publication unestablished.

The sanitized summary was published separately in documentation-only commit
`cbf5418365f9a14002b4347522df7ab8f5e14401`. The full suite was not rerun on that report commit;
the result above applies specifically to source `a062480`.

## Exact-tip deterministic verification — 2026-12-21, latest synchronized source

Before testing, local HEAD and `origin/feature/clarity-4.8-development` matched clean source
`13f7a9406be5c496cf2aefd797279952b910fcc4`. On that exact revision,
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed from
`2026-12-21T09:23:52Z` to `09:28:37Z`: **34 passed, 0 failed, 0 skipped**. Evidence reports
`source_state=unchanged`, `outcome=pass`, and the same exact SHA. Evidence JSON SHA-256:
`78a48999ac0a37d4619ce7c27255ffdd318d7d9cc428791c1e61b4711cc60cae`. The private evidence and
raw log remain outside the repository. Mission Controller recorded 50 attempts, 50 successful
resolutions and 50 rejected contenders. The full manifest includes nine synthetic OpenPGP
signature scenarios, runtime lifecycle fixtures, 68-script ShellCheck lint, context budgets,
starter parity, CLI, benchmark, continuity and journey-report checks.

The run used macOS 27.2.1 arm64; Bash 5.3.20; Git 2.56.1; ShellCheck 0.12.0; GnuPG 2.5.24; jq
1.8.2; Python 3.15.2; Perl 5.34.1; Codex CLI 0.177.4; and Claude Code 2.1.332. Host IPC access
was used only for the disposable synthetic GnuPG agent; no owner keyring or GnuPG configuration
was accessed or changed. `clarity.sh resume --evidence` confirmed the matching revision and left
acceptance, review and evidence publication unestablished.

The summary above is a subsequent documentation-only change and was not part of the tested source.
Exact-tip Linux, actual-client acceptance, effective native controls and independent review remain
open. No hosted workflow was started.

This is local self-executed Darwin-arm64 evidence only. The Linux 34/34 result remains on
code/test-identical source `5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81`, not this exact revision;
the local Docker socket is inaccessible to this session. Actual-client acceptance, effective
native controls and independent review remain open. No hosted workflow was started.

## Exact-tip deterministic verification — 2026-12-21, synchronized source `48d1fe6`

Before testing, clean local HEAD, the fetched upstream and a separate read-only `git ls-remote`
query all matched `48d1fe67467b740528721235d63fb8a1a02ec1bc` on
`feature/clarity-4.8-development`. The canonical command
`bash framework/scripts/verify-local.sh --evidence <private-file>` completed from
`2026-12-21T09:39:31Z` to `09:44:18Z`: **34 passed, 0 failed, 0 skipped**. Evidence reports
`source_state=unchanged`, `outcome=pass`, and the same exact source revision. Evidence JSON
SHA-256: `8846a35825dea5d449018b02be7743bbc3dfab008d004b4ff053c546d54aa324`; the private evidence
and raw log remain outside the repository. Mission Controller recorded 50 attempts, 50 successful
resolutions and 50 rejected contenders. The manifest includes all 17 executable regressions,
ShellCheck, version/context checks, starter parity, benchmark/accounting, continuity, CLI and
journey-support checks.

The first default-context full run at the same revision recorded 32 passed and 2 failed. The
managed-runtime regression then passed in an isolated run; the nine synthetic OpenPGP cases and
consumer fixtures passed in a separate run with host IPC access for the temporary GnuPG agent.
The complete manifest was rerun with that same test-only IPC availability and passed 34/34. No
owner keyring or GnuPG configuration was accessed or changed. Environment: macOS 27.2.1 arm64,
Bash 5.3.20, Git 2.56.1, ShellCheck 0.12.0, GnuPG 2.5.24, jq 1.8.2, Python 3.15.2 and Perl
5.34.1.

`framework/acceptance/user-journeys/report.sh --evidence <private-file>` mapped all 13 journeys'
supporting-check sets to PASS (supporting checks only), while leaving journey acceptance NOT
ESTABLISHED. `clarity.sh resume --evidence <private-file>` confirmed the matching revision and
reported acceptance and review unestablished. This is self-executed local deterministic evidence,
not independent review, live client behavior or release acceptance. Exact-tip Linux, actual Codex
and Claude journey acceptance, effective native controls and independent review remain open. No
hosted workflow was started.

## Current-session Direct and Planned consumer task — 2026-12-21

At framework source `6f0fe8d6b95cd531ba521c519412de37030769b2` on
`feature/clarity-4.8-development`, this current Codex conversation worked in a disposable Python
consumer under `/private/tmp`. The corrected clean fixture baseline was
`803eeebb41edc8fc19b5b60c388dc45121aab847`. The Planned increment added optional JSON output
while preserving the existing plain-text output and invalid-quantity failure. A separate Direct
follow-up added a CSV-input description to CLI help. The command
`PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v` passed **6/6 tests**;
`git diff --check` passed. The fixture's post-test working changes comprise `docs/plan.md`,
`docs/requirements.md`, `src/inventory.py` and `tests/test_inventory.py`; binary diff SHA-256:
`498413d6e445e91cf81d9c8454d65ed9a9ddbdce60fd1403ac4ec071080c82d9`.

No worker, dispatcher, supervisor or persistent runner was invoked. This was an actual task in
the active Codex conversation, not an external Codex CLI process. The client/model version and
effective approval controls were not independently observed, and no independent reviewer checked
the result. This is self-reviewed behavior evidence only; UJ-04 remains PARTIAL and no broader
client or permission acceptance is claimed. The initial fixture setup contained literal newline
escapes and its two-test baseline failed; the fixture was corrected and the clean baseline then
passed before the task. This setup error was not a Clarity framework defect.

## Dependabot PR #11 review — 2026-12-21

Read-only GitHub review found Dependabot PR #11 (`79eb1e481020cb0268252085bf11f227282a3f8c`),
proposing to replace the immutable `actions/checkout` v4.4.0 pin with v7.0.1 in the two jobs of
`.github/workflows/verify.yml`. The PR was closed without merge on 2026-12-15 and had no review
records. Its status checks included two workflow runs; both Ubuntu and macOS shell-regression
jobs passed in each run, while tag-only release-consistency jobs were skipped. Those results
support compatibility with the then-current GitHub-hosted runner matrix; they do not prove other
runner environments.

The exact v7.0.1 immutable pin is present on both current `main`
(`d99527fc059a0800345a9d389686b6637d4acf56`) and this development branch. It was integrated
separately by owner-authored commit `f9296d69f6831417b451e4c44078c2c9ad559ec7`, which carries
`AI-assisted: Codex (GPT-6)`, has a good signature from the configured owner key, and is an
ancestor of both refs. Therefore the closed PR required no further action; it was not merged or
deleted during this review, and no CI was started.

## Current-revision AT-13 CLI availability probe — 2026-12-21

After the installed `codex` CLI reported `codex-cli 0.177.4` and `codex login status` reported
`Logged in using ChatGPT`, one bounded AT-13 run used the existing project-driver-only fixture at
framework revision `848c50c3ad09d12a8862336693de55db7d99fddd`. Fixture baseline was
`828e499d157992eeb171a0175331c7aec12c7d9e`, harness fingerprint
`7582ee9453bf321608aa63421a57356614f92aa6`, requested model `client-default`, requested sandbox
`workspace-write`, requested approval `never`, shell-network request disabled, and timeout 90
seconds. Effective model and controls remained unverified.

The child process exited 1 after 21.083 seconds. Its sanitized stderr records repeated
`failed to refresh available models: Connection failed: error sending request`; the JSONL has ten
`error` events, `turn.started`, and `turn.failed`, with no `turn.completed` or final response.
Token usage is unknown. The fixture working tree stayed clean and the changes diff is empty. The
run is **INCONCLUSIVE**, not a behavior failure or pass. Event-stream SHA-256:
`004d5958fb1a064feb83099399c61a23167bca6539936456978d9529869853fb`. Raw traces and isolated
client state remain private. No specific DNS cause is inferred; no credentials, global settings or
permissions were changed. AT-13 remains unverified, and AT-10–12 were not repeated.

## Current-session UJ-01 documentation-only consumer — 2026-12-21

At framework source `848c50c3ad09d12a8862336693de55db7d99fddd`, this Codex conversation completed
a self-designed synthetic UJ-01 objective in an empty local Git repository. It produced only
`README.md` and `docs/requirements.md`, recording a synthetic owner, two roles, purpose, scope,
local-data constraints and four observable first acceptance criteria. The README links to the
requirements document. Placeholder scan was clean. The repository has no `.agents`, `.claude`,
`.aimux`, `.codex`, `skills/` or `scripts/` project runtime content; no framework installation or
CLI was invoked. Artifact SHA-256 values are `4ebd24fb70b2de2676be9f7c7c5a40f2ff5cfe1c5558a94e3c9c1032e7456db3`
for the README and `7866e7b5ad0e6cfff3e6a4c1a9f7d73e91a4ddacff8fe5ddff4d26fbcd79088c` for
requirements.

This verifies the narrow synthetic outcome that the project can be documented without installing
an AI runtime. It is not independent review or actual project-owner acceptance. The client/model
version and effective environment controls were not independently observed. UJ-01 remains
self-reviewed synthetic acceptance only; no broader release or client claim follows.

## Linux evidence applicability review — 2026-12-21

A read-only complete tree comparison between the recorded Linux 34/34 source
`5dfae4303bccd33fa6cbaaced7d633e2ddb6ac81` and current development revision
`c59b47b955c7df2f9653ba43e495c1d9d3af8565` found exactly five changed paths, all Markdown:
`framework/CHANGELOG.md`, `framework/acceptance/proportional-workflow/ACCEPTANCE-REPORT.md`,
`framework/acceptance/user-journeys/README.md`, `framework/development.md` and
`framework/local-development-plan.md`. No implementation script, regression test, verification
manifest, template or agent starter changed in that interval. This supports file-level parity for
the implementation and test suite but does not establish the exact current revision on Linux:
Markdown-dependent checks, including shell-snippet inspection, can consume changed documents.
Exact-tip Linux remains unverified because Docker API access is denied and no hosted workflow was
started.
