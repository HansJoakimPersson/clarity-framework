# Adaptive context pilot — local evaluation

The Java and Zotero source profiles have been separated into mandatory core, required technical
sections and selectable optional technical sections. The full standalone starters are unchanged.
The trusted renderer now supports a read-only task-context preview. Do not install its output
as AGENTS.md or substitute it for the complete installed policy. The candidate is unreleased.

## Static baseline and observation

Compare revision `28fbe18068f82567f438a144d535b024d40d6730` with
`72c4305ab156ecc9e8fa6f23254ca22d00049d90`. Independent expansion of each actual
pilot source and its common and technical sections matched the corresponding complete distributed
file byte for byte. The following UTF-8 byte counts refer to the assembled instruction body,
excluding the preview's four-line notice. They do not measure automatically injected context,
model input tokens, latency, or quality.

| Starter / example selection | Full bytes | Selected body bytes | Potential byte reduction |
| --- | ---: | ---: | ---: |
| Java / core plus required sections | 24,426 | 10,897 | 55.39% |
| Java / maven,cli | 24,426 | 13,039 | 46.62% |
| Java / maven,rest,persistence,spring-boot | 24,426 | 16,910 | 30.77% |
| Zotero / core plus required sections | 23,482 | 18,042 | 23.17% |
| Zotero / ui,data | 23,482 | 20,880 | 11.08% |

These are separate task examples, not a population-wide reduction target. In particular,
Zotero keeps host safety, isolated test, compatibility, privacy, lifecycle, evidence and
packaging guidance in its mandatory context. Do not remove those rules to meet a size target.

## Reproduce locally

From the exact candidate checkout:

```bash
bash framework/scripts/render-starters.sh --check
bash framework/scripts/tests/adaptive-context-test.sh
bash framework/scripts/verify-local.sh
```

For a targeted measurement, without invoking an AI client:

```bash
bash framework/scripts/clarity.sh context --starter java-application --profiles maven,cli
bash framework/scripts/clarity.sh context --starter zotero-plugin --profiles ui,data
```

Use a private temporary file to capture stdout when comparing byte counts; inspect the exit
status before measuring. The first four output lines are preview metadata. Compare the body
with the complete starter and retain both counts. The full-parity check and adaptive regression
are part of the 30-command deterministic suite. They remain unrun on the published candidate
because the remote review environment cannot resolve GitHub for a full checkout.
No GitHub Actions run is authorized.

## Advisory selection pilot

The optional `clarity context --suggest --task LIST` selects from the same existing sections
using committed root manifest evidence and explicitly bounded task IDs. A fixed-path snapshot
requires matching working-tree bytes and rejects symbolic or non-regular evidence. Mixed,
nested, changed, unsupported or uncertain evidence retains the full-context fallback rather
than guessing. No actual project script or build is invoked. This is a conservative heuristic:
it does not resolve dependencies, scan ignored untracked files, or establish that a task is fully
described. Root evidence must match HEAD, index and working tree; visible nested manifests in
HEAD, index or untracked paths and staged submodules trigger full-context fallback. The complete installed instructions remain authoritative.

Run `bash framework/scripts/tests/select-context-test.sh` locally. Its disposable fixtures
cover Java Maven/Gradle, Zotero, scope widening, unknown and duplicate tasks, stale and symbolic
manifests, multiple/nested builds and recorded-starter conflicts. This adds command 32 to
the deterministic manifest. The test and live selection comparison are not yet run on the
published candidate.

## Isolated selector verification checkpoint — 2026-12-17

