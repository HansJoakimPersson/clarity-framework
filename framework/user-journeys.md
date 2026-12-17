# User journeys

This is the canonical user-facing navigation and acceptance contract for Clarity. It explains what
a person wants to achieve, the entry conditions, the next actions, the result they should observe
and safe recovery when something fails. It does not replace the normative instructions in the
linked skills and guides. The 4.8 candidate is unreleased; use an authenticated stable release
for actual consumer installations. Examples describe the intended behavior, not completed tests.

## Start with an intent

| Intent | Journey | Expected outcome |
| --- | --- | --- |
| Organize documentation without AI | [UJ-01](#uj-01-documentation-only) | Small useful document set |
| Begin a new software project | [UJ-02](#uj-02-new-project) | Verified initial setup |
| Adopt Clarity in existing software | [UJ-03](#uj-03-adopt-an-existing-project) | Preserved work and mapped documents |
| Implement or fix something | [UJ-04](#uj-04-everyday-development) | Verified increment |
| Return after a break or switch agent | [UJ-05](#uj-05-resume-or-switch-agent) | Reconciled continuation |
| Use independent workers or unattended execution | [UJ-06](#uj-06-orchestration-and-persistence) | Appropriate controlled execution |
| Upgrade an installed framework | [UJ-07](#uj-07-update-framework) | Authenticated, content-preserving upgrade |
| Add one workflow | [UJ-08](#uj-08-add-a-skill) | Verified skill and correct inventory |
| Consolidate project documentation | [UJ-09](#uj-09-consolidate-documentation) | Reconciled information without loss |
| Diagnose an installation or run | [UJ-10](#uj-10-diagnose-a-problem) | Evidence-based diagnosis and next action |
| Recover a broken or missing runtime | [UJ-11](#uj-11-restore-or-recover) | Verified restoration or explicit blocker |
| Share, hand over or integrate work | [UJ-12](#uj-12-publish-and-handover) | Confirmed publication and truthful evidence |
| Prepare and publish a release | [UJ-13](#uj-13-release-a-version) | Owner-approved release or explicit hold |

The optional trusted CLI `clarity next` provides an advisory entry point before setup or after a
break. It distinguishes an empty Git project, existing content, existing version markers, a
recorded managed setup and ambiguous paths. Choose `clarity next --intent setup`, `--intent update`,
`--intent diagnose` or `--intent restore` to obtain the relevant safe next action. An update or
recovery request without a recorded installation routes to diagnosis, never automatic setup.
Restoration is limited to missing local-only skill copies; embedded drift requires reconciliation.
It never authenticates, initializes, modifies or publishes anything. A recommendation is not proof of ownership or permission; confirm the
intended outcome yourself. The default path is UJ-02 or UJ-03, then UJ-04 and UJ-05 repeatedly. UJ-06 to UJ-13 are
optional, intent-driven branches, not required stages. UJ-01 requires no AI client.
The owner chooses objectives, trust, consequential decisions and publication scopes. An agent
can inspect, recommend, implement and verify within delegated authority. A worker cannot grant
itself authorization, and a successful command is not owner approval.

Every journey ends with an observable result, an evidence statement and a concrete next step.
Use `verified`, `partial`, `blocked` or `not run` accurately; no additional mandatory status
file or framework runtime is introduced by this guide.

## UJ-01 Documentation only

**Actor and entry:** A developer or project owner has a project, but does not want AI tooling.

**Steps:** Define the project's purpose and the information that needs to be maintained. Select
the smallest applicable set of [document templates](../templates/) using the
[documentation guide](documentation-guide.md). Fill actual decisions, requirements and evidence;
omit irrelevant optional documents. Version the documents beside the implementation.

**Exit and evidence:** Relevant documents have identifiable owners and links, no unresolved
template placeholders masquerade as facts, and the change is reviewed. No agent instructions,
skill installation, dispatcher or CLI is needed.

**Alternate path:** Existing documents can stay where they are when their ownership is clear.
If consolidation becomes necessary, follow UJ-09 rather than copy information into competing
documents. To introduce AI later, follow UJ-03.

## UJ-02 New project

**Actor and entry:** The owner has a product objective and a new or unmanaged Git repository.
At least one supported AI client is available for AI-assisted setup.

**Steps:**

1. Select the repository and express the product objective, constraints and intended platform.
2. Enroll the release trust root and authenticate the owner-selected stable tag, exact object and
   signer using [authenticated distribution](security-runtime-guide.md#authenticated-distribution).
3. From the verified release, install the bootstrap skill at the checked client destinations.
   Invoke `$clarity-bootstrap` in Codex or `/clarity-bootstrap` in Claude Code.
4. Let the skill inspect the repository, select the smallest coherent document set and applicable
   starter/skills, and resolve only material gaps. For releases shipping a generator, verify the
   authenticated standalone starters against their source before copying. Review the proposed
   content and ownership.
5. Verify the resulting version, provenance, inventory, managed payload and document mapping.
   Record the initial scope and first acceptance criteria.

**Example request:** "Bootstrap this repository for a local desktop document viewer. Start with
a narrow import, review and export journey. Establish acceptance criteria; do not write product
code yet."

**Exit and evidence:** Project documentation and selected managed instructions exist, the
installation matches the authenticated source and the first product increment is identifiable.
Bootstrap does not create application code or silently grant permissions. Its report identifies
the next product increment and separates payload verification from actual client discovery.
Continue with UJ-04.

**Alternate path:** Existing managed markers route to UJ-07; occupied or ambiguous destinations
require ownership reconciliation. Missing client authentication blocks client execution, not
manual documentation (UJ-01). Missing trust pins or an invalid signature blocks installation;
do not substitute an unsigned candidate. See [bootstrap](../skills/clarity-bootstrap/SKILL.md).

## UJ-03 Adopt an existing project

**Actor and entry:** A developer owns or is authorized to change a repository with existing code,
documentation, instructions and possibly local changes.

**Steps:** Inspect Git state, stack, existing documents, instructions and skill names without
overwriting. Authenticate the release as in UJ-02. Ask bootstrap to map existing requirements,
architecture and constraints to their owning documents and choose the minimum setup. Reconcile
pre-existing instruction files and occupied skill destinations before adopting ownership.
Use UJ-09 for a substantial migration. Review the proposed diff and verify preservation and
installed payload.

**Example request:** "Adopt Clarity without changing application code or discarding project
instructions. Map the existing information, preserve unresolved decisions and tests, and report
conflicts before replacing anything."

**Exit and evidence:** Existing unique information and application changes are retained;
the project has a verified setup and one identifiable home for each active rule or requirement.
Existing checks are not retrospectively marked passed. Continue with UJ-04.

**Alternate path:** A managed project uses UJ-07. Unrelated dirty work stays intact; bootstrap stops before writing until the owner reconciles
it (the authenticated invocation-only bootstrap payload is treated separately). Changes on the
adoption surface or unclear ownership are reconciled before replacement. If a necessary
decision is missing, record it rather than invent a project convention.

## UJ-04 Everyday development

**Actor and entry:** A developer or owner has an initialized project and a bounded objective,
defect or requirement.

**Steps:** Ask the agent to read the project context and owning requirement, inspect the affected
implementation and select the lightest sufficient execution form. Use Direct for bounded work
and Planned for several related steps in one session. Implement the smallest coherent increment,
run relevant local checks, and update the owning documentation and evidence. Stage and commit only
under applicable authority. Publication is separate (UJ-12).

**Example request:** "Implement the next agreed increment. Preserve existing work, verify the
affected behavior locally, record blockers and use the lightest sufficient execution form."

**Exit and evidence:** The requirement has observable acceptance results, reviewed scope and
relevant tests. All shipped starters use the same brief continuation/closeout rule; the existing
AI Context snapshot identifies the next unmet acceptance criterion and concrete action when
applicable, without a separate progress document. For a maintenance task, record the observable
outcome instead of inventing a product story. For UI changes include rendered evidence from the running product where required.
Unrun or failed required checks prevent a completed acceptance claim. Continue with the next
increment or UJ-05. See [operation-specific verification](workflow-execution-guide.md#operation-specific-verification).

**Alternate path:** A blocker in one operation does not block unrelated authorized work. Optional
orchestration can be replaced by Direct/Planned after resolving ownership and partial effects;
required independent review cannot be replaced by self-review. Use UJ-06 only when warranted.

An experimental, read-only [adaptive context preview](acceptance/user-journeys/adaptive-context.md)
can help evaluate task-specific Java/Zotero instructions. It is not an installation or a substitute
for the full starter; ordinary development retains the complete authenticated instructions until
comparative local acceptance supports a separate promotion decision.

## UJ-05 Resume or switch agent

**Actor and entry:** A developer returns after a pause, changes client, or continues work started
elsewhere. The existing project objective and Git state remain authoritative.

**Steps:** Inspect current branch/commit, dirty paths, stashes, worktrees, local-only commits,
latest objective/plan/evidence, open blockers and live owners. Observe the remote only when
authorized; cached equality is not confirmed publication. Optionally use the trusted CLI
`clarity resume` and an applicable evidence file. Review its fixed `review=` flags for possible
live owners, local work, history and verification gaps; they are observations, not authorization.
Reconcile differences and identify the next
uncompleted acceptance criterion before editing. Continue with UJ-04.

**Example request:** "Resume from the current repository and durable evidence. Identify completed
and remaining work, reconcile local/remote changes without discarding either, then continue the
next authorized increment."

**Exit and evidence:** The agent reports the observed revision, remaining objective, ownership,
verification state and next action. No duplicate or overlapping owner is silently started.

**Alternate path:** Divergence, live ownership, an obsolete mandate or unavailable remote requires
reconciliation; preserve both histories and report uncertainty. Resuming does not automatically
select Persistent execution or authorize push. See [continuity](workflow-execution-guide.md#development-synchronization-and-continuity).

## UJ-06 Orchestration and persistence

**Actor and entry:** The owner or orchestrator needs material independent work/review, or an
explicitly required unattended multi-session outcome.

**Steps:** Choose Orchestrated only for useful separate workers/reviewers and Persistent only
when actual continuation across sessions/processes is required. Install applicable skills via
UJ-08. Check the [dispatcher setup](../skills/plan-driven-build/setup.md), native permissions
and resource limits before launching. Record the plan, scopes and evidence; for Persistent work
establish the Mission Mandate, runner ownership and completion criteria. Independently review
results where required.

**Exit and evidence:** Each worker's scope, result and relevant verification are recorded; a
Persistent mission has a valid terminal state and separate completion audit. No self-review is
represented as independent, and no new permissions are implied.

**Alternate path:** Optional unavailable dispatch can fall back to Direct/Planned after resolving
partial effects and owners. Required unavailable capabilities remain blocked. Stop and inspect
an active or interrupted runner; never delete ownership markers to force a second writer.
See [execution selection and failure](workflow-execution-guide.md#select-the-execution-form-before-prerequisites)
and [project-driver](../skills/project-driver/SKILL.md).

## UJ-07 Update framework

**Actor and entry:** A developer has a managed installation, identifies its current version,
inventory and placement, and has owner-approved target release pins.

**Steps:** Inspect current Git state and managed surface; preserve unrelated work. Authenticate
the target release, and independently authenticate the installed release when needed for
drift comparison. Follow the verified target [framework-update](../skills/framework-update/SKILL.md),
not stale installed instructions. Review exact replacements, structural migrations, renamed or
retired skills and project-owned content. Check generated starter parity when the target ships
its renderer; use only the authenticated standalone output. Verify scope, payload, version, provenance and client
discovery. Review the staged diff and record evidence before committing under authority.

**Example request:** "Update this managed project to the owner-pinned stable release. Preserve
project content and unrelated work, identify local drift, and report what cannot be migrated safely."

**Exit and evidence:** Intended managed files match the target; project-owned information survives;
recorded version and runtime inventory agree and actual client discovery is checked when relevant.
The update report identifies the next step for the existing objective; it does not start a new
objective or orchestration run.

**Alternate path:** Reject downgrade, invalid pins, unknown base drift, ambiguous ownership and
dirty update-surface conflicts. Do not silently overwrite. Embedded is the supported default.
External/Hybrid and compatible cross-release CLI preparation remain experimental; isolated
candidate creation is not promotion, and structural migration still uses reviewed procedures.
See [runtime placement](security-runtime-guide.md#experimental-runtime-placement-not-an-automatic-migration).

## UJ-08 Add a skill

**Actor and entry:** A developer needs a particular workflow in an already managed project.

**Steps:** Identify the need in the [skill catalog](../skills/README.md). Authenticate the recorded
release (or explicitly upgrade through UJ-07). Follow the [add-a-skill procedure](../skills/framework-update/SKILL.md#add-a-skill-to-a-managed-project).
Check exact destinations and ownership, install the entire verified directory in both client
roots, verify its payload and update the managed inventory only after verification.

**Exit and evidence:** The selected skill is recorded, complete and discoverable in the relevant
client; unrelated and third-party skills remain unchanged. Installing it does not automatically
authorize its runtime or require worker accounts.

**Alternate path:** A conflicting name or missing authenticated release blocks installation until
resolved. If the task is possible without a new skill, continue UJ-04 instead.

## UJ-09 Consolidate documentation

**Actor and entry:** The owner has overlapping, stale or fragmented project documents.

**Steps:** Inventory sources and classify ownership, active versus historical material and
conflicts. Choose canonical target documents using the [documentation guide](documentation-guide.md).
Map each unique requirement, decision, test result and unresolved issue to a destination.
Reconcile duplicates without erasing contradictory evidence; retire only fully mapped redundant
active sources. Verify coverage, identifiers, links, status and diff. Use
[documentation-migration](../skills/documentation-migration/SKILL.md) when installed.

**Exit and evidence:** The mapping demonstrates preservation of unique information; active
documents have a clear owning location and historical evidence remains accessible. Documentation
checks do not require application builds or model launches unless project policy specifically
requires them.

**Alternate path:** Unresolved conflicts remain explicit; do not invent resolution or delete a
source that has unmapped information. Split a large migration into coherent increments.

## UJ-10 Diagnose a problem

**Actor and entry:** A developer observes missing instructions, inconsistent version/skills,
failed build, stalled dispatch or unexpected application behavior.

**Steps:** Record the symptom, observed revision, client/runtime and relevant error. Inspect the
owning requirement or operation contract and distinguish application, installation, environment
and permissions. For a managed installation, optionally use trusted `clarity status`,
`clarity doctor` and `clarity verify --source REPO` with the authenticated release. For agent
execution inspect the relevant run evidence and owner state. Use
[systematic-debugging](../skills/systematic-debugging/SKILL.md) for root-cause analysis.

**Exit and evidence:** A reproducible failure or explicitly bounded uncertainty is recorded
with the next safe diagnostic or fix. Status and doctor are advisory; a successful exit does
not prove a healthy or authenticated installation.

**Alternate path:** Use UJ-11 for missing runtime copies; UJ-07 for version migration; UJ-04 for
application defects. Do not loosen permissions or repeat a writing operation blindly to make a
diagnostic pass. See [common CLI](security-runtime-guide.md#common-cli).

## UJ-11 Restore or recover

**Actor and entry:** A developer has a missing or damaged managed runtime, interrupted update
or interrupted execution, with access to the project baseline and applicable trusted sources.

**Steps:** Stop overlapping work and preserve current files, logs, owner records and Git state.
Identify the recorded release, runtime placement and actual failure. Authenticate the exact
source. For missing local copies, use the trusted `clarity restore --source REPO` only within
its supported restoration scope; verify after restoration. For differing existing content,
reconcile drift rather than overwrite. Recover interrupted execution under the actual owner
and applicable state/lock contract; review partial effects before selecting a new route.

**Exit and evidence:** The recovered payload matches the authenticated source and client
discovery is confirmed when relevant, or the remaining blocker and preserved recovery point
are documented. No automatic deletion, publication or inferred permission change.

**Alternate path:** If trust, baseline or ownership cannot be established, stop the affected
operation. A structural upgrade uses UJ-07; a stale mission needs owner reconciliation.
See [runtime recovery and CLI](security-runtime-guide.md#common-cli) and
[execution failure and ownership](workflow-execution-guide.md#failure-and-ownership).

## UJ-12 Publish and handover

**Actor and entry:** The owner or authorized developer wants another collaborator or agent to
retrieve a coherent increment or sanitized evidence.

**Steps:** Identify the exact repository, ref, publication scope, applicable local checks,
identity/signing and disclosure rules. Record source revision, individual check outcomes and
limitations, review intended changes and sanitize evidence. Commit coherently and publish only
to the authorized target. Observe the remote revision and distinguish local commits, remote
source, evidence publication and integration. The receiving party uses UJ-05, verifies the
retrieved revision and acknowledges blockers or completion.

**Exit and evidence:** Exact published source and evidence are confirmed; the receiving party
can identify the remaining work. Protected integration is a separate owner decision. No
successful push is treated as release or acceptance.

**Alternate path:** No mandate means local work only; divergence or failed publication preserves
both sides. A remote-only reviewer cannot infer local retrieval or final acknowledgment.
See [synchronization contract](workflow-execution-guide.md#development-synchronization-and-continuity).

## UJ-13 Release a version

**Actor and entry:** The product/release owner explicitly authorizes a release candidate after
applicable acceptance. For Clarity itself, use its maintainer policy, not consumer bootstrap.

**Steps:** Identify the exact candidate and release criteria, review scope and unresolved
findings, run all applicable local checks and real-client/actual-product acceptance, preserve
revision-bound evidence and obtain required independent review. Resolve or explicitly hold any
required gate. For Clarity, follow the [maintainer release strategy](../AGENTS.md#release-strategy):
consistent version markers, dated changelog, protected integration and authorized signed tag.
Hosted verification is optional only after local verification and explicit authorization under
the current maintainer policy. No automated release or signing-key enrollment is implied.

**Exit and evidence:** Approved release artifacts and provenance are verified against the
published revision/tag; release status and remaining limitations are accurately recorded.
Consumers obtain trust pins through the owner-approved channel.

**Alternate path:** Failed, skipped or unavailable required checks, missing signing capability
or missing approval mean hold. Keep the candidate unreleased, preserve evidence and identify
the exact blocker.

## Local acceptance

The [user-journey acceptance matrix](acceptance/user-journeys/README.md) defines the local checks
for these journeys. A written journey is not evidence that it works. Keep acceptance evidence
separate from this navigation guide.
