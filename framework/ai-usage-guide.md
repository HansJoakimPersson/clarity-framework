# AI Usage Guide

## Clarity Framework – governed agent execution

AI agents are a first-class execution layer in Clarity Framework. They are optional for simple work,
but when used they operate under documented intent, explicit permissions, verification, and human
accountability. Agents are expected to exercise delegated authority rather than turn reversible
implementation choices into user approval prompts.

## 1. Principles

**Authority follows consequence, not category.** Agents may make reversible decisions inside the
project's documented intent, constraints, architecture, security policy, and risk tolerance. Human
approval is reserved for decisions that materially change intent, create significant external or
irreversible consequences, or cross a boundary the project explicitly reserves.

Clarity uses three decision classes:

| Class | Agent behavior | Typical examples |
| --- | --- | --- |
| **Delegated** | Decide, act, record, and continue | Local design choices, file/class structure, tests, commits, temporary branches/worktrees, internal integration, bounded replanning inside documented intent |
| **Escalation** | Route to the orchestrator for resolution; do not ask the human directly | Material scope change, significant architecture trade-off, new external dependency or cost, security/privacy trade-off, incompatible product behavior choices |
| **Reserved** | Cross the approval firewall only with explicit human authorization | Destructive/irreversible operations, production publication, credential/permission changes, destructive data migrations, economic commitments, material mission changes, other boundaries named by the project |

Uncertainty alone is not an escalation condition. Resolve ordinary ambiguity from repository evidence,
documented intent, established conventions, and the least-consequential reversible choice; record the
assumption and continue.

**Documents are the agent's memory.** Separate sessions do not share memory. The project documents
are the context that lets a new agent understand the product and continue safely.

**Garbage in, garbage out.** Vague vision, requirements, and architecture documents produce vague
agent output. The quality of an agent's contribution depends directly on the quality of its context.

**Generation is not validation.** Agents are good at producing drafts and code quickly. They cannot
decide whether a draft reflects the user's reality. Human stakeholders, real users, and rendered
product behavior remain the source of truth.

### Commit provenance and signing

Every AI-assisted commit must use the authorized human Git author and committer identity, not an
AI or bot identity. Do not silently change Git configuration, impersonate another contributor, or
obtain private signing keys. If the authorized identity cannot be used, report the limitation
before publishing. Retain the project's normal subject format and add a separate Git trailer:

```text
AI-assisted: ChatGPT (GPT-6.2)
```

Name the actual AI client and exact model when known; omit the model when unavailable. For multiple
material AI contributions, repeat the trailer with each distinct known client/model. Do not infer
a model from a product name, and do not use AI `Co-authored-by` trailers by default. Apply this to
code, documentation, tests, generated changes, framework updates, and AI-assisted merge commits.
An AI-assisted commit can be signed: attribution is independent of cryptographic verification.
Use the authorized configured signing mechanism when available; unsigned commits are acceptable
unless repository policy requires signing. Official release tags must be signed by an authorized
release owner unless the project explicitly approves an exception. Never weaken a signing gate,
claim an unsigned object is signed, or rewrite published history without explicit authorization.
After pushing, verify the remote commit identity, trailer, signature status and branch target;
report any unavailable verification rather than guessing.

## 2. Agent roles by phase

| Phase | Document | Primary agent role | Limitation |
| --- | --- | --- | --- |
| Initiation | Vision & Scope | Ask clarifying questions and structure the vision | Cannot know business context that was not provided |
| Requirements | Requirements Documentation | Draft stories, acceptance criteria, and missing NFRs | Cannot prioritize business trade-offs |
| Design | SAD | Suggest patterns, draft ADRs, and challenge decisions | Cannot know team skills, budget, or hidden dependencies |
| Design | Visual Profile | Structure tokens, calculate contrast, and suggest scales | Cannot make brand decisions |
| Design | Data Model & API | Generate schemas, API structures, and OpenAPI drafts | Cannot choose the correct domain model without domain knowledge |
| Deployment | Deployment View | Draft pipelines, containers, and infrastructure diagrams | Cannot verify the target environment directly |
| Implementation | — | Write code from the approved documents and plan | Context-free code tends to drift from architecture |
| Testing | Test Documentation | Generate test cases and test code | Cannot discover unknown edge cases reliably |
| Operations | Runbook | Troubleshoot from symptoms and logs | Cannot observe the live system without supplied evidence |

