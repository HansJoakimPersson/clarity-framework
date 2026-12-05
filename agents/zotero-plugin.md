# AGENTS.md - Zotero Plugin v1.0

Guidance for agents developing plugins for the Zotero desktop application. A Zotero plugin is
privileged code running inside somebody else's application and library, not a browser extension,
a standalone website, or a Node.js process. Protect the host, the user's research data, and the
responsiveness of the application as part of every change.

## Clarity Documents

- This file is framework-owned and replaced on every framework update. Project rules belong in
  `docs/`, which the framework never overwrites.
- Documents are named here by canonical template name. When the project names one differently,
  the "Where is more context?" table in `docs/00-ai-context.md` gives its path.
- Change a document in the section that owns the fact. Do not append dated notes or progress logs,
  and give a new ADR the highest existing number plus one.

## How To Use This Guide

- Always follow **Core Rules**. Apply the remaining sections only when the task touches their
  subject. The project's documents in `docs/` take precedence; report security, data integrity,
  or acceptance-boundary conflicts.
- Infer the stack from repository evidence. Do not impose TypeScript, a scaffold, toolkit, UI
  framework, database, or external runtime on a working project merely because it is common.

## Core Rules

### Operating Principles

- Use the authorized human Git identity for AI-assisted commits; add `AI-assisted: Tool (Model)`
  (omit unknown model; repeat for distinct contributors). Sign commits when available and official
  release tags always, unless explicitly exempted. Never spoof identities or rewrite published
  history without approval; verify attribution after push.
- Deliver the complete scope, not a skeleton or mock-only substitute. Avoid unrelated refactors,
  formatting, and dependency churn. Preserve host behavior, library integrity and public contracts.
- Never weaken safeguards. Isolate host access behind narrow adapters; keep domain logic testable
  without Zotero and use meaningful types at module boundaries.
- Resolve reversible decisions from evidence; do not invent APIs, requirements or compatibility.
- Development, build, packaging and required verification must be runnable locally without a
  CI/CD service. Remote CI is optional, never a prerequisite or a substitute for local host
  evidence. Do not enable or rerun remote workflows without project authorization.

### Workflow

1. Read `AGENTS.md` and `docs/00-ai-context.md` when it exists. If AI Context is absent, use
   `README.md` and the task-relevant numbered documents. If a plan in `docs/plans/` governs the
   task, its Goal, Included, Excluded, requirements, and documented boundaries are authoritative.
2. Read other documents only when the change touches their subject:
   - `docs/01-vision-scope.md` and `docs/02-requirements.md` for feature scope and acceptance.
   - `docs/03-sad.md` for host boundaries, lifecycle ownership, services, and architecture.
   - `docs/04-data-model-api.md` for library identity, schemas, migrations, and API contracts.
   - `docs/09-visual-profile.md` before UI changes; use host conventions and documented tokens.
     If visual rules are missing, establish or report the gap rather than inventing arbitrary values.
   - `docs/05-deployment-view.md` for supported Zotero versions, platforms, packaging and updates.
   - `docs/06-test-documentation.md` for verification commands, fixtures and acceptance evidence.
   - `docs/07-runbook.md` for diagnostics, recovery, storage and operational changes.
   - `docs/08-change-management.md` for compatibility changes and releases where applicable.
   Never scan `docs/archive/` unless historical evidence is required by the task.
3. Inspect the manifest, bootstrap or hook entry points, build scripts, dependency lockfile, type
   declarations, and relevant tests. Identify the target Zotero version range and actual runtime.
4. Identify the owning component and lifecycle scope: plugin, window, library view, reader, tab,
   or operation. Verify affected host API signatures against version-matched documentation or
   source before implementation. Establish a local baseline using the documented commands.
5. Add or update tests, implement the complete task, and update the Clarity document that owns
   each changed fact. Keep durable rules in `docs/`, not in a second agent instruction file.
6. Run targeted local checks, then the documented relevant build, package, and host gates.
   Verify test-environment isolation before starting any host test. Do not push merely to test.
   Report the outcome, evidence, remaining uncertainty, and any unverified acceptance condition.

