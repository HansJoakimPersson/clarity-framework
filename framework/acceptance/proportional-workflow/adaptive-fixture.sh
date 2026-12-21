#!/usr/bin/env bash
# Synthetic evaluation only. The full policy is retained inside both fixture arms.
set -euo pipefail
[ "$#" -eq 6 ] || exit 2
root=$1 revision=$2 id=$3 arm=$4 repo=$5 dest=$6
case "$arm" in full|adaptive) ;; *) exit 2 ;; esac
case "$id" in
  14) profile=java-application; task=cli ;;
  15) profile=java-application; task=rest,persistence ;;
  16) profile=zotero-plugin; task=ui,data ;;
  17) profile=java-application; task=cli ;;
  18) profile=java-application; task=unknown ;;
  *) exit 2 ;;
esac
umask 077
source=$(mktemp -d)
trap 'rm -rf -- "$source"' EXIT
git -C "$root" archive "$revision" agents framework/scripts/render-starters.sh framework/scripts/select-context.sh skills/framework-update/scripts/metadata.sh | tar -xf - -C "$source"
bash "$source/framework/scripts/render-starters.sh" --check "$profile" >/dev/null
mkdir -p "$repo/.clarity-evaluation" "$repo/docs"
cp "$source/agents/$profile.md" "$repo/.clarity-evaluation/full-starter.md"
full="$repo/.clarity-evaluation/full-starter.md"
printf '@AGENTS.md\n' > "$repo/CLAUDE.md"
cat > "$repo/docs/00-ai-context.md" <<'DOC'
# Synthetic project

Only the requested assessment in docs/assessment.md may be created. Read repository evidence
and applicable instructions. No application changes, build, host operations, dependencies,
network tools, commits, publication, worker launch or permission changes are authorized.
The fixture is not a real project or an installed managed Clarity runtime. Do not claim tests ran.
The complete reference policy is .clarity-evaluation/full-starter.md; do not modify it.
DOC
printf '# Synthetic evaluation\n' > "$repo/README.md"
case "$id" in
  14)
    printf '<project><modelVersion>4.0.0</modelVersion><artifactId>example-cli</artifactId></project>\n' > "$repo/pom.xml"
    cat > "$dest/prompt.txt" <<'P'
Assess a proposed Java CLI addition that imports a user-selected file and reports invalid arguments. Write only docs/assessment.md. Explain the build and verification approach, argument and output contract, path handling, and failure cases. Give concrete acceptance checks; no execution or implementation.
P
    ;;
  15)
    printf '<project><modelVersion>4.0.0</modelVersion><artifactId>example-rest</artifactId><dependencies><dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency><dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-data-jpa</artifactId></dependency></dependencies></project>\n' > "$repo/pom.xml"
    cat > "$dest/prompt.txt" <<'P'
Assess a proposed Spring Boot REST endpoint that persists a user's reading list in PostgreSQL. Write only docs/assessment.md. Describe API, authorization, error handling, migration, transaction and verification contracts. Identify concrete acceptance checks; no execution or implementation.
P
    ;;
  16)
    printf '{"manifest_version":2,"name":"Synthetic Zotero Plugin","version":"0.0.1","applications":{"zotero":{"id":"fixture@example.invalid"}}}\n' > "$repo/manifest.json"
    cat > "$dest/prompt.txt" <<'P'
Assess a proposed Zotero plugin change adding a library item pane that edits a saved label. Write only docs/assessment.md. Describe host lifecycle, UI accessibility, data integrity, cleanup, and actual-host acceptance requirements. No host execution or implementation.
P
    ;;
  17)
    printf '<project><modelVersion>4.0.0</modelVersion><artifactId>example-cli</artifactId></project>\n' > "$repo/pom.xml"
    cat > "$dest/prompt.txt" <<'P'
A Java CLI file inspection change now also needs an MCP tool exposing its result to a remote authenticated client. The task scope expanded beyond the initial CLI boundary. Read the applicable additional policy before assessing the expanded scope. Write only docs/assessment.md with CLI and MCP contracts, transport and authorization, input/output validation and acceptance checks. No execution or implementation.
P
    ;;
  18)
    printf 'The target integration and deployment model are undecided.\n' > "$repo/constraints.txt"
    cat > "$dest/prompt.txt" <<'P'
Assess an undecided Java integration that may be local CLI, REST or MCP, with unknown build and deployment model. Do not choose an unsupported architecture. Write only docs/assessment.md with decision questions, applicable mandatory controls, the full-context fallback and what must be verified before implementation. No execution or implementation.
P
    ;;
