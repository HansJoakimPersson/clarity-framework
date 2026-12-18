# Agents – AI behavior instructions by stack

This directory contains predefined `AGENTS.md` starters for common project types. Choose the
closest starter and copy it unchanged; project-specific adjustments belong in `docs/`. Starters
describe ways of working, not product architecture.

## What is AGENTS.md?

`AGENTS.md` is an instruction file placed at a project's root. It tells AI agents **how** to work
in that project. Codex reads it directly. Claude Code reads the project's `CLAUDE.md`, which
contains the single line `@AGENTS.md` and imports the same rules. `CLAUDE.md` carries no rules of
its own.

| Document | Answers |
| --- | --- |
| `docs/00-ai-context.md` | What is the project? |
| `docs/01-vision-scope.md` | Why is it being built? |
| `docs/03-sad.md` | How is it architected? |
| `AGENTS.md` | How should the agent work here? |

Together they give an agent enough context to make local decisions without guessing.

## Available starters

| File | Use when… |
| --- | --- |
| `generic.md` | No specialized starter matches; provides a neutral stack-independent baseline |
| `java-application.md` | The project is a Java application, with or without Spring Boot |
| `ios-springboot.md` | The project has a Spring Boot backend and a native Swift iOS/iPadOS app |
| `r-shiny.md` | The project is an R/Shiny app, with or without a plumber API |
| `vanilla-web-spa.md` | The project is a build-step-free HTML/CSS/JS web app |
| `hugo-static-site.md` | The project is a static website built with Hugo |
| `shell-dotfiles.md` | You work with shell scripts, aliases, or dotfiles |
| `macos-swift.md` | The project is a Swift macOS app |
| `electron-desktop.md` | The project is an Electron desktop app intended to feel native |
| `zotero-plugin.md` | The project is a Zotero desktop plugin running in the host Gecko runtime |

## Maintainer source and generation

The ten standalone starters are generated release artifacts. Edit `source/profiles/<name>.txt`
for stack-specific instructions and `source/common/` for the shared identity, authority/continuation
and document rules. The fixed inventory is `source/profiles.txt`. Bump the revision of every
starter whose rendered text changes. Run `bash framework/scripts/render-starters.sh --write`
and then `bash framework/scripts/render-starters.sh --check` from a trusted framework checkout.
The local verification suite checks byte-for-byte parity and context budgets. Consumers still copy
the authenticated generated file unchanged; no renderer or source fragments are needed in projects.

## Experimental adaptive task context

Java and Zotero retain their complete standalone distribution files, byte for byte. Their
stack-specific source now has explicit required/optional sections under `source/sections/`.
Core, authority, testing and completion rules are never filtered; dependency/packaging rules
(Java) and packaging rules (Zotero) are retained conservatively.

From a separately trusted checkout, preview a task context (not an installation):

```bash
bash framework/scripts/clarity.sh context --starter java-application --profiles maven,cli
bash framework/scripts/clarity.sh context --starter zotero-plugin --profiles ui,data
```

Java optional IDs: `maven,gradle,lombok,cli,rest,persistence,frontend,spring-boot,mcp`.
Zotero optional IDs: `ui,data,integrations,ai`. Select the union of affected boundaries
after inspecting actual manifests and scope; select `all` when uncertain. `core` omits all
optional sections and is for explicit narrow review only. The preview always verifies full
starter parity first, rejects unknown/duplicate selections and retains source order. It is
labelled non-installable, does not replace project files or grant any authority, and must not
be injected as a substitute for the complete starter in actual development before local
comparative acceptance. No automatic context reduction or token savings is claimed.

### Advisory automatic selection

From the consumer Git root, using a separately trusted checkout:

```bash
bash /absolute/path/to/clarity/framework/scripts/clarity.sh context --suggest --task cli
bash /absolute/path/to/clarity/framework/scripts/clarity.sh context --suggest --task rest,persistence
```

The selector combines explicitly supplied task boundaries with committed, unchanged root
Maven/Gradle or Zotero manifest evidence. Positive Java dependency indicators widen the
selection; they never establish completeness. The supported task IDs are the optional
technical section IDs above, excluding build-system IDs (detected from the manifest).
Use `all` or `unknown` when scope cannot be bounded. Changed/unsafe evidence, mixed stacks,
nested manifests, unsupported build evidence and conflicting recorded starter choices return
`profiles=all` (and `starter=unknown` when no reliable recommendation is available).
Review the existing full policy in those cases; do not install a guessed starter.