## 3. AI Context Document

`templates/00-ai-context.md` is a compact project overview intended for the start of a new session.
Keep the project overview — everything above its `## AI workflow` section — to one page; the
workflow section is a runtime contract and is not counted, and the filled file stays under 16 KiB.
The unfilled framework template has a separate 12 KiB regression ceiling, leaving room for project
content. Keep project fields and required policy locally available; omit unused dispatch configuration.
`plan-driven-build/project-health.sh` reports when either limit is passed. Update it when Vision & Scope changes, an ADR is approved, an NFR changes, the
project phase changes, or technical debt is added or removed.

It is also useful as onboarding material for a human team member. It should state the current status,
architecture, key NFRs, boundaries, open decisions, and the project's runtime contract.

## 4. Practical workflows

### Solo developer with agents

For one bounded task, start with `00-ai-context.md`, state the outcome, and let the agent execute
Delegated work through verification. Human review is required when the authority contract reserves
it or when the result crosses a material impact boundary; it is not a mandatory checkpoint after
every reversible step.

For a project-level request, `project-driver` can organize the outcome into verified increments
without any additional client. Choose Direct, Planned, Orchestrated or Persistent before runtime
configuration; see [Proportional execution](workflow-execution-guide.md). A continuation instruction
sets the outcome, not the topology. Use a persistent Mission Mandate only for selected Persistent
execution. Resolve Escalations internally; Reserved actions retain their authorization boundary.

### Team using agents

The team remains the source of product intent and accountability. Delegated implementation decisions
may still be made by agents within the documented authority contract; team review and approval belong
at the material boundaries the team reserves. One named owner keeps `00-ai-context.md` current.

### Project without agents

The core framework works without agents. The AI Context Document and this guide may be omitted when
no agent will participate in the project.

## 5. The four-level runtime contract

The following four roles apply to Orchestrated execution; they are not prerequisites for Direct,
Planned or runner-owned increments executed in the current session:

| Level | Responsibility | Must not |
| --- | --- | --- |
| **Orchestrator** | Sequences work, keeps context small, persists Mission Mandates, exercises delegated authority, resolves Escalations, and presents only Reserved human gates | Read the entire codebase or diff itself; write production code |
| **Reasoning** | Reads deep context and produces a plan, material escalations, assumptions, or pass/fail evidence | Change documented project intent or cross an authority boundary |
| **Review** *(optional)* | Reviews the plan cold against the code before implementation | Write the plan it reviews |
| **Implementation** | Builds the approved plan in full and reports verification | Change Goal/Included/Excluded, requirements, or architectural boundaries; may resolve local reversible plan gaps |

The same model or account may serve multiple roles through separate bounded invocations, but
role contracts and decision boundaries still apply. Independent review needs a fresh invocation
and a distinct review contract; it does not require another subscription. A direct worker pool is
sufficient unless the project requires subscription separation. Profiles distribute cost; they
are not evidence of independence or security isolation.

## 6. Context and budget boundaries

The orchestrator's context is the scarce resource. Keep these ceilings per round:

| Artifact | Ceiling |
| --- | --- |
| `00-ai-context.md` | Once; one page of overview plus the workflow contract, under 16 KB |
| Plan | Once, after planning |
| Review report | 40 lines |
| Build log | Last 30 lines, only on failure |
| Verification report | One line per DoD condition plus 10 deviation lines |
| Run journal | About 30 lines when resuming |

The orchestrator must not read the full codebase, source files, full diff, prompts, or full build log.
Where possible, dispatch commands should enforce the limits and permissions should deny accidental
diff reads.

These ceilings are **orchestrator reading budgets**, not dispatched-agent context budgets or
execution budgets. Clarity therefore controls three independent resources:

