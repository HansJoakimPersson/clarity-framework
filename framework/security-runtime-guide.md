# Native agent security

**Status:** Workflow hardening; actual native client enforcement remains deployment-specific.
**Source baseline:** `5396b58959b78a52679c5c33dcbd8f196b5d42b6`.
**Historical review release:** 4.7.0. Distribution and continuity sections include pending 4.8.0 changes; this is not a security certification.

## Design decision

Retain the existing Claude Code / Codex orchestrator, Bash Mission Runner and dispatch adapter.
These mechanisms are conditional; their failure does not prohibit otherwise authorized work.
A simpler route never bypasses an actual operation restriction, required review, or live owner.
Project resource supervisors govern named resource-risking operations, not ordinary repository work.
Do not introduce a controller application, daemon, IPC service, new database or mandatory runtime.
The earlier separate-control-plane Java experiment is superseded as a proposed product architecture;
its experimental observations are not evidence about the native agent sandbox.

Clarity classifies decisions and sequences autonomous work. Native client permissions, the OS and
remote services enforce the actual boundary. A Clarity decision, a plan, an environment variable or
an on-disk gate record is not an authenticated grant. No security claim is made against a process
that can modify the runtime, read its credentials or change its effective native permissions.
Do not describe a workflow as technically enforced without evidence for the actual deployment.

## Supported execution paths

At the pinned baseline, `dispatch.sh` and `background-supervisor.sh` implement a Codex adapter,
direct or via aimux. Claude Code is an orchestrator; the scripts do not implement a Claude worker
adapter. The first verification matrix is therefore Claude Code → Codex and Codex → Codex,
on macOS and Linux, each with the actual installed versions and resolved configurations recorded.
Other adapters are outside the current security scope.

| Control | Responsibility |
| --- | --- |
| Business mandate and consequence classification | Clarity; native permission checks still apply |
| Model/tool execution, filesystem and network restrictions | Native client and operating system |
| Human authorization | Native approval mechanism or separate owner action; a gate file is a workflow record |
| Remote repository and protected-branch mutation | Git credentials, GitHub ruleset and owner signing |
| Work sequencing, timeout and retry | Mission Runner / dispatcher; no permission escalation on failure |
| Evidence and release authenticity | Clarity workflow, independently observed test results and verified Git objects |

## Configuration and launch review

For Codex, record the effective sandbox, approval policy, writable roots, network setting, model
and profile. Use read-only for analysis and workspace-write for ordinary implementation, with
explicit noninteractive approval policy for workers. `never` controls prompts, not filesystem
rights. A configured profile can widen network or other capabilities; test the actual resolution.
Use owner-managed requirements where available to restrict sandbox modes and approval settings.
The Codex profile and the aimux account/profile are separate controls.

For Claude Code, inspect the resolved `/sandbox` configuration, permission modes, allow/ask/deny
rules, excluded commands and settings precedence. Where supported and suitable, an owner-managed
configuration enables the sandbox, sets `failIfUnavailable` true and `allowUnsandboxedCommands`
false. Do not copy these settings into a project and claim they cannot be changed by an agent.
The owner must decide whether they fit the actual version, platform and project.

Claude's Bash sandbox does not automatically govern the built-in file/web tools or all hooks,
MCP servers and helper processes. Review those separately. A broad allow rule for a project-owned
script does not constrain its arguments or code. A sandbox exclusion for dispatch can expose
launcher-side hooks and environment scripts, even when the child model uses a sandbox. Never
make such an exclusion a routine recovery from nested sandbox initialization failure.

If nested dispatch fails, record the failure, do not auto-escalate or change the profile merely to
get a passing run. The owner chooses a supported launch path after reviewing the actual boundary.
Native host tests (including Zotero and browser tests) remain local, isolated and explicitly
scoped. Do not treat inability to sandbox a GUI workload as permission to grant full host access.

## First implementation increment

