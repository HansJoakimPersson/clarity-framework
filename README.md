# Clarity Framework

> A methodology-agnostic documentation framework for software development. It scales from a
> personal side project to a team of 20. AI agents are a first-class execution layer governed by
> documented decisions, verification gates, and human accountability.

**Version:** 4.8.0 · Unreleased development candidate · [CHANGELOG](./framework/CHANGELOG.md)

Release status is authoritative in the changelog and signed tags; a version marker alone is not
a published release. [Maintainer quick start and local handover](framework/development.md).
[Current local development plan and measurable goals](framework/local-development-plan.md).

## Three core principles

- **Just enough documentation** – every document must add value, not bureaucracy.
- **Documentation as code** – version documents in Git, review them with changes, and keep them near implementation.
- **Clarity over completeness** – a clear partial document is better than an unclear complete one.

## Getting started

You do not need agent orchestration to use Clarity. Start with your project and the outcome you want.
Start with the [user journey map](framework/user-journeys.md) for the full lifecycle, or the
[practical quick start](framework/getting-started.md) for new projects, adoption and daily work.

| Your situation | Start here |
| --- | --- |
| Documentation without AI | Use the relevant [templates](templates/) and the [documentation guide](framework/documentation-guide.md). No agent setup or runtime. |
| New or unmanaged project using AI | Authenticate a stable release, then invoke [clarity-bootstrap](skills/clarity-bootstrap/SKILL.md) with your product objective. |
| Existing Clarity project | [Continue development](framework/user-journeys.md#uj-04-everyday-development) or [resume a session](framework/user-journeys.md#uj-05-resume-or-switch-agent). Upgrade only when needed via [UJ-07](framework/user-journeys.md#uj-07-update-framework). |
| Existing documents that need consolidation | Use [documentation-migration](skills/documentation-migration/SKILL.md) when installed; no worker dispatch required. |
| Ordinary development | Ask your agent to implement the outcome. Use Direct or Planned execution in the current session. |

### Install once, then work normally

1. Choose an owner-approved **signed stable release**, not this unreleased branch. Establish the
   trust root and exact release pins using the [authenticated distribution instructions](framework/security-runtime-guide.md#authenticated-distribution).
2. In a new or unmanaged Git project, copy the verified bootstrap skill to both client-specific
   locations, after checking ownership and destination paths. In Codex invoke `$clarity-bootstrap`;
   in Claude Code invoke `/clarity-bootstrap`. The skill selects the documents, starter and
   workflows from project needs; it does not generate application code.
3. Review the resulting project documents and the proposed scope of work. Keep Embedded placement
   (tracked skill copies) as the default. Do not configure worker pools or grant new permissions
   merely to install the framework.

An existing managed project uses the target release's authenticated update procedure instead of
bootstrap. Authenticate the previous release separately when needed to distinguish local edits
from framework changes. See the [security guide](framework/security-runtime-guide.md#authenticated-distribution).

### Work on an outcome, not a workflow

| Need | Execution form | Extra setup |
| --- | --- | --- |
| Review or a bounded change | Direct | None |
| Multiple related changes in one session | Planned | None |
| Separate workers or independent reviewers add value | Orchestrated | Supported dispatcher, client and applicable controls |
| Work must continue across sessions/processes | Persistent | Supported dispatcher and Mission Runner |

Choose the lightest sufficient form. A plan or a request to continue does not imply Persistent
execution. Required independence, security controls and acceptance checks still apply.

For example, after installation ask your agent: "Read the project context and implement the
next agreed increment. Verify the affected behavior, preserve existing work and record the
remaining blockers." For multi-session work, keep the objective, progress and evidence in the
repository. Publication needs a separate scoped owner mandate; protected integration and release
are separate decisions.

### Everyday operations

| Need | Where to go |
| --- | --- |
| Update project requirements or technical decisions | The owning document in `docs/` |
| Resume development | Existing project objective, plan, Git history and evidence |
| Add a workflow | [Skill catalog](skills/README.md); install only what is needed from the authenticated recorded release |
| Diagnose or recover installed skills | [Diagnose](framework/user-journeys.md#uj-10-diagnose-a-problem) or [restore safely](framework/user-journeys.md#uj-11-restore-or-recover) |
| Upgrade the framework | Authenticated `framework-update` procedure; no general automatic CLI upgrade |
| Develop Clarity itself | [Maintainer development and handover](framework/development.md) |

The experimental CLI is optional. It is not required for bootstrap, ordinary tasks or documentation.
No new services, worker accounts or local-only deployment are prerequisites for normal use.

## Project structure

```text
my-project/
├── docs/
│   ├── 00-ai-context.md
│   ├── 01-vision-scope.md
│   ├── 02-requirements.md
│   ├── archive/                     # Cold history; explicit lookup only, never normal agent context
│   └── plans/
├── .agents/skills/                 # Codex copies of selected Clarity skills
├── .claude/skills/                 # Claude Code copies of selected Clarity skills
├── AGENTS.md                       # Unedited framework-owned stack starter
├── CLAUDE.md                       # Exactly one line: @AGENTS.md
└── …
```

Framework-owned files may be replaced during authorized updates after ownership and content checks.
Project-owned documents preserve their content while their structure is lifted to the current template.

## Ownership

The following ownership rules are normative for a configured project; reconcile pre-existing content before adopting a path:
`framework-update` reads it to decide what it may replace.

| Path | Owner | Contains |
| --- | --- | --- |
| `CLAUDE.md` | Framework | The single line `@AGENTS.md`, and nothing else — ever |
| `AGENTS.md` | Framework | How an agent works in this stack; replaced wholesale on update |
| `.agents/skills/<name>/`, `.claude/skills/<name>/` | Framework, **per name** | Copies of Clarity skills, replaced after content-preservation checks. Ownership is name-scoped: only the names on the `skills:` line of `docs/00-ai-context.md` are Clarity's. A skill with any other name is project- or third-party-owned and is never touched |
| `docs/` | Project | Everything about this project: decisions, conventions, and deviations |

**Skill ownership is name-scoped, never wildcard-scoped.** An update replaces the two directories
belonging to each managed name and nothing else — not `.claude/` broadly, not every skill it finds.
That is what makes it safe to keep your own skills beside Clarity's.

**Common CLI (experimental).** Run `bash /path/to/trusted-clarity/framework/scripts/clarity.sh help`
from a consumer repository. Status and doctor are read-only/advisory; verify authenticates the
recorded skill payload, restore materializes missing copies, placement previews or stages, and
update prepares a restricted isolated candidate. See the [security guide](framework/security-runtime-guide.md#common-cli).
Use the authenticated skills for initialization and structural upgrades. Embedded remains the default.

**Runtime placement.** Embedded remains the default. Experimental local-only/hybrid materialization
is described in the [security guide](framework/security-runtime-guide.md#experimental-runtime-placement-not-an-automatic-migration);
it is not an automatic installation or upgrade mode. The experimental same-release helper
previews and stages placement changes without deleting runtime files, and restores a recorded
profile after a fresh checkout. A separate experimental cross-release preparation command stages
an isolated candidate when active templates are version-compatible; structural migrations still
require the content-preserving update procedure.

**Optional release cache.** Use the separately trusted owner-side source-preparation helper to
reuse authenticated Git bundles across projects, including explicit offline use. Each use
re-authenticates the exact owner pin. See [authenticated distribution](framework/security-runtime-guide.md#authenticated-distribution).

**The target release owns the update procedure.** An installed `framework-update` copy is only the
bootstrap entry point. Once it authenticates the owner-selected stable tag, the target tag's
`skills/framework-update/SKILL.md` and scripts govern the rest of that run. This prevents an older
updater from interpreting a newer release with stale migration rules and makes direct upgrades across
multiple releases deterministic.

**`CLAUDE.md` is a pointer, not a rulebook.** It exists only so Claude Code loads the same
instructions Codex reads directly. It never holds project-specific instructions.

**Everything project-specific lives in `docs/`,** routed to the document that governs it:

| Project-specific content | Document |
| --- | --- |
| Architecture, boundaries, technology choices | `docs/03-sad.md`, where ADRs are written; `docs/08-change-management.md` records which ones were superseded |
| Behavior, acceptance criteria, priorities | `docs/02-requirements.md` |
| Data models and interface contracts | `docs/04-data-model-api.md` |
| Build, environments, delivery | `docs/05-deployment-view.md` |
| Test conventions and Definition of Done | `docs/06-test-documentation.md` |
| Commands, operations, recovery | `docs/07-runbook.md` |
| Visual rules and design tokens | `docs/09-visual-profile.md` |
| Agent orientation, runtime contract, boundaries, and anything without a numbered home | `docs/00-ai-context.md` |

A project never edits a framework-owned file to record its own rules. A convention worth enforcing
is worth documenting where the framework already governs it — that keeps it reviewed, versioned, and
visible to every contributor rather than buried in a side file.

There is no required `docs/.clarity-version` file. The update skill reads version markers already
present in project documents, especially `docs/00-ai-context.md`, and compares them with the stable
release tag.

## Further reading

| Topic | Guide |
| --- | --- |
| Which project documents to use | [Documentation guide](framework/documentation-guide.md) |
| Agent setup and governed execution | [AI usage guide](framework/ai-usage-guide.md) |
| Execution selection, recovery and continuity | [Workflow execution guide](framework/workflow-execution-guide.md) |
| Trust, native controls and distribution | [Security runtime guide](framework/security-runtime-guide.md) |
| Stack-specific instructions | [Agent starters](agents/README.md) |
| Optional workflows and installation | [Skill catalog](skills/README.md) |
| Dispatch-specific setup and recovery | [Setup](skills/plan-driven-build/setup.md), [reference](skills/plan-driven-build/reference.md) |
| Framework maintenance and verification | [Development guide](framework/development.md) |

## Repository structure

- `framework/`: normative guides, maintainer scripts and acceptance evidence.
- `templates/`: project documents and plan template.
- `agents/`: standalone stack-specific AGENTS starters.
- `skills/`: optional workflows, scripts, prompts and tests.
- `AGENTS.md` and `CLAUDE.md`: instructions for developing Clarity itself.

## Documentation flow

```text
00-ai-context          ← Compact project orientation; read at session start.
      ↕
01-vision-scope        ← Start here; establish the project intent baseline.
        ↓
02-requirements        ← Define NFRs before functional requirements.
02-user-stories        ← Optional; split the backlog out when it outgrows 02-requirements.
        ↓
03-sad                 ← Architecture grounded in the NFRs.
        ↓
04-data-model-api      ← Contract-first, before implementation.
        ↓
05-deployment-view     ← CI/CD and infrastructure.
        ↓
06-test-documentation  ← In parallel with implementation.
07-runbook             ← Created for the first staging deployment.
08-change-management   ← Maintained throughout the product lifecycle.
09-visual-profile      ← Established before visual UI implementation when a UI exists.
```

## Visual UX verification

Every meaningful UI change must be inspected in the running product at supported viewport sizes and
interaction states. Record the device/browser, viewport, date, journey, reviewer, and screenshots or
equivalent rendered evidence. Automated browser tests and accessibility scans support but do not
replace human visual inspection.

---

*Clarity Framework v4.8.0*
