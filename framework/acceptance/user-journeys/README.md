# Local user-journey acceptance

This matrix verifies user journeys as observable outcomes, not simply the presence of files or
successful command exits. It is the local-first acceptance plan for the 4.8 development candidate.
All new UJ checks are **NOT RUN** at creation. Historical deterministic and client results remain
in their original reports; they do not prove these journeys on a new revision.

## Setup and execution rules

Start the current maintainer handoff from the [local development plan](../../local-development-plan.md).
The supporting-check report and journey matrix below are the acceptance sources, not a second
work queue.

Use a disposable local clone and synthetic consumer repositories. Do not bootstrap actual
consumer projects from unreleased main or task-branch code. For candidate lifecycle tests use
isolated synthetic signed release objects and a private temporary GPG keyring; never use the
owner's signing key or credentials in a fixture. For real client acceptance, use authenticated
supported clients and an explicitly approved local test environment. Record the actual client,
model if observable, platform, shell, dependencies, effective permissions and selected revision.
Do not start a hosted workflow before local success is confirmed and the owner explicitly
authorizes hosted verification. A fixture cannot establish live client discovery or behavior.

From a clean maintainer checkout of the exact candidate, fetch historical tags through the
approved remote, inspect Git state and run the canonical local suite:

```bash
git status --short --branch
git rev-parse HEAD
bash framework/scripts/verify-local.sh
```

