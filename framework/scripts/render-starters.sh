#!/usr/bin/env bash
# Render the standalone, release-distributed AGENTS.md starters from reviewed source.
# The renderer runs only from a trusted framework checkout; consumers copy verified outputs.
set -euo pipefail
export LC_ALL=C
die() { printf 'STARTERS BLOCKED: %s\n' "$*" >&2; exit 2; }
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
root=$(CDPATH='' cd -- "$here/../.." && pwd -P)
source_dir="$root/agents/source"
mode=check
case "$#" in
  0) ;;
  1) case "$1" in --check) ;; --write) mode=write ;; *) die 'usage: render-starters.sh [--check [NAME] | --write]' ;; esac ;;
  2) [ "$1" = --check ] || die 'usage: render-starters.sh [--check [NAME] | --write]' ;;
  *) die 'usage: render-starters.sh [--check [NAME] | --write]' ;;
esac
selected=${2:-}

[ -d "$source_dir" ] && [ ! -L "$source_dir" ] || die 'regular source directory required'
[ -d "$source_dir/common" ] && [ ! -L "$source_dir/common" ] || die 'regular common directory required'
[ -d "$source_dir/profiles" ] && [ ! -L "$source_dir/profiles" ] || die 'regular profiles directory required'
regular() { [ -f "$1" ] && [ ! -L "$1" ] || die 'missing or non-regular source/output'; }
regular "$source_dir/profiles.txt"
for part in identity authority documents; do
  regular "$source_dir/common/$part.txt"
done
umask 077
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
trap 'exit 130' HUP INT TERM
seen=','; count=0; matched=no; failed=0
while IFS= read -r name; do
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'invalid profile name'
  case "$seen" in *",$name,"*) die 'duplicate profile name' ;; esac
  seen="$seen$name,"
  regular "$source_dir/profiles/$name.txt"
  if [ -n "$selected" ] && [ "$selected" != "$name" ]; then continue; fi
  matched=yes
  count=$((count+1))
  # Only three fixed markers, each used at most once. No evaluation or recursive includes.
  awk -v common="$source_dir/common" '
    function include(part, file, line, rc) {
      file=common "/" part ".txt"
      while ((rc=(getline line < file)) > 0) {
        if (line ~ /^@@/) exit 2
        print line
      }
      close(file)
      if (rc < 0) exit 2
    }
    /^@@(identity|authority|documents)@@$/ {
      part=$0; gsub(/@@/,"",part)
      if (++used[part] != 1) exit 2
      include(part); next
    }
    /^@@/ {exit 2}
    {print}
    END {if (used["identity"]!=1 || used["authority"]!=1) exit 2}
  ' "$source_dir/profiles/$name.txt" > "$lab/$name.md" || die "invalid profile source: $name"
  grep -Eq '^# AGENTS\.md .* v[0-9]+\.[0-9]+$' "$lab/$name.md" || die 'invalid starter revision'
  bytes=$(wc -c < "$lab/$name.md" | tr -d '[:space:]')
  [ "$bytes" -le 24576 ] || die "context budget exceeded: $name"
  output="$root/agents/$name.md"
  [ ! -L "$output" ] || die 'symbolic output'
  if [ -e "$output" ]; then regular "$output"; fi
  if [ "$mode" = check ]; then
    if ! cmp -s "$lab/$name.md" "$output"; then
      printf 'FAIL  starter drift: %s\n' "$name" >&2; failed=1
    else printf 'PASS  starter: %s (%s bytes)\n' "$name" "$bytes"; fi
  fi
done < "$source_dir/profiles.txt"
[ "$matched" = yes ] || die 'unknown or empty profile inventory'
# Detect undeclared profiles and generated files (including accidental leftovers).
for path in "$source_dir/profiles/"*.txt "$root/agents/"*.md; do
  [ -e "$path" ] || [ -L "$path" ] || continue
  name=$(basename -- "$path")
  [ "$name" != README.md ] || continue
  name=${name%.*}
  case "$seen" in *",$name,"*) ;; *) die "undeclared profile: $name" ;; esac
done
if [ "$mode" = write ]; then
  # Validate the whole inventory before replacing any output.
  for path in "$lab/"*.md; do
    name=$(basename -- "$path")
    cp -- "$path" "$root/agents/$name"
    chmod 644 "$root/agents/$name"
  done
fi
[ "$failed" -eq 0 ] || exit 1
printf 'STARTERS: %s %s profile(s)\n' "$mode" "$count"
