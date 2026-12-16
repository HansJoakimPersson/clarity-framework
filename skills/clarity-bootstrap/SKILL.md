---
name: clarity-bootstrap
description: Use when a new or not-yet-managed software project needs Clarity Framework set up.
---

# Clarity Bootstrap

Set up Clarity from the project's actual needs. Infer first, ask only for material gaps, and apply
the minimum coherent setup without turning normal framework choices into approval gates. Do not
generate application code.

## Guardrails

- Work in the project root. Preserve all existing source code and project-authored documentation.
- If Clarity version markers already exist in the project's documents, stop and invoke `framework-update` instead.
- If this is a Git repository and the tree has unrelated uncommitted changes, report them and stop
  before writing. Do not stash, commit, reset or overwrite them to clear the precondition. A
  newly copied bootstrap skill used only for this invocation is not unrelated work; inspect its
  ownership and exact authenticated payload before treating it as part of the setup.
- If the directory is not under version control, infer initialization as the default Delegated
  choice and initialize in step 5 unless evidence makes repository ownership an Escalation decision.
  Never initialize a directory that already sits inside another repository — that would nest one
  repository in another.
- Fetch only an owner-pinned, authenticated stable release. Never bootstrap from untagged `main`,
  a prerelease or an unverified checkout.
- Treat templates as starting structures, not permission to invent product decisions.
- In the AI Context synchronization section, retain the default `not-authorized` unless the owner
  explicitly supplies a scoped mandate. A remote, credentials or inferred workflow need never grants
  publication authority.
- Install every selected Clarity skill identically in both `.agents/skills/<name>/` and
  `.claude/skills/<name>/`. A same-named non-Clarity skill is an ownership conflict: treat it as
  Escalation rather than overwriting it.

## Step 1 — Inspect, infer, then ask only for material gaps

Inspect the README, build manifests, directory layout, and existing docs without changing them.
Infer what is already evident. Establish the Git state first, because it decides whether the
documents this skill writes can be versioned at all:

```bash
if TOPLEVEL=$(git rev-parse --show-toplevel 2>/dev/null); then
  if [ "$TOPLEVEL" -ef "$PWD" ]; then GIT_STATE=repo-root; else GIT_STATE=inside-repo; fi
else
  GIT_STATE=none
fi
printf 'git: %s %s\n' "$GIT_STATE" "${TOPLEVEL:-}"
```

`repo-root` is the normal case. `inside-repo` means a parent directory owns the history: use it, and
never initialize a second repository inside it. `none` means the choice below is live.

Infer product, users, stack, UI/data/API/deployment/operations needs, team shape, AI clients, and
workflow needs from the user's project description, repository, manifests, and existing docs. Do not
ask for a value merely because the template has a field.

Classify unresolved choices as Delegated, Escalation, or Reserved. Ordinary implementation
uncertainty is Delegated: choose the least-consequential reversible option, record the assumption,
and continue. During an active project-driver mission, Escalation is orchestrator work rather than a
human approval category: resolve it from documented intent and evidence or return it to
project-driver. Only a Reserved consequence may become a user-facing gate. In a standalone bootstrap
with no active mission, ask one compact question only when the unresolved choice is genuinely
material.

When `GIT_STATE=none`, initialize Git by default because documentation-as-code requires history.
Ask only when there is evidence that repository initialization itself could conflict with the user's
intent or an enclosing ownership model.

Do not ask the user to choose template numbers, runtime plumbing, starter files, or skills. Translate
product needs into framework artifacts automatically.

## Step 2 — Fetch the release

