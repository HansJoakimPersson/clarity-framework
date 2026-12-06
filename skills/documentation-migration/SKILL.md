---
name: documentation-migration
description: Migrate and consolidate an existing documentation set into Clarity while preserving content, identifiers, decisions, status and evidence; retire superseded active documents after reconciliation.
---

# Documentation Migration

Use the current authorized session. Direct execution is sufficient for a small consolidation;
use Planned execution for a large migration. Do not start aimux, dispatch, Mission Runner,
application builds, host tests or resource supervisors solely to migrate documentation. If an
actual required operation needs a control, retain it. Select a separate reviewer only when
required or materially valuable. Do not fabricate facts, approval, test results or product scope.

## 1. Inventory and baseline

Record the starting Git revision, branch, dirty/untracked paths and document scope. Preserve
unrelated changes and project ownership. Inventory all active documentation, root README,
checklists, backlogs, architecture and test/verification documents, and referenced historical
sources. Include generated documentation, portal/navigation and local links. Read archive only
when historical evidence is required. Distinguish source, generated view, current rule, decision,
historical evidence, duplicate, external reference and project-owned content.

Create a project-owned migration map and work journal. For every source record path, section or
stable item, kind, current/historical status, unique IDs, canonical target/section, disposition,
evidence reference and verification status. Include source revision; do not assume tracked files
are the entire source set. Split large sources into independently checkable units.

## 2. Map and reconcile

Map content by ownership, not filename: vision/scope to 01, requirements to 02, stories/backlog
to 02-user-stories when justified, architecture and ADRs to 03, data/API to 04, deployment to 05,
verification to 06, operations to 07, change/technical debt to 08, visual conventions to 09,
compact orientation and cross-cutting agent rules to 00. Preserve project language and canonical
name mappings. Keep README/navigation as views, not competing sources of truth.

Preserve exact requirement, story, use-case, ADR and action IDs, priorities, statuses,
acceptance criteria, negative results, blockers, dates, source revisions, evidence paths and
context. Do not infer completion, approval, MoSCoW or coverage where the source does not establish
it. Merge duplicate statements only after comparing meaning. Record unresolved contradictions
with both source references and leave a decision open; do not choose a product change by accident.
Keep project-specific rules in their owning documents rather than editing managed AGENTS/skills.

## 3. Migrate and verify each unit

Copy all unique material to its owning document, keeping appropriate level of detail. Preserve
evidence in place or archive it with stable links and revision context. A summary is not a substitute
for a backlog row, acceptance criterion or test result. Update the migration map as each source
unit is transferred. Maintain a complete, resumable plan and continue without routine approval.

For each mapped source verify target existence, coverage, ID sets and counts, status fidelity,
decision history, evidence references, local link targets and navigation. Compare source text/IDs
to target; check that a generated view links to the authoritative location. Use bounded local
document checks and Git diff/check; do not run unrelated application or host tests for content
changes. Record unrun required tests as unverified, not passed. A changed product claim needs
its own evidence; documentation migration does not establish application readiness.

## 4. Retire and consolidate

Only after a source's unique units are mapped and verified, remove its redundant active copy or
archive historical evidence. Keep unresolved sources active or explicitly listed until reconciled.
Do not archive every replaced source by default: Git history retains prior versions, while material
historical evidence must remain accessible. Do not delete untracked/user-owned material or rewrite
history without appropriate authorization. Update inbound links, README, generated navigation,
portal configuration and references to retired documents; verify no broken local link is introduced.
Preserve separate generated artifacts when their generator/source contract requires them.

## 5. Closeout

Compare the final inventory against the baseline. Every source unit has a verified disposition
(migrated, merged, archived, retained with reason, or unresolved). Report exact counts and
unresolved items. Do not declare complete with an unmapped unique item, conflicting decision,
lost evidence, required verification missing, or redundant active source without a reason.
Check canonical files, IDs, statuses, evidence links, references to retired paths, diff and scope.
Report the actual checks and results; commit coherent authorized work according to project policy.
No release, push or merge is implied by a documentation migration.
