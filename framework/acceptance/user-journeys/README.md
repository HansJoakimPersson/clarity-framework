# Local user-journey acceptance

This matrix verifies user journeys as observable outcomes, not simply the presence of files or
successful command exits. It is the local-first acceptance plan for the 4.8 development candidate.
All new UJ checks are **NOT RUN** at creation. Historical deterministic and client results remain
in their original reports; they do not prove these journeys on a new revision.

## Setup and execution rules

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
[development.md](../../development.md#deterministic-verification). Keep raw logs private.

## Journey matrix

| ID | Representative local scenario | Required observable outcome | Negative / recovery case | Status |
| --- | --- | --- | --- | --- |
| UJ-01 | Documentation-only generic project | Minimal applicable documents, no AI runtime requirement | Unneeded template omitted; no forced worker setup | NOT RUN |
| UJ-02 | New Java CLI consumer in disposable Git repository, then repeat with another supported client | Trusted source, minimum starter/documents, exact managed inventory, client recognizes bootstrap/skills | Invalid signer, missing pins, occupied destinations refuse safely | NOT RUN |
| UJ-03 | Existing project with unique requirements and third-party instructions | All source content accounted for; unrelated edits untouched | Conflicting ownership preserved and reported | NOT RUN |
| UJ-04 | Small change and multi-step feature in same client | Direct/Planned selected, relevant checks and evidence; no unnecessary dispatch | Failed local check retained, no false completion | NOT RUN |
| UJ-05 | Switch session/client after local increment | Exact revision, outstanding work and ownership reconciled | Divergent refs, dirty paths and active owner preserved | NOT RUN |
| UJ-06 | Independent review and required persistent task | Scope separation, real client invocation, correct runner/audit state | Optional unavailable route falls back; required mode blocked; no overlapping runner | NOT RUN |
| UJ-07 | Embedded consumer on synthetic signed prior release, update to signed target | Correct version/provenance, payload, content preservation, client discovery | Downgrade, unknown drift and dirty update surface rejected | NOT RUN |
| UJ-08 | Add one selected skill beside an unrelated third-party skill | Both runtime copies verify; only selected inventory changes; client discovers skill | Existing name conflict or tampered payload blocks | NOT RUN |
| UJ-09 | Two conflicting requirement documents with historical evidence | Complete mapping, unique IDs and contradictions preserved; valid links | Unmapped source cannot be retired | NOT RUN |
| UJ-10 | Missing skill and failing application test | Advisory diagnostics separate from authenticated verify and application failure | Unavailable dependency or missing source is not success | NOT RUN |
| UJ-11 | Fresh checkout with missing local-only runtime, then conflicting existing file | Exact-source restoration and verified payload; preserve existing differences | Invalid source, collision or live owner stops affected operation | NOT RUN |
| UJ-12 | Two local clones with disposable bare Git remote | Exact source/evidence publication and retrieval, receiving acknowledgment | No mandate, diverged history, signing failure or unavailable remote never silently bypassed | NOT RUN |
| UJ-13 | Synthetic signed release candidate with pending then satisfied checks | Required gates separate from release, signed tag verified after explicit fixture approval | Unreleased or failed gate remains hold; no real release/publication | NOT RUN |

Use the [proportional workflow scenarios](../proportional-workflow/README.md),
[synchronization acceptance record](../development-synchronization/ACCEPTANCE-REPORT.md) and
the canonical deterministic suite as supporting evidence when applicable. UJ-06 and UJ-12
particularly depend on the existing AT/SYNC matrices; do not replace them with a shorter
journey checklist. The experimental External/Hybrid/CLI paths require separate acceptance
and are not promoted to supported defaults by this matrix.

The existing CLI regression suite additionally exercises `clarity next` against disposable
new, existing, managed, malformed-record, legacy and unsafe-path fixtures. A successful routing
fixture does not prove installation, update, client discovery or continuation. Keep UJ-02–05 and
UJ-07 NOT RUN until the corresponding end-to-end outcomes are observed.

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