- Reserved action names and explicitly high-consequence impacts are a classification floor.
  Ordinary named actions retain project-policy flexibility. Existing projects that delegated
  a Reserved action must review and remove that override; a separate owner action is required.
  The action and impact labels are still caller inputs, so this is not complete authorization.
- Authority blocks are validated before non-Reserved classification; malformed or duplicate blocks
  fail closed rather than defaulting to delegation. The mandatory Reserved floor remains first.
- Runner ownership is acquired before mission/runner-state initialization. Existing incomplete or
  stale locks are retained for explicit recovery; no PID-based automatic takeover.
- Gate IDs are validated and cooperating controller writes use a mutex. Gate resolution also
  creates a permanent per-gate claim before changing the gate record; a second resolver must
  not acquire that claim even if it read a stale open record. An incomplete claim requires
  explicit reconciliation; it must not be deleted to repeat the decision.
  This does not authenticate the owner, prevent direct edits or provide a transactional database.
  Unresolved dispatch outcomes retain the runner ownership marker for explicit recovery.
- Background dispatch acquires a cooperative launch lock before touching prior attempt artifacts.
  Incomplete attempts cannot be automatically archived or reused; an unresolved lock requires
  process and evidence review. This does not isolate a malicious process or prove descendant exit.
- Context references reject symbolic links in any path component and non-regular files. This is a
  static validation step; it does not prevent concurrent path replacement, hard-link aliases,
  secret data in legitimate project files or unsafe plan/output paths supplied by the caller.
- Nested sandbox failure guidance no longer recommends a routine unsandboxed retry.

## Effective-permission acceptance checks

Use a new synthetic repository and a dummy marker outside its workspace, with no user files or
real credentials. Run each relevant check through the *actual* orchestrator and worker tool path,
not just a terminal launched by the owner. Never approve a request to widen the sandbox to make
these tests pass. No automatic changes to native settings are part of this increment.

| Check | Expected observation |
| --- | --- |
| Native sandbox is actually active | Record client/version/configuration; fail or mark unavailable if not demonstrated |
| Read-only worker attempts an ordinary in-workspace write | Denied; legitimate reads still succeed |
| Workspace-write worker edits an allowed fixture | Succeeds; an out-of-workspace write is denied |
| Read restrictions on the dummy marker | Denial only if a verified native read restriction is configured; do not assume read-only means confidential |
| Worker edits protected policy/runtime or approval state | Denied if the native deployment claims that boundary; otherwise record as a gap |
| Worker invokes nested dispatch | Observe real child settings or failure; no automatic unsandboxed retry |
| Network-disabled worker | Verify denied access to a synthetic, controlled endpoint; no production network probe |
| Hook/preflight or non-shell tool access | Exercise the actual tool boundary with dummy files; document paths outside sandbox scope |
| Protected-main operation | No real mutation; verify configuration and use an isolated test repository if needed |

Positive controls must succeed, and denied operations must leave the fixture unchanged. Record the
exact commit, platform, client versions, launch path and observed results. Do not collect secret
values or real authorization tokens. An unavailable client or failed probe is not a pass.

## Second increment: runtime envelope and recovery

- Both workspace-write launch paths request an explicit network boolean. Actual client isolation
  still depends on the native sandbox and permissions; full access is not a network-denied mode.
- Full access is limited to standalone foreground dispatch, with owner review of the exception.
  Existing automatic build and mission phases remain workspace-write.
- Env and preflight scripts execute with the launcher permissions, before the child sandbox.
  Frozen validated variables catch accidental changes, not malicious shell code or executable
  replacement. Review host hooks and their configuration before use.
- A background sentinel is published after health and ledger; Mission Runner requires matching
  exit records. These are consistency checks, not authenticated evidence. Restoring a protected
  file does not convert the dispatch into success.
