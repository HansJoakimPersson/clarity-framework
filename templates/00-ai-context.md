# AI Context Document

## [Product name]

> **Purpose:** Compact onboarding and current project contract.
> **Length:** About 100 lines before `## AI workflow`; entire filled document at most 16 KiB.
> **Update when:** Intent, phase, ADRs, NFRs, boundaries or debt change.

| | |
| --- | --- |
| **Last updated** | YYYY-MM-DD |
| **Framework version** | Clarity Framework v4.8.0 |
| **Framework source** | tag=[stable tag]; tag-object=[full SHA]; commit=[full SHA]; signer=[primary fingerprint] |
| **Project phase** | Initiation / Requirements / Design / Implementation / Operations |

---

## What is this?

[Product, problem and users in 2–3 sentences.]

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

[Architecture pattern, components and responsibilities in 3–5 sentences.]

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

> Snapshot, not log. Move delivered work to `08-change-management.md` §3; keep only active status here.
> For continuation, identify the next unmet acceptance criterion and the next concrete action in
> Work in progress / Next milestone. Link existing plan or evidence; do not duplicate it.

**Work in progress:** [What is active now, e.g. “Implementing FR-005 through FR-009”]
**Latest release:** [Version and date, or “Not released”]
**Next milestone:** [e.g. “MVP release v0.1 – target YYYY-MM-DD”]

---

## Open questions and decisions

[Unresolved material product or architecture decisions.]

- [ ] [Open question 1]
- [ ] [Open question 2]

---

## Known technical debt

| ID | Description | Impact |
| --- | --- | --- |
| TD-001 | [Short description] | High / Medium / Low |

---

## Important boundaries

[Explicit exclusions and boundaries.]

- [Out-of-scope 1]
- [Out-of-scope 2]

---

## Project conventions

Record authorized Git identity/signing exceptions here. Project decisions override stack defaults,
not mandatory Reserved floors, required checks or native controls. Keep conventions short;
ADRs: 03, operations: 07, tests: 06, visual rules: 09. Never edit managed instructions or add
rules to `CLAUDE.md`.