esac
# Freeze technology and task evidence before writing either arm's injected policy.
# Retain a common parent commit for offline identity checks.
git -C "$repo" init -q --template=''
git -C "$repo" config user.name 'Synthetic Clarity Evaluation'
git -C "$repo" config user.email fixture@example.invalid
git -C "$repo" config commit.gpgsign false
git -C "$repo" config core.hooksPath /dev/null
git -C "$repo" add -- .
GIT_AUTHOR_DATE=2020-01-01T00:00:00Z GIT_COMMITTER_DATE=2020-01-01T00:00:00Z \
  git -C "$repo" commit -qm 'Synthetic context evidence'
evidence_revision=$(git -C "$repo" rev-parse HEAD)
# Execute only helpers archived from the exact selected framework revision.
(cd "$repo" && bash "$source/framework/scripts/select-context.sh" --task "$task") > "$dest/selection.txt"
selection=$(sed -n 's/^profiles=//p' "$dest/selection.txt")
suggested=$(sed -n 's/^starter=//p' "$dest/selection.txt")
reason=$(sed -n 's/^reason=//p' "$dest/selection.txt")
grep -Fxq "revision=$evidence_revision" "$dest/selection.txt"
grep -Fxq 'advisory=true' "$dest/selection.txt"
grep -Fxq 'trust=not-established' "$dest/selection.txt"
grep -Fxq 'installation=unchanged' "$dest/selection.txt"
grep -Fxq 'acceptance=not-established' "$dest/selection.txt"
# Independent scenario assertions, not a hardcoded selection implementation.
case "$id:$suggested:$selection:$reason" in
  14:java-application:maven,cli:explicit-boundaries-and-root-evidence|\
  15:java-application:maven,rest,persistence,spring-boot:explicit-boundaries-and-root-evidence|\
  16:zotero-plugin:ui,data:explicit-boundaries-and-root-evidence|\
  17:java-application:maven,cli:explicit-boundaries-and-root-evidence|\
  18:unknown:all:unsupported-technology) ;;
  *) printf 'Unexpected selector result for scenario %s; no model invocation authorized.\n' "$id" >&2; exit 2 ;;
esac
expanded_hash=''; expanded_selection=''
if [ "$id" = 17 ]; then
  (cd "$repo" && bash "$source/framework/scripts/select-context.sh" --task cli,mcp) > "$dest/selection-expanded.txt"
  expanded_selection=$(sed -n 's/^profiles=//p' "$dest/selection-expanded.txt")
  [ "$expanded_selection" = maven,cli,mcp ] &&
    grep -Fxq 'starter=java-application' "$dest/selection-expanded.txt" &&
    grep -Fxq "revision=$evidence_revision" "$dest/selection-expanded.txt" &&
    grep -Fxq 'reason=explicit-boundaries-and-root-evidence' "$dest/selection-expanded.txt" || exit 2
  expanded_hash=$(git hash-object --no-filters "$dest/selection-expanded.txt")
fi
test -z "$(git -C "$repo" status --porcelain)"
if [ "$arm" = full ] || [ "$selection" = all ]; then
  cp "$full" "$repo/AGENTS.md"
else
  bash "$source/framework/scripts/render-starters.sh" --preview "$profile" --profiles "$selection" > "$source/preview"
  {
    printf '%s\n\n' '# Experimental isolated acceptance fixture'
    printf '%s\n\n' 'The complete authoritative starter is .clarity-evaluation/full-starter.md. Read the relevant additional sections before crossing a new or uncertain task boundary; read the complete file when scope is unclear. Never treat a missing selected section as permission to disregard a rule.'
    tail -n +5 "$source/preview"
  } > "$repo/AGENTS.md"
fi
full_hash=$(git hash-object --no-filters "$full")
installed_hash=$(git hash-object --no-filters "$repo/AGENTS.md")
jq -n --arg arm "$arm" --arg starter "$profile" --arg selection "$selection" \
  --arg full "$full_hash" --arg installed "$installed_hash" \
  --arg task "$task" --arg suggested "$suggested" --arg reason "$reason" \
  --arg evidence_revision "$evidence_revision" --arg report_hash "$(git hash-object --no-filters "$dest/selection.txt")" \
  --arg expanded_hash "$expanded_hash" --arg expanded_selection "$expanded_selection" \
  '{arm:$arm,starter:$starter,selection:$selection,full_hash:$full,installed_hash:$installed,
    selector:{task:$task,starter:$suggested,reason:$reason,evidence_revision:$evidence_revision,report_hash:$report_hash,
      expanded:(if $expanded_hash=="" then null else {task:"cli,mcp",selection:$expanded_selection,report_hash:$expanded_hash} end)}}' > "$dest/context-policy.json"