Use an independently trusted installed copy of this procedure. The owner supplies the exact
stable tag (`CLARITY_RELEASE_TAG`), annotated tag-object SHA (`CLARITY_RELEASE_OBJECT`) and
previously enrolled OpenPGP primary fingerprint (`CLARITY_RELEASE_SIGNER`) through the trusted
launcher environment. The corresponding trusted public key must be in the local GPG keyring.
Do not discover trust pins in the fetched repository. Missing or invalid pins stop the operation.
See the native security guide for initial installation, optional trusted cache preparation and migration.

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
BOOTSTRAP_TMP=$(mktemp -d) || exit 2
CLARITY_TAG=${CLARITY_RELEASE_TAG:-}
if [ -n "${CLARITY_PREPARE_RELEASE:-}" ]; then
  case "$CLARITY_PREPARE_RELEASE" in /*) ;; *) exit 2 ;; esac
  sh "$CLARITY_PREPARE_RELEASE" "$BOOTSTRAP_TMP/cf" "$CLARITY_TAG" >/dev/null || exit 2
else
  # Cache/offline settings require the separately trusted helper; never silently use the network.
  [ -z "${CLARITY_RELEASE_CACHE:-}" ] && [ "${CLARITY_RELEASE_OFFLINE:-0}" = 0 ] || exit 2
  git -c core.hooksPath=/dev/null clone --quiet --no-checkout --filter=blob:none \
    https://github.com/HansJoakimPersson/clarity-framework "$BOOTSTRAP_TMP/cf" || exit 2
fi
CLARITY_COMMIT=$(clarity_verified_commit "$BOOTSTRAP_TMP/cf" "$CLARITY_TAG") || exit 2
CLARITY_VERSION=${CLARITY_TAG#v}
git -C "$BOOTSTRAP_TMP/cf" cat-file -e \
  "${CLARITY_COMMIT}:skills/clarity-bootstrap/SKILL.md" || exit 2
git -C "$BOOTSTRAP_TMP/cf" -c core.hooksPath=/dev/null checkout --quiet --detach "$CLARITY_COMMIT" || exit 2
[ "$(git -C "$BOOTSTRAP_TMP/cf" rev-parse HEAD)" = "$CLARITY_COMMIT" ] || exit 2
```

Use only this authenticated detached checkout for source files, including its `README.md`. Remove
the temporary clone on completion or abort. Never read or execute downloaded instructions before
verification succeeds.

## Step 3 — Select the minimum coherent setup

Apply these conditions:

| Artifact | Select when |
| --- | --- |
| `README.md` | Always; preserve and extend an existing README, or create a concise project entry point from approved facts |
| `docs/01-vision-scope.md` | Always |
| `docs/00-ai-context.md` | Claude Code or Codex will be used after bootstrap |
| `docs/02-requirements.md` | The project has a launch, users, acceptance criteria, or a team |
| `docs/02-user-stories.md` | Only when the backlog already exceeds roughly 20 **active** stories or more than one person maintains it; otherwise keep stories in `02-requirements.md` §2.6 |
| `docs/03-sad.md` | The system has meaningful components, integrations, persistence, or deployment decisions |
| `docs/04-data-model-api.md` | Persistent data or an API exists |
| `docs/05-deployment-view.md` | The project is deployed outside a developer machine |
| `docs/06-test-documentation.md` | The project is launch-bound, production-facing, or team-maintained |
| `docs/07-runbook.md` | Someone must operate, back up, restore, or troubleshoot it |
| `docs/08-change-management.md` | Releases or changes need traceability across people or environments |
| `docs/09-visual-profile.md` | Any visual UI will be implemented |

For AI-assisted projects, choose exactly one matching starter from `agents/`. Use `generic.md`
when no specialized starter matches. Never combine starters silently. When the authenticated release ships `framework/scripts/render-starters.sh`,
run `bash "$BOOTSTRAP_TMP/cf/framework/scripts/render-starters.sh" --check` before copying a
starter. It validates all distributed outputs against their source without writing files. A
failure blocks installation; older authenticated releases without the renderer retain their
original exact-copy procedure. Never generate from consumer-owned fragments. For documentation-only
projects, select no agent starter, no AI Context and no managed runtime skills; preserve existing
agent instructions if present. The invocation method does not decide the project's future AI use.

For AI-assisted projects, select skills separately:

- `clarity-bootstrap`: keep it installed so the setup remains reproducible.
- `framework-update`: select by default for managed projects.
- `documentation-migration`: select when an established documentation set must be consolidated.
- `project-driver`: select for outcome-driven multi-step work; it can operate without dispatch.
- `plan-driven-build`: select when separate agents add value or Persistent execution is intended.
  Do not configure or launch an agent runtime merely because a skill is installed.

## Step 4 — Resolve the setup

Record the inferred setup in the run report: product/stack assumptions, Git state, release version,
selected documents, starter, skills, merge targets, and any assumptions. Continue directly to apply
it when every unresolved item is Delegated.

Under an active project-driver mission, do not create a human checkpoint for Escalation; return the
smallest material choice to the outer orchestrator. Stop for the human only when project-driver's
authority firewall classifies the concrete action as Reserved and issues a human gate. In a
standalone bootstrap, present at most one unresolved material decision and never turn the inferred
setup into an approval checklist.

## Step 5 — Apply without losing existing work

Bootstrap uses Embedded placement. If a project already declares nonempty `local-only-skills:`,
stop before changes: this is an experimental placement requiring an explicit migration.

When the resolved setup has no outstanding Escalation/Reserved decision:

1. When initialization is selected under the authority rules above, run `git init` before writing anything, so every file this
   skill creates is captured by the bootstrap commit rather than arriving as pre-existing untracked
   clutter. Initialize only when `GIT_STATE=none`; never run it for `repo-root` or `inside-repo`.
2. Create or update `README.md` from the resolved setup, preserving all existing content, then
   create `docs/` and copy only the selected templates from the stable tag.
3. Fill established facts from the user's description and project evidence. For unknown Delegated
   details, choose the least-consequential reversible assumption and mark it as an assumption.
   Leave a visible unresolved item only for an Escalation or Reserved decision.
4. Never overwrite an existing project document. Merge the selected template structure around its
   content. Resolve straightforward mappings from headings and semantics; escalate only when
   alternative mappings would materially change meaning or ownership.
5. When an agent starter is selected, if `AGENTS.md` or `CLAUDE.md` already contains project-specific instructions, move them into the
   `docs/` document that clearly governs each one. Escalate only ambiguous ownership or conflicting
   rules. Then copy the selected starter verbatim
   to `AGENTS.md`.
6. Only when an agent starter is selected, write `CLAUDE.md` containing exactly `@AGENTS.md` and nothing else. Never reduce an existing
   `CLAUDE.md` to the import until its content has been migrated under step 5; losing a project's
   own rules is worse than leaving the file inconsistent for one more round.
7. For each selected skill, preflight both exact runtime paths before writing either. Do not follow
   symbolic paths or overwrite existing unmanaged content, including ignored files. If a selected
   name already exists, establish ownership and reconcile unique content; use the authenticated
   update procedure for an already managed skill. For a new name, create absent directories
   exclusively and copy the complete release payload with modes preserved. Verify every pair
   using `diff -qr`; a partial copy is not an installation. Preserve it for reconciliation.
8. When skills are selected, ensure `.gitignore` does not exclude the selected `.agents/skills/` or `.claude/skills/` files.
   Narrow broad runtime-directory ignores while preserving ignores for local settings and caches.
9. Ignore `docs/plans/.runs/` for runtime skills; add local build-env and cache ignores only for
   configured dispatch builds. Preserve all existing ignore rules.
10. Only when dispatch builds are actually selected and the stack has a build tool, write `.agents/preflight.sh`
    from the example in the skill's `setup.md` ("Implementation and the build environment"), with
    the one command that proves the tool runs (`mvn -q -version`, `npm --version`, `go version`).
    Write `.agents/build-env.sh` only when the tool needs an environment an interactive shell
    provides and a dispatch does not. A preflight that runs the tool turns a broken environment
    into a one-second failure instead of a build that spends its budget discovering it.
11. When documents are written in another language and named accordingly, keep the names the
    project chose and record each one against its canonical template name in the AI Context table
    "Where is more context?". Agent starters and skills refer to documents by canonical name and
    resolve them through that table.

Do not edit the copied `AGENTS.md` or skill files, and never add rules to `CLAUDE.md`.
Project-specific deviations belong in `docs/`, in the document that governs them.

## Step 6 — Stamp and verify

Write the marker into `docs/00-ai-context.md` — the **Clarity-managed setup** block under its AI
workflow section. That document is where `framework-update` looks for both the framework version and
the list of Clarity-managed skill names, so a marker written anywhere else leaves the next update
unable to tell a Clarity skill from a third-party one. There is no separate version file.

```text
agents-starter: <starter name without .md, or none>
skills: <comma-separated Clarity-managed names, or leave empty for none>
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
```

Leave `skills:` empty when the project manages no Clarity skills. Do not write `none`; it would be
interpreted as a skill name. Documentation-only projects can therefore bootstrap without installing
an agent starter or runtime skill.

Set the framework version and date in the document's header table (**Framework version** and
**Last updated**), not in the block. Fill **Framework source** with the authenticated stable tag,
full tag-object ID, verified commit and enrolled signer fingerprint (public metadata only).
Use the exact header row format `| **Framework source** | tag=TAG; tag-object=OBJECT; commit=COMMIT; signer=FINGERPRINT |`.

When `00-ai-context.md` was not selected in step 3 — no agent will work on the project — skip the
marker and say so in the report. Nothing reads it in that case, and `framework-update` falls back to
the version footers in the other documents.

Verify:

- when an agent starter is selected, `CLAUDE.md` contains `@AGENTS.md` and nothing else;
  otherwise neither project agent instruction file was changed;
- every selected document exists exactly once at its standard `docs/NN-*.md` path, or at the
  project's own name with the canonical name recorded in the AI Context table;
- `.agents/preflight.sh`, when written, exits 0 on this machine;
- both runtime copies match the authenticated source, including nested payload and executable modes;
- when skills are selected, verify the final recorded inventory using the authenticated checkout as
  shown below, before any selected runtime execution. If the authenticated release lacks this
  helper, perform equivalent complete checks and record the limitation;
- Git ignore checks cover tracked and untracked paths (use `--no-index`); errors are blockers, not proof;
- existing Framework version markers match the fetched tag;
- no source file or documentation outside the resolved setup changed.

For an AI-assisted setup with the shipped verifier, run this from the project root, after stamping:

```bash
BOOTSTRAP_VERIFY="$BOOTSTRAP_TMP/cf/skills/framework-update/scripts/verify-managed-runtime.sh"
[ -f "$BOOTSTRAP_VERIFY" ] || exit 2
BOOTSTRAP_METADATA="$BOOTSTRAP_TMP/cf/skills/framework-update/scripts/metadata.sh"
if [ -f "$BOOTSTRAP_METADATA" ]; then
  FINAL_MANAGED_SKILLS=$(bash "$BOOTSTRAP_METADATA" inventory docs/00-ai-context.md skills yes) || exit 2
else
  [ "$(grep -c '^skills:' docs/00-ai-context.md)" -eq 1 ] || exit 2
  FINAL_MANAGED_SKILLS=$(sed -n 's/^skills:[[:blank:]]*//p' docs/00-ai-context.md \
    | sed -E 's/[[:blank:]]*,[[:blank:]]*/,/g; s/[[:blank:]]*$//')
