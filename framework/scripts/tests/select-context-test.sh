#!/usr/bin/env bash
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd -P)
cli="$root/framework/scripts/clarity.sh"
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
fixture() {
  mkdir "$lab/$1"
  cd "$lab/$1"
  git init -q --template=''
  git config user.name Fixture
  git config user.email fixture@example.invalid
  git config commit.gpgsign false
  git config core.hooksPath /dev/null
}
save() { git add -A; git commit -qm fixture; }
suggest() { bash "$cli" context --suggest --task "$1" > "$lab/out"; }
has() { grep -Fxq -- "$1" "$lab/out"; }
expect() { suggest "$1"; has "starter=$2"; has "profiles=$3"; has "reason=$4"; has 'installation=unchanged'; has 'trust=not-established'; }
fixture java
printf '<project><modelVersion>4.0.0</modelVersion><artifactId>example</artifactId></project>\n' > pom.xml
save
expect cli java-application maven,cli explicit-boundaries-and-root-evidence
expect mcp,cli java-application maven,cli,mcp explicit-boundaries-and-root-evidence
expect unknown java-application all uncertain-task
expect cli,cli java-application all ambiguous-task
expect 'cli; touch unexpected' java-application all uncertain-task
test ! -e unexpected
has "revision=$(git rev-parse HEAD)"
test -z "$(git status --porcelain)"
# A changed or untracked manifest cannot justify reducing context.
printf '\n<!-- changed -->\n' >> pom.xml
expect cli unknown all changed-or-unsafe-evidence
git checkout -- pom.xml
# An index change must block reduction even if the working file is restored to HEAD.
printf '\n<!-- staged change -->\n' >> pom.xml
git add pom.xml
git show HEAD:pom.xml > pom.xml
expect cli unknown all changed-or-unsafe-evidence
git reset -q HEAD -- pom.xml
mkdir -p pending/module
printf '<project/>\n' > pending/module/pom.xml
expect cli unknown all nested-technology-evidence
git add pending/module/pom.xml
rm pending/module/pom.xml
expect cli unknown all nested-technology-evidence
git reset -q HEAD -- pending/module/pom.xml
rmdir pending/module pending
# Ignored nested manifests still identify a multi-project boundary, including unusual path bytes.
fixture ignored-nested
printf 'nested*/\n' > .gitignore
printf '<project><modelVersion>4.0.0</modelVersion><artifactId>root</artifactId></project>\n' > pom.xml
save
mkdir $'nested\nproject'
printf '{"applications":{"zotero":{"id":"fixture@example.invalid"}}}\n' > $'nested\nproject/manifest.json'
git check-ignore -q $'nested\nproject/manifest.json'
expect cli unknown all nested-technology-evidence
# Dependency package manifests are not project-root boundaries for this pilot.
fixture ignored-dependencies
printf 'node_modules/\n' > .gitignore
printf '<project><modelVersion>4.0.0</modelVersion><artifactId>root</artifactId></project>\n' > pom.xml
save
mkdir -p node_modules/example
printf '{"name":"example"}\n' > node_modules/example/package.json
git check-ignore -q node_modules/example/package.json
expect cli java-application maven,cli explicit-boundaries-and-root-evidence
# A staged submodule is a boundary even before it is committed.
git update-index --add --cacheinfo "160000,$(git rev-parse HEAD),pending-submodule"
expect cli unknown all submodule-scope
git update-index --force-remove pending-submodule
printf 'plugins { id "java" }\n' > build.gradle
expect cli unknown all changed-or-unsafe-evidence
save
expect cli unknown all multiple-build-manifests
rm build.gradle
printf '<project><dependencies><dependency><artifactId>spring-boot-starter-web</artifactId></dependency><dependency><artifactId>spring-boot-starter-data-jpa</artifactId></dependency><dependency><artifactId>lombok</artifactId></dependency></dependencies></project>\n' > pom.xml
save
expect cli java-application maven,lombok,cli,rest,persistence,spring-boot explicit-boundaries-and-root-evidence
mkdir docs
printf 'agents-starter: generic\n' > docs/00-ai-context.md
save
expect cli unknown all starter-record-conflict
printf 'agents-starter: java-application\nagents-starter: generic\n' > docs/00-ai-context.md
save
expect cli java-application all ambiguous-starter-record
printf 'agents-starter: java-application\n' > docs/00-ai-context.md
mkdir module
printf '<project/>\n' > module/pom.xml
save
expect cli unknown all nested-technology-evidence
fixture gradle
printf 'plugins { id "java" }\n' > build.gradle
save
expect cli java-application gradle,cli explicit-boundaries-and-root-evidence
printf 'include("module")\n' > settings.gradle
save
expect cli java-application all multi-module-build
fixture zotero
printf '{"applications":{"zotero":{"id":"fixture@example.invalid"}}}\n' > manifest.json
save
expect data,ui zotero-plugin ui,data explicit-boundaries-and-root-evidence
expect rest zotero-plugin all uncertain-task
mkdir nested
(cd nested && expect ui unknown all repository-root-not-selected)
test -z "$(git status --porcelain)"
fixture duplicate-manifest
printf '{"applications":{"other":{"id":"other@example.invalid"}},"applications":{"zotero":{"id":"fixture@example.invalid"}}}\n' > manifest.json
save
expect ui unknown all unsupported-or-ambiguous-manifest
fixture other
printf '{"name":"example"}\n' > manifest.json
save
expect ui unknown all unsupported-or-ambiguous-manifest
fixture links
printf '<project></project>\n' > real
ln -s real pom.xml
save
expect cli unknown all changed-or-unsafe-evidence
printf 'select-context-test: ok\n'
