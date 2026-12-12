# Setup – Plan-Driven Build

One-time setup only when Orchestrated or Persistent execution is selected. Direct/Planned work
requires no dispatch configuration. `SKILL.md` assumes this setup is complete for selected dispatches;
what a run needs when something goes wrong is in `reference.md`.

> **Verify flags and configuration keys against your installed version** before trusting them in an
> unattended workflow. Codex and Claude Code have changed flag and settings names between versions.
> Run `codex --help`, `codex exec --help`, and test a short dispatch first. A wrong approval flag can
> otherwise be discovered as a hung build halfway through execution.

---

## 0. Install the same skill for both tools

Codex and Claude Code follow the same Agent Skills format but search different project paths. Copy
the same directory to both locations:

```bash
mkdir -p .agents/skills .claude/skills
cp -R /path/to/clarity-framework/skills/plan-driven-build .agents/skills/
cp -R /path/to/clarity-framework/skills/plan-driven-build .claude/skills/
diff -qr .agents/skills/plan-driven-build .claude/skills/plan-driven-build
```

- Claude Code: invoke `/plan-driven-build`.
- Codex: invoke `$plan-driven-build` or select the skill through `/skills`.

Codex custom prompts under `~/.codex/prompts/` are deprecated and unused. Files under the skill's
own `prompts/` directory are internal instructions for dispatched processes and must remain there;
they are not custom prompts for either client.

---

## 1. Worker pools and optional subscription separation

The level split separates responsibilities and bounded invocations. A direct `cli:codex` pool
is sufficient when separate subscription capacity is not required. It does not isolate billing.
If the project requires moving token usage away from the interactive subscription, use separate
subscriptions/accounts and optional aimux profiles. A profile selects CLI, credentials, model
default and capacity; it is not an agent persona. Keep required separation in the project contract.

**Name each aimux profile after the subscription it is, not after the level it will fill.** aimux
manages the profiles; the framework binds levels to them. Naming one `implementation` collapses the
two and makes it unusable for any other level:

```bash
aimux profile add <your-subscription-name> --cli codex && aimux auth login <your-subscription-name>
aimux profile list
```

The `--cli` value is read from the aimux configuration at dispatch time. Only the Codex worker
adapter is implemented; selecting another CLI does not implement its adapter.

Then record which profile fills which level in the project's runtime contract,
`docs/00-ai-context.md`. That table is the mapping — step 0 of `SKILL.md` reads it and verifies the
profiles exist. The binding is arbitrary and project-owned: any profile may fill any level, one
profile may fill several, and adding a subscription is an edit to that table, not a rename.

An aimux profile may carry a stored model (`aimux profile update <name> -m <model>`), but Clarity
now treats that as a default for read-only work, not as the Implementation policy. **Implementation
must always pass an explicit model and a positive rollout budget.** `dispatch.sh --model NAME`
overrides whichever pool member pays, and `--max-rollout-tokens N` maps to Codex's native rollout
budget. This separation is intentional: changing or borrowing a profile changes the subscription,
not the model allowed to write code.

Reasoning effort is independent from model selection. Use `dispatch.sh --reasoning-effort medium`
(or `none`, `low`, `high`, or `xhigh`) when the run needs an explicit reasoning level. The dispatch
summary reports both `model=` and `reasoning_effort=` so a run can be audited without guessing
whether `medium` was a model name or a reasoning setting.

For new workflows, also use `--phase`, `--job-id`, and the automatic ledger (in the run directory
of a foreground dispatch, beside `--log` for a background one). Add `--preflight FILE` for project-owned read-only runtime and service checks. The
`implementation` phase fails closed unless it runs in the background under a writable mode with
both `--model` and `--max-rollout-tokens`; planning, review, and verification fail closed unless
they remain read-only. When child
agents may be created, provide `--model-evidence FILE` with one observed parent or child model per
line; a mismatch fails closed as `model-routing`.

Review does not need a separate profile. What keeps it from repeating the drafting level's blind
spots is a different prompt file (`prompts/2-review.txt` vs `prompts/1-plan.txt`), not a different
subscription. `$PROFILE_REVIEW` may equal `$PROFILE_REASONING`.

