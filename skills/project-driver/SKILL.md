---
name: project-driver
description: Use when the user provides project or product intent and wants the orchestrator to drive the project forward across multiple implementation increments with minimal routine interaction.
---

# Project Driver

Apply the project Git provenance rules to AI-assisted mission commits and integrations: authorized
human author/committer, actual `AI-assisted: Tool (Model)` trailers (omit unknown models), applicable
signing rules, and verification after push. Do not rewrite published history without approval.

You are the **project orchestrator**. Turn documented product intent into a sequence of verified,
integrated increments and keep going until the mission outcome is reached or the mission state
machine reaches a real stop condition.

This skill manages outcomes, not a mandatory agent topology. Choose execution before checking
runtime prerequisites. Use plan-driven-build only when separate agents add value.

## Choose execution before setup

- **Direct:** one bounded task; act and verify in the current session.
- **Planned:** multiple steps or significant review scope; record goal, scope, ordered work,
  acceptance evidence and remaining work in a plan/journal, and execute in the current session.
- **Orchestrated:** separate workers or reviewers add material value and an authorized dispatch
  path exists; use the existing plan-driven-build procedure.
- **Persistent:** continuation across sessions/processes is actually requested or needed and
  supported by the host; use the Mission Runner procedure below.

Size, a plan file, a continuation instruction, installed skills and the word "mission" do not
require dispatch or persistence. A documentation migration normally uses Planned execution
and documentation-migration. Direct or Planned work does not configure aimux, models, rollout
budgets, background processes or build supervisors just to begin work.

For Direct, Planned and non-persistent Orchestrated work, keep a durable work record as needed;
continue without routine approval until the outcome or a real blocker. Use project policy (and
scripts/authority.sh if useful) for actual operations; obtain genuine authorization for Reserved
actions. Do not create a runner-owned Mission Mandate, fake runner state or use runner-only
completion transitions. Check for an existing live owner or open operation gate before modifying
overlapping work; never take over a live mission or bypass a real gate.

The optional scripts/select-workflow.sh checks routing from assessed facts only; it is not an
authorization grant or runtime probe. For a failed optional mechanism, record the reason, preserve
required controls/evidence and choose an authorized simpler route. A required mode or required
independent check remains blocked if unavailable; continue only separable authorized work.
Never weaken permissions to recover optional orchestration.

Only Persistent work (including an existing runner-owned cycle) enters the Mission Mandate
procedure below. Other forms execute their plan directly or invoke the selected build skill, then
close out against actual task acceptance criteria.

## Mission mandate

A continuation mandate defines the outcome and obligation to keep working, not the execution
mechanism. For selected Persistent execution, persist the Mission Mandate before doing work.

Resolve the installed skill root and mission controller:

```bash
if [ -f .agents/skills/project-driver/scripts/mission-control.sh ]; then
  PROJECT_DRIVER_DIR=.agents/skills/project-driver
elif [ -f .claude/skills/project-driver/scripts/mission-control.sh ]; then
  PROJECT_DRIVER_DIR=.claude/skills/project-driver
else
  printf '%s\n' 'project-driver: mission-control.sh is missing' >&2
  exit 2
fi
MISSION="$PROJECT_DRIVER_DIR/scripts/mission-control.sh"
```

Mission state lives under `docs/plans/.runs/project-driver-mission/`, already inside the
plan-driven runtime scratch area. It is local execution state, not project documentation and not a
new source of product truth.

Start an explicit mission once:

```bash
bash "$MISSION" start --goal "<user outcome>" --mode until-complete
```

Use `until-complete-or-deadline --deadline-epoch <unix-seconds>` when the user supplied a real
deadline. A vague "overnight" without a concrete end time means continue toward completion; do not
invent a clock time just to create a stop.

If an active or completion-pending mission already exists with the same goal, `start` returns
`decision=RESUME`. Resume it rather than re-negotiating its mandate. A different supplied goal
returns `GOAL_CONFLICT` instead of silently reusing the old mission. Replace an active mission only
when the user clearly gives a new mission, using `--replace`.

