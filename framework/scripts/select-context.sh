#!/usr/bin/env bash
# Advisory selection only. Inspect fixed root evidence, never execute a project build or script.
# Scope is explicitly supplied as controlled task boundaries, not inferred from natural language.
set -euo pipefail
export LC_ALL=C GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
tool_root=$(CDPATH='' cd -- "$here/../.." && pwd -P)
die() { printf 'CONTEXT BLOCKED: %s\n' "$*" >&2; exit 2; }
[ "$#" -eq 2 ] && [ "$1" = --task ] || die 'usage: select-context.sh --task BOUNDARIES'
task=$2
starter=unknown
selection=all
revision=unknown
report() {
  printf 'starter=%s\nprofiles=%s\nrevision=%s\nreason=%s\n' "$starter" "$selection" "$revision" "$1"
  printf '%s\n' 'advisory=true' 'trust=not-established' 'installation=unchanged' 'acceptance=not-established'
}
fallback() { selection=all; report "$1"; exit 0; }
command -v git >/dev/null || die 'Git required'
root=$(git rev-parse --show-toplevel 2>/dev/null) || fallback repository-not-established
root=$(CDPATH='' cd -- "$root" && pwd -P)
[ "$root" = "$(pwd -P)" ] || fallback repository-root-not-selected
[ "$root" != "$tool_root" ] || fallback maintainer-checkout
revision=$(git rev-parse --verify HEAD 2>/dev/null) || { revision=unknown; fallback revision-not-established; }
[[ "$revision" =~ ^[0-9a-f]{40}$ ]] || die 'unsupported revision format'
umask 077
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
# Only fixed evidence paths; require matching committed, staged and working-tree bytes.
# No Git filters, builds, project hooks, XML expansion or recursive filesystem discovery.
snapshot() {
  local path=$1 entry mode oid size actual index_entry
  entry=$(git ls-tree "$revision" -- "$path") || return 2
  index_entry=$(git -c core.fsmonitor=false ls-files --stage -- "$path") || return 2
  if [ -z "$entry" ]; then
    [ -z "$index_entry" ] && [ ! -e "$path" ] && [ ! -L "$path" ] || return 2
    return 1
  fi
  mode=$(printf '%s\n' "$entry" | awk 'NR==1 {print $1}')
  oid=$(printf '%s\n' "$entry" | awk 'NR==1 {print $3}')
  case "$mode" in 100644|100755) ;; *) return 2;; esac
  [ "$index_entry" = "$(printf '%s %s 0\t%s' "$mode" "$oid" "$path")" ] || return 2
  [ -f "$path" ] && [ ! -L "$path" ] || return 2
  if [ "$path" = docs/00-ai-context.md ]; then [ ! -L docs ] || return 2; fi
  size=$(git cat-file -s "$oid") || return 2
  [ "$size" -le 262144 ] || return 2
  [ "$(wc -c < "$path" | tr -d '[:space:]')" = "$size" ] || return 2
  actual=$(git hash-object --no-filters -- "$path") || return 2
  [ "$actual" = "$oid" ] || return 2
  git cat-file blob "$oid" > "$lab/$(basename -- "$path")" || return 2
}
[ ! -L docs ] || fallback changed-or-unsafe-evidence
for path in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts manifest.json package.json docs/00-ai-context.md; do
  rc=0
  snapshot "$path" || rc=$?
  case "$rc" in 0|1) ;; *) fallback changed-or-unsafe-evidence ;; esac
done
# Restrict the pilot to a single root stack. Nested manifests/submodules require review.
git ls-tree -r --full-tree -z "$revision" > "$lab/tree" || die 'cannot inspect committed tree'
while IFS= read -r -d '' entry; do
  path=${entry#*$'\t'}
  case "$entry" in '160000 commit '*) fallback submodule-scope ;; esac
  case "$path" in
    */pom.xml|*/build.gradle|*/build.gradle.kts|*/settings.gradle|*/settings.gradle.kts|*/manifest.json|*/package.json)
      fallback nested-technology-evidence ;;
  esac