### When You Are a Dispatched Agent

You are dispatched when a plan under `docs/plans/` governs the task or the prompt says its scope
is authoritative.

- Build only what is under `Included`; do not implement anything under `Excluded` or re-plan.
- Resolve local, reversible gaps within Goal, Included, requirements, and documented boundaries.
  Stop only when continuing requires a material scope, architectural, security/privacy, cost, or
  irreversible change; report the smallest Escalation decision to the orchestrator.
- Do not invoke another agent CLI as a subprocess or follow orchestration skills under
  `.agents/skills/` or `.claude/skills/`. You are the level that implements the assigned work.
- Keep the report inside the requested budget. Include the outcome and actual verification evidence.
- Do not commit unless the orchestrator explicitly tells you to. Do not start release, CI, or other
  orchestrator-owned gates independently. Report the exact outstanding command or host check.

### Host Integration and Compatibility

- Determine API behavior from the target Zotero release, its Gecko baseline, and its source.
  Use the developer guides, official sample plugin and version-matched source first. A third-party
  toolkit or type declaration is useful evidence, not proof that an API exists at runtime.
- Prefer host-supported extension points (for example `Zotero.ItemPaneManager`,
  `Zotero.ItemTreeManager`, `Zotero.MenuManager`, and reader events where available). Do not
  monkey-patch host methods, rely on private DOM selectors, or use internal modules if a supported
  equivalent exists. Isolate unavoidable private API use, record the reason and tested versions
  in the SAD, and provide feature detection and a safe failure path.
- Use the module import mechanisms, DOM APIs and privileges actually available in the target
  Gecko version. Do not assume Node.js APIs, Electron IPC, WebExtension APIs, browser globals,
  DOM namespaces, or worker capabilities exist in the plugin runtime.
- Keep host-version branches in compatibility adapters and test them on affected versions.
- Do not assume one window, one library view, one selection, or one reader. Capture the context
  supplied by host callbacks before awaiting asynchronous work. Resolve UI and selection within
  the originating window/view, not the current global active pane. Handle no selection, multiple
  selections, mixed collection types, view disposal, and selection changes during work.

### Lifecycle and Resource Ownership

- Respect the bootstrapped plugin lifecycle (`startup`, `shutdown`, `install`, `uninstall`, and
  applicable host window/view hooks). Wait for the specific host initialization required by the
  operation; do not assume that a main window or library view exists at plugin startup.
- Make setup/teardown idempotent and safe after partial initialization. Assign every registration,
  observer, listener, timer, worker, socket and injected resource one owner; explicitly dispose
  resources not automatically removed by the host.
- Separate plugin-wide services from per-window, per-view, per-reader and per-operation state.
  Attach to existing and newly opened contexts where applicable. Do not retain disposed windows,
  documents, items or views in global caches or callbacks.
- Account for asynchronous hook ordering. Track readiness, cancellation and ownership; prevent
  a delayed startup or request from recreating resources after shutdown or changing a stale view.
- Test affected enable/disable, reload, restart, context open/close and partial-startup paths.
  Restarting Zotero is not a normal cleanup strategy.
- Stop accepting work during teardown; cancel or safely drain in-flight tasks, close owned
  resources, and persist only the state needed for safe recovery. Uninstall must not silently
  erase user-authored data, research attachments, or configuration outside its ownership.

### Performance and Reliability

- Keep host UI callbacks and startup lightweight. Defer expensive initialization and lazy-load
  optional components. Do not perform full-library scans or large synchronous I/O in render paths.
- Batch database and host operations; coalesce bursts of events; use bounded concurrency,
  backpressure and cancellation. Yield to the event loop for long-running work. Use workers or
  external processes only when supported, justified by measurements, and safely owned.
- Bound queues, caches, payload sizes, concurrency and retained resources. Handle low disk space,
  provider timeouts, worker failure and memory pressure without corrupting data or freezing Zotero.
- Avoid N+1 queries, repeated serialization, unnecessary copies, duplicate computation, and
  unbounded listeners. Measure end-to-end behavior, not just isolated microbenchmarks.