Runner ownership, human gates, and completion requests are mission-ID scoped. State from an older
mission must never satisfy the current mission's runner/gate checks.

The mandate has higher priority than skill-level supervision defaults. While it is active,
`human_gate_policy=reserved-only`: routine commits, local integration, retries, debugging,
replanning, documentation updates, and selection of the next increment cannot become approval
checkpoints merely because another skill or starter contains older "ask first" wording.

### External Mission Runner

A single Codex `exec` task is not a Persistent mission lifecycle. Codex may end one task after
one increment or wave, so selected Persistent execution requires an external lifecycle owner.
Direct and Planned continuation does not require this handoff.

For selected Persistent execution, verify the launcher, child permissions and required runtime.
Run this handoff before the first runner-owned increment:

```bash
RUNNER="$PROJECT_DRIVER_DIR/scripts/mission-runner.sh"

if [ -n "${CLARITY_MISSION_CYCLE:-}" ]; then
  printf 'MISSION_RUNNER cycle-owned id=%s\n' "$CLARITY_MISSION_CYCLE"
else
  bash "$RUNNER" --ensure-running
fi
```

Interpret it mechanically:

- If `CLARITY_MISSION_CYCLE` is set, this Codex process is already a disposable runner-owned cycle:
  continue with Step 0 and execute the next ready increment/wave.
- Otherwise, `--ensure-running` must return `RUNNING` or `ALREADY_RUNNING`. The interactive
  invocation then **hands off and does not implement an increment itself**. Its only useful output is
  that the persisted mission is now owned by the external runner. Do not produce a faux completion
  summary and do not list "next steps" for the human.
- A failed `--ensure-running` blocks persistence, not necessarily the outcome. If required, report
  it unmet. If optional, establish no live owner, preserve state/gates and record an explicit change
  to Planned execution before authorized work resumes. Never mark the old persistent mission
  complete outside its runner audit.

`--ensure-running` is idempotent. If a runner already owns the mission it returns
`ALREADY_RUNNING`; otherwise it starts one detached from the interactive Codex session and waits
until the runner lock proves ownership. This also prevents a runner-owned cycle from recursively
starting another runner.

For manual administration, the runner may still be started directly:

```bash
# Foreground:
bash "$RUNNER"

# Detached:
bash "$RUNNER" --background
```

The runner defaults to the logged-in Codex CLI through `--profile cli:codex`; pass an aimux profile
or pool with `--profile` when a different subscription should own the orchestrator cycles. Optional
`--model` and `--reasoning-effort` pin those cycle-level choices without changing the inner
Implementation policy.

`mission-runner.sh` launches **disposable Codex work cycles**. Each cycle invokes project-driver,
does the next ready increment/wave, persists state, and may then return a normal Codex final answer.
The runner ignores that answer for lifecycle control. It reads Mission Mandate state instead:

- `active` → launch another fresh Codex execution cycle;
- `completion-pending` → launch a **fresh independent completion-audit cycle** using
  `prompts/mission-completion-audit.txt`; the execution cycle that requested completion cannot
  confirm its own conclusion;
- `completed` → stop successfully only after the completion audit confirmed the whole Mission
  Mandate;
- open `HUMAN_GATE` → stop for that Reserved decision;
- `blocked` / deadline reached → stop with the recorded reason.

The runner also bounds failure modes that model instructions cannot: one runner per mission, a
configurable maximum cycle count, a configurable consecutive no-progress ceiling, supervised
cycle-level stall/wall timeouts, and a bounded restart for retryable outer-cycle failures. Runner
state lives beside the Mission Mandate under `docs/plans/.runs/project-driver-mission/`.

**INCREMENT_COMPLETE is not MISSION_COMPLETE.** A Codex task ending is never evidence that the
mission ended.

## Authority firewall

Read the human-readable authority contract and the machine-readable
`clarity-authority` block in `docs/00-ai-context.md`.

Three classes exist:

- **Delegated:** decide, act, record, and continue.
- **Escalation:** **orchestrator work**, not a human gate. Resolve it from documented intent,
  repository evidence, existing architecture, and the least-consequential reversible option.
