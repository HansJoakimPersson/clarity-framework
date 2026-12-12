# Clarity Framework

> A methodology-agnostic documentation framework for software development. It scales from a
> personal side project to a team of 20. AI agents are a first-class execution layer governed by
> documented decisions, verification gates, and human accountability.

**Version:** 4.8.0 · [CHANGELOG](./framework/CHANGELOG.md)

Release status is authoritative in the changelog and signed tags; a version marker alone is not
a published release. [Maintainer quick start and local handover](framework/development.md).

## Three core principles

- **Just enough documentation** – every document must add value, not bureaucracy.
- **Documentation as code** – version documents in Git, review them with changes, and keep them near implementation.
- **Clarity over completeness** – a clear partial document is better than an unclear complete one.

## Repository structure

```text
clarity-framework/
│
├── framework/
│   ├── documentation-guide.md       # Main guide for all document types and lifecycle rules
│   ├── ai-usage-guide.md            # Governed agent workflow, synchronization, continuity, safeguards
│   ├── workflow-execution-guide.md  # Proportional execution and synchronization acceptance
│   ├── security-runtime-guide.md    # Native Claude Code / Codex security boundaries
│   ├── PROJECT-INSTRUCTIONS.md      # Custom-instruction template for chat-based projects
│   └── CHANGELOG.md                 # Framework version history and release notes
│
├── templates/
│   ├── 00-ai-context.md             # Compact project context for new AI sessions
│   ├── 01-vision-scope.md           # Product vision, users, goals, boundaries, and risks
│   ├── 02-requirements.md           # NFRs, roles, story map, use cases, and traceability
│   ├── 02-user-stories.md           # Story backlog, split out when it outgrows 02-requirements
│   ├── 03-sad.md                    # System architecture, components, boundaries, and ADRs
│   ├── 04-data-model-api.md         # Domain model, schema, API, security, and compatibility
│   ├── 05-deployment-view.md        # Environments, infrastructure, CI/CD, monitoring, and rollback
│   ├── 06-test-documentation.md     # Test strategy, acceptance evidence, and visual UX verification
│   ├── 07-runbook.md                # Deployment, operations, recovery, and incident response
│   ├── 08-change-management.md      # Releases, superseded decisions, incidents, and technical debt
│   ├── 09-visual-profile.md         # Brand, design tokens, accessibility, and visual verification
│   └── plan.md                      # Transient work order for plan-driven implementation
│
├── agents/                         # Stack-specific AGENTS.md starters
│   ├── README.md                   # Starter selection and integration guidance
│   ├── generic.md                  # Neutral fallback when no stack starter matches
│   ├── java-application.md         # Java and Spring Boot projects
│   ├── ios-springboot.md           # Spring Boot backend with native Swift iOS/iPadOS app
│   ├── electron-desktop.md         # Electron desktop applications
│   ├── zotero-plugin.md            # Zotero desktop plugins
│   ├── macos-swift.md              # Native Swift macOS applications
│   ├── r-shiny.md                  # R/Shiny applications and Plumber APIs
│   ├── vanilla-web-spa.md          # Build-step-free HTML/CSS/JavaScript web applications
│   ├── hugo-static-site.md         # Static websites built with Hugo
│   └── shell-dotfiles.md           # Shell scripts, aliases, and dotfiles
│
├── skills/
│   ├── README.md                   # Skill catalog, ownership, installation, and precedence
│   ├── RENAMES                     # Old skill name → new name, read by framework-update
│   ├── clarity-bootstrap/           # Need-driven setup of a new or unmanaged project
│   │   └── SKILL.md
│   ├── project-driver/               # Outer loop: project intent → successive verified increments
│   │   ├── SKILL.md                 # Mission Mandate and continuation contract
│   │   ├── prompts/                 # One-cycle prompt for disposable Codex orchestrator tasks
│   │   ├── scripts/                 # Authority, persistent mission state, and external Mission Runner
│   │   └── tests/                   # Approval, continuation, and multi-cycle regression tests
│   ├── framework-update/            # Upgrade framework-owned files without losing project content
│   │   ├── SKILL.md
│   │   ├── scripts/                 # Project inspection, update-scope, runtime-verification, and commit-rendering helpers
│   │   └── tests/                   # Regression tests for update safety
│   └── plan-driven-build/           # Governed planning, review, build, verification, and impact gates
│       ├── SKILL.md                 # Orchestrator procedure
│       ├── prompts/                 # Instructions for dispatched agents
│       ├── dispatch.sh              # Bounded supervised dispatch with pinned execution policy
│       ├── background-supervisor.sh # Heartbeat, stall/wall watchdog, process-tree teardown, and completion sentinel
│       ├── dispatch-health.sh        # Mechanical finished/healthy/stale/lost liveness probe
│       ├── context-pack.sh           # Builds the frozen bounded project-document context for a run
│       ├── dispatch-tail.sh          # Bounded, readable tail of a dispatch event stream
│       ├── evidence.sh               # Records orchestrator-run verification and baselines for the verifier
│       ├── project-health.sh         # Non-blocking report on the rules nothing else enforces
│       ├── usage.awk                 # Token usage from a Codex event stream
│       ├── tests/                   # Dispatch, context-pack, and tool regression tests
│       ├── plan-template.md         # Copy of templates/plan.md
│       ├── journal-template.md      # Cross-session workflow state
│       ├── reference.md             # Situational reference: failures, recovery, shell rules
│       ├── setup.md                 # One-time profile, sandbox, and permissions setup
│       └── settings.example.json    # Claude Code permissions example
│
├── AGENTS.md                       # How an agent works in this repository
├── CLAUDE.md                       # Exactly one line: @AGENTS.md
└── README.md                       # This file
```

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