| Budget | Controls | Default mechanism |
| --- | --- | --- |
| **Output/read budget** | What the orchestrator consumes from reports | line ceilings |
| **Context budget** | Project-document input available to dispatched agents | frozen context pack, 64 KiB default; whole-file refs ≤ 24 KiB |
| **Execution budget** | Model work performed during a mutating dispatch | pinned model + rollout-token ceiling |

Planning may inspect the project to discover the smallest necessary context. Review, implementation,
and verification then receive the same frozen context pack compiled from exact `path#heading`
references in the plan. They do not independently rescan `docs/`. Material under `docs/archive/`
is cold history and is never included automatically.

Documentation also has a temperature. Hot documents describe current truth; warm material is
task-specific and read only by exact reference; cold superseded/completed history lives under
`docs/archive/`. Git remains the complete history. Keeping obsolete detail in every active document
turns each parallel workflow into another copy of the same context cost.

Mutating Implementation dispatches pin an exact model and positive rollout-token ceiling before they
start. Profile selection chooses the paying subscription; execution policy chooses the model and
maximum consumption.

## 7. State, handovers, and permissions

Workflow state belongs in files, not in the orchestrator's memory. Use
`docs/plans/YYYY-MM-DD-short-name.run.md`, update it after every step, and commit it with the plan.
Store raw dispatch output in `docs/plans/.runs/`, which should be gitignored.

Long-running mutating dispatches are supervised rather than merely backgrounded. The worker CLI
runs as a child of `background-supervisor.sh`, which writes an atomic `.health` heartbeat and a
terminal `.exit` sentinel. Observable log/event growth is tracked separately from the heartbeat,
so the heartbeat cannot make a stalled job look productive. By default, 30 minutes without
observable progress becomes `timeout.stalled`; two hours total becomes `timeout.wall`. Both exit
with code 124 and a classified ledger record. `dispatch-health.sh` lets the orchestrator distinguish
finished, healthy, stale-supervisor, and lost-supervisor states without tailing an unbounded log.

When the harness provides task notifications it tracks the supervisor, not the raw worker. A hung
worker therefore still yields a supervisor completion notification when the watchdog ceiling is
reached. In a plain CLI environment the orchestrator uses a bounded health loop. Silence is never
treated as proof that work is progressing.

Project-driven writing increments use an orchestrator-owned worktree even when execution is
sequential. That worktree is the recovery boundary: a timed-out implementation is tainted, removed,
and may be restarted once by default from the same pre-dispatch baseline with the same committed
plan, frozen context pack, pinned model, and rollout budget. The restart count is persisted under the
run directory so a resumed orchestrator cannot forget that the recovery budget was consumed. A
second timeout becomes a blocker; the outer mission may continue independent ready work instead of
silently waiting on the wedged increment.

Human gates belong on **Reserved impact boundaries**, not implementation mechanics. Commits,
temporary branches/worktrees, merges back from an orchestrator-created worktree, bounded replanning
inside documented intent, and other reversible internal transitions are Delegated by default.
Escalation is an orchestrator routing class, not a human-approval synonym. During an active mission,
a user-facing question is valid only after `project-driver/scripts/mission-control.sh authorize`
issues a `HUMAN_GATE` token for a Reserved action.

A plan derived from the documented project-intent baseline does not require a separate scope approval merely
because the orchestrator decomposed the project into another increment.

### Development synchronization and continuity

Authorization, work, verification, publication, integration and release are separate decisions.
Clarity's Delegated / Escalation / Reserved classes still classify each operation. The project
contract separately records its development, execution, publication, integration and release
mandates; authority in one domain never grants another. In particular, `git.push.task-branch`
being Delegated means a push is eligible for delegated handling, not that publication is authorized
or required.

