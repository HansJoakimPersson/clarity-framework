#!/usr/bin/env bash
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd -P)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
mkdir -p "$lab/framework/scripts" "$lab/agents"
cp "$root/framework/scripts/render-starters.sh" "$lab/framework/scripts/"
cp -R "$root/agents/source" "$lab/agents/"
cp "$root/agents/"*.md "$lab/agents/"
render() { bash "$lab/framework/scripts/render-starters.sh" "$@"; }
render --check
render --check java-application
if render --check missing; then exit 1; fi
printf '\ndrift\n' >> "$lab/agents/java-application.md"
if render --check; then exit 1; fi
render --write
render --check
cmp "$root/agents/java-application.md" "$lab/agents/java-application.md"
odd_root="$lab/renderer\\npath with spaces"
mkdir -p "$odd_root/framework/scripts" "$odd_root/agents"
cp "$root/framework/scripts/render-starters.sh" "$odd_root/framework/scripts/"
cp -R "$root/agents/source" "$odd_root/agents/"
cp "$root/agents/"*.md "$odd_root/agents/"
bash "$odd_root/framework/scripts/render-starters.sh" --check >/dev/null
printf '\n@@identity@@\n' >> "$lab/agents/source/profiles/java-application.txt"
if render --write; then exit 1; fi
cmp "$root/agents/java-application.md" "$lab/agents/java-application.md"
cp "$root/agents/source/profiles/java-application.txt" "$lab/agents/source/profiles/"
printf '\n@@unknown@@\n' >> "$lab/agents/source/profiles/java-application.txt"
if render --check java-application; then exit 1; fi
cp "$root/agents/source/profiles/java-application.txt" "$lab/agents/source/profiles/"
cp "$lab/agents/generic.md" "$lab/agents/extra.md"
if render --check; then exit 1; fi
rm "$lab/agents/extra.md"
rm "$lab/agents/generic.md"
mkdir "$lab/agents/generic.md"
if render --write; then exit 1; fi
rmdir "$lab/agents/generic.md"
render --write
render --check
printf 'render-starters-test: ok\n'