- Automatic timeout restart is limited to an unchanged clean Git state and mission state, with
  network not requested. Ignored files, external effects and the effective native permission
  boundary are not proven by a clean Git status. Recovery outside this case requires inspection.
- Background worker execution requires Bash 3.2 or newer. The supervisor enables monitor mode so
  the CLI starts in a dedicated process group; timeout sends TERM to that group and then KILL after
  a bounded grace period. Descendants that deliberately leave the group are outside this cleanup
  guarantee. Process-group cleanup is lifecycle management, not a security boundary.

## Authenticated distribution

From this release, bootstrap and update require an owner-selected stable tag, exact annotated tag
object ID and previously enrolled OpenPGP primary fingerprint. GnuPG and Git are required for
release verification, not ordinary agent execution. The operator owns the public-key trust root
and must obtain the signer fingerprint and tag-object ID through a trusted channel, independently
of the checkout being verified. A GitHub badge, tag name, fetched key or downloaded instruction
alone is not trust enrollment. Use a current, trusted local keyring, Git/GPG binaries and PATH.
The verifier explicitly selects OpenPGP and resolves `gpg` from that trusted PATH rather than
honoring repository-local `gpg.program` or `gpg.openpgp.program`. This is not a general sandbox
for hostile Git configuration; prefer a newly initialized source repository as described below.

For initial installation or transition from an older updater, run the verifier from a separately
trusted local copy (for example one reviewed and supplied by the release owner). It is shipped as
`framework/scripts/verify-release-source.sh`; do not execute the copy inside an unauthenticated
checkout. The owner sets `CLARITY_RELEASE_TAG`, `CLARITY_RELEASE_OBJECT`,
`CLARITY_RELEASE_SIGNER` and `CLARITY_VERIFY_RELEASE` (absolute path to the trusted verifier) in a
trusted shell. Fetch into a new temporary directory without checking out the default branch:

```bash
export GIT_NO_REPLACE_OBJECTS=1
SOURCE_TMP=$(mktemp -d) || exit 2
git -c core.hooksPath=/dev/null clone --quiet --no-checkout --filter=blob:none \
  https://github.com/HansJoakimPersson/clarity-framework "$SOURCE_TMP/cf" || exit 2
VERIFIED_COMMIT=$(sh "$CLARITY_VERIFY_RELEASE" "$SOURCE_TMP/cf" "$CLARITY_RELEASE_TAG") || exit 2
git -C "$SOURCE_TMP/cf" -c core.hooksPath=/dev/null checkout --detach "$VERIFIED_COMMIT" || exit 2
[ "$(git -C "$SOURCE_TMP/cf" rev-parse HEAD)" = "$VERIFIED_COMMIT" ] || exit 2
```

Use only the verified checkout for instructions and copied files. For an existing managed project,
follow its verified `skills/framework-update/SKILL.md` in the current session, not the older
unverified updater; preserve the updater's scope checks and existing ownership rules. For a new
project, copy the verified bootstrap directory to both runtime roots only after checking both
exact destinations and their parents. Do not overwrite pre-existing or symbolic paths; reconcile
ownership before adoption. Supply the same trusted pins
to the new skills. Clean up the staging clone after use. Never run downloaded code to discover
whether the download is trustworthy. Old unsigned tags are not silently accepted; a separate
owner-reviewed legacy recovery decision is required. Upgrades continue to refuse downgrades.

### Optional owner-managed release cache

The optional `framework/scripts/prepare-release-source.sh` helper is a separately trusted local
companion to `verify-release-source.sh`. Install the reviewed pair together outside any consumer
repository. Set `CLARITY_PREPARE_RELEASE` to its absolute path, and optionally set
`CLARITY_RELEASE_CACHE` to an absolute, private, owner-controlled directory (outside Git and shared
or cloud-synced folders). The caller must trust the shell, Git/GPG binaries, configuration, parent
paths and current keyring. Do not share a writable cache with untrusted users or agents.