**A level's pool is resolved once per run, not rotated between runs by hand.** `docs/00-ai-context.md`
names an ordered, comma-separated pool per level — for example `codework1,codework2,codework3` for
Implementation. Within a single dispatch, `dispatch.sh` tries the pool in that order and, for
read-only dispatches only, moves to the next profile automatically if one fails; a `workspace-write`
dispatch picks the first profile that resolves and does not retry after it starts, because a failed
build cannot be safely resumed on a different subscription without knowing what it already wrote.
Put the profiles you want tried first at the front; changing the order is an edit to
`docs/00-ai-context.md`, not a runtime rotation the skill manages.

For an aimux-backed target, `dispatch.sh` uses `aimux run <profile> -- <cli invocation>`. This was verified to
compose with background execution under `nohup` on aimux 0.25.0 — the profile's authentication and
subscription apply to the child process, and the `.exit` sentinel is still written.

Read-only pools retry only evidence classified as transient, such as a rate limit or temporary
service unavailability. Workspace-write dispatches never retry after launch. The resulting ledger
records the final failure class and whether another attempt was allowed.

### Which CLI runs a dispatch

`dispatch.sh` resolves the CLI from the resolved profile's `cli` field in `~/.aimux/config.yaml`.
`codex` is the only adapter implemented. The adapter is the one place that knows a tool's grammar:
its binary name, how sandbox, approval, output-file, network and model are spelled. Everything else
in the dispatcher — profile pools, budgets, sentinels, retries, prompts — is the same whatever runs
underneath.

A pool entry written `cli:NAME` (for example `--profile codework1,cli:codex`) is an explicit
escape hatch: it runs `NAME` directly, with no `aimux run` wrapper and no subscription separation,
and only after every real profile ahead of it fails to resolve. `dispatch.sh` prints a `FALLBACK:`
line when it stands in for a profile that did not resolve. A pool that consists only of `cli:`
entries is a deliberate single-subscription setup, not a fallback, and prints no such line.

**Pool syntax.** Every entry is either an aimux profile name or `cli:NAME`. A bare CLI name
(`codex`) is read as a profile called `codex`; when no entry resolves, the error lists the profiles
that exist. Projects whose runtime contract was written before the `cli:` form existed should
rewrite a bare CLI name to `cli:NAME` in `docs/00-ai-context.md`.

That boundary matters for ownership. A project changes tools with `aimux profile update`, never by
editing this skill: the copied skill is framework-owned and is replaced wholesale at the next
update, so an edit here would be silently reverted. Supporting a new CLI is a framework change —
one adapter function in `dispatch.sh` — and it leaves the levels, plan, journal, budgets and gates
untouched.

---

## 2. Permission model

**Gates belong on decisions, not tool calls.** The human decisions in this workflow are scope
(step 3), merge (step 7), release, and deleting the plan (step 8). Everything else is a tool call
inside a sandbox and should proceed without asking. A workflow that stops to ask permission to run
`git status` has gated the wrong thing.

### Codex – always set both dimensions

Sandbox and approval are independent settings. Set both explicitly, or an unattended dispatch can
stop to ask a question that never gets answered.

| Level | Flags |
| --- | --- |
| Reasoning, review | `codex -a never exec -s read-only …` |
| Implementation | `codex -a never exec -s workspace-write …` |

`--full-auto` is shorthand for `workspace-write` plus a less restrictive approval policy. It works,
but explicit flags make the command's behavior visible.

### Codex as orchestrator

This is the special case that explains why Codex may complain about permissions while orchestrating:
the orchestrator starts subprocesses that need **network access** to reach the model API, while
`workspace-write` blocks network access by default. The dispatch then dies or escalates to an
approval question. Add a profile to `~/.codex/config.toml`:

```toml
[profiles.orchestrator]
approval_policy = "never"
sandbox_mode    = "workspace-write"

[profiles.orchestrator.sandbox_workspace_write]
network_access = true
```

Run `codex --profile orchestrator`. A Codex profile (`codex --profile`) and an aimux profile are different: the Codex profile
controls codex's own behavior, while the aimux profile determines which CLI runs and which
subscription pays. `dispatch.sh --profile` refers to the aimux one.

`danger-full-access` solves the same problem more bluntly by removing the sandbox entirely. Do not
use it as the default; unattended implementation should still run inside a sandbox.

### An orchestrator that is itself sandboxed