| Convention | Reason |
| --- | --- |
| [e.g. Use the project's package manager wrapper, never the global binary] | [Why it matters here] |
| [e.g. Never modify `legacy/`; it is replaced by FR-0XX] | [Why it matters here] |

---

## AI workflow

Choose Direct / Planned / Orchestrated / Persistent before setup. A plan or continuation
request does not require dispatch. On optional failure, reconcile effects and live ownership
before a simpler authorized route; required controls/review remain binding.

Configure the following table and budgets only for selected dispatch; otherwise mark not
configured. Pools are ordered `cli:codex` or aimux profiles. Implementation model and budget
remain fixed across fallback. Use separate subscriptions when project policy requires it.

| Level | Agent / profile pool | Model | Rollout budget | Sandbox + approval | Responsibility |
| --- | --- | --- | --- | --- | --- |
| Orchestrator | [client/profile] | — | — | [effective sandbox and approval] | Sequences, resolves Escalations, records evidence and routes Reserved gates. In Orchestrated mode, reads bounded reports rather than writing code. |
| Reasoning | [worker pool] | [optional] | [optional] | `read-only` + approval `never` | Plans and verifies; does not implement. |
| Review *(optional)* | [worker pool] | [optional] | [optional] | `read-only` + approval `never` | Fresh invocation critiques plan; distinct review contract. |
| Implementation | [worker pool] | [required exact model] | [required positive rollout ceiling] | `workspace-write` + approval `never` | Implements approved scope; resolves reversible gaps, escalates boundary changes. |

Set sandbox and approval separately. Do not waive effective-permission checks.
**Skill paths:** identical managed copies in `.agents/skills/<name>/` and
`.claude/skills/<name>/`; invoke with `$<name>` in Codex or `/<name>` in Claude Code.
Skill `prompts/` are internal resources.

**Clarity-managed setup:** maintained by bootstrap/update; version is in the header.

```text
agents-starter: [starter name without .md, or none]
skills: [comma-separated Clarity-managed skill names, or leave empty for none]
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
```

Only `skills:` names are framework-owned; preserve others. Record managed installations.

**Build environment:** [None, or environment file, toolchain versions, verification command
and local dependency cache.]

**Plans:** `docs/plans/YYYY-MM-DD-short-name.md`; publish only under the mandate below.
Remove on integration only after preserving durable decisions/evidence and within cleanup authority.

**Run journal:** `docs/plans/YYYY-MM-DD-short-name.run.md`; record completed step, next action
and evidence locations. Commit with the plan. Raw output in `docs/plans/.runs/` stays local/ignored.
On resume, reconcile local/observed remote revisions, exact evidence, mandate and live ownership;
optional `clarity resume` is advisory, never an authorization.

**Orchestrator budget:** [Bounded plan, review and verification report limits; dispatch only.]

**Context-pack budget:** [Default 65536 bytes total, 24576 per whole file; larger references
by exact heading. Never pack `docs/archive/` automatically.]

**Parallelism:** [Default max-workflows: 2; only independent increments with disjoint writes.]

**Dispatch watchdog:** [Default heartbeat 30s, stall 1800s, wall 7200s, clean restart limit 1.
Retry timed-out writing work only from a fresh isolated worktree at the same baseline.]

**Mission Runner:** [Persistent only; verified launcher, `--ensure-running`, optional override
of profile/cycle/stagnation/retry limits. Exclusive ownership and independent completion audit.]

**Default gate profile:** [semi-automatic / interactive / unattended; active mission authority
wins over routine pauses.]

**Delegated authority:** [Project-specific reversible decisions, routine implementation,
tests, documentation, commits and internal integration.]

**Escalate when:** [Material scope, architecture, security, cost or behavior decisions.]
Resolve within the orchestrator first.

**Reserved for a human:** [Project-specific additions to the mandatory Reserved floor below.]

**Development synchronization (owner-maintained; default not authorized):**
`status: not-authorized | authorized | revoked`; `VCS/repository/destination: [exact target or none]`;
`commit scope: [coherent local increments or none]`; `source refs: [exact refs]`;
`evidence: [location or none]`; `issue updates: [none or exact tracker,
objective and allowed updates]`; `publish checks: [required checks and whether incomplete results are allowed]`;
`identity/signing: [project policy]`; `owner decision: [provenance and date]`. Only an explicit
owner decision may authorize or amend this record. State scope and any superseded decision; later
decisions replace only overlapping scope. Revocation is effective immediately within its scope.
`git.push.task-branch` being Delegated does not itself grant publication authority.

Machine-readable policy for `project-driver/scripts/authority.sh`: one action per line.
Project entries may override non-Reserved defaults, never the Reserved floor.

<!-- clarity-authority:start -->
mode=autonomous
human_gate=reserved-only
unknown_reversible=delegated
unknown_external=escalation
# delegate=project-specific.action
# escalate=project-specific.material-choice
# reserve=project-specific.irreversible-action
<!-- clarity-authority:end -->

Use `authority.sh` when installed for exact action names/defaults; never infer permission from its result.
Mandatory Reserved impacts: production, irreversible, credential, permission or economic.
Reserved actions:
`production.deploy`, `production.release`,
`production-data.delete`, `migration.destructive`, `credential.*`, `permission.*`,
`economic.commitment`, `git.push.protected-main`, `git.merge.protected-main`,
`mission.material-intent-change`. Escalation by default: `architecture.material-change`,
`product-scope.material-change`, `dependency.new-external-service`, `dependency.new-paid-service`,
`public-api.breaking-change`, `security-boundary.change`, `externally-visible-behavior.change`.
Delegated defaults cover reversible code/tests/docs/planning/debugging, CI fixes, internal Git,
existing/free-local dependencies, reversible migrations and dependency resolution.

Classification is not approval or a sandbox. Native controls bind; resolve reversible uncertainty
from evidence. Active missions require an issued `HUMAN_GATE` for Reserved approval questions.
Publication requires its own mandate; record owner-approved exceptions separately.

---

## Where is more context?

> Keep canonical names unchanged; put actual project paths in **Document**.
> Remove rows for absent documents.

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
