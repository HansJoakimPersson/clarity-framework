---
name: framework-update
description: Use when an existing Clarity project needs a framework version update or a managed skill installation.
---

# Framework Update (framework-update)

Bring this project to the shape the owner-selected stable Clarity release prescribes without losing
project-owned content.

The installed copy of this skill is the trusted bootstrap entry point. Only after authenticating the
pinned release may its `skills/framework-update/SKILL.md` and scripts govern the rest of the run.

Do not dispatch other agents. Perform the update in this session.

## Ownership and authority

Read the target release's `README.md` **Ownership** section first; it is normative.

- **Framework-owned:** `AGENTS.md`, `CLAUDE.md`, and each Clarity-managed skill name listed in the
  project's `docs/00-ai-context.md`. Replace these from the target release.
- **Project-owned:** `docs/`. Preserve its authored content while lifting active standard documents
  to the target template structure.
- **Everything else:** untouched.

Never delete project-owned content, never touch source code, and never wildcard across all skills.

The project's documents may not carry the template names: a project that writes in another language
often names `03-architecture.md` something else. The AI Context "Where is more context?" table maps
each canonical template name to the project's file. Use that mapping for every `docs/NN-*.md` step
below; when a document has no canonical name recorded and the match is not obvious from its
content, that mapping is one Escalation decision, and the answer is recorded in the table.

Routine upgrades are **Delegated** when every write is deterministic, reversible, and
content-preserving. Stop only for an **Escalation** or **Reserved** condition such as ambiguous skill
ownership, ambiguous document mapping, project-authored content inside a retired managed-skill
directory, a project that is ahead of the target release, a locally edited framework-owned file, or
a project rule that reserves framework commits.

`CLAUDE.md` must end as exactly `@AGENTS.md`. If it currently contains project-specific rules,
move each rule first to its unambiguous home under `docs/`. If destination or meaning is ambiguous,
leave `CLAUDE.md` untouched and escalate before deleting anything.

Skill ownership is name-scoped. If the Clarity-managed setup block or its `skills:` line is absent,
ownership is ambiguous: present the discovered Clarity-looking names as one Escalation decision and
record the resolved list before replacing any skill.

## Preconditions

- Run from the project root of a Git repository.
- The ordinary updater supports Embedded runtime placement. If the project declares a nonempty
  `local-only-skills:` list, stop before changes. The security guide describes separate experimental
  placement, restoration and version-compatible cross-release candidate preparation. These are not
  automatic upgrades or profile conversion; structural migration still requires reviewed content mapping.
- Git and a trusted source route are available: upstream access or an explicitly configured
  authenticated offline bundle cache.
- Unrelated source/build/test/application changes may remain dirty and staged.
- A dirty update-surface path is a blocker: `AGENTS.md`, `CLAUDE.md`, `.gitignore`,
  `docs/NN-*.md`, or either runtime copy of a skill shipped by the target release or already listed
  as managed by the project.
- An untracked `framework-update` directory copied only to bootstrap this run is allowed.

When the scope check blocks, it has changed nothing and its hint says what clears it: an ordinary
commit of the listed paths, made by whoever owns that work. Do not stash, reset, or commit them as
part of the update. A blocked path whose name ends in a space and a number (`SKILL 2.md`) is a
possible sync-client conflict copy; its name proves nothing about its content. See "Conflict copies" below.

The shell snippets below are written for `bash` and `zsh` alike. Keep `${NAME}` braced where a
colon follows it: zsh reads `$NEW:skills` as a modifier on `$NEW`, not as `$NEW` followed by text.

## Step 1 — Resolve and authenticate the target release

The owner supplies `CLARITY_RELEASE_TAG`, `CLARITY_RELEASE_OBJECT` and `CLARITY_RELEASE_SIGNER`
from a trusted channel, with the enrolled OpenPGP public key in the local keyring. Do not fetch
trust pins from an unverified checkout. Stop if a pin or key is unavailable; never fall back to
an unsigned release or another tag. See the native security guide for initial migration and optional trusted cache preparation.