Framework-owned files are replaced wholesale during updates. Project-owned documents preserve their
content while their structure is lifted to the current template.

## Ownership

Every path has exactly one owner, and nothing crosses between them. This table is normative:
`framework-update` reads it to decide what it may replace.

| Path | Owner | Contains |
| --- | --- | --- |
| `CLAUDE.md` | Framework | The single line `@AGENTS.md`, and nothing else — ever |
| `AGENTS.md` | Framework | How an agent works in this stack; replaced wholesale on update |
| `.agents/skills/<name>/`, `.claude/skills/<name>/` | Framework, **per name** | Copies of Clarity skills, replaced wholesale. Ownership is name-scoped: only the names on the `skills:` line of `docs/00-ai-context.md` are Clarity's. A skill with any other name is project- or third-party-owned and is never touched |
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

## Getting started

### New project

First establish trust in the release owner and the exact stable release. Follow the initial
installation procedure in the [native agent security guide](framework/security-runtime-guide.md#authenticated-distribution).
Do not execute bootstrap instructions downloaded from unverified `main`. From an authenticated
release checkout, copy the bootstrap skill into both runtime roots. Then invoke `$clarity-bootstrap`
in Codex or `/clarity-bootstrap` in Claude Code with the owner-supplied release pins available to
the trusted launcher. The skill infers the smallest coherent setup and applies Delegated choices
without inventing product decisions.

Manual setup:

1. Create `/docs` in the project repository.
2. Copy the relevant templates from `/templates/` into `/docs/`.
3. Start with `01-vision-scope.md`.
4. Add `09-visual-profile.md` before visual UI implementation.
5. Add `00-ai-context.md` when an AI agent will work on the project.

### Existing project

Use the authenticated release source and the owner-supplied pins described in the native security
guide. For older installed updaters, authenticate the target and use its verified update procedure
before allowing it to execute any scripts. The updater preserves project-owned content, replaces
framework-owned files, performs unambiguous structural migrations autonomously, stamps active
version markers and creates a dedicated update commit when Delegated. It stops on failed release
verification, ambiguous mapping or another Escalation/Reserved condition.

### Project-driven work

Use `skills/project-driver/` for outcome-driven work. Direct and Planned execution work in the
current session without aimux, dispatch or Mission Runner. Add `plan-driven-build` only when
separate agents add value or Persistent execution is selected. A continuation mandate sets the
outcome, not a mandatory runtime. See [Proportional execution](framework/workflow-execution-guide.md).

For Persistent execution only, establish the supported launcher and hand off to
`mission-runner.sh --ensure-running`. The existing exclusive ownership, bounded cycles, provisional
completion and separate completion-audit cycle remain mandatory in this mode. If an optional
mechanism fails, continue via an authorized simpler form only after checking ownership, preserving
gates and recording the change. Required controls and independent verification cannot be waived.

Use isolated worktrees for dispatched writing increments, concurrent writers and changes requiring
isolation for safe recovery. Sequential Planned execution can use the authorized owning branch.

### Existing documentation migration

Use `skills/documentation-migration/` to inventory sources, map every unique fact/ID/evidence item
to the owning document, reconcile duplicates and conflicts, verify coverage, then retire replaced
active sources or archive historical evidence. No second agent or application test runtime is
required for content-only migration.

### Plan-driven work

For a selected Orchestrated increment, install `skills/plan-driven-build/` in both runtime roots. It uses the
four-level runtime contract, separate aimux profiles where available, bounded reports, a committed run
journal, and impact gates only for Escalation/Reserved decisions. Planning compiles exact document
references into one frozen context pack (64 KiB default) reused by review/build/verification, while
Codex dispatch ledgers capture native token usage. Background implementations are supervised with a
health heartbeat, a no-progress stall ceiling, and a hard wall-clock ceiling; timeout recovery uses
at most one clean-worktree restart by default. Routine commits, temporary branches/worktrees, and
internal integration are Delegated by default.

It requires a supported worker invocation, not necessarily a separate account or CLI installation.
`codex` is the implemented adapter; use explicit `cli:codex` pools or aimux profiles according to
the project's resource policy. Do not edit the managed skill to change profiles.

## Documentation flow

```text
00-ai-context          ← Updated continuously; pasted into a new AI session.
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