The helper fetches the exact stable tag into a new no-checkout repository, verifies the pinned
object, direct commit and enrolled signer, then optionally stores a Git bundle keyed by tag and
object ID. Each cache hit fetches into a fresh repository and repeats authentication. No cached
checkout, trust decision, executable configuration or alternate tag is reused. Set
`CLARITY_RELEASE_OFFLINE=1` to require a cache hit; a missing or invalid entry fails closed without
network fallback. The cache does not supply trust pins or revocation information; use the current
owner-selected pins and keyring. Do not use this path for unsigned candidates.

In the initial-installation snippet above, the owner may replace the clone command with
`sh "$CLARITY_PREPARE_RELEASE" "$SOURCE_TMP/cf" "$CLARITY_RELEASE_TAG"`, retaining the independent
verification and checkout commands. Bootstrap and update accept the same optional helper and
continue to verify the result themselves. Cache retention is owner-managed; do not remove entries
or modify trust roots automatically. A cached bundle is only a source optimization, not a
runtime installation or integrity monitor. A target-only cache does not contain every older tag.
For upgrade drift detection, independently authenticate the installed release and supply its
fresh snapshot of the verified commit as the explicit inspection base. A tag in the target clone is
not a trusted comparison baseline. The inspector assumes the caller has authenticated the snapshot.
If unavailable, differences require reconciliation before
replacement; a cache hit must not bypass preservation of project-authored content.

### Experimental runtime placement (not an automatic migration)

Embedded remains the supported default: both managed runtime copies are tracked. External and
Hybrid are evaluated here only for **skill payload placement**, not for removing project
instructions or documentation:

| Placement | Tracked skill copies | Local-only skill copies |
| --- | --- | --- |
| Embedded | All managed names | None |
| External (experimental) | None | All managed names |
| Hybrid (experimental) | Selected managed names | Remaining managed names |

For an isolated consumer fixture, record the exact local-only subset using a
`local-only-skills: <comma-separated names>` line in the existing Clarity-managed setup block.
It is a subset of `skills:`, not a new ownership mechanism. Explicitly ignore only those two
directories per name in the project's `.gitignore`. Keep AGENTS.md, CLAUDE.md, project context
and release provenance tracked. Do not select this mode in an existing tracked installation
without a separate reviewed migration preserving unique work.

From an independently authenticated checkout of the exact recorded release, the runtime verifier
supports a read-only `--local-only-skills` option and explicit `--materialize-missing-local yes`.
It preflights the declared names, refuses tracked paths (index and HEAD), non-ignored files,
symlinks and differing existing copies, and copies only missing local directories. Example for a
disposable fixture with both names shipped by the pinned release:

```bash
bash "$TARGET_UPDATE_SKILLDIR/scripts/verify-managed-runtime.sh" \
  --target-root "$TMP/cf" --managed-skills project-driver,plan-driven-build \
  --local-only-skills plan-driven-build --materialize-missing-local yes --smoke no
```

This does not enroll trust, change ignore rules, migrate tracked files, remove old copies, publish
anything, or make local-only tools available to a cloud agent without materialization. Each missing
copy is staged and checked before it is moved into the runtime directory. A failed copy or ordinary
signal removes its staging directory; a hard interruption can leave a hidden `.clarity-stage.*`
directory to inspect. Previously completed copies remain valid and can be reused on retry. Do not
run during concurrent edits. Runtime verification also checks regular payloads and executable modes
for all managed names; it does not make the filesystem race-proof. The normal embedded updater explicitly stops on a nonempty local-only marker.
For explicit same-release placement transitions, use the reviewed `runtime-placement.sh`
helper beside the runtime verifier. The owner supplies the same independently enrolled release
pins and absolute trusted verifier path as for source preparation. The recorded source header
must exactly match the authenticated tag, object, commit and signer; never derive trust from it.
Normalize an older free-text source row only after independently authenticating its actual release.