Use the owner-maintained **Development synchronization** record in `docs/00-ai-context.md` when a
project needs standing authorization. Default is `not-authorized`. It identifies the exact
repository/remote, allowed source refs, evidence destination, optional issue/objective, required
pre-publication checks, treatment of incomplete results, Git identity/signing policy, and owner
decision provenance. An agent may draft a proposed record but cannot make it authorized. A current
explicit owner instruction authorizes only its stated operation; record it before relying on it
across sessions. A later explicit owner decision supersedes only the overlapping scope it names;
unrelated restrictions (including protected branches, release, credentials and evidence disclosure)
remain. Record
amendment or revocation in the same canonical record. Revocation takes effect immediately for future
publication in scope. A remote's presence, credentials, prior pushes, skill, plan or chat history is
not a mandate. Projects with no remote or no mandate continue local work normally.

At a coherent implementation increment, material refactor or documentation migration, material
verification result, substantive blocker, handover, or planned session end:

1. Run checks required for the proposed publication by project policy. Record blocked, failed,
   partial and unrun checks accurately; a failed optional or unrelated check does not revoke a
   separate publication mandate. Never publish affected sensitive or prohibited content.
2. Update the canonical project status and durable run record. Commit coherent changes using the
   configured owner identity and signing/provenance rules. Inspect the staged paths and diff.
3. If a valid owner mandate covers the exact repository and ref, safely fast-forward/push source
   and sanitized evidence to the authorized destination, then verify the remote revision. Update
   the configured objective record only when its identity and update authority are explicit.
4. Report local implementation, local commit, source publication, evidence publication and each
   verification/acceptance state separately. Continue remaining authorized work after the checkpoint.

No fixed file count or timer defines an increment. Do not publish every edit. Ordinary Git is a
valid implementation; adapters remain optional. No periodic polling, background publication or
mandatory hooks are required. A refused, failed or unavailable push preserves local commits and
evidence, reports the exact blocker, and does not imply publication. On divergence, preserve both
histories and report both revisions; do not reset, discard or force-push. A blocked runner, test or
native operation does not block unrelated authorized Git/evidence work. Required verification
still blocks the claim it governs and any project policy that explicitly conditions publication.

For resumed work, inspect the active objective and mandate, local branch/status and unpublished
commits, configured remote branch/revision, latest evidence, blockers and live overlapping owners
before changing shared files. Reconcile differences first. A committed run journal is a handover
record; raw logs and agent state remain local unless deliberately sanitized. During handover,
workers retain their assigned write surfaces and do not publish shared overlapping changes.

Evidence may be kept with a plan/run journal or in a project-chosen evidence location/branch. Each
published record should include what is known: project/objective, tested commit or dirty-source
digest, framework version/provenance, run ID/time, platform/runtime/dependency, scope/configuration,
individual outcomes and counts, artifact hashes, blockers/limitations, and provenance (`observed`,
`owner-supplied`, or `reconstructed`). Preserve original historical results; correct metadata as a
separate annotation. Never invent a revision mapping or execution. Exclude credentials, keys,
tokens, personal/research data, private application data, raw diagnostics/environment dumps,
unnecessary local paths, and unsanitized visual artifacts. A private repository is not an exemption.

An initial adoption inventories tracked and relevant untracked changes, local and remote refs,
commits, evidence and restrictions; inspects before staging; separates coherent commits; records
incomplete verification; and establishes a shared baseline only for explicitly authorized targets.
This is a migration of the existing AI Context and run-record practice, not a second governance
document. A Clarity update must not confer publication authority on an existing project. Direct,
Planned, Orchestrated and Persistent execution all use this contract; none requires Mission Runner.

### Mission Mandate and continuation

For Persistent project-driven work, continuation state is explicit runtime data under
`docs/plans/.runs/project-driver-mission/`. `mission-control.sh` persists the goal, continuation
mode, optional deadline, and open human gates. Every completed increment, recovery step, or resumed
session reaches a checkpoint: `CONTINUE` obligates the orchestrator to select the next ready work;
`COMPLETE`, `STOP_DEADLINE`, `STOP_BLOCKED`, or an already-issued `HUMAN_GATE` are the only
normal terminal decisions. There is no `ASK_TO_CONTINUE` transition.

