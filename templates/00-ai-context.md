# AI Context Document

## [Product name]

> **Purpose:** A compact project overview for a new AI session or team member.
> **Length:** Everything above `## AI workflow` is one page, about 100 lines. The AI workflow
> section is a runtime contract and is not counted; the whole file stays under 16 KB. Brevity is a
> quality, not a deficiency.
> **Update when:** The phase changes, an ADR is added, an NFR changes, or technical debt changes.

| | |
| --- | --- |
| **Last updated** | YYYY-MM-DD |
| **Framework version** | Clarity Framework v4.8.0 |
| **Project phase** | Initiation / Requirements / Design / Implementation / Operations |

---

## What is this?

[2–3 sentences: what the product does, which problem it solves, and for whom. An AI should gain immediate understanding without additional context.]

---

## Technical stack

| Component | Technology | Version |
| --- | --- | --- |
| Backend | [e.g. Spring Boot] | [X.X] |
| Frontend | [e.g. React] | [X.X] |
| Database | [e.g. PostgreSQL] | [X.X] |
| Hosting | [e.g. Hetzner VPS / AWS] | — |
| CI/CD | [e.g. GitHub Actions] | — |

---

## Architecture at a glance

[3–5 sentences about the architecture pattern, key components, and their responsibilities. Enough for an AI to make local design decisions consistent with the whole.]

---

## Key NFRs

| NFR | Requirement |
| --- | --- |
| Performance | [e.g. Response time < 300 ms, p95] |
| Availability | [e.g. 99.5% uptime] |
| Scalability | [e.g. Handle 10x data growth without redesign] |
| [Other critical NFR] | [Concrete requirement] |

---

## Current status

> A snapshot, not a log. When an FR ships, its record moves to `08-change-management.md` §3
> (release history); this section states only what is active now. A project observed carrying every
> delivered FR here in reverse-chronological order for two weeks — the section had grown past 60% of
> the document before it was pruned.

**Work in progress:** [What is active now, e.g. “Implementing FR-005 through FR-009”]
**Latest release:** [Version and date, or “Not released”]
**Next milestone:** [e.g. “MVP release v0.1 – target YYYY-MM-DD”]

---

## Open questions and decisions

[List unresolved architectural or product questions. This helps the AI distinguish real Escalation
decisions from ordinary Delegated assumptions.]

- [ ] [Open question 1]
- [ ] [Open question 2]

---

## Known technical debt

| ID | Description | Impact |
| --- | --- | --- |
| TD-001 | [Short description] | High / Medium / Low |

---

## Important boundaries

[What has deliberately been excluded from the product. Prevents the AI from suggesting solutions outside scope.]

- [Out-of-scope 1]
- [Out-of-scope 2]

---

## Project conventions

Record the authorized Git identity or account and any project-specific commit-signing requirements
here when they differ from the configured defaults. AI-assisted commits follow `AGENTS.md`.

> Rules specific to this project that override the framework-owned `AGENTS.md`. This is the home for
> conventions with no other numbered document: everything architectural belongs in `03-sad.md`,
> operational commands in `07-runbook.md`, test rules in `06-test-documentation.md`, and visual rules
> in `09-visual-profile.md`. Never put project rules in `CLAUDE.md`; it contains only `@AGENTS.md`.
>
> Keep this list short. A convention that needs a paragraph of justification is a decision, and
> decisions belong in an ADR in `03-sad.md` §6.