Nested sandbox initialization can fail, depending on platform and CLI versions. If the dispatched
CLI fails before its first event with `operation not permitted`, Clarity may report
`failure_class=environment.sandbox-nested`. This is a diagnostic classification, not proof of the
cause. Stop and inspect the effective parent and child configuration. Do not retry unsandboxed,
add a broad excluded command, or switch to full access automatically. An owner may select a
supported launcher path, after reviewing the host-side scripts, hooks, environment, credentials
and actual child permissions. A child sandbox does not retroactively constrain its launcher.

### What the build sandbox cannot do

The Implementation sandbox confines more than writes. Inside it, a browser, Electron, or any GUI
process cannot start (on macOS the launch is refused or aborts), suites that open many file
watchers or sockets fail with `EMFILE` or `EPERM`, and services outside the workspace are
unreachable. These are properties of the sandbox, not defects in the code, and a build agent that
meets one will spend its remaining budget "fixing" it.

So the plan assigns such commands to the **Orchestrator** in its Verification table, the build
prompt tells the agent to report them as `SANDBOX-BLOCKED` and move on, and step 4b of `SKILL.md`
runs them from the orchestrator's shell with `evidence.sh`. Do not solve this by giving the build
`danger-full-access`.

### Implementation and the build environment

Codex uses local binaries, but a sandboxed non-interactive dispatch may not see the same login-shell
environment as an interactive terminal. Version managers and shell startup files can therefore make
`java`, `node`, `go`, or another tool resolve differently inside step 4 than they do in a normal
shell.

Keep the dispatcher language-agnostic. Put project-specific build bootstrap in an explicit env file
instead:

```text
.agents/build-env.sh        # committed when it is portable for the project
.agents/build-env.local.sh  # gitignored machine-specific override
```

For example, a Java 21 project on macOS might use:

```sh
if command -v /usr/libexec/java_home >/dev/null 2>&1; then
  JAVA_HOME="$(/usr/libexec/java_home -v 21)"
  PATH="$JAVA_HOME/bin:$PATH"
  export JAVA_HOME PATH
fi

# Keep Maven artifact writes inside the workspace sandbox instead of ~/.m2.
# A relative path on purpose: MAVEN_OPTS is split on whitespace, so "$PWD" breaks every
# Maven command as soon as the project path contains a space ("My Projects/app").
MAVEN_OPTS="${MAVEN_OPTS:-} -Dmaven.repo.local=.m2/repository"
export MAVEN_OPTS
```

The same trap exists in every variable a tool splits on whitespace (`MAVEN_OPTS`, `JAVA_OPTS`,
`NODE_OPTIONS`, `GOFLAGS`): use a path relative to the directory the build runs from, or a tool
setting that takes the path as one value (`.mvn/maven.config`, `.npmrc`). `dispatch.sh` prints a
`WARNING` line when the repository path contains a space.

Pair the env file with a preflight that actually runs the tool, so a broken environment fails in a
second instead of inside a build:

```sh
#!/usr/bin/env sh
# .agents/preflight.sh — read-only; must not repair anything.
set -eu
[ ! -f .agents/build-env.sh ] || . .agents/build-env.sh
mvn -q -version >/dev/null    # or: npm --version, go version, dotnet --version
```

Step 4 passes it with `--preflight` when the file exists. `test -d .m2` is not a preflight: it
passed on a project whose every Maven command was failing.

Step 4 passes the selected file with `dispatch.sh --env-file FILE`. The file is sourced before
`codex exec`, so Codex and every build command it starts inherit the same environment. Env and
preflight scripts are executable host-side inputs, not sandboxed by the child CLI. Review them
before use; owner-approved launcher permissions must cover their real effects. Dispatch freezes
its validated mode, network flag and other execution parameters against accidental reassignment.
This does not make arbitrary shell code safe or prevent it from modifying other configuration.
Use the project's own build verification as the hard guard: Maven Enforcer, package-manager
`engines`, `go.mod`, CI images, or equivalent should fail clearly for the wrong runtime.

Dependency caches should follow the same rule: keep build writes inside the workspace unless there
is a deliberate reason to grant access elsewhere. For Maven, prefer `maven.repo.local` under the
project, such as `.m2/repository`, and gitignore it. For other ecosystems, use the equivalent
workspace-local cache when the tool supports one. Granting `~/.m2`, package-manager home caches, or
other user-level directories to the implementation sandbox is a larger exception and should be
journaled as such.

