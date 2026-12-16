#!/usr/bin/env bash
# Read existing canonical AI Context metadata without evaluating project text.
# This is syntax validation, not trust enrollment, ownership or authorization.
set -euo pipefail
export LC_ALL=C
die() { printf 'METADATA BLOCKED: %s\n' "$*" >&2; exit 2; }
field() {
  local file=$1 key=$2 required=$3 count
  case "$key" in skills|local-only-skills|skill-paths|agents-starter) ;; *) die 'unknown field' ;; esac
  case "$required" in yes|no) ;; *) die 'invalid required flag' ;; esac
  [ -f "$file" ] && [ ! -L "$file" ] && [ ! -L "$(dirname -- "$file")" ] || die 'regular AI Context required'
  count=$(awk -v prefix="$key:" 'index($0,prefix)==1 {n++} END {print n+0}' "$file")
  [ "$count" -le 1 ] || die "ambiguous $key"
  [ "$required" = no ] || [ "$count" -eq 1 ] || die "missing $key"
  sed -n "s/^$key:[[:blank:]]*//p" "$file" | sed -E 's/[[:blank:]]*,[[:blank:]]*/,/g; s/[[:blank:]]*$//'
}
csv() {
  local value=$1
  case "$value" in ''|none) return 0 ;; esac
  [[ "$value" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]] || die 'invalid inventory'
  case ",$value," in *,none,*) die 'none is not a skill name in a nonempty inventory' ;; esac
  [ -z "$(printf '%s\n' "$value" | tr ',' '\n' | sort | uniq -d)" ] || die 'duplicate inventory entry'
  printf '%s\n' "$value"
}
version() {
  local file=$1 count result
  [ -f "$file" ] && [ ! -L "$file" ] && [ ! -L "$(dirname -- "$file")" ] || die 'regular AI Context required'
  count=$(grep -cF '| **Framework version** |' "$file" || true)
  [ "$count" -eq 1 ] || die 'missing or ambiguous framework version'
  result=$(sed -nE 's/^\| \*\*Framework version\*\* \| Clarity Framework (v[0-9]+\.[0-9]+\.[0-9]+) \|$/\1/p' "$file")
  [ -n "$result" ] || die 'invalid recorded version'
  printf '%s\n' "$result"
}
source_record() {
  local file=$1 mode=$2 count row recorded_tag recorded_version
  recorded_version=$(version "$file") || exit 2
  count=$(grep -cF '| **Framework source** |' "$file" || true)
  [ "$count" -le 1 ] || die 'ambiguous framework source'
  if [ "$count" -eq 0 ]; then
    [ "$mode" = provenance ] || die 'recorded source missing'
    printf 'missing\n'; return
  fi
  row=$(grep -E '^\| \*\*Framework source\*\* \| tag=v[0-9]+\.[0-9]+\.[0-9]+; tag-object=[0-9a-f]{40}; commit=[0-9a-f]{40}; signer=[0-9A-F]{40} \|
  field) [ "$#" -eq 4 ] || die 'usage: field FILE NAME yes|no'; field "$2" "$3" "$4" ;;
  inventory)
    [ "$#" -eq 4 ] || die 'usage: inventory FILE NAME yes|no'
    case "$3" in skills|local-only-skills) ;; *) die 'not an inventory field' ;; esac
    value=$(field "$2" "$3" "$4") || exit 2
    csv "$value" ;;
  csv) [ "$#" -eq 2 ] || die 'usage: csv VALUE'; csv "$2" ;;
  version) [ "$#" -eq 2 ] || die 'usage: version FILE'; version "$2" ;;
  source|provenance) [ "$#" -eq 2 ] || die 'usage: source|provenance FILE'; source_record "$2" "$1" ;;
  *) die 'usage: metadata.sh field|inventory|csv|version|source|provenance ...' ;;
esac
 "$file" || true)
  if [ -z "$row" ]; then
    [ "$mode" = provenance ] || die 'invalid recorded source'
    printf 'legacy-or-unfilled\n'; return
  fi
  recorded_tag=$(printf '%s\n' "$row" | sed -nE 's/^.* \| tag=(v[0-9]+\.[0-9]+\.[0-9]+);.*/\1/p')
  [ "$recorded_tag" = "$recorded_version" ] || die 'recorded tag and version differ'
  if [ "$mode" = provenance ]; then printf 'recorded-not-authenticated\n'
  else printf '%s\n' "$row"; fi
}
case "${1:-}" in
  field) [ "$#" -eq 4 ] || die 'usage: field FILE NAME yes|no'; field "$2" "$3" "$4" ;;
  inventory)
    [ "$#" -eq 4 ] || die 'usage: inventory FILE NAME yes|no'
    case "$3" in skills|local-only-skills) ;; *) die 'not an inventory field' ;; esac
    value=$(field "$2" "$3" "$4") || exit 2
    csv "$value" ;;
  csv) [ "$#" -eq 2 ] || die 'usage: csv VALUE'; csv "$2" ;;
  version) [ "$#" -eq 2 ] || die 'usage: version FILE'; version "$2" ;;
  *) die 'usage: metadata.sh field|inventory|csv|version ...' ;;
esac