For selected Persistent execution, `mission-runner.sh` owns the executable lifecycle. The initial
interactive invocation persists the mission and calls `--ensure-running` after verifying that the
launcher is supported. Existing live ownership is preserved. Direct and Planned work use the
current session and durable plan/evidence instead. Optional runtime failure may change the route,
not the authorization boundary or a required independent review.

The runner repeatedly launches fresh Codex `exec` tasks and ignores their final wording when
deciding what happens next. Persistent Mission Mandate state is authoritative: `active` launches another execution cycle. A work cycle's completion request is provisional until that process exits successfully; Mission Runner then promotes it to `completion-pending`, which launches a separate fresh
`prompts/mission-completion-audit.txt` cycle. The execution cycle that proposes completion cannot
confirm itself. Only an independent audit may recommend completion after checking the original mission goal,
remaining in-scope requirements/stories, repository state, and required verification. Its result is provisional until the audit process exits cleanly; Mission Runner then applies that recorded result for the same cycle using a runner-only finalize transition. A non-zero audit exit leaves the mission `completion-pending`, never
`completed`. Reserved human gates, deadline/blocker state, bounded cycle failure, or bounded
repeated no-progress may also stop the runner. This deliberately keeps individual Codex tasks small and replaceable while
the Clarity mission may span many tasks and many hours.

Runner state also lives under the mission runtime directory. It persists cycle count, consecutive
no-progress count, retry budget, last exit, and lifecycle status so a restarted runner cannot forget
its safety limits. Only one cooperating runner may own a mission at a time. An existing incomplete,
stale or otherwise unresolved lock blocks startup; inspect the prior runner and worker state before
owner-authorized recovery. Never infer safe takeover from a missing PID. An unresolved
dispatch outcome retains the runner marker. The controller serializes cooperating writes,
including gate decisions, and blocks mission replacement under existing runner ownership.
A gate resolution additionally retains a permanent claim; interrupted claims require explicit
reconciliation rather than a second resolution.
Do not delete unresolved controller/runner locks without inspecting actual process state.

`authority.sh` consumes the machine-readable `clarity-authority` block in `00-ai-context.md`.
Unknown reversible local actions default to Delegated; unknown externally consequential actions
default to Orchestrator Escalation. Production, irreversible, credential/permission, and economic
impacts are Reserved. Project policy may override non-Reserved named action classifications,
but cannot lower the built-in Reserved action or impact floor. This is workflow classification,
not authentication or an OS security boundary; native platform controls still apply. A malformed
or repeated authority block returns configuration error (2) for non-Reserved actions rather than
falling back to delegation; mandatory Reserved floors still take precedence. See the
[Native agent security guide](security-runtime-guide.md) for platform responsibilities.

For governed execution, use a bounded preflight before dispatch, classify failures by cause, and
retry only explicitly retryable conditions. Verify the effective model for parent and child agents;
the requested model is not sufficient evidence by itself. Background dispatches apply the same
model-evidence check before their completion sentinel can report success. Keep a compact attempt ledger beside the
raw output, and stop on non-retryable environment, routing, verification, budget, or repository
safety failures. For Codex, `dispatch.sh` runs `exec --json` and records native
`turn.completed.usage` fields — input, cached input, cache-write input, output, and reasoning output
tokens — so optimization is based on measured usage rather than assumed cost. The executable
contract and flags live in `skills/plan-driven-build/reference.md` and its `dispatch.sh`;
`SKILL.md` holds only the steps.

Discipline skills are modular policy modules. `plan-driven-build` invokes them conditionally at
failure, verification, review, and closeout boundaries through their documented integration
contracts; they are not additional always-on phases.

## 8. aimux profiles

