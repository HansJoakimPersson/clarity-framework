# Getting started with Clarity

Clarity helps you develop software with just enough documentation, explicit decisions and
verifiable results. Worker orchestration and the experimental CLI are optional. Start with
the product objective, not with a workflow or a model pool.

Use the [complete journey map](user-journeys.md) for every supported user intent, prerequisites,
expected outcomes and recovery paths. The quick start below is an introduction to the three
most common AI-assisted journeys, not a second normative procedure.

If you already have a separately trusted full Clarity checkout, the optional command
`bash /absolute/path/to/clarity/framework/scripts/clarity.sh next` provides a read-only journey
recommendation from your selected project directory. It does not initialize Git, install skills,
contact a remote or authorize work. You can also choose the journey directly below.

## Choose a path

| Your starting point | First action |
| --- | --- |
| Documentation only | Select the relevant [templates](../templates/) and follow the [documentation guide](documentation-guide.md). |
| New Git project using an AI agent | Authenticate a stable release and invoke [clarity-bootstrap](../skills/clarity-bootstrap/SKILL.md). |
| Existing project without Clarity | Use the same bootstrap procedure; inspect and preserve existing documentation and instructions. |
| Existing Clarity project | Continue from its recorded objective, or use authenticated [framework-update](../skills/framework-update/SKILL.md) when upgrading. |

## 1. Start a new project

Create or select the intended Git repository. The owner chooses and independently authenticates
a signed stable release using [authenticated distribution](security-runtime-guide.md#authenticated-distribution).
Do not bootstrap a consumer from untagged main or an unreleased candidate.

Install the verified bootstrap skill in the appropriate client locations, as described in the
[installation instructions](../README.md#install-once-then-work-normally). Invoke
`$clarity-bootstrap` in Codex or `/clarity-bootstrap` in Claude Code.

Example objective:

> Build a local desktop application that imports a document, lets the user review its metadata
> and exports the result. Keep the initial scope narrow and use the smallest applicable Clarity
> document set. Establish verifiable acceptance criteria before implementation.

Review the generated project context and document mapping. Confirm that existing content is
preserved, any installed managed skills match their authenticated source, and the proposed
product scope matches your intent. No worker runtime or new client permission is required for
ordinary Direct or Planned development.

## 2. Adopt Clarity in an existing project

Start with the same authenticated bootstrap procedure. Tell the agent to inspect the repository
before choosing a stack starter or changing a file. For example:

> Adopt Clarity in this repository without rewriting existing application code or discarding
> project-specific instructions. Map current requirements and architecture to the appropriate
> documents. Preserve unresolved decisions and existing verification evidence. Report conflicts
> and use the smallest coherent setup.

If the repository already has Clarity version markers, bootstrap stops and routes to the
authenticated updater. For a substantial existing document set, use the
[documentation migration skill](../skills/documentation-migration/SKILL.md) when installed.
Verify content preservation and ownership before replacing or retiring files. Never resolve a
conflict by silently deleting unique information.

## 3. Continue an existing Clarity project

Use the project's existing context, objective and recorded requirements. An everyday instruction
can be as simple as:

> Implement the next agreed increment. Read only the relevant project context and requirements,
> preserve existing work, verify the affected behavior and record any remaining blockers.
> Use the lightest sufficient execution form.

For continuation across sessions, inspect the current Git revision, unresolved work, live owners
and revision-bound evidence. The [continuity contract](workflow-execution-guide.md#development-synchronization-and-continuity)
describes the difference between local, cached and observed remote state. Publication is a separate
scoped owner decision; a request to resume does not itself authorize push or release.

For an upgrade, authenticate the target stable release and follow its update procedure.
Do not infer release trust from a project version marker or overwrite project-owned changes.

## Know when the work is done

A plan, successful build, generated report or agent's final response is not by itself acceptance.
Verify the actual behavior against the owning requirement, record the commands and outcomes, and
identify unrun or inconclusive checks. For UI changes, inspect the running product at the relevant
viewport sizes and record rendered evidence. Do not equate synthetic fixtures with actual client
behavior or independent review.

## Where to go next

- [Documentation guide](documentation-guide.md): choose and maintain project documents.
- [Workflow execution guide](workflow-execution-guide.md): Direct, Planned, Orchestrated and Persistent work.
- [Security runtime guide](security-runtime-guide.md): trust, native permissions and runtime recovery.
- [Development guide](development.md): maintenance of Clarity itself, not consumer projects.
