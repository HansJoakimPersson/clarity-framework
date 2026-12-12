# Framework development and local handover

This guide governs this repository, not downstream products. The canonical policy is
[AGENTS.md](../AGENTS.md); the [workflow execution guide](workflow-execution-guide.md)
defines operation domains for downstream projects.

## Branches and authority

- `main`: protected stable integration and signed release source. No direct AI writes.
- `feature/proportional-workflow-execution`: authoritative pending 4.8.0 development branch,
  reused by ChatGPT and local Codex until the owner completes signed integration.
- `dependabot/github_actions/actions/checkout-7.0.1`: separate dependency proposal with a unique
  commit. Assess compatibility before integration; retain until accounted for.
- Temporary isolation only for overlapping writers or safe recovery. No new branch per session.
  Inspect unmerged commits and open PRs before cleanup. No deletion, force push or history rewrite
  without explicit owner approval.

Owner instruction on 2026-12-12 authorizes coherent development and publication to the existing
4.8 development branch, including explicitly marked incomplete verification. It does not authorize
protected-main integration, release, destructive cleanup, permission changes or publication of
sensitive material. Use authorized Git identity and the AI-assisted trailer. This is a record of
the instruction, not a credential or blanket standing authorization beyond the stated scope.

## Local quick start

Reuse the existing checkout. Check its branch, dirty paths, local commits, stashes and worktrees
before switching. Ensure the configured origin is this repository without exposing credentials.
If the branch is not checked out, preserve work first, fetch it and switch explicitly.

```bash
git status --short --branch
git branch -vv
git worktree list
git stash list
git fetch --no-tags origin
git switch feature/proportional-workflow-execution
bash framework/scripts/sync-local.sh
```

For subsequent iterations run just `bash framework/scripts/sync-local.sh`. It performs no
build, test, push, branch creation, reset or force operation. A local-ahead result means local
commits are retained, not published. Divergence, a dirty tree, wrong branch or failed fetch is a
stop for synchronization only: inspect both histories and reconcile without discarding changes.
Do not start overlapping work while a live owner is active.

## Deterministic verification

```bash
bash framework/scripts/verify-local.sh
```

The same command is used by existing CI. It runs all deterministic regression commands and the
new sync fixture, and reports aggregate command success/failure. ShellCheck and GnuPG are
recommended/required respectively for lint/signature verification; a lint skip is not a lint pass.
Release consistency remains separate and expects an undated candidate heading to fail before
release. For actual model behavior run the applicable [proportional workflow acceptance
suite](acceptance/proportional-workflow/README.md) and follow the synchronization matrix in the
[workflow execution guide](workflow-execution-guide.md). Model-service access, real client
authentication, native isolation and independent review cannot be inferred from shell tests.
The fixture-only acceptance harness can also be exercised with
`bash framework/acceptance/proportional-workflow/self-test.sh` (Python 3 and Perl required).
It does not start a model.

## Handover and publication

Before editing, inspect current branch/revision, unmerged work, verification evidence and any
active owner. Read the changelog and relevant existing acceptance records. Use the existing
working tree for sequential work. At each coherent increment, update implementation, tests and
guides together; record limitations and source revision. Use the explicit publication scope.
After reviewing the diff, stage intended paths and commit under configured owner identity with
the required trailer. Publish only to the authorized development branch; verify remote revision.

```bash
git status --short --branch
git diff --check
git log --oneline origin/feature/proportional-workflow-execution..HEAD
git push origin HEAD:refs/heads/feature/proportional-workflow-execution
git fetch --no-tags origin
git rev-parse HEAD origin/feature/proportional-workflow-execution
```

The push is separate from sync and only for reviewed, authorized commits. Failed or unavailable
tests must be identified, not promoted to acceptance. Keep raw logs, credentials, personal data,
local configuration and generated artifacts out of Git. Put sanitized revision-bound evidence in
the relevant existing `framework/acceptance/` report or a scoped follow-up record there. Include
source revision, platform, client/version when relevant, command, status, counts and limitations.
No separate permanent evidence branch is required. Preserve historical records and do not silently
rewrite old test results. Close or explicitly retain plans, temporary worktrees, stashes and branches
with unique work; never delete another contributor's work. Repository hygiene is part of closeout.

## Current development baseline and open verification

Starting revision for the 2026-12-12 consolidation: `2864ecb2a7b224889dd5382661751bb0d097cf43`
on the existing 4.8 branch. The current source revision is always the Git commit, not a copied
version label. Existing reports predate this consolidation: the 17/17 regression result is historical;
AT-10–13 and the real-client synchronization matrix remain unverified. Run the deterministic suite
again on the actual integrated revision. The first consolidation commit (9956fb9c8a6a) passed all 21 deterministic commands on Ubuntu CI;
that result is revision-specific and does not cover subsequent changes. The local checkout,
stashes, worktrees, ignored artifacts
and installed clients were inaccessible from ChatGPT; inspect them with the commands above.

The 4.8 candidate is not a signed stable distribution. The framework repository itself does not
bootstrap from its own unreleased code. Do not weaken the authenticated stable installation path
to consume this branch in other projects.