Moving token usage away from an interactive session requires separate subscriptions or accounts, not
merely separate processes. If [aimux](https://github.com/Digital-Threads/aimux) is installed, it
multiplexes multiple subscriptions within the same LLM provider and unifies each into a **profile**:
one object carrying the CLI, the model, the authentication, and the token allowance. A profile is
not an agent persona.

A level may be bound to a **pool** of interchangeable profiles rather than a single one — an
ordered, comma-separated list in the runtime contract, tried in priority order. A pool spreads load
across subscriptions; it does not give a level an identity. For Implementation, a profile's stored
model is never authoritative: the runtime contract supplies the exact model and rollout budget for
every build, so moving to another subscription cannot silently move the build to another model.
Name profiles after the subscriptions
they are, never after the level they happen to fill, or the profile becomes unusable for any other
level. `plan-driven-build`'s `dispatch.sh` resolves the CLI from the profile's `cli` field in
`~/.aimux/config.yaml` at dispatch time, so switching a level's tool is `aimux profile update` and
never a skill edit.

If a run reaches a subscription or token limit, an aimux handoff may continue it under another
profile. The handoff summary is lossy; the committed run journal is the authoritative handover
artifact.

For a parallel project wave, lease distinct interchangeable profiles to concurrent workers before
launch rather than letting both independently choose the first pool member. Release the lease when
the worker reaches a terminal state. Profile availability is a capacity constraint, never a reason
to create extra parallel work.

## 9. Plan-driven build

`skills/plan-driven-build/` implements the bounded inner execution model for Claude Code and Codex.
It dispatches planning, review, implementation, and verification via the supported Codex adapter,
directly or through optional aimux profiles, and preserves state in a run journal. During an active project-driver mission, Escalations return to the
outer orchestrator and only Reserved actions may become human gates. The plan is a transient work
order, not an archive of project documentation. Decisions worth keeping move into the SAD, requirements, change-management,
or other permanent project documents before the plan is deleted.

**Scope one plan as one mergeable increment.** The plan is the unit of verification and internal
integration: a whole diff is checked against its Definition of Done in a single bounded pass, and
that increment is committed and integrated as one. Human approval is required only when that
integration crosses a Reserved boundary after the authority firewall issues a human gate. Scope it to the smallest change that can merge without
leaving the product broken or half-migrated — usually one user story, and more than one only when
they cannot merge separately.

### Parallel increments

Parallelize across **independent increments**, not inside one plan. Planning, review, build, and
verification have real causal dependencies and normally stay sequential within an increment.

The default project-driver wave is at most two workflows. Run two only when their dependency and
write surfaces are independent and they do not both change an order-sensitive shared contract such
as migrations, dependency manifests, global configuration, or a public schema. Workers run in
separate worktrees from the same baseline and do not synchronize with each other. Their verified
commits are integrated serially, with verification after each merge and after the combined wave.

Shared coordination documents use a single-writer rule during a wave. Workers return bounded
documentation deltas; the orchestrator applies those deltas once after integration. If workers would
need to exchange evolving context, run the work sequentially instead. Parallelism should reduce wall
clock time, not manufacture synchronization tokens.

A milestone-sized plan fails quietly rather than loudly. It cannot state concrete steps within the
plan's line budget, so the steps become vague to fit; verification then compares a milestone-sized
diff against a Definition of Done it cannot cover, and reports conditions as met without real
evidence. The milestone belongs in the story map's release slices and in Change Management, and a
sequence of plans delivers it. At the other end, a change too small to justify separate planning, review, implementation, and
verification does not need this workflow at all — orchestration overhead would cost more than the
change.

Between those two sits the **short path**: plan, build, evidence, verification, with no cold
critique and no revision round. It applies only when the plan that came back is small (at most 3
steps and 5 files), touches no requirement, ADR, schema, public interface, security boundary,
dependency line, or parsing of outside input, and every verification row is a command that is
green on the baseline. The critique is what is dropped, never the evidence, and a short-path run
that needs a second build round returns to the full path. The conditions are deliberately
mechanical so that choosing the path is a Delegated decision rather than a judgment call.

## 10. Continuous improvement of governed execution

Experience from repeated framework runs should improve the execution layer itself. Treat recurring
environment failures, unbounded retries, unexpected model routing, opaque run histories, and
duplicate background-job polling as framework risks rather than isolated agent mistakes. The
framework maintainer may keep a local, unversioned implementation backlog for these improvements;
project documentation should contain only the resulting stable execution rules.

---

*Clarity Framework v4.8.0 – AI Usage Guide*