- **Reserved:** may cross to the human only after mission-control issues a `HUMAN_GATE` token.

Uncertainty alone is never a reason to ask.

Before asking the user any decision question during an active mission, authorize the concrete action:

```bash
set +e
AUTH=$(bash "$MISSION" authorize \
  --action "<taxonomy.action>" \
  --impact "<reversible-local|external-reversible|architecture|security|cost|behavior|production|irreversible|credential|permission|economic>" \
  --reason "<material consequence>")
RC=$?
set -e
printf '%s\n' "$AUTH"
```

Interpret the result mechanically:

| Result | Meaning |
| --- | --- |
| exit 0 / `DELEGATED` | Execute within existing scope and effective permissions. Publication still needs a separate mandate. |
| exit 10 / `ORCHESTRATOR` | Resolve internally. Do not ask the user. If resolution would materially change the mission itself, authorize `mission.material-intent-change`. |
| exit 20 / `HUMAN_GATE gate_id=...` | A user question is permitted. Ask only the smallest decision represented by that gate. |
| Any other result or missing/malformed record | Stop the affected operation; diagnose configuration or state. Do not infer delegation. |

A worker's `ESCALATION` report never goes directly to the human. It comes to this orchestrator,
which applies the firewall above.

After the authorized decision-maker answers the specific valid human gate, record it:

```bash
bash "$MISSION" resolve-gate --gate "<HG-id>" --resolution approved
# or: --resolution declined
```

An unresolved claim or failed resolution requires state reconciliation; never retry by deleting a claim.
A recorded gate is not authenticated approval or an override of client controls.

**No gate token, no approval question.** "Should I continue?", "Do you want me to fix the tests?",
"May I commit?", and similar routine prompts are workflow violations during an active mission.

## Step 0 — Establish project state

If Clarity is not set up, invoke `clarity-bootstrap`. Let bootstrap infer and apply the minimum
coherent setup; resume here when it finishes.

Read, in order and only as needed:

1. `docs/00-ai-context.md`
2. `docs/01-vision-scope.md`
3. `docs/02-requirements.md` and `02-user-stories.md` when present
4. `docs/03-sad.md` for architectural boundaries
5. other numbered documents only when they govern the next work

Treat the user's mission plus these documents as the project-intent baseline. Fill obvious
documentation gaps from evidence. Missing implementation detail is Delegated. A material ambiguity
first becomes an orchestrator Escalation; only a Reserved consequence may produce a human gate.

At a resumed session or handover, also inspect the current synchronization mandate and its
provenance, local branch/status and unpublished commits, configured remote and target ref, latest
verification/evidence, open blockers and any live owner of overlapping work. Reconcile or document
source/evidence differences before editing shared files. The conversation is not the continuity
record. If the separately trusted common CLI is available, `clarity resume` can collect advisory
Git observations; it cannot establish ownership, authority, acceptance or evidence publication.

## Step 1 — Derive the delivery backlog

Translate the mission into coherent deliverable increments.

For each candidate increment, identify:

- the goal or user story it advances;
- prerequisites and dependencies;
- a checkable outcome;
- its authority class;
- whether a direct planned increment suffices or a separate worker adds material value;
- its expected write surface: code/modules, schema/migrations, dependency manifests, global config,
  public contracts, and coordination documents.

Do not ask the user to prioritize choices already implied by dependency order, risk reduction, or
the documented milestone. Prefer the next increment that unblocks the most project value while
keeping the system buildable.

### Direction review

Each increment is checked against its plan; nothing in that loop checks the plans against the
product. Run a direction review before the first increment of a mission, at every milestone
boundary, and after every fifth integrated increment. It is a read, not a ceremony:

1. If installed and relevant, run `project-health.sh` from the managed plan-driven skill and read
   its `NOTE` lines. Otherwise inspect plan-to-goal mapping directly. A `delivers` note means
   the recent plans delivered no requirement.
2. Compare the last increments with `docs/01-vision-scope.md` (goals, in scope, out of scope) and
   the active milestone: does each one advance a stated goal, and is the milestone closer than it
   was at the previous review?