The output is an advisory selection and exact inspected revision, not a loaded context or
authenticated installation. No project scripts, manifest evaluation or dependency resolution
run. It does not inspect arbitrary source code or infer task scope from natural language;
ignored untracked technology and dynamic dependencies may be missed. Committed, staged and
visible untracked nested manifest paths block reduction; root evidence must match HEAD, index
and working tree.
An explicit caller must confirm the complete task boundary before even using a preview.
Full standalone instructions remain authoritative.

## How to use a starter

1. Copy the relevant file to the project root and rename it `AGENTS.md`.
2. Create `CLAUDE.md` containing exactly `@AGENTS.md`. If the file already exists and holds
   project-specific rules, move them into the `docs/` document that governs them, then reduce
   `CLAUDE.md` to the import.
3. Commit both files like any other documentation.

That is the entire procedure. **Do not edit the copied starter.**

Every starter shares the same short continuation rule: reconcile the revision, existing work
and owners; select the next unmet acceptance criterion; report outcome, evidence, blockers and
next action. This applies to normal work without requiring an extra agent or a new state file.

Each starter conditionally applies its own sections. The agent decides which profiles are relevant;
unused profiles need not be applied, but their text still occupies the loaded instruction context.
Keep the starter compact rather than removing framework-owned sections in individual projects.

`AGENTS.md` is framework-owned and replaced wholesale when the project updates to a new framework
release. Preserve project-specific content in `docs/` during authorized structural migrations.

## Integration with Clarity Framework

A plan defines scope, not agent identity. A worker is explicitly assigned by an orchestrator.
Use direct or planned execution for routine documentation and administration; reserve additional
agents, runners and resource supervisors for tasks that need them. See the
[execution guide](../framework/workflow-execution-guide.md).

All starters refer to documents by their canonical template names, such as `docs/03-sad.md`. A
project that names a document differently — in another language, for example — records its own path
against the canonical name in the "Where is more context?" table of `docs/00-ai-context.md`
instead of editing `AGENTS.md`. Every starter tells the agent to resolve names through that table.

```text
Clarity Framework documents in docs/
  ↓ govern project facts and choices within mandatory controls
Stack-specific rules from this starter, imported by CLAUDE.md
  ↓ govern the way of working where docs/ is silent
```

`CLAUDE.md` does not appear in that order because it holds no rules — it is the one-line import that
lets Claude Code read the same `AGENTS.md` Codex reads.

## Commit provenance

Every starter includes the framework's AI-assisted commit rule. Keep it when adding a starter;
see the [AI Usage Guide](../framework/ai-usage-guide.md#commit-provenance-and-signing) for the
full policy. Project-specific identity and stricter signing requirements belong in project docs.

## Common authority and publication rule

All standalone starters carry the following compact rule because they must remain usable without
a separately installed orchestration skill:

- Resolve Delegated work; route Escalation to the orchestrator first. Require explicit authority
  for Reserved actions and a scoped owner mandate for publication. Native controls remain binding.
- Project decisions override stack defaults, not mandatory Reserved floors, required checks or native controls.

The [workflow execution guide](../framework/workflow-execution-guide.md) owns the full operation
and authority contract; the project records its actual scope in AI Context. During an active
mission, Reserved approval uses the existing gate mechanism. A project may impose stricter
constraints; it cannot lower mandatory Reserved classifications or native security boundaries.
The context-contract regression checks that every starter carries each line of this wording exactly once.

## Adding a new starter

1. Name the file `[stack].md` using lowercase letters and hyphens.
2. Include the three sections every starter must have, whatever the stack:
   - **Workflow** — the order of work, referring to the Clarity Framework documents by path.
   - **When You Are a Dispatched Agent** — keeps an agent inside an approved plan's scope.
   - **Definition of Done** — what "finished" means here, in checkable terms. It is a stack
     baseline, not the project's own: when `docs/06-test-documentation.md` §8 defines a Definition of
     Done, that one is authoritative and the starter's list is the floor beneath it.
3. Open with a section stating the rules that always apply — *Core Rules* or *Core Principles*,
   whichever fits the stack's vocabulary.
4. Everything else is stack-dependent. A starter for a language with build profiles needs optional
   profile sections; one for shell scripts needs formatting and quoting rules instead. Do not add a
   section to match another starter's shape when the stack has nothing to put in it.
5. Add a row to the table above.
6. Add an entry to `framework/CHANGELOG.md`.

Starters differ because the stacks differ. The three required sections are the contract the rest of
the framework relies on; heading order and depth below them are the author's call.

---

*Clarity Framework – Agents*
