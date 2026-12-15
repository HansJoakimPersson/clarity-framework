---
name: finishing-a-development-branch
description: Use when work on a branch is believed complete and ready to merge, or when closing out a branch after its work landed.
---

# Finishing a Development Branch

Use the authorized human Git identity and actual `AI-assisted: Tool (Model)` trailer(s) for
AI-assisted integration commits. Follow the repository's signing rules and authenticated release
requirements; an exception to commit signing does not make an unsigned tag an authenticated stable
Clarity source. Verify attribution after push.

Believing a branch is done is not the same as it being mergeable, and merging is not the same as
the branch being finished.

## Guardrails

- Run the actual verification the branch's work requires — tests, build, the plan's Definition of
  Done — before calling it ready. See the `verification-before-completion` skill.
- Confirm the diff matches what is being claimed: no debug code, no unrelated changes, no file left
  half-migrated. Scan the whole diff, not only the files you remember touching.
- Report local commits, source/evidence publication refs, verification, integration and release
  states independently. Publish a development branch or evidence only when the owner-maintained
  synchronization mandate authorizes that exact repository/ref; verify the remote revision after
  pushing. If no mandate exists, leave the branch local and report it as unpublished.
- Classify the integration boundary before asking. Merging an orchestrator-created temporary branch
  or `.worktree` back into the task's owning branch is Delegated after verification. A merge or push
  to a shared branch follows the explicit publication mandate and authority contract. A delegated
  task-branch push classification alone is not publication authorization; protected branches retain
  their built-in Reserved status.
- After integration, verify the target revision contains the intended change. For merge/fast-forward,
  check ancestry; for squash/rebase, compare the integrated content and traceability. Do not require
  a merge commit for a valid fast-forward or infer integration from a branch name.
- Close the tracking issue or plan and preserve durable decisions, evidence and follow-ups. Inventory
  unique commits, dirty paths, stashes, worktrees, remote refs and open reviews before cleanup.
  Remove only verified redundant temporary artifacts within applicable cleanup authority; retain the
  authoritative development branch and any unresolved or unowned work. Destructive cleanup and
  remote branch deletion require their own applicable authorization; never force or discard work.

## What this is not

Not a requirement to squash history or follow one specific Git workflow — the project's own
branching convention decides that. This is about the branch's actual state matching what everyone
believes about it before it disappears.

## Integration contract

When used by `plan-driven-build`, receive the final verification result, changed-path summary, open
findings, branch state, authority contract, and release requirement. Perform Delegated internal
integration and cleanup directly, including verified worktree-to-owning-branch merges. Return evidence
for any remaining external transition. Stop only when that transition is Escalation or Reserved;
do not manufacture a human gate for reversible repository plumbing.