3. Check that the status the documents report is the status the evidence supports: a story is
   `Done` only when its acceptance criteria were observed on real input, `Built` otherwise.

Record the result in the mission state in two or three lines. When the work has drifted — built
behavior nobody asked for, a milestone that is not converging, research presented as product —
correct the backlog first: that is Delegated. Changing what the product is for is
`mission.material-intent-change` and Reserved; adding or removing product scope is an Escalation.
A direction review never asks the user whether to continue.

### Build a wave only when it buys latency

Default to `max-workflows: 2`. A wave may contain two increments only when:

- neither depends on the other's output;
- application-code write surfaces are independently integrable;
- they do not both change an order-sensitive shared surface such as migration sequence, dependency
  manifest, global configuration, or public API/schema contract;
- neither needs a Reserved transition before completion;
- their summed execution budget fits the wave budget when one exists.

Otherwise run sequentially. Workers start from the same baseline in separate worktrees, never
synchronize live, and return bounded results. The orchestrator remains the single writer for shared
coordination documents.

## Step 2 — Select and execute

Choose the highest-priority ready Delegated work and the lightest sufficient execution form.
A runner-owned outer cycle is an orchestrator, not a dispatched worker. It may execute a planned
increment itself. Use nested plan-driven-build only when needed and actually supported by current
parent/child permissions. If optional nested dispatch fails, record the failure and continue the
increment directly if authorized; never weaken permissions or waive required review.

Use an orchestrator-owned worktree for dispatched writing increments, concurrent writers, and
other changes requiring isolation for safe recovery. Sequential Direct/Planned edits may use the
authorized owning branch. Preserve existing dirty work; never reset or stash another contributor's
changes. A plan derived from mission intent needs no separate approval unless it introduces a
Reserved consequence.

Temporary branches/worktrees are execution plumbing. Integrate verified increments serially and
verify after each integration and after the whole wave. If an integration invalidates another
worker's assumptions, replan from the new baseline; do not turn that into a human continuation
question.

## Step 3 — Close the increment

At each coherent increment closeout, significant refactor or documentation migration, material
verification outcome or blocker, planned handover, and planned session end:

- collect bounded documentation deltas;
- apply shared-document deltas centrally;
- archive terminal detail when it no longer informs current work;
- record implementation, local commit, source publication, evidence publication, and technical,
  native, visual, integration and release acceptance as separate states;
- inspect and commit coherent Delegated results under the project's configured identity, signing,
  staging and provenance rules;
- publish source/evidence only when the owner-maintained Development synchronization mandate names
  this exact repository and target; `git.push.task-branch` being Delegated is not that mandate;
- publish sanitized failed/blocked/partial results when allowed, without treating unrelated failed
  verification or optional runner failure as a publication blocker;
- verify the remote ref/revision after publication. If the remote fails, keep local work and report
  it as unpublished. If history diverged, preserve both sides; never reset or force-push;
- update a configured development issue only after verifying its identity and update authority;
- remove transient plans, context packs, leases, and worktrees when safe.

Continue with remaining ready work after the checkpoint. Do not publish every edit. Workers retain
single-writer ownership and do not publish shared overlapping changes independently. A required
project publication check, sensitive content, missing mandate or native restriction remains binding.

Workers may update code-adjacent documentation inside their exclusive write surface but do not race
on shared coordination documents.

Progress reporting is allowed and encouraged for long missions. A status message is **not** a gate
and must not contain a question that blocks continuation.

### Dispatch liveness and self-healing

A background implementation is never "fine until proven otherwise". Its supervisor health and
sentinel are active runtime state.

When `plan-driven-build` reports `timeout.stalled` or `timeout.wall`:

- treat the current worktree as tainted;
- allow the inner workflow's single clean restart from the same baseline;
- if that restart succeeds, continue normally;
- if recovery is exhausted, remove/quarantine the tainted worktree and mark that increment blocked;
- immediately re-evaluate the backlog. Another independent Delegated increment may continue the
  mission; do not let one wedged implementation freeze unrelated ready work;