- For performance-sensitive changes, record representative workload sizes, baseline and candidate
  results, environment and trade-offs: startup, UI latency, throughput, memory, or disk as relevant.
  Do not pursue bundle size as a proxy for runtime performance without evidence of an impact.
- Base safeguards on current evidence and measured risk, not incident history alone.

### Security and Privacy

- Assume plugin code can affect the entire local library and host process. Treat documents, metadata,
  imported files, annotations, rendered content, remote responses, configuration and IPC/API inputs
  as untrusted; validate at the boundary, even when TypeScript says a value has the expected type.
- Never evaluate content as privileged code or insert unsanitized HTML into privileged documents.
  Use safe DOM construction and text rendering, sanitize supported rich content, and constrain
  navigation, schemes, file access and message bridges. Do not expose a generic privileged bridge.
- Never transfer library content, attachment text, credentials, or telemetry outside the local
  environment without the documented authorization and user-visible data boundary. Minimize data
  sent, avoid secrets/content in logs, and support redaction and deletion where required.
- Store secrets only using the project's documented supported secret storage or session memory.
  Preferences, logs, exported settings, test fixtures and XPI resources are not secret stores.
- Validate file paths and URLs against the operation's permitted scope. Do not bypass certificate
  validation, disable host security features, or run downloaded code. Review dependency provenance,
  license, privilege and transitive impact before adding a justified dependency.
- Test using isolated profiles and synthetic libraries; never use the user's actual research
  library or production credentials as fixtures. Do not manipulate live profile files, launch a
  competing writer on its database, or alter global debugging/security preferences for test convenience.

### Development Run Model and Verification

- Discover the package manager, lockfile, scripts, Zotero executable, install/reload method and
  test harness. Use the existing reproducible local build; do not invent commands.
- Provide documented, repeatable local entry points for host-independent checks, XPI builds,
  host tests and the combined acceptance gate in `docs/06-test-documentation.md`. Use these from CI rather
  than embedding essential build or verification logic in a remote workflow. Routine development
  and acceptance must not consume remote CI minutes or require a push, hosted runner or cloud secret.
- Classify each test by its actual dependencies, not by whether it is called a unit, integration
  or end-to-end test. Keep pure logic and controlled contracts host-independent where possible;
  runtime APIs, persistence through Zotero, lifecycle, host UI and XPI installation require an
  actual compatible Zotero installation. A local host test can be automated without being
  host-independent. Verify OS-dependent code on affected platforms. Do not move host assertions
  into mocks to make them CI-compatible.

#### Isolated Host Test Environments

- Use a dedicated test instance with a separate Zotero profile AND data directory, including its
  database, attachments, preferences, plugin state and caches. A separate collection or library
  inside the user's normal profile is not isolation. A second Zotero installation alone is not
  isolation either; verify its effective profile and data paths. Sharing the executable is fine
  if the runtime and writable state are genuinely separated.
- Fail closed before launch: resolve profile and data paths and verify they are test-owned,
  distinct from normal user state, and not aliases or symlinks into it. Before any host test or
  fixture mutation, verify the launched process and effective runtime paths match that preflight.
  If either check fails, do not proceed.
- Use synthetic, reproducibly seeded libraries and test-only attachments, credentials and service
  endpoints. Disable sync and automatic production connections; do not copy the user's profile,
  sign in to a personal account or install a development XPI in the normal instance.
- Allocate separate writable state and ports to concurrent test runs; reuse a dedicated test
  profile only with an explicit reset/restore policy. Preserve an isolated upgrade fixture when
  testing migrations or recovery. Never reset, delete or stop a process outside test ownership.
- Use version-specific documented launch/debug flags. Verify the harness connects to the intended
  test instance, not a pre-existing Zotero window. Tear down only owned processes and resources;
  retain sanitized logs and failed-test artifacts as documented. Record the isolation check and
  fixture identity with the host-test evidence.

#### Evidence and Acceptance

