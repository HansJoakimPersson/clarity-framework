#!/usr/bin/env sh

set -eu

PLAN=''
OUT=''
MAX_BYTES=65536
MAX_FILE_BYTES=24576

die() { printf '%s\n' "$1" >&2; exit 2; }

while [ "$#" -gt 0 ]; do
  case "$1" in
    --plan) PLAN=${2:-}; shift 2 ;;
    --out) OUT=${2:-}; shift 2 ;;
    --max-bytes) MAX_BYTES=${2:-}; shift 2 ;;
    --max-file-bytes) MAX_FILE_BYTES=${2:-}; shift 2 ;;
    *) die "context-pack.sh: unknown argument: $1" ;;
  esac
done

[ -n "$PLAN" ] || die 'context-pack.sh: --plan is required'
[ -n "$OUT" ] || die 'context-pack.sh: --out is required'
case "$MAX_BYTES:$MAX_FILE_BYTES" in
  *[!0-9:]*|:*|*:) die 'context-pack.sh: byte limits must be positive integers' ;;
esac
[ "$MAX_BYTES" -gt 0 ] || die 'context-pack.sh: --max-bytes must be positive'
[ "$MAX_FILE_BYTES" -gt 0 ] || die 'context-pack.sh: --max-file-bytes must be positive'

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die 'context-pack.sh: run from a Git repository'
cd "$ROOT"
[ -f "$PLAN" ] && [ -r "$PLAN" ] && [ ! -L "$PLAN" ] ||
  die "context-pack.sh: plan missing, unreadable or symbolic link: $PLAN"
ROOT=$(pwd -P)
PLAN_PARENT=$(CDPATH='' cd -P -- "$(dirname -- "$PLAN")" 2>/dev/null && pwd -P) ||
  die "context-pack.sh: plan parent is not a directory: $PLAN"
PLAN_PATH="$PLAN_PARENT/$(basename -- "$PLAN")"
case "$PLAN_PATH" in "$ROOT"/*) ;; *) die 'context-pack.sh: plan is outside the repository' ;; esac
case "$OUT" in
  ''|/*|.|..|./*|../*|*/./*|*/.|*/../*|*/..|*//*|*/)
    die "context-pack.sh: unsafe output path: $OUT" ;;