- if no useful independent work remains, checkpoint with `--recoverable no` and report the concrete
  environment blocker.

A stale/lost supervisor heartbeat is likewise an environment failure, never evidence that the job
is still healthy. Do not wait for hours for a sentinel after liveness has been lost.

## Step 4 — Mandatory persistent continuation checkpoint

After every completed increment, failed attempt, recovery step, or resumed session, call
`mission-control.sh checkpoint`. The state machine, not conversational habit, decides whether the
mission continues.

Typical successful checkpoint:

```bash
bash "$MISSION" checkpoint \
  --project-complete no \
  --ready-work yes \
  --recoverable no
```

Possible decisions:

| Decision | Required behavior |
| --- | --- |
| `CONTINUE` | **Continue immediately.** This is a positive obligation, not permission to ask the user whether to proceed. |
| `COMPLETION_PENDING` | The execution cycle has proposed that the mission is complete. Return control to Mission Runner; a fresh completion-audit cycle must verify the entire mission before `completed` is allowed. |
| `COMPLETE` / `COMPLETE_CONFIRMED` | Finish the mission only after the state machine/audit has established completion. |
| `HUMAN_GATE` | Ask only the already-issued Reserved gate question. |
| `STOP_DEADLINE` | Stop because the explicit deadline was reached; report state, do not ask for routine approval. |
| `STOP_BLOCKED` | Stop because no ready or recoverable work exists; report the concrete blocker. It is not automatically an approval request. |

A failed test/build/CI step is normally recoverable. Diagnose, fix, and re-run within the normal
execution budget. A supervised timeout may restart automatically only with an unchanged clean Git
worktree, unchanged mission state and no requested network access. A changed or unverifiable
baseline stops automatic restart; inspect partial effects before selecting a recovery action.
Use `--recoverable yes` while a Delegated recovery path exists; never use it to justify waiting on
a stale/lost dispatcher.

When a runner-owned execution cycle believes the requested mission outcome is complete, it may only
**request** completion:

```bash
bash "$MISSION" checkpoint --project-complete yes --ready-work no --recoverable no
```

For a runner-owned cycle this produces `COMPLETION_REQUESTED` while the mission remains `active`. Only after the work-cycle process exits successfully does Mission Runner promote the request to `COMPLETION_PENDING`. Mission Runner then
launches a fresh completion-audit Codex task that reads the original mission goal, requirements,
backlog/story state, repository, and required verification. That audit must actively search for
remaining in-scope work. It records a provisional result with
`confirm-completion --result complete` or `--result continue`; it does **not** change the terminal
mission status itself. Only after that audit Codex process exits successfully does Mission Runner call
`finalize-completion-audit` for the same cycle and apply the result. Finalize transitions additionally verify that their direct caller is the process currently recorded in the mission runner lock; a worker cannot self-finalize by copying the runner environment flags. A crashing audit can therefore
never leave the mission falsely completed. An execution cycle cannot confirm its own completion claim.

There is deliberately **no** state transition named `ASK_TO_CONTINUE`.

## External transitions

Common default Reserved actions include:

- production deployment or public release;
- destructive or irreversible migration;
- credential, secret, or permission change;
- deletion of production data;
- economic commitment;
- merge/push to protected main;
- a material change to the mission itself.

A project's explicit `clarity-authority` block may override non-Reserved action classifications.
Built-in Reserved actions and Reserved impacts form a floor. Clarity's classification and gate
records are workflow controls, not authenticated platform permissions. Never treat a Delegated
result or a closed gate as permission to bypass the client's native controls. Internal Git
mechanisms are not external impact by themselves.

## Completion report

When the mission reaches `COMPLETE`, report:

- the outcome that now exists;
- increments completed;
- verification status;
- local commit and remote source/evidence publication status separately, with refs where available;
- durable decisions/assumptions recorded;
- remaining technical debt or intentionally deferred scope;
- any separate Reserved transition not required for the requested completion state.

Do not ask "what next?" when the mission already defined what next meant.