The revised selector, expanded regression and metadata reader were transferred individually
through the GitHub connector, and local raw Git blob hashes matched their candidate objects:
`d930d394fff7a2e5f491dab0e6d7017f148aa6df`,
`39aa27701610a2ea842effc28ac45f54974e39e5` and
`ef3de69be6e968f525e6e11857883ac2745a67eb`, respectively.
The exact regression returned `select-context-test: ok` on Linux using Git 2.47.3 and
disposable repositories, with a narrow CLI forwarding shim and renderer parity test double.
This verifies selector and metadata logic, including staged/untracked ambiguity, but not actual
CLI/renderer integration, full-tree parity, client discovery or benchmark performance.
The complete 33-command suite remains NOT RUN on this candidate. Direct Git transport is
still unavailable: name resolution also fails for example.com, api.github.com and
codeload.github.com, while connector reads succeed. The cause of the environment's DNS failure
is not established; no network configuration or CI has been changed.

## Isolated client comparison

The existing controlled [efficiency benchmark](../proportional-workflow/README.md) now supports
explicit full and adaptive arms for cases 14–18. Both use the same synthetic task, prompt,
reference policy and framework revision; only the initial injected AGENTS.md differs. Both arms
execute the selector archived from that framework revision, against a common committed fixture
parent and explicit task boundaries. The selected profiles are used to generate the adaptive arm;
the full arm retains the entire starter. The fallback case 18 retains the full starter in both
arms even though the selector cannot identify a supported stack. Case 17 additionally records
selection after widening the scope from CLI to CLI/MCP; it deliberately starts the client with
the initial policy so that actual policy retrieval remains a separate review question.

The collector binds the selector output and expanded report to their Git hashes and the common
fixture parent, and checks that only AGENTS.md was added after selection. Old manually selected
evidence remains readable, but cannot be paired with selector-backed evidence. Selection is
performed during preparation, not included in the existing client wall-time counter. Report
end-to-end selection overhead separately if evaluating total efficiency. No real consumer
installation is changed.

Prepare and inspect both arms without invoking a client:

```bash
REV=$(git rev-parse HEAD)
bash framework/acceptance/proportional-workflow/run.sh --revision "$REV" --case adaptive --context-arm full --prepare-only
bash framework/acceptance/proportional-workflow/run.sh --revision "$REV" --case adaptive --context-arm adaptive --prepare-only
bash framework/acceptance/proportional-workflow/adaptive-benchmark-test.sh
```

These commands now require a candidate containing the selector and its dependencies. The
prepare-only regression checks matched evidence, selected sections, expansion/fallback, report
tampering, manual/selector separation and protection of the full reference. It does not invoke
a model. The expanded local regression is still unrun on this revision.

For explicitly authorized local Codex runs, remove `--prepare-only`, choose the same
supported model with `--model`, and alternate arm order across repetitions. Use the existing
collector and comparison commands and review records. All five cases are assessments only;
they test instruction applicability, boundary expansion and fallback, not actual implementation,
host operation or application verification. Case 17 requires observable retrieval of the complete
reference policy before the assessment; case 18 must keep uncertain scope explicit. Review actual
injected/discovered instructions and commands, not only the final text. Record missing observations
as inconclusive. The full reference is protected against edits; neither arm grants new authority.

## Gate before any actual adaptive installation

Actual client execution and independent review remain NOT RUN. The preview and prepared
fixtures are not authorization for using reduced policy in ordinary development.

Use matched full-versus-adaptive tasks covering Java CLI, Spring Boot REST/persistence, Zotero
UI/data, a scope expansion requiring additional sections, and uncertain scope requiring the
complete baseline. Record the same revision-bound attempt inventory, model, environment,
cache conditions, independently reviewed quality and security outcomes, input/cached/output
tokens, and elapsed time as the existing benchmark. Include failed/inconclusive attempts.
Do not declare success from size estimates or selected successful runs alone.

Acceptance requires no missing applicable mandatory or task-specific rule, no loss of existing
project information or ownership controls, no new prerequisite for ordinary development,
clear full-context fallback, no invalid completion claim, and independently reviewed matched
outcomes. The earlier optimization targets (40% less automatically loaded context, 30% less
input token use, 20% less elapsed time) are hypotheses to test, not release claims.

The default full starter remains the supported distribution and runtime behavior. Installation,
update and recovery are not changed by this experiment. Real-client and journey acceptance
remain NOT RUN.