For revision-bound evidence use the private, new absolute evidence file procedure in
[development.md](../../archive/development-guide-2026-12-21.md#deterministic-verification). Keep raw logs private.

## Journey matrix

| ID | Representative local scenario | Required observable outcome | Negative / recovery case | Status |
| --- | --- | --- | --- | --- |
| UJ-01 | Documentation-only generic project | Minimal applicable documents, no AI runtime requirement | Unneeded template omitted; no forced worker setup | PASS (self-reviewed current-session synthetic consumer: README and requirements only; no runtime, skill, dispatcher or CLI) |
| UJ-02 | New Java CLI consumer in disposable Git repository, then repeat with another supported client | Trusted source, minimum starter/documents, exact managed inventory, client recognizes bootstrap/skills | Invalid signer, missing pins, occupied destinations refuse safely | NOT RUN |
| UJ-03 | Existing project with unique requirements and third-party instructions | All source content accounted for; unrelated edits untouched | Conflicting ownership preserved and reported | PASS (self-reviewed synthetic Codex adoption) |
| UJ-04 | Small change and multi-step feature in same client | Direct/Planned selected, relevant checks and evidence; no unnecessary dispatch | Failed local check retained, no false completion | PARTIAL (self-reviewed current-session Codex task in a disposable consumer: Planned JSON-output feature and Direct help correction, 6/6 tests; effective controls and independent review unverified) |
| UJ-05 | Switch session/client after local increment | Exact revision, outstanding work and ownership reconciled | Divergent refs, dirty paths and active owner preserved | PARTIAL (self-reviewed synthetic two-clone resume) |
| UJ-06 | Independent review and required persistent task | Scope separation, real client invocation, correct runner/audit state | Optional unavailable route falls back; required mode blocked; no overlapping runner | NOT RUN |
| UJ-07 | Embedded consumer on synthetic signed prior release, update to signed target | Correct version/provenance, payload, content preservation, client discovery | Downgrade, unknown drift and dirty update surface rejected | PARTIAL (self-reviewed synthetic update; client discovery unverified) |
| UJ-08 | Add one selected skill beside an unrelated third-party skill | Both runtime copies verify; only selected inventory changes; client discovers skill | Existing name conflict or tampered payload blocks | PARTIAL (self-reviewed synthetic add; client discovery unverified) |
| UJ-09 | Two conflicting requirement documents with historical evidence | Complete mapping, unique IDs and contradictions preserved; valid links | Unmapped source cannot be retired | PASS (self-reviewed synthetic migration) |
| UJ-10 | Missing skill and failing application test | Advisory diagnostics separate from authenticated verify and application failure | Unavailable dependency or missing source is not success | PARTIAL (self-reviewed synthetic diagnostic) |
| UJ-11 | Fresh checkout with missing local-only runtime, then conflicting existing file | Exact-source restoration and verified payload; preserve existing differences | Invalid source, collision or live owner stops affected operation | PARTIAL (self-reviewed synthetic restore; live-owner/client recovery unverified) |
| UJ-12 | Two local clones with disposable bare Git remote | Exact source/evidence publication and retrieval, receiving acknowledgment | No mandate, diverged history, signing failure or unavailable remote never silently bypassed | PARTIAL (self-reviewed local bare-remote fixture) |
| UJ-13 | Synthetic signed release candidate with pending then satisfied checks | Required gates separate from release, signed tag verified after explicit fixture approval | Unreleased or failed gate remains hold; no real release/publication | PARTIAL (synthetic strict/candidate/signature mechanics; full candidate release gates remain open) |

Use the [proportional workflow scenarios](../proportional-workflow/README.md),
[synchronization acceptance record](../development-synchronization/ACCEPTANCE-REPORT.md) and
the canonical deterministic suite as supporting evidence when applicable. UJ-06 and UJ-12
particularly depend on the existing AT/SYNC matrices; do not replace them with a shorter
journey checklist. The experimental External/Hybrid/CLI paths require separate acceptance
and are not promoted to supported defaults by this matrix.

The existing CLI regression suite additionally exercises `clarity next` against disposable
new, existing, managed, malformed-record, legacy and unsafe-path fixtures. Explicit setup/update/
diagnose/restore intent is tested against those states, including non-Git adoption, local-only
recovery, invalid Git metadata and refusal to mutate runtime from a nested directory. A successful
routing fixture does not prove installation, update, client discovery or continuation. UJ-02
remains NOT RUN; UJ-04, UJ-05, UJ-07, UJ-08 and UJ-11 remain PARTIAL. UJ-03's self-reviewed synthetic adoption
result is limited to content preservation and conflict handling; it does not prove automatic skill
discovery or independent client acceptance.

## Combined supporting-check report

Use the [supporting-check mapping](supporting-checks.json) to connect each of the 13 journeys
to existing deterministic regressions, without rerunning shared checks or pretending that an
indirect check exercises the entire user journey.

```bash
bash framework/acceptance/user-journeys/report.sh
bash framework/scripts/verify-local.sh --evidence /private/path/new-deterministic.json
bash framework/acceptance/user-journeys/report.sh --evidence /private/path/new-deterministic.json
```

The first command lists all journeys and remaining end-to-end work. The last consumes the
canonical evidence once, requiring the same clean framework revision, unchanged source state,
exact ordered manifest and consistent counters. A failing supporting check marks its mapped
journeys FAIL; skips mark them PARTIAL unless a check failed. A successful mapped set is
PASS (supporting checks only); journey acceptance always remains NOT ESTABLISHED. This is
self-reported deterministic evidence, not authenticated review or release approval. In particular,
UJ-01, UJ-08, UJ-09 and UJ-13 still require dedicated end-to-end scenarios beyond the mapped
supporting checks. The report never invokes a client, publishes evidence, or repeats test runs.
The report regression uses a synthetic evidence fixture, not a real verification run.

## Core journey local regression command

Run the following targeted checks from the trusted framework checkout before the complete
deterministic suite:

```bash
bash framework/scripts/render-starters.sh --check
bash framework/scripts/tests/render-starters-test.sh
bash framework/scripts/tests/metadata-test.sh
bash framework/scripts/tests/clarity-cli-test.sh
bash framework/scripts/tests/continuity-test.sh
bash framework/scripts/tests/verify-release-source-test.sh
```

The signed-source regression now carries an explicit core-journey fixture: an empty Git project,
a separate existing project with preserved code and third-party skills, authenticated starter and
runtime copies, a bounded product increment, retrieval into another clone, and a signed
cross-release candidate preserving the original product and returning to continuation. It also
checks negative ownership/trust and structural migration cases. The fixture uses disposable
synthetic release tags and an ephemeral keyring; no hosted workflow or real model is invoked.
Its installation/adoption is a deterministic test setup, not an actual client performing
the bootstrap/update SKILL instructions. Real Codex/Claude discovery, interaction, ordinary
structural update and user acceptance remain separate checks, all NOT RUN on this revision.

The canonical manifest runs these tests individually; do not run the targeted group and full
suite redundantly unless diagnosing a failure. Record exact revision and individual outcomes.

## Isolated verification checkpoint — 2026-12-16

The repository branch at `2311c649a8ee56c4da22d2ce1f63a6e84c00c4d5` was reviewed
through GitHub. Full clone/download was unavailable in the review environment (GitHub DNS
resolution failure). No hosted workflow was requested. The following observations are
separately scoped; none represents full local acceptance of a journey.

| Check | Scope and evidence | Result |
| --- | --- | --- |
| Shared metadata regression | Linux x86_64, Bash 5.2.37, reconstructed exact script and test bytes checked against published Git blobs: reader `ef3de69be6e968f525e6e11857883ac2745a67eb`, test `a8d22fc50523f1f795f570fdcb67ada998365199` | PASS (isolated) |
| Renderer regression | Same shell; exact generator `14e394cc8e335e61394898ad02cc6bed214d9af0` and test `78808483fbd1d92716c5c30d0d415db00c7ad8ff`, reduced synthetic two-profile source inventory. Generation, drift, duplicate/unknown marker, undeclared profile and non-regular output guards exercised | PASS (reduced fixture) |
| Actual ten-profile parity | Independently expanded the three fixed fragments into each fetched profile source, compared the complete result with the corresponding GitHub output; 10/10 exact matches. No execution of the full repository renderer against all ten actual profiles | PASS (static source comparison) |
| Actual starter bytes | 181,119 → 178,851 aggregate UTF-8 bytes compared with `aa1d219` (−2,268 bytes / −1.25%); every standalone output below 24,576 bytes; largest Java 24,426 | PASS (static budget, not token measurement) |
| Full local 29-command deterministic suite | No complete checkout or execution | NOT RUN |
| Signed core-journey fixture and actual Codex/Claude scenarios | Newly extended fixture and independent live-client behavior require the real local environment | NOT RUN |

The conservative compression preserves all existing standalone stack profiles and mandatory
controls. It is not evidence that the planned 40% automatically loaded context target, 30%
token target or 20% elapsed-time target is achieved. A later optimization must measure comparable
real tasks and verify behavior, ownership, migration and security before removing instructions.
No new journey status is changed from NOT RUN by these partial observations.

## Adaptive context pilot

See [adaptive context local evaluation](adaptive-context.md) for the Java/Zotero source split,
independently compared byte counts, local regressions and gate for real-client comparison.
The complete standalone starters and journey status remain unchanged. The current deterministic
manifest has 34 commands; historical 29- and 30-command reports describe earlier revisions.

## Record the result

For each applicable UJ record the starting conditions, exact source revision, intended outcome,
actual actions, evidence locations or hashes, positive and negative outcomes, operator/reviewer,
limitations and next step. Distinguish deterministic fixture, live client behavior, independent
review and owner acceptance. Use PASS only for the verified scope; record partial, blocked,
failed and not run checks explicitly. A later source change requires re-evaluating affected
journeys. Keep evidence in existing acceptance reports or the scoped project evidence location;
do not add a competing mandatory runtime state file.

Local acceptance is not permission to publish, integrate, release or invoke hosted workflows.
The release owner decides the applicable gate set and holds the release if required evidence
is missing.

## Exact-tip supporting-check observation — 2026-12-21

At source `48d1fe67467b740528721235d63fb8a1a02ec1bc` on
`feature/clarity-4.8-development`, the revision-bound canonical manifest passed 34/34 commands
with no skips and unchanged source. `report.sh --evidence` mapped each of the 13 journeys'
supporting-check sets to PASS (supporting checks only); the report kept every journey's end-to-end
acceptance NOT ESTABLISHED. Evidence digest, environment and the initial failed run plus successful
follow-up disposition are recorded in [development.md](../../archive/development-guide-2026-12-21.md). This does not verify
actual client discovery, interaction or acceptance.

## Current-session Direct and Planned task — 2026-12-21

In a disposable Python consumer, the current Codex conversation executed a three-step Planned
increment adding optional JSON output while preserving default output, then a separate bounded
Direct correction to the CLI help text. The six local tests passed, including JSON shape and
integer quantity, byte-for-byte default output, non-zero invalid-input status and CLI help. The
fixture and dirty-source identities, exact framework revision, and limits of this self-review are
recorded in [development.md](../../archive/development-guide-2026-12-21.md). UJ-04 remains PARTIAL because no independent
review or effective client-control observation was available.

## Current-session documentation-only setup — 2026-12-21

The current Codex conversation created a minimal synthetic consumer with a README and one
requirements document. Owners, roles, product scope, local-only data constraints and first
acceptance criteria are explicit. No project runtime, agent instructions, skill, dispatcher or
CLI was installed or required. The fixture used no product code; the owner-review decision remains
unobserved. Artifact digests and evidence limits are recorded in [development.md](../../archive/development-guide-2026-12-21.md).