An orchestrator may correct the env file during a run when the sandbox sees the wrong local
toolchain. Journal the correction. Changing the project's supported runtime, dependency baseline, or
ADR is not an environment correction; it is a scope or decision change.

### Implementation and the network

The same `workspace-write` default applies to the build dispatch, where it blocks dependency
resolution: Maven reaching Central, npm reaching the registry, Go reaching a module proxy. The build
cannot negotiate its way past it either, because `dispatch.sh` runs `-a never` — approval prompts
and background execution do not compose, and a build that stops to ask is a build that hangs until
someone notices.

So step 4 passes `--network`, which sets `sandbox_workspace_write.network_access` for that single
dispatch:

```bash
"$SKILLDIR/dispatch.sh" --profile "$PROFILE_IMPLEMENTATION" --mode workspace-write --background --network \
  --env-file .agents/build-env.sh …
```

`$PROFILE_IMPLEMENTATION` is the shell variable `SKILL.md` step 0 binds from the runtime
contract — not a literal profile name. Writing `--profile implementation` here, even as a
placeholder, contradicts § 1's own rule against naming or using a subscription after the level it
fills.

Workspace-write dispatches explicitly request network access true or false, including when a
profile already has a network setting. Read-only keeps its native sandbox policy. These flags
are requested settings; validate effective permissions in the installed client. Full access is
only a foreground standalone exception for an owner-approved operation, never a background or
governed phase. Its network reach is not constrained by the workspace-write network flag.

Pre-fetching dependencies from a normal shell (`mvn dependency:go-offline`, `npm ci`,
`go mod download`) still works and is a reasonable habit for slow or flaky registries. It is a
convenience, not a prerequisite; the build no longer depends on a warm cache.

`dispatch.sh --background` uses `nohup` to keep the child alive after the short-lived dispatch
command returns. If a build PID disappears with an empty log and no sentinel, treat that as a
wrapper or host-process cleanup failure and debug the dispatch path before continuing to
verification.

`danger-full-access` is still the wrong tool here. It removes the sandbox altogether, which is a
much larger grant than the one thing a build actually needs.

### Where the repository lives

Keep the repository out of cloud-synced folders (iCloud Drive, Dropbox, OneDrive, Google Drive).
A sync client that sees an agent rewrite a file creates conflict copies — `SKILL 2.md`,
`dispatch 2.sh` — that then get committed, shipped, or picked up as a second skill. When the
repository must stay there, build in a git worktree outside the synced root:

```bash
git worktree add ~/worktrees/<project>-<short-name> -b <branch>
```

`dispatch.sh` and `project-health.sh` warn when they detect a synced path.

### Reading a dispatch's output

A dispatch's stdout is a JSONL event stream. It is stored as `<name>.events.jsonl`; the readable
view is:

```bash
sh "$SKILLDIR/dispatch-tail.sh" --events "$RUN/build.events.jsonl" --lines 15
```

One bounded line per event: type, command, exit code, message. A finished background build also
appends a plain-text summary to its `--log`, so `tail -45 "$RUN/build.log"` is normally enough.

### Sizing the rollout budget

`--max-rollout-tokens` caps one Implementation dispatch. The number in the runtime contract should
come from measurement: every finished dispatch records `total_tokens` in its ledger and health
file, including one that stopped on its budget. As a starting point before any data exists, take
about 200 000 tokens for an increment of up to 5 files and roughly 100 000 more for each further 3
files, and split a plan that would need more than about 600 000. Then replace the guess with the
largest figure the project's own completed builds actually used, plus a third. Input tokens are
counted on every turn, so a long build re-reads its context many times; the figure is far larger
than the size of the diff. A budget stop with every step reported complete is a verification
problem, not a reason to raise the ceiling — see `reference.md`, "Budget stop".

Codex reads the shared skill from `.agents/skills/plan-driven-build/SKILL.md`. Start the orchestrator
profile and select `$plan-driven-build`; no separate prompt installation is needed.

The most common reason to switch orchestrators mid-run is that the first one reaches its limit. The
run journal carries the workflow forward; the new client invokes its copy of the same skill and
continues from the journal's next step.

### Claude Code as orchestrator

Copy `settings.example.json` to the project's `.claude/settings.json` (or merge it with an existing
file) so the workflow's own commands are not gated one by one.