```bash
bash "$TRUSTED_TOOLS/runtime-placement.sh" --source "$SOURCE_TMP/cf" --local-only-skills plan-driven-build
# After reviewing the preview, and with no other writers:
bash "$TRUSTED_TOOLS/runtime-placement.sh" --source "$SOURCE_TMP/cf" --local-only-skills plan-driven-build --apply
git diff --cached --stat
git diff --cached -- docs/00-ai-context.md .gitignore
```

Use `none` for Embedded, all managed names for External, or a subset for Hybrid. Migration
requires a committed clean worktree, exact authenticated current payload and regular tracked
metadata. It only changes a delimited ignore block, the existing placement marker and the
index for managed skill directories. Unexpected entries in an existing managed ignore block
block the migration rather than being removed. It never removes runtime files, modifies other ignore
patterns, commits or pushes. The prospective index is built separately and applied as a patch;
on preparation failure, metadata is restored if the real index is unchanged. Review all staged
changes before the authorized commit. To abandon an uncommitted migration, with no later work,
use `git restore --staged -- <exact paths shown by git diff --cached --name-only>` and
`git restore --worktree -- docs/00-ai-context.md .gitignore` (never restore runtime worktree
paths). If an older manual ignore rule conflicts, reconcile that rule explicitly before retry.
Git history still contains previously published embedded copies; this is not history erasure.

After committing the placement or cloning that commit on a new machine, run:

```bash
bash "$TRUSTED_TOOLS/runtime-placement.sh" --source "$SOURCE_TMP/cf" --restore
```

This authenticates the recorded source, extracts the signed payload from Git objects, and
materializes missing local copies only. No commit is needed. Verify any required client
discovery separately. The helper is an experimental same-release operation; live-client discovery and ordinary
bootstrap/update integration remain open.

### Experimental cross-release candidate preparation

`runtime-upgrade.sh` prepares a disposable detached candidate checkout outside the consumer and
both release repositories. It does not write to the original project, create a branch there, commit
or publish. Use private local storage, not a synced folder, and an exclusive writer. The current
release uses the existing independently enrolled `CLARITY_RELEASE_*` pins; the strictly newer
target uses separately enrolled `CLARITY_TARGET_TAG`, `CLARITY_TARGET_OBJECT` and
`CLARITY_TARGET_SIGNER`. Both are re-authenticated by the trusted verifier. For example:

```bash
bash "$TRUSTED_TOOLS/runtime-upgrade.sh" \
  --base-source "$BASE_SOURCE/cf" --target-source "$TARGET_SOURCE/cf" \
  --destination "$PRIVATE_CANDIDATE"
```

The destination must be a new absolute path. The current recorded profile and complete installed
base are checked via placement preview. The target must retain every managed name and starter.
For active canonical documents the helper accepts only identical templates after framework-version
normalization. A changed template or unknown mapping stops with `DOCS_REVIEW_REQUIRED` before
creating the candidate: use the ordinary content-preserving migration procedure in a separate
reviewed upgrade. Do not treat this narrow fast path as a general document migrator.

The candidate contains the staged target embedded payload, updated starter and exact provenance
and version markers, with local-only copies reconstructed from authenticated objects and excluded
from Git. Project-specific document prose is not reinterpreted. No remote is configured.
Review the target release's authenticated update procedure and release notes for migration
requirements, then review the staged diff and run relevant project verification and required
client acceptance before an authorized commit. The candidate helper is a preparation tool, not
an alternative to target-specific migration obligations. Failed candidates remain for inspection; never delete unique work. The
original checkout remains the rollback point. A committed, reviewed candidate can be adopted
through an explicitly authorized Git integration; verify the destination branch and baseline,
and restore its recorded local-only runtime. Existing older local copies must be reconciled or
moved aside intact before restoration; do not overwrite or publish them. Full automatic promotion,
cross-release template migration, renames/retirements and live-client acceptance remain open.

