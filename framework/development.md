# Framework development and local handover

This guide governs development of Clarity Framework itself. The repository policy is in
[AGENTS.md](../AGENTS.md). Historical session evidence is preserved in the dated snapshots under
[archive](archive/development-guide-2026-12-21.md); use this guide and the [current development
plan](local-development-plan.md) for active instructions and status.

## Branch authority

For the 2026-12-22 consolidation, `feature/clarity-4.8-development` is the authoritative source
branch. The owner authorized signed integration into `main`, publication of the new
`feature/clarity-lifecycle-and-efficiency` branch, archival refs, and removal of redundant active
branches and worktrees. Preserve the configured human Git identity and signing key, and include
the required AI-assisted trailer in every AI-assisted commit. Do not rewrite or force-push history.

After consolidation, `main` and `feature/clarity-lifecycle-and-efficiency` are the only active
branches. The feature branch starts at consolidated `main`. Archived source refs are retained under
`refs/archive/2026-12-22/` and are not active development branches. Version 4.8.0 remains
Unreleased. Do not create a release tag or start GitHub Actions.

At the start of work, inspect the branch, status, refs, stashes and worktrees. Fetch before making
branch decisions. Stop and reconcile divergence explicitly; never discard unique work to make a
fast-forward succeed.

```bash
git status --short --branch
git branch -avv
git worktree list
git stash list
git fetch origin
```

## Verification

Run the canonical deterministic suite locally whenever scripts, templates, policy or verification
tooling change:

```bash
bash framework/scripts/verify-local.sh
```

Keep raw revision-bound evidence outside Git. Record the exact tested source, platform, tool
versions, command counts and any skipped or failed checks. Documentation-only changes should run
their relevant checks and state what was not run. Missing ShellCheck is a skip, not a lint pass;
the synthetic OpenPGP regression must use a disposable keyring, never the owner's keyring.

Local verification comes before optional hosted verification. This repository's workflow is
`workflow_dispatch` only; do not dispatch it without the owner's explicit authorization. A
documentation-only evidence commit made after a suite run is not itself the tested source; state
both revisions clearly.

## Current acceptance limits

Historical exact-source macOS and Linux results are summarized in the [current development
plan](local-development-plan.md), with detailed source-bound records in the
[historical evidence snapshot](archive/local-development-plan-2026-12-21.md) and archived guide.
They do not establish acceptance of a later revision. Real Codex and Claude journey outcomes,
effective native controls, independent journey review and measured efficiency remain open. Linux
verification must be repeated on the selected source with the required tools available.

## Release boundary

Clarity Framework 4.8.0 remains Unreleased. Releases are manually prepared and tagged only by the
release owner after local release checks, version consistency, template footer checks and an
authorized signed annotated tag. See [AGENTS.md](../AGENTS.md) for the complete release procedure.