| Convention | Reason |
| --- | --- |
| [e.g. Use the project's package manager wrapper, never the global binary] | [Why it matters here] |
| [e.g. Never modify `legacy/`; it is replaced by FR-0XX] | [Why it matters here] |

---

## AI workflow

Keep project authority and managed-skill ownership even without multiple agents. Select the
lightest sufficient execution form before runtime setup: Direct / Planned / Orchestrated /
Persistent. A continuation instruction or plan does not require a runner. Record required versus
optional execution controls; if an optional mechanism fails, use a simpler authorized route.
Never bypass actual operation controls or required independent verification.

The profile table and dispatch budgets apply only to selected dispatch execution. Omit or mark
not configured when unused; do not fabricate values or block ordinary work on missing runtime.

> **The profile pool column is the level-to-profile binding** that `plan-driven-build` reads at
> step 0. Name the project's real aimux profiles here. A profile selects the CLI, authentication and
> paying subscription and may carry a default model, but it is not a role. Any profile may fill any
> level, one profile may fill several, and a pool (comma-separated, priority order) spreads load
> across interchangeable subscriptions. Switching which CLI or subscription runs a level is
> `aimux profile update <name> --cli <cli>` plus an edit to this column — never a skill edit.
> Implementation is stricter: its Model and Rollout budget columns are mandatory execution policy,
> so borrowing another profile changes who pays without changing what model may write code.

| Level | Agent / profile pool | Model | Rollout budget | Sandbox + approval | Responsibility |
| --- | --- | --- | --- | --- | --- |
| Orchestrator | [e.g. Claude Code or Codex] | — | — | [e.g. allowlist in `.claude/settings.json` or a Codex orchestrator profile] | Sequences the workflow, exercises Delegated authority, resolves Escalations internally, and presents only Reserved human gates. An active project-driver mission persists continuation across increments and resumed sessions. Does not read the codebase or diff itself in Orchestrated execution. |
| Reasoning | [e.g. pool `codework1,codework2` — aimux profile names] | [optional; empty uses profile default] | [optional] | `read-only` + approval `never` | Writes the plan to `docs/plans/` and verifies the diff against it. Does not build or approve its own work. Uses a different profile pool from the Orchestrator. |
| Review *(optional)* | [e.g. reuse Reasoning's pool, or its own] | [optional; empty uses profile default] | [optional] | `read-only` + approval `never` | Reviews the plan cold against the code, from a different prompt file than Reasoning's. Does not need a different profile — the prompt is what separates it. |
| Implementation | [e.g. pool `codework3,codework4` — aimux profile names] | [required exact model, e.g. `gpt-5.6-luna`] | [required positive token ceiling sized to the plan, e.g. `300000`; see `plan-driven-build` `setup.md`, "Sizing the rollout budget"] | `workspace-write` + approval `never` | Builds the approved plan. Model and budget remain fixed when another profile pays. May resolve local reversible implementation gaps but must escalate boundary changes. |

> Sandbox and approval are independent settings. If only the sandbox is set, approval remains at its
> default and an unattended run may stop to ask. Always set both.

**Skill paths:** Clarity skills used by both clients are installed as identical copies under
`.agents/skills/<name>/` for Codex and `.claude/skills/<name>/` for Claude Code. Claude invokes
`/<name>`; Codex invokes `$<name>` or selects the skill through `/skills`. Internal `prompts/`
directories are resources for the skill's scripts, not client custom-prompt directories.

**Clarity-managed setup:** written by `clarity-bootstrap` and refreshed by `framework-update`. The
framework version and date are not repeated here — they live in this document's header table, and a
second copy would only drift from it.

```text
agents-starter: [starter name without .md, or none]
skills: [comma-separated Clarity-managed skill names]
skill-paths: .agents/skills, .claude/skills
```

The `skills:` line is the ownership boundary `framework-update` reads: those names are replaced
wholesale on update, and every other skill in the runtime roots is left untouched. A skill missing
from this list is treated as project- or third-party-owned, so adding a Clarity skill later means
adding it here too.

**Build environment:** [None, or path such as `.agents/build-env.sh`. State the required local
runtime/toolchain versions and the project-owned verification that fails on the wrong one, e.g. Maven
Enforcer, package-manager `engines`, `go.mod`, or CI image. State any workspace-local dependency
cache path used by sandboxed builds, e.g. `.m2/repository`.]

**Plans:** `docs/plans/YYYY-MM-DD-short-name.md` (template: framework `templates/plan.md`). Publish
only under the synchronization mandate below; a cloud agent that cannot read the authorized shared
state cannot be assumed to have the plan. Delete it when the change is merged.

**Run journal:** `docs/plans/YYYY-MM-DD-short-name.run.md` – workflow state outside the orchestrator's
context: completed step, next action, and report locations. Commit it with the plan. It enables
another session or CLI to take over an interrupted run. Raw output in `docs/plans/.runs/` is local
and gitignored.

**Orchestrator budget:** [What the orchestrator may read per round, e.g. “plan + review ≤ 40 lines +
verification ≤ DoD + 10 lines”. If it reads the codebase or diff, cost separation is illusory.]

**Context-pack budget:** [default `65536` bytes total; whole-file references default to at most
`24576` bytes. Larger material must be cited by exact Markdown heading. `docs/archive/` is cold
context and is never packed automatically.]

**Parallelism:** [default `max-workflows: 2`; only dependency-independent increments with disjoint
write surfaces may share a wave. Prefer sequential execution when synchronization or shared-contract
work would erase the latency benefit.]

**Dispatch watchdog:** [default heartbeat `30s`; stall timeout `1800s`; wall timeout `7200s`;
maximum clean self-heal restarts `1`. A timed-out project-driver increment is retried only from a
fresh orchestrator-owned worktree created from the same baseline.]

**Mission Runner:** [unused unless Persistent execution is selected. For Persistent execution use
`--ensure-running`, a verified launcher, profile `cli:codex` by default, maximum cycles `100`,
no-progress cycles `2`, retryable outer restarts `1`. Preserve exclusive ownership and the
runner-only completion request / independent audit / finalization sequence. No automatic
sandbox widening or takeover. Direct/Planned completion is verified against the plan, not runner state.]

**Default gate profile:** [semi-automatic (default) / interactive / unattended — supervision/reporting
level for standalone `plan-driven-build`. During an active project-driver mission, the mission mandate
takes precedence: Delegated work continues and only Reserved actions may create a human gate.]

**Delegated authority:** [e.g. decompose approved requirements, local architecture-consistent design,
tests, dependency-neutral refactors, commits, temporary branches/worktrees, merge worktrees back to
the task branch, push to a named task branch]

These are action classifications, not a standing publication mandate. See the owner-maintained
synchronization scope below before publishing source, evidence, or issue updates.

**Escalate when:** [e.g. project scope materially changes; a new paid/external dependency is needed;
architecture, security/privacy, cost, or externally visible behavior has materially different
reasonable alternatives]

**Reserved for a human:** [e.g. production release/deployment, destructive data migration, credential
or permission changes, deletion of production data, push/merge to protected main]

**Development synchronization (owner-maintained; default not authorized):**
`status: not-authorized | authorized | revoked`; `VCS/repository/destination: [exact target or none]`;
`commit scope: [coherent local increments or none]`; `source refs: [exact refs]`;
`evidence: [location or none]`; `issue updates: [none or exact tracker,
objective and allowed updates]`; `publish checks: [required checks and whether incomplete results are allowed]`;
`identity/signing: [project policy]`; `owner decision: [provenance and date]`. Only an explicit
owner decision may authorize or amend this record. State scope and any superseded decision; later
decisions replace only overlapping scope. Revocation is effective immediately within its scope.
`git.push.task-branch` being Delegated does not itself grant publication authority.

The block below is the machine-readable approval policy consumed by
`project-driver/scripts/authority.sh`. Keep one action per line. Project entries can override
non-Reserved defaults; built-in Reserved actions and impacts cannot be lowered. `Escalation`
routes to the orchestrator, not directly to the human.

<!-- clarity-authority:start -->
mode=autonomous
human_gate=reserved-only
unknown_reversible=delegated
unknown_external=escalation
# delegate=project-specific.action
# escalate=project-specific.material-choice
# reserve=project-specific.irreversible-action
<!-- clarity-authority:end -->

Use the framework's action names where one fits. Mandatory Reserved classification:
`production.deploy`, `production.release`,
`production-data.delete`, `migration.destructive`, `credential.*`, `permission.*`,
`economic.commitment`, `git.push.protected-main`, `git.merge.protected-main`,
`mission.material-intent-change`. Escalation by default: `architecture.material-change`,
`product-scope.material-change`, `dependency.new-external-service`, `dependency.new-paid-service`,
`public-api.breaking-change`, `security-boundary.change`, `externally-visible-behavior.change`.
Delegated by default: `code.*`, `tests.*`, `docs.*`, `plan.*`, `debug.*`, `ci.fix`, `git.commit`,
`git.worktree.*`, `git.branch.local`, `git.merge.internal`, `git.push.task-branch`,
`dependency.update-existing`, `dependency.add-free-local`, `migration.create-reversible`,
`network.dependency-resolution`.

This block guides what an agent may decide; it is not an authenticated approval or sandbox.
Native client permissions and isolation must enforce the effective boundary. Never relax them
based on this block or a gate file. Record any owner-approved exceptions separately.

> Uncertainty alone is not a reason to ask. Use repository evidence, project intent, conventions, and
> the least-consequential reversible option for Delegated decisions; record the assumption and
> continue. A user-facing approval question during an active mission requires an issued
> `HUMAN_GATE` token; worker Escalations are resolved by the orchestrator first.

---

## Where is more context?

> The **Canonical name** column is how agent starters, skills, and `framework-update` refer to a
> document. When the project names a file differently (another language, another convention), write
> the project's path in **Document** and leave the canonical name as it is. Delete rows for
> documents the project does not have.

| Question | Document | Canonical name |
| --- | --- | --- |
| Why is it being built? | `docs/01-vision-scope.md` | `01-vision-scope.md` |
| What is being built? | `docs/02-requirements.md` | `02-requirements.md` |
| What should it look like? (if UI) | `docs/09-visual-profile.md` | `09-visual-profile.md` |
| How is it built? | `docs/03-sad.md` | `03-sad.md` |
| Data model and API? | `docs/04-data-model-api.md` | `04-data-model-api.md` |
| How is it deployed? | `docs/05-deployment-view.md` | `05-deployment-view.md` |
| How is it tested? | `docs/06-test-documentation.md` | `06-test-documentation.md` |
| How is it operated? | `docs/07-runbook.md` | `07-runbook.md` |
| What changed, and when? | `docs/08-change-management.md` | `08-change-management.md` |
| What is being built now? | `docs/plans/` (when the plan-driven workflow is used) | — |
| Historical/superseded material? | `docs/archive/` — explicit lookup only; never normal session context | — |

---

*Clarity Framework v4.8.0 – AI Context Document*