```bash
# clarity-verify-release:start
# Run from the trusted owner environment, never from downloaded project code.
clarity_verified_commit() (
  set -eu
  reject() { printf 'REJECT: %s\n' "$*" >&2; exit 1; }
  repo=$1
  tag=$2
  oid=${CLARITY_RELEASE_OBJECT:-}
  signer=${CLARITY_RELEASE_SIGNER:-}
  printf '%s\n' "$tag" | grep -Ex 'v[0-9]+\.[0-9]+\.[0-9]+' >/dev/null || reject 'stable tag pin required'
  printf '%s\n' "$oid" | grep -Ex '[0-9a-f]{40}' >/dev/null || reject 'full tag-object pin required'
  printf '%s\n' "$signer" | grep -Ex '[0-9A-F]{40}' >/dev/null || reject 'enrolled OpenPGP fingerprint required'
  export GIT_NO_REPLACE_OBJECTS=1
  actual=$(git -C "$repo" rev-parse --verify "refs/tags/$tag") || reject 'tag missing'
  [ "$actual" = "$oid" ] || reject 'tag ref differs from owner pin'
  [ "$(git -C "$repo" cat-file -t "$oid")" = tag ] || reject 'annotated tag required'
  raw=$(git -C "$repo" cat-file tag "$oid") || reject 'tag unreadable'
  commit=$(printf '%s\n' "$raw" | sed -n '1s/^object //p')
  printf '%s\n' "$commit" | grep -Ex '[0-9a-f]{40}' >/dev/null || reject 'invalid target'
  [ "$(printf '%s\n' "$raw" | sed -n '2p')" = 'type commit' ] || reject 'direct commit required'
  [ "$(printf '%s\n' "$raw" | sed -n '3p')" = "tag $tag" ] || reject 'embedded tag name differs'
  [ "$(git -C "$repo" cat-file -t "$commit")" = commit ] || reject 'commit missing'
  status=$(git -C "$repo" -c gpg.format=openpgp -c gpg.program=gpg -c gpg.openpgp.program=gpg verify-tag --raw "$oid" 2>&1) || reject 'signature invalid or key unavailable'
  printf '%s\n' "$status" | awk -v expected="$signer" '
    $1=="[GNUPG:]" && $2 ~ /^(BADSIG|ERRSIG|NO_PUBKEY|REVKEYSIG|EXPKEYSIG|EXPSIG|KEYEXPIRED|SIGEXPIRED|FAILURE)$/ { bad=1 }
    $1=="[GNUPG:]" && $2=="VALIDSIG" {
      n++; if (NF >= 12 && $12==expected) valid++
      else if (NF==11 && $3==expected) valid++
    }
    END { exit !(bad != 1 && n==1 && valid==1) }
  ' || reject 'signature does not match enrolled primary fingerprint'
  printf '%s\n' "$commit"
)
# clarity-verify-release:end

export GIT_NO_REPLACE_OBJECTS=1
TMP=$(mktemp -d) || exit 2
NEW=${CLARITY_RELEASE_TAG:-}
if [ -n "${CLARITY_PREPARE_RELEASE:-}" ]; then
  case "$CLARITY_PREPARE_RELEASE" in /*) ;; *) exit 2 ;; esac
  sh "$CLARITY_PREPARE_RELEASE" "$TMP/cf" "$NEW" >/dev/null || exit 2
else
  # Cache/offline settings require the separately trusted helper; never silently use the network.
  [ -z "${CLARITY_RELEASE_CACHE:-}" ] && [ "${CLARITY_RELEASE_OFFLINE:-0}" = 0 ] || exit 2
  git -c core.hooksPath=/dev/null clone --quiet --no-checkout --filter=blob:none \
    https://github.com/HansJoakimPersson/clarity-framework "$TMP/cf" || exit 2
fi
NEW_COMMIT=$(clarity_verified_commit "$TMP/cf" "$NEW") || exit 2
NEW_VERSION=${NEW#v}

git -C "$TMP/cf" -c core.hooksPath=/dev/null checkout --quiet --detach "$NEW_COMMIT" || exit 2
[ "$(git -C "$TMP/cf" rev-parse HEAD)" = "$NEW_COMMIT" ] || exit 2
TARGET_UPDATE_SKILLDIR="$TMP/cf/skills/framework-update"
[ -r "$TARGET_UPDATE_SKILLDIR/SKILL.md" ] || {
  printf '%s\n' "Release $NEW is missing framework-update" >&2
  exit 2
}

FRAMEWORK_SKILLS=$(git -C "$TMP/cf" ls-tree -d --name-only "${NEW_COMMIT}:skills" | tr '\n' ',' | sed 's/,$//')
PROJECT_MANAGED_SKILLS=''
if [ -r docs/00-ai-context.md ]; then
  # Older authenticated releases may not ship the shared reader.
  if [ -f "$TARGET_UPDATE_SKILLDIR/scripts/metadata.sh" ]; then
    PROJECT_MANAGED_SKILLS=$(bash "$TARGET_UPDATE_SKILLDIR/scripts/metadata.sh" field \
      docs/00-ai-context.md skills no) || exit 2
  else
    [ "$(grep -c '^skills:' docs/00-ai-context.md || true)" -le 1 ] || exit 2
    PROJECT_MANAGED_SKILLS=$(sed -n 's/^skills:[[:blank:]]*//p' docs/00-ai-context.md \
      | sed -E 's/[[:blank:]]*,[[:blank:]]*/,/g; s/[[:blank:]]*$//')
  fi
fi

bash "$TARGET_UPDATE_SKILLDIR/scripts/check-update-scope.sh" \
  --framework-skills "$FRAMEWORK_SKILLS" \
  --managed-skills "$PROJECT_MANAGED_SKILLS"
```