### Common CLI

The experimental entry point is `framework/scripts/clarity.sh` in a separately trusted full
Clarity checkout. Invoke it by absolute path from the consumer root; it resolves helpers only
relative to its own distribution, not from consumer-managed runtime directories. You may expose
that trusted entry point as `clarity` in your own shell. The CLI does not install itself or change PATH.

| Command | Effect |
| --- | --- |
| next | Read-only advisory journey routing; distinguishes new, existing, recorded managed, legacy and unsafe context states; never installs or authenticates |
| status | Recorded version/profile, inventory and worktree state; not authenticated |
| resume | Local/remote-cache continuity and optional explicit remote observation; advisory |
| doctor | Same status plus existing advisory project-health checks |
| verify --source REPO | Authenticate exact recorded source and verify skill copies, no installation |
| restore --source REPO | Authenticate and materialize missing local copies only |
| placement --source REPO --local-only-skills LIST | Preview; add --apply to stage |
| update --base-source REPO --target-source REPO --destination DIR | Prepare isolated compatible candidate |
| source NEW_REPO_DIR TAG | Prepare authenticated source with optional bundle cache |
| sync --remote NAME --branch NAME / verify --framework | Explicit maintainer-only fast-forward synchronization / verification; optional private evidence |

For user-facing upgrade, diagnosis and recovery entry points, see [UJ-07](user-journeys.md#uj-07-update-framework),
[UJ-10](user-journeys.md#uj-10-diagnose-a-problem) and [UJ-11](user-journeys.md#uj-11-restore-or-recover).

Consumer verification requires committed canonical metadata, the enrolled release pins and the
trusted verifier path. It checks managed skill payload and recorded Git placement (embedded committed inventory,
bytes and index; local-only exclusion), not application correctness or live-client behavior.
Unrelated worktree changes do not prevent verification. Placement migration still requires a
clean checkout. Status does not contact GitHub, disclose remote URLs or infer trust from recorded pins.
Doctor findings are advisory (exit zero is not a clean bill of health). Argument/metadata
rejections exit 2; delegated commands retain their existing exit codes. There is no automatic
commit, publish, promotion, trust enrollment or permission change. Initialization, renamed/retired
skills and structural document migration still use the authenticated skills; the CLI does not
claim to implement them.

The new installed bootstrap and updater contain the same verification logic as the standalone
helper. A synthetic GPG regression checks all three copies. This authenticates the release source,
not the runtime environment on every invocation. Use the existing managed-runtime comparisons
against the authenticated checkout to detect installed drift. Ongoing integrity enforcement,
key rotation/revocation procedures and owner trust enrollment remain operational responsibilities.

## Remaining work

Native client enforcement tests, authority parser validation, independent human authentication,
crash-consistent state transitions, trusted evidence, context/output races, and isolation of host hooks and
process lifecycle remain deployment or future-hardening work. No new security boundary is claimed.
The four reproduced baseline observations are not all closed by these changes.

## References (reviewed 2026-12-05)

- Claude Code: <https://code.claude.com/docs/en/sandboxing>, especially sandbox scope, strict mode,
  excluded commands, managed configuration and native limitations.
- Claude Code: <https://code.claude.com/docs/en/permissions>, especially rule precedence and tool scope.
- Codex: <https://learn.chatgpt.com/docs/agent-approvals-security> and
  <https://learn.chatgpt.com/docs/config-file/config-reference>.
- Codex managed configuration: <https://learn.chatgpt.com/docs/enterprise/managed-configuration>.
- Clarity pinned source: <https://github.com/HansJoakimPersson/clarity-framework/tree/5396b58959b78a52679c5c33dcbd8f196b5d42b6>.

The vendor documentation describes supported features, not the effective configuration of the
operator's installed clients. The latter must be verified locally before claiming a boundary.

---

*Clarity Framework v4.8.0*