esac
OUT_PATH="$ROOT/$OUT"
[ "$OUT_PATH" != "$PLAN_PATH" ] || die "context-pack.sh: output path collides with plan: $OUT"
OUT_PARENT=${OUT%/*}
[ "$OUT_PARENT" != "$OUT" ] || OUT_PARENT=.
validate_output_path() {
  check_path=$OUT_PARENT
  while [ "$check_path" != . ]; do
    [ ! -L "$check_path" ] || die "context-pack.sh: symbolic link in output path: $OUT"
    check_path=$(dirname -- "$check_path")
  done
  [ ! -L "$OUT" ] || die "context-pack.sh: symbolic link output is forbidden: $OUT"
  [ ! -e "$OUT" ] || [ -f "$OUT" ] || die "context-pack.sh: output is not a regular file: $OUT"
  if GIT_LITERAL_PATHSPECS=1 git ls-files --error-unmatch -- "$OUT" >/dev/null 2>&1; then
    die "context-pack.sh: output path is tracked: $OUT"
  fi
  if [ -e "$OUT" ] && [ "$(sed -n '1p' "$OUT")" != '# Context Pack' ]; then
    die "context-pack.sh: existing output is not a context pack: $OUT"
  fi
}
validate_output_path
mkdir -p "$OUT_PARENT" || die "context-pack.sh: cannot create output directory: $OUT_PARENT"
validate_output_path

TMP_ROOT=$(mktemp -d)
trap 'rm -rf "$TMP_ROOT"' EXIT HUP INT TERM
REFS="$TMP_ROOT/refs"
PACK="$TMP_ROOT/pack"
SECTION="$TMP_ROOT/section"

awk '
  /^## Context to read first[[:space:]]*$/ { in_context=1; next }
  in_context && /^##[[:space:]]/ { exit }
  in_context && /^\|/ {
    if (match($0, /`[^`]+`/)) {
      ref=substr($0, RSTART+1, RLENGTH-2)
      if (ref != "Reference" && ref != "Document") print ref
    }
  }
' "$PLAN" | awk '!seen[$0]++' > "$REFS"

[ -s "$REFS" ] || die 'context-pack.sh: plan has no context references'

BASELINE=$(git rev-parse HEAD 2>/dev/null || printf unknown)
{
  printf '# Context Pack\n\n'
  printf 'Plan: %s\n' "$PLAN"
  printf 'Baseline: %s\n' "$BASELINE"
  printf 'Policy: max-pack-bytes=%s; max-whole-file-bytes=%s; archive=explicitly-forbidden\n' "$MAX_BYTES" "$MAX_FILE_BYTES"
} > "$PACK"

ref_count=0
while IFS= read -r ref; do
  [ -n "$ref" ] || continue

  case "$ref" in
    AGENTS.md|CLAUDE.md)
      # Runtime instruction files are injected by the agent harness and must not be duplicated.
      continue
      ;;
  esac

  case "$ref" in
    /*|../*|*/../*|*/..)
      die "context-pack.sh: unsafe reference: $ref"
      ;;
  esac

  case "$ref" in
    *'#'*)
      path=${ref%%#*}
      selector=${ref#*#}
      [ -n "$selector" ] || die "context-pack.sh: empty selector in reference: $ref"
      ;;
    *)
      path=$ref
      selector=''
      ;;
  esac

  case "$path" in
    docs/archive/*|*/docs/archive/*)
      die "context-pack.sh: archive content is cold context and cannot be packed automatically: $path"
      ;;
  esac

  # References must be normal workspace files. Check each component, not only
  # the leaf: a symlinked directory can also escape the workspace or archive rule.
  case "$path" in
    ''|/*|.|..|./*|../*|*/./*|*/.|*/../*|*/..|*//*|*/)
      die "context-pack.sh: unsafe reference: $path" ;;
  esac
  candidate="./$path"
  while [ "$candidate" != . ]; do
    [ ! -L "$candidate" ] || die "context-pack.sh: symbolic link in reference: $path"
    candidate=$(dirname -- "$candidate")
  done
  [ -f "$path" ] && [ -r "$path" ] || die "context-pack.sh: referenced file not readable or not regular: $path"
  # A plan selects version-controlled documentation, not arbitrary local files.
  # Literal pathspecs prevent wildcard or magic expansion. Hidden paths are never context.
  case "/$path/" in */.*/*) die "context-pack.sh: hidden path forbidden: $path" ;; esac
  case "$path" in *.md|*.markdown|*.MD) ;; *) die "context-pack.sh: non-document reference: $path" ;; esac
  GIT_LITERAL_PATHSPECS=1 git ls-files --error-unmatch -- "$path" >/dev/null 2>&1 ||
    die "context-pack.sh: reference is not tracked: $path"
  path="./$path"
  # Account for the exact separator, reference and final newline before extraction.
  used=$(wc -c < "$PACK" | tr -d ' ')
  overhead=$(printf '\n---\n\n## %s\n\n' "$ref" | wc -c | tr -d ' ')
  remaining=$((MAX_BYTES - used - overhead))
  [ "$remaining" -ge 0 ] || die "context-pack.sh: context pack exceeds $MAX_BYTES bytes before $ref"
  : > "$SECTION"

  if [ -z "$selector" ]; then
    file_bytes=$(wc -c < "$path" | tr -d ' ')
    [ "$file_bytes" -le "$MAX_FILE_BYTES" ] || die "context-pack.sh: whole-file reference exceeds $MAX_FILE_BYTES bytes; add a #heading selector: $path ($file_bytes bytes)"
    [ "$file_bytes" -le "$remaining" ] || die "context-pack.sh: context pack exceeds $MAX_BYTES bytes at $ref"
    cat "$path" > "$SECTION"
  else
    # Resolve the selector to one heading line. A planner writes what it sees: the exact heading
    # text, a GitHub-style slug of it, or the heading without the backticks a reference cannot
    # carry. All three must find the same section, and an exact match must beat a looser one.
    # Case folding covers ASCII only; non-ASCII letters must match as written.
    target=$(awk -v selector="$selector" '
      function plain(t) {
        gsub(/`/, "", t)
        gsub(/[[:space:]]+/, " ", t)
        sub(/^ /, "", t); sub(/ $/, "", t)
        return tolower(t)
      }
      function slug(t) {
        t = plain(t)
        gsub(/[][!"#$%&\047()*+,.\/:;<=>?@\\^{|}~]/, "", t)
        gsub(/ /, "-", t)
        return t
      }
      BEGIN { want_plain = plain(selector); want_slug = slug(selector); best = 9 }
      /^```/ { fenced = !fenced; next }
      fenced { next }
      /^#+[[:space:]]/ {
        title = $0
        sub(/^#+[[:space:]]+/, "", title)
        sub(/[[:space:]]+#*[[:space:]]*$/, "", title)
        rank = 9
        if (title == selector) rank = 1
        else if (plain(title) == want_plain) rank = 2
        else if (slug(title) == want_slug) rank = 3
        else if (index(title, selector) > 0) rank = 4
        else if (index(plain(title), want_plain) > 0) rank = 5
        if (rank < best) { best = rank; line = NR; count = 1 }
        else if (rank == best && rank < 9) { count++ }
      }
      END { if (best < 9 && count == 1) print line; else if (count > 1) print "ambiguous" }
    ' "$path")
    [ "$target" != ambiguous ] || die "context-pack.sh: ambiguous heading selector: $ref"
    [ -n "$target" ] || die "context-pack.sh: heading selector not found: $ref (cite the heading text as written, without backticks, or its slug)"
    LC_ALL=C awk -v target="$target" -v limit="$remaining" '
      function bounded(line) {
        bytes += length(line) + 1
        if (bytes > limit) exit 3
        print line
      }
      function heading_level(line, x) {
        x=line
        sub(/[^#].*$/, "", x)
        return length(x)
      }
      /^```/ { fenced = !fenced }
      NR == target { found=1; selected_level=heading_level($0); bounded($0); next }
      found && !fenced && /^#+[[:space:]]/ && heading_level($0) <= selected_level { exit }
      found { bounded($0) }
    ' "$path" > "$SECTION" || die "context-pack.sh: context pack exceeds $MAX_BYTES bytes or section extraction failed: $ref"
  fi

  {
    printf '\n---\n\n## %s\n\n' "$ref"
    cat "$SECTION"
    printf '\n'
  } >> "$PACK"
  ref_count=$((ref_count + 1))

  bytes=$(wc -c < "$PACK" | tr -d ' ')
  [ "$bytes" -le "$MAX_BYTES" ] || die "context-pack.sh: context pack exceeds $MAX_BYTES bytes after $ref ($bytes bytes)"
done < "$REFS"

[ "$ref_count" -gt 0 ] || die 'context-pack.sh: all context references were runtime instructions; add project context references'

validate_output_path
mv "$PACK" "$OUT"
bytes=$(wc -c < "$OUT" | tr -d ' ')
printf 'CONTEXT_PACK refs=%s bytes=%s max=%s out=%s\n' "$ref_count" "$bytes" "$MAX_BYTES" "$OUT"
