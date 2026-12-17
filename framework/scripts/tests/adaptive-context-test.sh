#!/usr/bin/env bash
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd -P)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
mkdir -p "$lab/framework/scripts" "$lab/agents"
cp "$root/framework/scripts/render-starters.sh" "$root/framework/scripts/clarity.sh" "$lab/framework/scripts/"
cp -R "$root/agents/source" "$lab/agents/"
cp "$root/agents/"*.md "$lab/agents/"
render() { bash "$lab/framework/scripts/render-starters.sh" "$@"; }
preview() { render --preview "$1" --profiles "$2"; }
reject() {
  local rc=0
  preview "$@" > "$lab/rejected" 2> "$lab/error" || rc=$?
  [ "$rc" -ne 0 ] && [ ! -s "$lab/rejected" ]
}
has() { grep -Fxq -- "$1" "$lab/out"; }
lacks() { if grep -Fxq -- "$1" "$lab/out"; then return 1; fi; }
render --check
for name in java-application zotero-plugin; do
  preview "$name" all > "$lab/out"
  tail -n +5 "$lab/out" | cmp - "$lab/agents/$name.md"
done
preview java-application maven,cli > "$lab/out"
has 'EXPERIMENTAL TASK CONTEXT — NOT AN INSTALLABLE AGENTS.md.'
has '## Core Rules'
has '## Profile: Maven'
has '## Profile: CLI'
has '## Profile: Dependency Policy'
has '## Profile: Packaging and Runtime'
lacks '## Profile: Gradle'
lacks '## Profile: Spring Boot'
lacks '## Profile: MCP Server'
grep -Fq 'Native controls' "$lab/out" || grep -Fq 'native controls' "$lab/out"
grep -Fq 'Clarity Framework v4.8.0' "$lab/out"
tail -n +5 "$lab/out" > "$lab/java-body"
[ "$(wc -c < "$lab/java-body")" -lt "$(wc -c < "$lab/agents/java-application.md")" ]
cp "$lab/out" "$lab/first"
preview java-application cli,maven > "$lab/out"
# Only the descriptive selection order differs, not the assembled instructions.
tail -n +5 "$lab/first" > "$lab/first-body"
tail -n +5 "$lab/out" | cmp - "$lab/first-body"
preview java-application core > "$lab/out"
has '## Profile: Dependency Policy'
has '## Profile: Packaging and Runtime'
lacks '## Profile: CLI'
preview zotero-plugin ui,data > "$lab/out"
has '## Core Rules'
has '## User Interface'
has '## Library Data and Persistence'
has '## Packaging and Distribution'
has '## Definition of Done'
has '## Technical References'
lacks '## External Integrations'
lacks '## AI and Content Processing'
tail -n +5 "$lab/out" > "$lab/zotero-body"
[ "$(wc -c < "$lab/zotero-body")" -lt "$(wc -c < "$lab/agents/zotero-plugin.md")" ]
bash "$lab/framework/scripts/clarity.sh" context --starter zotero-plugin --profiles ui,data | cmp - "$lab/out"
for bad in missing 'maven,maven' 'maven,,cli' 'maven,all' '../maven' 'packaging'; do
  reject java-application "$bad"
done
reject generic all
reject '../java-application' all
# Source loss/drift is a failure even when the lost section was not selected.
section="$lab/agents/source/sections/java-application/mcp.txt"
mv "$section" "$lab/mcp"
reject java-application maven
ln -s "$lab/mcp" "$section"
reject java-application maven
rm "$section"
mv "$lab/mcp" "$section"
printf '\nchanged\n' >> "$section"
reject java-application maven
cp "$root/agents/source/sections/java-application/mcp.txt" "$section"
printf 'undeclared\n' > "$lab/agents/source/sections/java-application/extra.txt"
reject java-application maven
rm "$lab/agents/source/sections/java-application/extra.txt"
render --check
for file in "$root/agents/"*.md; do
  cmp "$file" "$lab/agents/$(basename -- "$file")"
done
printf 'adaptive-context-test: ok\n'
