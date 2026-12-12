# AGENTS.md – Clarity Framework repository instructions

> Read automatically by Codex and imported by Claude Code through `CLAUDE.md`.
> These instructions govern the framework repository itself, not projects that use it.

## What this repository is

Clarity Framework is a methodology-agnostic documentation framework for software development. It
scales from a personal side project to a team of 20. AI agents are a first-class execution layer
governed by documented decisions, verification gates, and human accountability.

**Three core principles:** Just enough documentation · Documentation as code · Clarity over completeness

**Current version:** 4.8.0

**Repository structure:**

```text
/framework/    – Framework guides, CHANGELOG, and project instructions
/templates/    – Templates to copy into a project's /docs
/agents/       – AGENTS.md starters by stack
/skills/       – Skills to copy into .agents/skills and .claude/skills
```

All framework content is English. Keep file names, headings, placeholders, paths, commands, and
examples in English as well.

## Commit discipline

Work on a task branch when commits cannot be signed by the authorized owner. `main` accepts only
verified signed commits; integrate unsigned work by a signed squash commit, never by a merge
that introduces unsigned ancestors. Do not push unsigned commits to `main` or bypass its ruleset.
One commit is one meaningful, complete unit of change.

**Format:** `[type] Short imperative description`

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

For this repository, the authorized GitHub identity is `HansJoakimPersson`. Preserve the original
AI attribution in signed integration commits. The repository owner configures the GitHub ruleset
for `main`: required signed commits, no force pushes, no deletion and no bypass actors. Agents
without signing capability hand off the prepared branch and verification evidence to the owner.
Do not enable the ruleset until the owner has confirmed a working signing and recovery path.

| Type | When |
| --- | --- |
| `patch` | Corrections, typos, and clarifications |
| `minor` | New sections, templates, or documents |
| `major` | Breaking changes affecting completed documents |
| `docs` | Changes in `/framework` that are not templates |
| `chore` | Repository maintenance and script changes |

A commit is incomplete when it has no CHANGELOG entry, affected guides and templates are inconsistent,
the required version markers were not updated, or a shipped script changed without its regression
test being run. A `patch`, `minor` or `major` change prepares the corresponding version increment
relative to the latest published release. Further changes of the same or lower increment may join
that pending, untagged version; raise it only if the release's required increment increases.
`docs` and `chore` do not automatically increment the version. Record their entries in the pending
version, or in an unversioned `Unreleased` section if no new version is pending.

The repository ships seventeen executable regression tests. Run all of them when any `*.sh` or
`*.awk` under `skills/` or `framework/scripts/` changes. The release-source regression uses
synthetic OpenPGP keys and requires GnuPG locally; it never uses the owner's keyring:

```bash
sh   skills/plan-driven-build/tests/dispatch-test.sh
sh   skills/plan-driven-build/tests/context-pack-test.sh
sh   skills/plan-driven-build/tests/tools-test.sh
bash skills/project-driver/tests/authority-test.sh
sh   skills/project-driver/tests/select-workflow-test.sh
bash skills/project-driver/tests/mission-control-test.sh
bash skills/project-driver/tests/mission-runner-test.sh
bash skills/framework-update/tests/check-update-scope-test.sh
bash skills/framework-update/tests/inspect-project-test.sh
bash skills/framework-update/tests/verify-managed-runtime-test.sh
bash skills/framework-update/tests/runtime-replacement-test.sh
bash skills/framework-update/tests/render-update-commit-test.sh
bash framework/scripts/tests/check-version-consistency-test.sh
bash framework/scripts/tests/verify-release-source-test.sh
bash framework/scripts/tests/check-context-budgets-test.sh
bash framework/scripts/tests/check-skill-snippets-test.sh
bash framework/scripts/tests/lint-shell-test.sh
```

Also run `bash framework/scripts/check-skill-snippets.sh` when a shell snippet in any Markdown file
changes. Orchestrators paste those snippets into zsh as readily as bash, and the check rejects the
constructs the two shells read differently (`"$VAR:text"`, an unquoted `$x_args` list, a word that
starts with `=`).

Also run `bash framework/scripts/check-context-budgets.sh` for any agent-starter or
`templates/00-ai-context.md` change. It enforces the hot-instruction budgets used by CI.
`framework/scripts/lint-shell.sh` runs shellcheck over every tracked `*.sh` file when installed;
`framework/scripts/check-version-consistency.sh` automates release steps 2–4 below.

A green test is necessary, not sufficient: a test that asserts the current output will happily lock
in a defect. When a script's *output* changes — a commit message, a report line, a flag name — read
the assertion as well and confirm it still encodes the rule you meant, not just the behavior you got.