**The two halves of the file are not equally important.** The `deny` list is the reason the file
exists: it turns the reading budget from an instruction into a mechanism. The `allow` list is
convenience — it removes permission prompts for the commands this workflow runs anyway, and a
project that prefers to approve them interactively can drop it entirely without weakening anything.
Treat `allow` as a starting point to adjust per project; treat `deny` as the part to keep.

The `allow` list covers dispatch and its read-only helper scripts (`dispatch-health.sh`,
`dispatch-tail.sh`, `context-pack.sh`, `project-health.sh`), the Git commands the workflow actually
runs, and reading the plan directory. `evidence.sh` is deliberately absent: it runs whatever
verification command the plan names, so allowing it allows any command. Add
`Bash(sh "$SKILLDIR/evidence.sh":*)` yourself in a project where that is acceptable.

These rules belong to the client, not to the framework's authority contract. The
`clarity-authority` block in `docs/00-ai-context.md` says what an agent *may* decide; it does not
stop Claude Code or Codex from asking before a command. A project that declares `local-commit` as
Delegated but has no matching `allow` rule will still be prompted at every commit — add the rule
here, in the project's client settings. Routing every dispatch through `dispatch.sh` makes it matchable: a background command
with environment prefixes is difficult to describe reliably, while a stable script path is not.

Its patterns match the literal command text, before the shell expands anything. `SKILL.md` step 0
runs `mkdir -p "$RUN"` and `cp "$SKILLDIR/journal-template.md" …`, so a pattern anchored on
`mkdir -p docs/plans/` never matches and the command prompts anyway. That is why the shipped
patterns are the plain verbs — `Bash(mkdir -p:*)`, `Bash(cp:*)`, `Bash(test:*)` — rather than
path-anchored ones. Narrow them if a project wants tighter control, but verify against the commands
as written in `SKILL.md`, not as they look after expansion.

The `deny` list is the important half. It turns the reading budget into a mechanism rather than a
matter of discipline:

| Rule | Why |
| --- | --- |
| `Bash(git diff:*)`, `Bash(git show:*)` | The orchestrator must never read the diff; that is step 5's job. Without this rule it is only an instruction, and instructions to avoid information are the first to fail when something looks strange |
| `Read(…/prompts/**)` | Prompts live in files to keep them outside the orchestrator's context. A rule that prevents reading is cheaper than an instruction asking the orchestrator not to read them |

If you exceptionally need to inspect a hunk, remove the rule deliberately for that run instead of
keeping it disabled by default.

The file lives here rather than in `.claude/` because that directory is gitignored in the framework
repository. In a project, `.claude/settings.json` is worth versioning because it is part of how the
project is built.

### If you edit the prompts

Each `prompts/*.txt` file contains a line telling the dispatched agent to ignore orchestration skills
found in the repository and never invoke `codex` as a subprocess. Removing it can cause a dispatched
agent that finds the copied `SKILL.md` to run the workflow itself and spawn nested processes. Keep it.

---

## 3. The project's `.gitignore`

```gitignore
docs/plans/.runs/
.agents/build-env.local.sh
.m2/
```

`docs/plans/.runs/` is raw dispatch output — reviews, build logs, verification reports — and is local
working material. The run journal (`docs/plans/*.run.md`) is the durable handover surface and may be
committed locally. A cloud agent sees shared state only after it is published to an authorized
destination; follow the owner's Development synchronization mandate rather than assuming a push.

`.agents/build-env.local.sh` is the machine-specific override from § 2. Its committed sibling
`.agents/build-env.sh` is versioned; the `.local` one is not, which is the entire distinction between
them — committing it pushes one developer's toolchain paths onto everyone else.

`.m2/` is the workspace-local Maven cache § 2 recommends so a sandboxed build can resolve
dependencies without write access to `~/.m2`. Replace it with whatever workspace-local cache path
your ecosystem uses, or drop the line for a project that has none. It is here because a dependency
cache inside the workspace is large, machine-specific, and reproducible — three reasons never to
commit it.

`clarity-bootstrap` adds these three automatically when `plan-driven-build` is selected. Add them by
hand when you set the workflow up yourself.

---

## 4. Verify the setup

```bash
aimux profile list
aimux run <one of your profile names> -- codex -a never exec -s read-only "Answer with one word: ok"
```

If it completes without asking for permission, the approval policy is configured correctly. If it
asks or hangs, that is the question that would otherwise stop an unattended build in the middle of
the night.

---

*Clarity Framework – Plan-Driven Build Setup*