done < "$lab/tree"
# Include staged and visible untracked paths, even when they are absent from HEAD.
git -c core.fsmonitor=false ls-files --stage -z > "$lab/index" || die 'cannot inspect index'
while IFS= read -r -d '' entry; do
  case "$entry" in '160000 '*) fallback submodule-scope ;; esac
  path=${entry#*$'\t'}
  case "$path" in
    */pom.xml|*/build.gradle|*/build.gradle.kts|*/settings.gradle|*/settings.gradle.kts|*/manifest.json|*/package.json)
      fallback nested-technology-evidence ;;
  esac
done < "$lab/index"
git -c core.fsmonitor=false ls-files --others --exclude-standard -z > "$lab/untracked" || die 'cannot inspect visible untracked paths'
while IFS= read -r -d '' path; do
  case "$path" in
    */pom.xml|*/build.gradle|*/build.gradle.kts|*/settings.gradle|*/settings.gradle.kts|*/manifest.json|*/package.json)
      fallback nested-technology-evidence ;;
  esac
done < "$lab/untracked"
# Ignored nested technology manifests are still evidence of a multi-project repository. Query
# only the manifest pathspecs rather than enumerating every ignored build/cache file. Dependency
# package manifests under node_modules are not project boundaries for this pilot.
git -c core.fsmonitor=false ls-files --others --ignored --exclude-standard -z -- \
  ':(glob)**/pom.xml' ':(glob)**/build.gradle' ':(glob)**/build.gradle.kts' \
  ':(glob)**/settings.gradle' ':(glob)**/settings.gradle.kts' \
  ':(glob)**/manifest.json' ':(glob)**/package.json' > "$lab/ignored" ||
  die 'cannot inspect ignored technology manifests'
while IFS= read -r -d '' path; do
  case "/$path/" in */node_modules/*) continue ;; esac
  case "$path" in
    */pom.xml|*/build.gradle|*/build.gradle.kts|*/settings.gradle|*/settings.gradle.kts|*/manifest.json|*/package.json)
      fallback nested-technology-evidence ;;
  esac
done < "$lab/ignored"
# A concurrent change of HEAD invalidates the snapshot.
[ "$(git rev-parse --verify HEAD)" = "$revision" ] || fallback changed-or-unsafe-evidence
build=''
if [ -f "$lab/pom.xml" ]; then
  grep -Eq '<project([[:space:]>])' "$lab/pom.xml" || fallback unsupported-build-evidence
  if grep -Eq '<packaging>[[:space:]]*pom[[:space:]]*</packaging>' "$lab/pom.xml"; then fallback multi-module-build; fi
  build=maven
fi
for path in build.gradle build.gradle.kts; do
  if [ -f "$lab/$path" ]; then
    [ -z "$build" ] || fallback multiple-build-manifests
    grep -Eiq "id[[:space:](]+['\"](java(-library)?|application|org\.springframework\.boot)['\"]|apply[[:space:]]+plugin:[[:space:]]*['\"]java['\"]|^[[:space:]]*java[[:space:]]*$" "$lab/$path" || fallback unsupported-build-evidence
    build=gradle
  fi
done
zotero=no
if [ -f "$lab/manifest.json" ]; then
  command -v jq >/dev/null || fallback manifest-parser-unavailable
  command -v python3 >/dev/null || fallback manifest-parser-unavailable
  # jq intentionally normalizes duplicate object keys to one value. Reject duplicate keys first
  # so ambiguous project metadata cannot justify selecting a narrower starter context. Python is
  # used only as a standard-library parser; if unavailable, the advisory selector falls back to all.
  if ! python3 - "$lab/manifest.json" 2>/dev/null <<'PY'
import json
import sys

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate object key")
        result[key] = value
    return result

try:
    with open(sys.argv[1], "r", encoding="utf-8") as source:
        json.load(source, object_pairs_hook=unique_object)
except (OSError, UnicodeError, ValueError):
    sys.exit(1)
PY
  then
    fallback unsupported-or-ambiguous-manifest
  fi
  jq -e 'type=="object"' "$lab/manifest.json" >/dev/null 2>&1 || fallback invalid-manifest
  if jq -e '(.applications.zotero // .browser_specific_settings.zotero) | type=="object"' "$lab/manifest.json" >/dev/null 2>&1; then
    zotero=yes
  else
    fallback unsupported-or-ambiguous-manifest
  fi