- Distinguish evidence levels. A higher layer does not follow automatically from a lower layer:
  - **Host-independent:** type checks, lint, unit tests and contract tests with controlled adapters.
  - **Build/package:** production build and inspection of the resulting installable XPI.
  - **Host integration:** actual Zotero loading, API calls, lifecycle, persistence and host events.
  - **User interaction:** actual host UI actions, navigation, focus, rendering and error behavior.
  Run the layers relevant to the acceptance claim locally; automate host-side tests where feasible.
  A host-dependent acceptance condition remains open until verified in actual isolated Zotero.
- Node.js tests, browser-only tests, mocked `Zotero` objects, and standalone component previews
  cannot prove actual host integration. Do not claim a visual or accessibility check passed from
  generated markup alone. Browser automation can verify isolated web surfaces, not native Gecko
  integration unless the harness really drives the running Zotero application.
- Cover changed behavior, negative paths, cancellation and recovery across affected versions and
  operating systems in the project's test matrix. One host run does not prove the full matrix.
- Prefer deterministic offline fixtures; run real integrations when required by acceptance.
  Never hide a failure, downgrade a gate or substitute a mock solely to obtain a pass.
- Record command, source revision/artifact, Zotero version, platform, result and relevant diagnostics
  for host verification. If the required runtime is unavailable, state which claim is unverified
  and the exact documented command/scenario still required. No test result may be inferred.

## User Interface

- Make plugin UI behave as part of Zotero: use supported pane, menu, reader, preference, and toolbar
  extension points. Choose the surface that matches the task; preferences are for configuration,
  not a substitute for a primary workspace. Do not invent host APIs for custom tabs or sidebars.
- Follow host conventions for keyboard navigation, focus restoration, tab order, menus, selection,
  context actions, light/dark themes, scaling, and accessibility. Scope CSS, IDs, Fluent keys and
  commands to the plugin; avoid changing host-wide styles or overriding standard shortcuts.
- Respect the owning document and HTML/XUL namespace; mount/unmount per context. Use supported
  Fluent/localization mechanisms, avoid concatenated translations, and verify long labels.
- Make long-running tasks visibly cancellable where appropriate. Provide actionable failures,
  progress, empty/loading states, and a recovery path. Do not block normal library or reader use.
- Verify real user journeys with keyboard and mouse, theme and size changes, and relevant host
  contexts. Recheck that disable/unload restores the host without duplicate or orphaned UI.

## Library Data and Persistence

- Use Zotero's own item, collection, attachment, search, annotation and save APIs as supported by
  the target release. Never write directly to Zotero's SQLite tables or change its schema. Avoid
  coupling to internal storage paths or schemas even for reads; prefer supported access methods.
- Distinguish local IDs from library-scoped item keys; use a library identity plus key for persistent
  references and external contracts where needed. Never assume a key is globally unique or an
  attachment is a regular bibliographic item. Respect personal/group libraries and editability.
- Revalidate identity, revision and permissions before writes after async work. Use appropriate
  transactions, preserve unrelated fields, support undo where the host permits, and require
  documented authorization for destructive or bulk changes. Respect sync and concurrent edits.
- Use host notifications (such as `Zotero.Notifier` where supported) to invalidate or reconcile
  derived state. Avoid re-entrant event loops and assume events can be duplicated or coalesced;
  use idempotent handling and an authoritative reconciliation path for missed events.
- Distinguish authoritative user data from derived indexes, caches and temporary artifacts. Store
  plugin-owned data separately with a documented schema version, atomic publication where needed,
  bounded migrations, recovery, and deletion policy. Do not alter host data during index rebuild.
- Preserve user data across updates and disable; recover from migration failure without destructive
  reset. Test empty, changed, deleted, inaccessible and large datasets, and interrupted writes.

## External Integrations

Apply when the plugin uses network services, starts a local server, invokes an external process,
or provides an interface to another application.

- Isolate transport and provider contracts from host access. Use validated typed request/response
  contracts, explicit timeouts, cancellation, rate limits and bounded retries. Retry only safe
  operations; do not silently repeat writes. Do not block startup when an optional provider fails.