The detached checkout is the **only** release source for this run. Never copy from `main` or another
branch. Read `$TMP/cf/README.md` and then the target release's copy of this skill. If it differs
from the installed copy, continue using the target procedure; do not combine old procedure text with
new release files.

Clean up `$TMP` when the run completes or aborts.

## Step 2 — Establish current project state

Determine the current framework version in this order:

1. `Framework version` in `docs/00-ai-context.md`;
2. a `*Clarity Framework vX.Y.Z*` footer in an active standard project document;
3. no marker — treat every active standard document as needing a structural check.

Normalize a leading `v` before comparison.

Read the project's Clarity-managed setup block when present:

```text
agents-starter: <name or none>
skills: <comma-separated managed names, or leave empty for none>
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
```

Leave `skills:` empty when the project manages no Clarity skills. Do not write `none`; it would be
interpreted as a skill name. Documentation-only projects can remain without a managed agent runtime.

If the project already reports `$NEW_VERSION`, still verify that the selected starter and every
managed skill exist, match the target release, exist identically in both runtime roots, and are not
ignored by Git. A matching version marker alone is not proof of a complete update.

Then let the target release inspect the project. The script writes nothing:

```bash
INSPECT_RC=0
bash "$TARGET_UPDATE_SKILLDIR/scripts/inspect-project.sh" \
  --target-root "$TMP/cf" --target-version "$NEW_VERSION" > "$TMP/inspect.out" || INSPECT_RC=$?
cat "$TMP/inspect.out"
case "$INSPECT_RC" in 0|3) ;; *) exit 2 ;; esac
```

It reads the starter, the managed skill list, and the current version from the AI Context; pass
`--starter`, `--managed-skills`, `--current-version`, or `--docs` when the project records them
elsewhere. Independently authenticate the recorded installed release using its own owner-supplied
tag/object/signer pins and the trusted verifier, even when its tag is present in the target clone.
Extract the verified commit's bytes into a fresh private snapshot and supply it with `--base-root`
on the inspection command. Verify that the authenticated identity matches the recorded release;
legacy records without pins require independent owner confirmation. The inspector does not
authenticate the supplied directory itself. Never use a mutable or project-controlled base.
If the base cannot be authenticated, differing installed content requires reconciliation, not
automatic replacement. Every line it prints is an instruction for the steps below:

| Line | Meaning | Action |
| --- | --- | --- |
| `DECISION ahead` | The project records a newer version than the selected stable tag | **Stop.** Replacing would downgrade the project. Report both versions; never "update" backwards |
| `DECISION starter-ahead` | `AGENTS.md` carries a newer starter version than the target ships | Stop as above for `AGENTS.md` only; the rest of the update may continue when the user says so |
| `DECISION non-regular` / `ownership-collision` | Unsafe payload type or ambiguous managed ownership | Preserve and reconcile before replacement |
| `DECISION starter-missing` | The recorded starter is not in the target release | Escalation: ask which starter replaces it |
| `DECISION local-edit <file>` | A framework-owned file differs from the release the project records, so someone edited it | Show the diff. Move each project rule to its home under `docs/` when unambiguous, then replace; otherwise Escalation. Never replace it silently and never keep it silently |
| `RENAMED old -> new` | A managed skill was renamed (`skills/RENAMES` in the target) | Step 3, "Renamed managed skills" |
| `RETIRED name` | A managed skill is gone and has no successor | Step 3, "Retired managed skills" |
| `NOTE unknown-base` | No separately authenticated comparison base was supplied | Obtain its authenticated source or reconcile before replacing differences |
| `DECISION unknown-base` | Installed content differs and the installed base is unavailable | Stop the affected replacement until the baseline or project content is reconciled |
| `NOTE pair-drift` / `differs` / `missing` | A runtime copy is absent, or differs from its twin or from the target | Replace only after any associated decisions are resolved |
| `NOTE conflict-copy` | Potential sync-conflict copies sit in the update surface | "Conflict copies" below |
| `NOTE template-copy` | The project keeps its own copy of the templates | Report in step 7; see "New optional artifacts and orphans" |
| `NOTE doc-name` | An active document has no canonical template name | Resolve through the AI Context table as described under Ownership |
| `NOTE pool-syntax` | The AI Context uses a model-pool syntax the target release no longer reads | "Model pool syntax" below |
| `NOTE new-skill` | The target ships a skill the project does not manage | Report in step 7; "Add a skill to a managed project" below when the user wants it |

The final `INSPECT managed=… decisions=N notes=N` line is the summary. `decisions=0` means nothing
in the inspection needs a human.

## Step 3 — Build the update set

### Framework-owned

- When the authenticated target ships `framework/scripts/render-starters.sh`, run
  `bash "$TMP/cf/framework/scripts/render-starters.sh" --check` before replacing a starter;
  any mismatch blocks the update. Older authenticated releases without it retain their exact-copy
  procedure. Replace `AGENTS.md` with the matching generated starter from `$TMP/cf/agents/`.
  Never generate from consumer-owned fragments or overwrite unreconciled project rules.
- For each managed skill still shipped by the target release, replace both exact runtime directories
  from `$TMP/cf/skills/<name>/`; remove stale files inside those two directories first.
- Verify each runtime pair with `diff -qr`.
- `project-driver` works alone for Direct/Planned tasks. `plan-driven-build` is required only for
  selected Orchestrated or Persistent execution. Do not install an undeclared dependency or
  configure a runtime just to update framework-owned files.
- A managed `project-driver` replacement includes its complete nested runtime payload — scripts,
  prompts, and tests. Never copy only `SKILL.md`; the Mission Runner, completion-audit prompt,
  authority resolver, and mission controller are part of the managed skill.
- Ensure `CLAUDE.md` contains exactly `@AGENTS.md`, migrating existing project rules first.
- Narrow `.gitignore` only when required to keep managed runtime copies versioned; preserve ignores
  for local settings, caches, credentials, and machine-only state.

Framework-owned differences from the target release are expected only when their provenance
is established. Resolve all affected DECISION findings before replacing any payload. Preserve
unique content, including mode changes, retired names and conflict-looking files. An unknown
base is not evidence that an installed difference is framework-owned.

### Renamed managed skills

The target release's `skills/RENAMES` lists every skill name the framework has replaced, as
`old-name new-name since-version`. For each `RENAMED old -> new` line:

1. Install the new name from `$TMP/cf/skills/<new>/` into both runtime roots.
2. Remove the two exact directories of the old name — Delegated when both hold only framework-owned
   files, exactly as for a retired skill; otherwise Escalation.
3. Rewrite the `skills:` line in the AI Context setup block to the new name.
4. Search the project's documents for the old name and the old path
   (`grep -rn '<old>' docs/ --include='*.md'`). Update references in active documents; leave
   `docs/archive/` alone. Report the count.

A renamed skill is an update of the same skill, not an optional new one: do not report it as
"available" and do not leave the old directory beside the new one.

### Conflict copies

A name ending in a space and a number can indicate a sync conflict, but does not prove a duplicate.
Compare each candidate with its intended counterpart, including nested files and executable modes.
Preserve any unique content and block affected replacement until reconciled. A managed directory
replacement must not implicitly remove such files. Even an identical untracked copy may only be
removed under the user's applicable cleanup authority; never delete tracked or unique work based
on a filename. Recommend a Git worktree outside the synced directory when appropriate.

### Model pool syntax

`NOTE pool-syntax` means the AI Context still carries a form the target `plan-driven-build` does
not parse. Rewrite it in place, changing no model choice:

- `--local-fallback NAME` in a documented dispatch command becomes a pool entry `cli:NAME` at the
  end of that level's pool.
