# Skills – reusable workflows for Claude Code and Codex

This directory contains ready-made skills to copy into a project when a workflow is needed.

A declared Clarity-managed skill **belongs to the framework and must not be edited in the project**. It is replaced
wholesale when the project updates to a new framework release. Only Clarity skill names listed in
`00-ai-context.md` are managed; local and third-party skills are never touched. Project-specific
workflow differences belong in `docs/00-ai-context.md`. See the ownership table in the framework
`README.md`.

## What is a skill?

A skill is a named workflow in the Agent Skills format that Claude Code and Codex can invoke. It
answers a different question from the other Clarity documents:

| Document | Answers |
| --- | --- |
| `docs/00-ai-context.md` | What is the project? |
| `AGENTS.md` | How must the agent always work here? |
| `.agents/skills/*/SKILL.md` / `.claude/skills/*/SKILL.md` | How is this specific workflow run? |

`AGENTS.md` applies to every task. A skill applies only when invoked.

## Available skills

| Directory | Use when… |
| --- | --- |
| `clarity-bootstrap/` | A new or unmanaged project needs the smallest relevant document set, stack starter, and skills for both clients |
| `project-driver/` | Outcome-driven increments with Direct, Planned, Orchestrated or Persistent execution |
| `plan-driven-build/` | A selected Orchestrated increment benefits from separate workers/reviewers; requires a supported worker invocation (`codex` today; direct or aimux) |
| `documentation-migration/` | Consolidate existing documentation with complete content/evidence mapping, retirement and verification; no agent runtime required |
| `framework-update/` | A project on an older framework version must be upgraded without losing completed work |
| `verification-before-completion/` | Any task, story, build, or checklist item is about to be reported done |
| `systematic-debugging/` | A bug, test failure, crash, or unexpected behavior needs investigating before a fix is proposed |
| `requesting-code-review/` | A change is ready for another reviewer, before merging or asking for approval |
| `receiving-code-review/` | Review feedback has come back and needs a response |
| `finishing-a-development-branch/` | A branch is believed done, or its work has landed and needs closing out |

These workflow skills are invoked by name. `project-driver/` manages successive outcomes and can
run without worker dispatch. Only Orchestrated/Persistent execution requires `plan-driven-build/`;
only Persistent execution uses the external Mission Runner. `documentation-migration/` is a
self-contained content workflow. Select execution before configuring optional runtime. Existing
authority and operation-specific verification remain applicable in every form.

The five discipline skills (`verification-before-completion/` through
`finishing-a-development-branch/`) are single-file, self-contained, and apply to any task an agent
performs in the project — not only work started through one of the three named workflows. They also
expose small integration contracts for `plan-driven-build`: debugging classifies failures,
verification validates completion claims, review skills handle review boundaries, and branch-finish
handles closeout. Install whichever ones fit the project; the contracts are optional outside that
workflow and do not make the skills depend on one another.

`RENAMES` in this directory lists every skill name the framework has replaced, one
`old-name new-name since-version` line each. `framework-update` reads it so that a project managing
a skill under its old name is carried to the new one — both runtime directories, the `skills:` line
in the AI Context, and references in active documents — instead of being left with a retired copy
beside an uninstalled successor. Record a rename in that file in the same commit. A removed name without a successor is retired;
apply the updater's content-preservation checks before removal.

Adding a framework skill to a project that is already managed is a documented `framework-update`
path ("Add a skill to a managed project"): copy the whole directory from the recorded release into
both runtime roots, list it under `skills:`, and run `verify-managed-runtime.sh`. Configure runtime
values only for the selected execution form.

Unrelated changes in project code, build files, tests, or application configuration do not need to
be committed first. `framework-update` protects its own write surface and proposes a separate
commit using an explicit path list.

The `framework-update/scripts/metadata.sh` helper reads the existing AI Context fields and validates
inventory syntax and version headers. CLI, inspection, placement and upgrade use the same reader;
it is part of the complete managed update payload, not a new project metadata file or trust source.

## How to use a skill