Update all files carrying a framework version:

```bash
git grep -lE 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+|Current version:|\*\*Version:\*\*' \
  -- '*.md' ':!framework/CHANGELOG.md'
```

## Files that move together

| Change | Include |
| --- | --- |
| Template change | Template and any affected guide |
| `templates/plan.md` | Identical `skills/plan-driven-build/plan-template.md`; verify with `diff` |
| Story block in `templates/02-requirements.md` §2.6 | The same block in `templates/02-user-stories.md`. Splitting the backlog moves stories between them, so a field added to one and not the other silently disappears on the move |
| Dispatch prompt change | The matching prompt and `SKILL.md` when placeholders change |
| `plan-driven-build` procedure change | `SKILL.md` holds the steps; anything read only when a situation arises goes in `reference.md`, with a row in its situation table. Keep `SKILL.md` under about 550 lines |
| Shipped script change | The script and its test in the same directory's `tests/` (a skill's or `framework/scripts/`) |
| New file in a managed skill | The required-payload list in `skills/framework-update/scripts/verify-managed-runtime.sh` and the file table in `skills/README.md` |
| Skill rename or removal | A line in `skills/RENAMES`; `framework-update` reads it to carry a project from the old name to the new one |
| Story status vocabulary | `templates/02-requirements.md` §2.3 and both story blocks, `templates/02-user-stories.md`, and the closeout section of `templates/plan.md` |
| Agent starter rule change | The starter's own `vN.M` in its first heading; `framework-update` compares it to detect a project that is ahead of a release |
| Agent starter or AI-context size change | `framework/scripts/check-context-budgets.sh` and its regression test when the policy changes |
| New template | New file, README, and CHANGELOG entry |
| Framework guideline change | Guide and affected templates |
| Release | CHANGELOG, version markers, and annotated Git tag |

At the end of a session, summarize changed files, group them logically, and propose commit messages.
Wait for approval before committing unless a persistent, explicit owner mandate covers this
repository, target branch, and commit scope. A publication mandate does not authorize protected
main integration or release; existing signing and identity rules remain in force.

## Release strategy

Releases are explicit and manually tagged, never automatic.

```text
MAJOR.MINOR.PATCH
  │     │     └── Backward-compatible corrections
  │     └──────── New templates, sections, and additions (backward-compatible)
  └────────────── Breaking changes (require migration of completed documents)
```

Normally a version is prepared before release. Fold unversioned `Unreleased` maintenance entries
into the next pending version. If only maintenance entries are pending and the release owner
requests a release, first prepare a patch-version increment, update every required version marker,
and move the entries into that version's heading. Never reuse an already published release tag.

**When the user triggers a release:**

1. Verify that `git status` is clean.
2. Verify that the version is consistent in every tracked file carrying it:
   `git grep -hoE 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' -- '*.md' ':!framework/CHANGELOG.md' | sort -u`
   must return exactly one line.
3. Verify that no template lost its version footer — that check finds an inconsistent marker but
   not a missing one, and `framework-update` reads these footers to detect a project's version:
   `ls templates/*.md | while read -r f; do grep -q '^\*Clarity Framework v' "$f" || echo "MISSING: $f"; done`
   must print nothing.
4. Date the pending version heading in `framework/CHANGELOG.md`. If earlier headings are still
   undated, they were superseded before they were ever tagged: fold their entries into the version
   being released rather than leaving a heading that points at a tag no project can resolve.
   `grep -c 'Unreleased' framework/CHANGELOG.md` must return `0` before step 5.

   Steps 2–4 can be run in one command: `bash framework/scripts/check-version-consistency.sh`. A
   `FAIL` line names which check failed; the manual commands above remain the authoritative
   definition of steps 2–4. The script also checks that the marker matches the newest changelog
   heading and that every older heading has a tag or a `never tagged` note (skipped in a clone
   without tags). CI runs it on every tag push.
5. Commit `framework/CHANGELOG.md` with subject `[chore] Release vX.Y.Z`, following the commit
   provenance and signing rules above.
6. Create a signed annotated tag using the release owner's configured signing key:
   `git tag -s vX.Y.Z -m "Clarity Framework vX.Y.Z – description"`.
   Verify it with `git tag -v vX.Y.Z` before pushing. If signing is unavailable, hand off to the
   release owner rather than creating an unsigned release tag.
7. Push only the release commit and its tag with `git push --atomic origin main vX.Y.Z`.

The tag is the only source read by `skills/framework-update/`. A project never updates from untagged
`main`, so it does not matter that the version was incremented before the tag exists.

---

*Clarity Framework v4.8.0*