- A bare provider name in a pool line becomes `cli:NAME`; an aimux profile stays a bare name.

Read the target `skills/plan-driven-build/setup.md`, "Which CLI runs a dispatch", for the current
grammar, and add the AI Context to `UPDATE_PATHS`.

### Retired managed skills

If a project-managed skill name is absent from the target release, it is retired. Removing its two
exact runtime directories and the name from the managed setup block is Delegated **only** when both
directories contain framework-owned copies with no project-authored additions. Otherwise escalate
before removal.

### Project-owned active documents

For each existing `docs/NN-*.md` with a corresponding target template:

1. Use the target template as the structural destination.
2. Move filled-in project passages to the matching section **unchanged**. For compacted templates,
   replace demonstrably unmodified framework explanatory text with the target guidance; never
   remove a project-authored rule, value, mandate or restriction as if it were boilerplate. If
   provenance is unclear, retain the passage and flag it for review.
3. Keep new template sections with their placeholder text when the project has no content yet —
   unless the section cannot apply to this project (a deployment section in a library, a UI section
   in a CLI). Write `Not applicable – <reason in one line>` there instead of leaving placeholders
   that the next reader has to decide about again. When it is unclear whether a section applies,
   keep the placeholder and list it in step 7.
4. Re-attempt placement of any existing
   `## Parked content (no matching section in current template)` entries.
5. Put content that still has no matching home under that exact parked-content heading.
6. Preserve project metadata such as owner/status/date except the framework version fields stamped
   later.
7. Preserve the existing Development synchronization mandate, restrictions and provenance. If
   adopting the new section, add it as `not-authorized` unless the project owner explicitly
   authorizes a scope; a framework update cannot create publication authority.

If a target structure splits one existing passage in a way that has materially different reasonable
mappings, stop on that document as Escalation. Straightforward heading/semantic mappings are
Delegated.

A framework update is a **structural migration, not a retention sweep**. New lifecycle rules such as
archiving completed stories, superseded ADRs, resolved debt, or old incidents apply to subsequent
project work. Do not retroactively move historical content to `docs/archive/` during the upgrade
unless the user separately requested that cleanup.

### New optional artifacts and orphans

- New framework skills not already managed: report them as available with a one-line use/trigger
  description. Do not install them automatically. A skill listed in `skills/RENAMES` as the
  successor of a managed one is not new; see "Renamed managed skills".
- A project copy of the templates (`docs/templates/`, `templates/`, or wherever `NOTE template-copy`
  points): the framework does not own it and the update does not touch it. Report it with its
  version and say that it is now stale; the project either deletes it (templates are read from the
  release when needed) or asks for it to be refreshed, which is a separate, explicit request.
- New templates not already used: report them as available. Add one autonomously only when existing
  documented project intent makes it clearly required without inventing product content.
- Files no longer shipped by the framework but not covered by retired managed-skill handling:
  report them with a recommendation. Check target/history before calling a rename an orphan.

These are non-blocking unless ownership is ambiguous.

### Add a skill to a managed project

Use this when the user asks for a framework skill the project does not manage yet. It is the same
operation whether it happens during an update or on its own; on its own, resolve and pin the
release the project already records (step 1 with the corresponding owner-supplied pins).

1. Copy the complete directory from the pinned checkout into both runtime roots — never `SKILL.md`
   alone, and never from `main`. A new managed name must have no existing payload in either
   runtime root. Check both destinations (including ignored paths) before writing either.
   An occupied path requires ownership/content reconciliation; do not adopt, delete or overwrite
   a third-party skill merely because its name matches. Run this from the project root using an
   exclusive writer and the authenticated source:

   ```bash
   SKILL_NAME=plan-driven-build
   (
     set -e
     case "$SKILL_NAME" in ''|*[!a-z0-9-]*|-*) exit 2 ;; esac
     for root in .agents/skills .claude/skills; do
       for path in "${root%/*}" "$root" "$root/$SKILL_NAME"; do
         if [ -L "$path" ]; then
           printf 'Symbolic runtime path: %s\n' "$path" >&2; exit 2
         fi
       done
       if [ -e "$root/$SKILL_NAME" ]; then
         printf 'Occupied runtime path: %s\n' "$root/$SKILL_NAME" >&2; exit 2
       fi
       [ ! -e "$root" ] || [ -d "$root" ] || exit 2
       [ ! -e "${root%/*}" ] || [ -d "${root%/*}" ] || exit 2
     done
     test -f "$TMP/cf/skills/$SKILL_NAME/SKILL.md" || exit 2
     for root in .agents/skills .claude/skills; do
       mkdir -p "$root" || exit 2
       mkdir "$root/$SKILL_NAME" || exit 2
       cp -pR "$TMP/cf/skills/$SKILL_NAME/." "$root/$SKILL_NAME/" || exit 2
     done
   ) || exit 2
   diff -qr ".agents/skills/${SKILL_NAME}" ".claude/skills/${SKILL_NAME}"
   ```

