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
selection=all
case "$#" in
  0) ;;
  1) case "$1" in --check) ;; --write) mode='write' ;; *) die 'usage: render-starters.sh [--check [NAME] | --write]' ;; esac ;;
  2) [ "$1" = --check ] || die 'usage: render-starters.sh [--check [NAME] | --write]' ;;
  4)
    [ "$1" = --preview ] && [ "$3" = --profiles ] || die 'usage: --preview NAME --profiles LIST'
    mode=preview; selection=$4 ;;
  *) die 'usage: render-starters.sh [--check [NAME] | --write | --preview NAME --profiles LIST]' ;;
esac
selected=${2:-}
if [ "$mode" = preview ]; then
  [[ "$selected" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'invalid preview profile name'
  case "$selection" in
    all|core) ;;
    *) [[ "$selection" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]] || die 'invalid optional section list'
       [ -z "$(printf '%s\n' "$selection" | tr ',' '\n' | sort | uniq -d)" ] || die 'duplicate optional section' ;;
  esac
  # The complete distributed source remains authoritative. Fail before producing a partial preview
  # if the full generated starter has drifted or any section is missing.
  bash "$here/render-starters.sh" --check "$selected" >/dev/null || die 'full starter parity failed'
fi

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
seen=','; count=0; matched=no; failed=0; preview_file=''
while IFS= read -r name; do
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'invalid profile name'
  case "$seen" in *",$name,"*) die 'duplicate profile name' ;; esac
  seen="$seen$name,"
  regular "$source_dir/profiles/$name.txt"
  if [ -n "$selected" ] && [ "$selected" != "$name" ]; then continue; fi
  matched=yes
  count=$((count+1))
  # Section paths derive only from the fixed source markers in this trusted checkout.
  # Check all declared files even for a preview that omits them.
  section_dir="$source_dir/sections/$name"
  if [ -e "$source_dir/sections" ] || [ -L "$source_dir/sections" ]; then
    [ -d "$source_dir/sections" ] && [ ! -L "$source_dir/sections" ] || die 'non-regular sections root'
  fi
  if [ -e "$section_dir" ] || [ -L "$section_dir" ]; then
    [ -d "$source_dir/sections" ] && [ ! -L "$source_dir/sections" ] &&
      [ -d "$section_dir" ] && [ ! -L "$section_dir" ] || die 'non-regular section directory'
    awk '/^@@(required|optional):[a-z0-9][a-z0-9-]*@@$/ {print}' \
      "$source_dir/profiles/$name.txt" > "$lab/markers" || die 'cannot inspect section markers'
    while IFS= read -r marker; do
      id=${marker#*:}; id=${id%@@}
      regular "$section_dir/$id.txt"
    done < "$lab/markers"
    for section in "$section_dir/"*.txt; do
      [ -e "$section" ] || [ -L "$section" ] || continue
      regular "$section"
      id=$(basename -- "$section" .txt)
      [[ "$id" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'invalid section file name'
      grep -Fxq "@@required:$id@@" "$source_dir/profiles/$name.txt" ||
        grep -Fxq "@@optional:$id@@" "$source_dir/profiles/$name.txt" || die "undeclared section: $id"
    done
  fi
  if [ ! -d "$section_dir" ] && grep -Eq '^@@(required|optional):' "$source_dir/profiles/$name.txt"; then
    die 'declared sections missing'
  fi
  if [ "$mode" = preview ] && [ ! -d "$section_dir" ]; then die 'adaptive preview not supported for this starter'; fi
  # Fixed common and section markers only; never evaluate content or resolve nested includes.
  CLARITY_COMMON_DIR="$source_dir/common" CLARITY_SECTIONS_DIR="$section_dir" \
  awk -v selection="$selection" '
    function include(file, line, rc) {
      while ((rc=(getline line < file)) > 0) {
        if (line ~ /^@@/) exit 2
        print line
      }
      close(file)
      if (rc < 0) exit 2
      print ""
    }
    /^@@(identity|authority|documents)@@$/ {
      part=$0; gsub(/@@/,"",part)
      if (++used[part] != 1) exit 2
      include(common "/" part ".txt"); next
    }
    BEGIN {
      common=ENVIRON["CLARITY_COMMON_DIR"]
      sections=ENVIRON["CLARITY_SECTIONS_DIR"]
      if (common=="" || sections=="") exit 2
      if (selection!="all" && selection!="core") {
        n=split(selection, ids, ",")
        for(i=1;i<=n;i++) wanted[ids[i]]=1
      }
    }
    /^@@(required|optional):[a-z0-9][a-z0-9-]*@@$/ {
      marker=$0; gsub(/@@/,"",marker); split(marker,fields,":")
      kind=fields[1]; id=fields[2]
      if (++section_seen[id]!=1) exit 2
      if (kind=="optional") optional[id]=1
      if (selection=="all" || kind=="required" || id in wanted) include(sections "/" id ".txt")
      next
    }
    /^@@/ {exit 2}
    {print}
    END {
      if (used["identity"]!=1 || used["authority"]!=1) exit 2
      for (id in wanted) if (!(id in optional)) exit 2
    }
  ' "$source_dir/profiles/$name.txt" > "$lab/$name.md" || die "invalid profile source: $name"
  grep -Eq '^# AGENTS\.md .* v[0-9]+\.[0-9]+$' "$lab/$name.md" || die 'invalid starter revision'
  bytes=$(wc -c < "$lab/$name.md" | tr -d '[:space:]')
  [ "$bytes" -le 24576 ] || die "context budget exceeded: $name"
  output="$root/agents/$name.md"
  [ ! -L "$output" ] || die 'symbolic output'
  if [ -e "$output" ]; then regular "$output"; fi
  if [ "$mode" = preview ]; then
    # Hold the result until the entire source/inventory has been validated.
    preview_file="$lab/$name.md"
  elif [ "$mode" = check ]; then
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
if [ "$mode" = preview ]; then
  [ -n "$preview_file" ] || die 'preview not produced'
  printf '%s\n\n' 'EXPERIMENTAL TASK CONTEXT — NOT AN INSTALLABLE AGENTS.md.'
  printf 'Starter: %s; optional sections: %s. Read the complete authoritative starter for any uncertain or additional task boundary; select all if scope is unclear.\n\n' "$selected" "$selection"
  cat "$preview_file"
else
  printf 'STARTERS: %s %s profile(s)\n' "$mode" "$count"
fi