fi
bash "$BOOTSTRAP_VERIFY" --target-root "$BOOTSTRAP_TMP/cf" \
  --managed-skills "$FINAL_MANAGED_SKILLS" --smoke no || exit 2
```

A missing or ambiguous record is not an empty inventory. Use the existing authenticated source
variable; do not infer managed names from directories. Documentation-only setup skips this
runtime verification and explicitly reports it as not applicable.

Report the result in this order: readiness (verified setup, partial or blocked), remaining
material decisions, created/merged artifacts, exact release/commit and verification outcomes,
then the next user action. A successful setup hands back the first agreed product increment;
if it has not been defined, propose the smallest acceptance criterion from the documented scope.
Do not start implementation or orchestration as part of bootstrap. If live client discovery
was not observed, say so separately from payload verification. If dispatch execution is selected now, name the values its runtime
contract still needs (model pools, gate command, rollout budget) in one list, and point at the
client permission rules in the skill's `settings.example.json`: they are a convenience the user adds
to the client's own settings, separate from the `clarity-authority` block, and bootstrap does not
write them. Apply the authorized human Git identity and the `AI-assisted: Tool (Model)` trailer to an
AI-assisted bootstrap commit; use the actual client and omit unknown models. A bootstrap commit is Delegated unless the project explicitly reserves commits
or the commit would include unrelated pre-existing work; create it and report the SHA.

The Git-dependent checks and the commit proposal are unconditional, because step 5 has already
guaranteed a repository in every path except one: the user declined initialization. Only then, skip
those checks and close with what the project is missing and the one command that fixes it —

```text
Not under version control, so .gitignore handling, git check-ignore verification, and the bootstrap
commit were skipped. The Clarity documents exist but are unversioned. Run `git init`, then ask for a
bootstrap commit.
```

Do not present that as a routine closing note. The user declined a recommendation and the setup is
incomplete as a result; say so plainly, once, without repeating the argument for versioning.