Use [UJ-08 Add a skill](../framework/user-journeys.md#uj-08-add-a-skill) for the user-facing
installation journey. The authenticated update procedure remains authoritative for exact steps.

For a new project, use authenticated [clarity-bootstrap](clarity-bootstrap/SKILL.md) to choose
the minimal setup. For an existing managed project, use the [add-a-skill procedure](framework-update/SKILL.md#add-a-skill-to-a-managed-project)
against the independently authenticated recorded release. Check both runtime destinations before
copying: an occupied name, including an ignored directory, is an ownership question, not permission
to overwrite. Install the entire verified directory in both roots and record its name only after
the payload verifies. See [authenticated distribution](../framework/security-runtime-guide.md#authenticated-distribution).

Invoke an installed skill by name, e.g. `$documentation-migration` in Codex or
`/documentation-migration` in Claude Code. For normal single-session tasks, no worker setup is needed.
Read [setup.md](plan-driven-build/setup.md) only when dispatch is actually selected; a configured
client and effective permissions are required for that runtime. Project deviations belong in
`docs/00-ai-context.md`; leave managed copies unchanged.

### What the files in `project-driver/` do

| File | Role |
| --- | --- |
| `SKILL.md` | Outer delivery loop and Mission Mandate contract |
| `scripts/mission-control.sh` | Persists mission state, continuation checkpoints, deadlines, and human-gate tokens |
| `scripts/mission-runner.sh` | External lifecycle loop that chains disposable Codex tasks until persistent mission state reaches a real stop |
| `scripts/authority.sh` | Resolves actions as Delegated, Orchestrator Escalation, or Reserved HUMAN_GATE |
| `prompts/mission-cycle.txt` | Bounded instruction for one disposable Codex project-driver work cycle; its final answer never controls mission completion |
| `prompts/mission-completion-audit.txt` | Fresh independent audit that either confirms the whole Mission Mandate or reopens it for more work |
| `tests/authority-test.sh` | Regression test for policy/default authority classification |
| `scripts/select-workflow.sh` | Optional advisory routing from assessed task/availability/control facts; no client or runtime probes |
| `tests/select-workflow-test.sh` | Scenario regression for routing, optional recovery and required controls |
| `tests/mission-control-test.sh` | Regression test that successful increments continue and only Reserved actions create human gates |
| `tests/mission-runner-test.sh` | Regression test for multi-cycle continuation, stagnation bounds, retryable cycle failures, and Reserved gate stops |

### What the files in `plan-driven-build/` do

| File | Role |
| --- | --- |
| `SKILL.md` | The procedure: the steps, the reading budget, and the choice between the short and the full path. The only file the orchestrator reads on every run |
| `reference.md` | Situational reference read one section at a time: shell rules, failure classes, profile pools, budget stop, timed-out build, plan gap, usage limit, and the reasons behind the rules |
| `prompts/*.txt` | Instructions for dispatched agents, kept outside the orchestrator's context: plan, review, revise, build, and verification |
| `dispatch.sh` | Dispatch entry point; sets sandbox/approval, pins execution policy, starts supervised background jobs, and records native usage |
| `background-supervisor.sh` | Owns a background worker, writes health heartbeats, detects no-progress and wall-clock timeouts, terminates the process tree, and always produces a classified completion sentinel |
| `dispatch-health.sh` | Reads sentinel/health state mechanically as finished, healthy, stale, or lost without tailing the worker log |
| `context-pack.sh` | Compiles exact plan references into the frozen bounded document context used by review/build/verification |
| `dispatch-tail.sh` | Prints the last events of a dispatch's JSONL stream as one bounded line each, so reading progress does not cost the orchestrator its context |
| `evidence.sh` | Runs one orchestrator-owned command (a baseline, a browser check, the project gate) and appends a bounded, commit-stamped entry to the evidence file the verifier reads |
| `project-health.sh` | Reports, without blocking: AI Context size, stale plans, old uncommitted work, a cloud-synced or space-containing path, missing or different copies of declared managed skills (not authenticated release verification), and plans that deliver no requirement |
| `usage.awk` | Extracts token usage from a Codex event stream, including a run that died on its budget before reporting a completed turn |
| `tests/dispatch-test.sh` | Regression test for profile resolution, CLI flag ordering, telemetry, sentinels, silent hangs, hard wall timeouts, and watchdog recovery |
| `tests/context-pack-test.sh` | Regression test for heading extraction, byte ceilings, and cold-context rejection |
| `tests/tools-test.sh` | Regression test for usage extraction, the event tail, evidence recording and timeouts, and the project-health notes |
| `plan-template.md` | The plan template, identical to `templates/plan.md` |
| `journal-template.md` | The run journal template and handover state |
| `setup.md` | One-time setup for profiles, permissions, and gitignore |
| `settings.example.json` | Claude Code permissions example |

Skills are versioned in the project repository like all other documentation. Use `git check-ignore --no-index`
to ensure broad `.claude/` or `.agents/` rules do not exclude the managed copies while local
settings, credentials, and caches remain ignored.

The `prompts/` directories are internal resources for their scripts. They are unrelated to Codex's
deprecated `~/.codex/prompts/` and Claude Code's older `.claude/commands/`; both clients use the
shared `SKILL.md` frontend.

## Writing or auditing a skill

A `SKILL.md` needs YAML frontmatter with exactly two required fields:

- `name` — letters, numbers, and hyphens only, matching the directory name.
- `description` — third person, starting with "Use when…", stating only the triggering
  situation. Never summarize the skill's steps here: an agent that reads a summarized workflow in
  the description tends to follow that summary instead of opening the file, which defeats a skill
  whose actual procedure differs in any detail from its one-line gloss.

Prefer a single self-contained `SKILL.md` (the five discipline skills above are all this shape).
Reach for extra files only for a heavy reference the body would drown in, or a reusable script or
template — `plan-driven-build/` is the example already in this directory. Keep the body scoped to
what an agent must do differently because of this skill; move anything else to the guide or template
that already owns it.

There is no fixed length requirement — a discipline reminder loaded on every relevant task earns
its brevity, while a multi-step, infrequently-invoked orchestration procedure like
`plan-driven-build/` earns the precision that comes with being explicit. Favor tables and short
guardrail lists over prose narrative and flowcharts; a workflow's real decision points are almost
always better shown as a table (see `plan-driven-build/`'s Gate profiles) than as a diagram.

## Precedence

Within mandatory Reserved floors, applicable required checks and native controls:

1. An authorized explicit user instruction in the session
2. The project's `docs/` — its decisions, conventions, and deviations
3. The project's framework-owned `AGENTS.md` — stack defaults where `docs/` is silent
4. The skill's `SKILL.md` — workflow procedure, not a grant of authority

`CLAUDE.md` is absent from this order deliberately: it contains only `@AGENTS.md` and carries no
rules of its own. Resolve conflicts within the existing authority model; do not bypass required controls or edit
managed copies. See [instruction ownership](../framework/workflow-execution-guide.md#instruction-ownership-and-precedence).

---

*Clarity Framework v4.8.0*