fi
if [ -n "$build" ] && [ "$zotero" = yes ]; then fallback mixed-technology; fi
if [ "$build" = maven ] && { [ -f "$lab/settings.gradle" ] || [ -f "$lab/settings.gradle.kts" ]; }; then fallback multiple-build-manifests; fi
if [ "$build" = gradle ] && [ -f "$lab/settings.gradle" ] && [ -f "$lab/settings.gradle.kts" ]; then fallback multiple-build-manifests; fi
if [ -n "$build" ]; then starter=java-application
elif [ "$zotero" = yes ]; then starter='zotero-plugin'
else fallback unsupported-technology; fi
# A recorded different starter is a reconciliation signal, not authority to replace it.
if [ -f "$lab/00-ai-context.md" ]; then
  recorded=$(bash "$tool_root/skills/framework-update/scripts/metadata.sh" field "$lab/00-ai-context.md" agents-starter no 2>/dev/null) ||
    fallback ambiguous-starter-record
  if [ -n "$recorded" ] && [ "$recorded" != "$starter" ]; then
    starter=unknown
    fallback starter-record-conflict
  fi
fi
# Explicitly supplied scope must be complete. Unknown/empty/ambiguous tasks retain all sections.
case "$task" in all|unknown|'') fallback uncertain-task ;; esac
[[ "$task" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]] || fallback uncertain-task
[ -z "$(printf '%s\n' "$task" | tr ',' '\n' | sort | uniq -d)" ] || fallback ambiguous-task
wanted=','
add() { case "$wanted" in *",$1,"*) ;; *) wanted="$wanted$1," ;; esac; }
IFS=',' read -r -a tasks <<< "$task"
for boundary in "${tasks[@]}"; do
  case "$starter:$boundary" in
    java-application:cli|java-application:rest|java-application:persistence|java-application:frontend|java-application:mcp|java-application:lombok|java-application:spring-boot|zotero-plugin:ui|zotero-plugin:data|zotero-plugin:integrations|zotero-plugin:ai)
      add "$boundary" ;;
    *) fallback uncertain-task ;;
  esac
done
if [ "$starter" = java-application ]; then
  add "$build"
  # These are positive text indicators, not a complete dependency resolver.
  # Include detected capabilities even when the requested task is narrower.
  if [ "$build" = maven ]; then
    evidence="$lab/pom.xml"
    grep -Eq '<[[:space:]]*modules([[:space:]>])' "$evidence" && fallback multi-module-build
  else
    evidence="$lab/build.gradle"
    [ -f "$evidence" ] || evidence="$lab/build.gradle.kts"
    for settings in "$lab/settings.gradle" "$lab/settings.gradle.kts"; do
      if [ -f "$settings" ] && grep -Eq '(^|[^[:alnum:]_])include(Build)?([[:space:](])' "$settings"; then fallback multi-module-build; fi
    done
  fi
  if grep -Eiq 'spring-boot|org\.springframework\.boot' "$evidence"; then add spring-boot; fi
  if grep -Eiq 'spring-boot-starter-web|spring-web|spring-webflux|jakarta\.ws\.rs' "$evidence"; then add rest; fi
  if grep -Eiq 'data-jpa|jdbc|hibernate|flyway|liquibase|postgresql|sqlite|mysql' "$evidence"; then add persistence; fi
  if grep -Eiq 'lombok' "$evidence"; then add lombok; fi
  if grep -Eiq 'modelcontextprotocol|spring-ai-starter-mcp' "$evidence"; then add mcp; fi
  if grep -Eiq 'picocli' "$evidence"; then add cli; fi
  [ ! -f "$lab/package.json" ] || add frontend
  order='maven gradle lombok cli rest persistence frontend spring-boot mcp'
else
  order='ui data integrations ai'
fi
# Canonical source order, not caller order; verify complete starter parity before advising.
selection=''
for id in $order; do
  case "$wanted" in *",$id,"*) selection="${selection:+$selection,}$id";; esac
done
[ -n "$selection" ] || fallback uncertain-task
bash "$here/render-starters.sh" --check "$starter" >/dev/null || die 'trusted starter parity failed'
report explicit-boundaries-and-root-evidence