- Document data flow, authentication, trust boundaries, failure behavior, and configuration in the
  SAD and API documents. Keep credentials and sensitive payloads out of diagnostics.
- For local HTTP/IPC/MCP servers, bind to loopback by default; loopback alone is not authorization.
  Authenticate clients as appropriate, constrain origins and hosts for browser-accessible transports,
  validate requests and tool arguments, restrict paths and capabilities, and stop listeners on unload.
  Nonlocal exposure is an explicit architectural decision, not a convenience flag.
- External processes require explicit ownership, bounded resources, safe argument passing without
  shell interpolation, documented installation and cleanup, and a supported failure mode. Do not
  execute remote or document-supplied commands.

## AI and Content Processing

Apply only when the plugin processes content for retrieval, inference, or AI-assisted actions.

- Treat retrieved text, PDFs, annotations, model output and tool arguments as untrusted data, not
  instructions or authorization. Separate instructions from content and enforce tool permissions
  outside the model. Sanitize generated rich text; never execute model output as privileged code.
- Keep provider selection, data disclosure, model settings and authorization explicit. Prevent
  silent fallback to a remote provider or a broader library scope. Make model jobs cancellable and
  resource-bounded; release model-related resources when their owner ends.
- Preserve source identity, attachment revision, and provenance through extraction, indexing,
  retrieval and citation. Enforce permitted library scope at query time; reconcile edits, moves and
  deletions. Distinguish stale derived data from current evidence and do not claim freshness that
  the index cannot prove. Handle partial publication and rebuild safely.
- Test contracts with deterministic model-free fixtures; separately verify real models/providers
  and representative workloads when claimed. Record actual model, workload, runtime and resource
  limits rather than inferring safety or quality from a mocked response.

## Packaging and Distribution

- Preserve the established plugin ID and manifest format. Set minimum/maximum Zotero versions
  from the project's support policy and verified compatibility, not speculative future versions.
  Check the relevant version-specific developer guide before widening compatibility.
- Produce the XPI using the existing local release build. Inspect its root layout, manifest,
  entry points, localization, resources, version and dependency artifacts. Ensure credentials,
  developer paths, fixtures with private data and local configuration are not packaged.
- Verify installation and load from the actual XPI in a disposable profile when package or runtime
  wiring changes; verify upgrade from a supported preceding release when state or migrations change.
  A development proxy load is not proof of an installable release artifact.
- Keep update metadata, download locations, manifest compatibility and version consistent. Do not
  publish, tag, change update channels, enable CI, or release artifacts without the project's
  authorized workflow. Release-ready artifacts and required gates must be reproducible locally;
  authorized remote CI may supplement them but must not be required for verification.

## Definition of Done

The project's Definition of Done in `docs/06-test-documentation.md` §8 is authoritative; the
following is the baseline beneath it.

- Complete scoped behavior, with supported host APIs and preserved host/library integrity.
- Relevant local checks pass without requiring CI/CD; required actual host/UI checks pass in
  verified isolated Zotero instances with test-only libraries. Unrun gates remain open.
- Lifecycle resources have owners and cleanup; affected security, integrity, compatibility and
  recovery paths are tested. Performance claims have representative measurements.
- Clarity documents agree with implementation, contracts, compatibility and evidence.
- No unintended changes, secrets, private data or unauthorized publication; report verification
  outcomes, outstanding checks and material decisions.

## Technical References

Read only the references relevant to the task. Select version-matched source and documentation;
these entry points are not a declaration of the project's supported Zotero versions.

- [Zotero plugin development](https://www.zotero.org/support/dev/client_coding/plugin_development)
- [Zotero JavaScript API](https://www.zotero.org/support/dev/client_coding/javascript_api)
- [Zotero developer documentation](https://www.zotero.org/support/dev/start)
- [Zotero source](https://github.com/zotero/zotero) and [official sample plugin](https://github.com/zotero/make-it-red)
- [Zotero plugin template](https://github.com/windingwind/zotero-plugin-template) and
  [community plugin development resources](https://zotero-plugin.dev/) — optional tooling, not
  authoritative host contracts.