If copying fails, preserve the partial directory for inspection and reconcile before retrying.
   Do not record the name as managed or commit until the full payload verifies.

2. Install dependencies only for selected execution forms; `project-driver` needs
   `plan-driven-build` for Orchestrated/Persistent execution, not Direct/Planned.
3. Make sure neither copy is ignored (`git check-ignore -v .claude/skills/${SKILL_NAME}/SKILL.md`
   must print nothing); narrow `.gitignore` if it is.
4. Add the name to the `skills:` line of the AI Context setup block.
5. Configure runtime only when that execution form is selected. For actual dispatch, read
   `setup.md` and establish model pools, build environment, preflight, gate and rollout budget.
   Missing optional runtime values do not block installation or documentation work.
6. Suggest the client permission rules the skill ships (`settings.example.json` beside its
   `SKILL.md`). They are a convenience in the client's own settings, separate from the
   `clarity-authority` block, and the user adds them; the update does not write client settings.
7. Run the verifier with the new list, then commit the two directories, the AI Context, and any
   `.gitignore` change together:

   ```bash
   bash "$TARGET_UPDATE_SKILLDIR/scripts/verify-managed-runtime.sh" \
     --target-root "$TMP/cf" --managed-skills "$FINAL_MANAGED_SKILLS" --smoke yes
   ```

## Step 4 — Classify and continue

Record a compact update summary: detected version → target tag, exact framework-owned replacements
and removals, active document structural merges, unrelated dirty paths accepted by the checker, and
non-blocking optional/orphan findings.

Continue directly when all operations are Delegated. Do not create a universal "approve update"
checkpoint.

For one real Escalation/Reserved condition, present only that decision and stop. Resume the same run
after it is resolved.

## Step 5 — Apply

Apply only the update set from Step 3 using files from the detached target checkout.

Never use broad deletion or copy commands over `.agents/`, `.claude/`, `skills/`, or `docs/`.
A managed skill replacement may delete only:

```text
.agents/skills/<managed-name>/
.claude/skills/<managed-name>/
```

Keep a logical `UPDATE_PATHS` set containing every path changed by this run. Pre-existing staged
source changes may remain staged; do not reset, unstage, or include them.

## Step 6 — Stamp, verify, and commit

Stamp the target version in **active standard project documents only** (`docs/NN-*.md`):

- update the `Framework version` field in `docs/00-ai-context.md`;
- fill or add the `Framework source` header row with the authenticated tag, full tag-object ID,
  verified commit and enrolled signer fingerprint, using `| **Framework source** | tag=TAG; tag-object=OBJECT; commit=COMMIT; signer=FINGERPRINT |`. Never use a previous source record as trust enrollment;
- update existing `*Clarity Framework vX.Y.Z*` footers;
- refresh the Clarity-managed setup block when the starter or managed skill list changed.

Do **not** rewrite `docs/archive/`; archived records describe historical states.

Add every stamped active document to `UPDATE_PATHS`, even when version stamping is its only change.
A stale active marker makes the next update report the wrong starting point.

Before committing, verify:

- `CLAUDE.md` is exactly `@AGENTS.md`;
- every managed skill pair passes `diff -qr`;
- neither managed runtime copy is ignored by Git;
- all active standard framework markers equal `$NEW_VERSION`;
- no source/build/test/application path was modified by this run;
- unrelated pre-existing staged paths remain staged but outside `UPDATE_PATHS`.

Then re-read the final managed-skill list from the updated AI Context and run the target release's
runtime verifier against the **installed** copies:

```bash
FINAL_MANAGED_SKILLS=''
if [ -f docs/00-ai-context.md ] && [ ! -L docs/00-ai-context.md ] && [ ! -L docs ]; then
  FINAL_MANAGED_SKILLS=$(bash "$TARGET_UPDATE_SKILLDIR/scripts/metadata.sh" inventory \
    docs/00-ai-context.md skills yes) || exit 2
elif [ -e docs/00-ai-context.md ] || [ -L docs/00-ai-context.md ] || [ -L docs ]; then
  exit 2
fi

bash "$TARGET_UPDATE_SKILLDIR/scripts/verify-managed-runtime.sh" \
  --target-root "$TMP/cf" --managed-skills "$FINAL_MANAGED_SKILLS" --smoke yes || exit 2
```

This verification is release-critical, not optional. For a managed `plan-driven-build` it proves
that both runtime roots hold the complete payload — dispatcher, supervisor, health and evidence
tools, every prompt — that `dispatch.sh` is executable, and that the installed copy passes its own
regression tests on this machine. For a managed `project-driver` it proves that
both runtime roots contain the target release's exact Mission Runner, conditional handoff rules,
completion-audit prompt, mission controller, authority resolver and routing helper. The local
fixture tests do not require live AI clients. Verify dispatch payload and watchdog tests only
when that skill is managed. Required persistent completion controls remain unchanged. A successful version stamp without this runtime
verification is an incomplete framework update.

Generate the exact commit script **after stamping** with the target release renderer:

```bash
bash "$TARGET_UPDATE_SKILLDIR/scripts/render-update-commit.sh" --version "$NEW_VERSION" \
  --path AGENTS.md \
  --path <each-other-update-path> > "$TMP/commit-update.sh"
bash -n "$TMP/commit-update.sh"
```

Always commit through the renderer; do not write the `git add`/`git commit` by hand. It accepts
exact managed skill directories and project Markdown/agent/ignore paths, rejects broad roots,
archive and source paths, and uses literal Git pathspecs from the project root.
The caller still reviews actual ownership and the complete update diff, including explicit
mapped documents. It leaves staged work outside those paths staged and uncommitted,
and produces the same message for every project. The renderer also auto-includes tracked active
`docs/NN-*.md` carrying a Clarity marker. That is a backward-compatibility safeguard for older
updater procedures that rendered before stamping. A project commit hook that rejects the message
format is a project rule: adapt the message in the generated script, not the path list.

Inspect the generated `UPDATE_PATHS`. Before an AI-assisted update commit, add the actual
`AI-assisted: Tool (Model)` trailer as a separate message paragraph in the rendered commit command;
retain the exact path list and subject, use the authorized human Git identity and signing policy,
and omit an unknown model. Recheck the script syntax after adapting its message.
If commits are Delegated, execute:

```bash
bash "$TMP/commit-update.sh"
```

If commits are Reserved, do not execute it; preserve the generated block for handoff.

After a Delegated commit, verify the commit contains only update paths and unrelated previously staged
paths remain staged and uncommitted.

## Step 7 — Hand back

Report, in this order:

1. Anything that still needs human action: Escalation/Reserved items, new empty sections, parked
   content, conflict copies left in place, a stale project copy of the templates, client permission
   rules worth adding, and optional new skills/templates worth considering.
2. Framework-owned replacements/removals/renames and confirmation that both runtime copies match
   and are not ignored.
3. Active project documents structurally merged/stamped, plus orphans/recommendations.
4. The update commit SHA when Delegated; otherwise the renderer's exact commit block.

5. Whether the original product objective and its next acceptance criterion remain intact;
   report any required real-client discovery check separately from payload verification. State
   the next action: resume the existing objective, reconcile a specific blocker, or complete an
   unrun required check. Do not start a new product objective or restart orchestration merely
   because the framework changed.

Do not ask for routine confirmation after a successful Delegated update.

## Notes

- Upgrade directly to the owner-selected authenticated stable tag; do not replay intermediate releases.
- A project edit inside a framework-owned file is not preserved by default. Project rules belong in
  `docs/`; if you discover such content before replacement, move it only when its destination is
  unambiguous, otherwise escalate.
- A new optional skill is not a migration requirement merely because the target release ships it.
- The target tag, not the installed updater version and not repository `main`, defines the run.
- An update never moves a project backwards. If a project records a version newer than the
  selected tag, stop rather than replacing newer files with older ones.
- Between updates, `verify-managed-runtime.sh --smoke no` against a checkout of the recorded
  release is a cheap project-gate check that the managed skills are still the released ones.
