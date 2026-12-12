#!/usr/bin/env bash

# Automates AGENTS.md's release-verification steps: a single version marker across tracked
# Markdown, no template missing its version footer, and no undated ("Unreleased") CHANGELOG
# heading left before a release. It also checks that the marker matches the newest changelog
# heading and that every older heading has a tag or a "never tagged" note. Run before tagging.
# --candidate permits exactly one versioned Unreleased heading at the top. It is not release approval.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die 'check-version-consistency.sh: run from a Git repository'
cd -- "$REPO_ROOT"

candidate=no
case "$#" in
  0) ;;
  1) [ "$1" = --candidate ] || die 'usage: check-version-consistency.sh [--candidate]'; candidate=yes ;;
  *) die 'usage: check-version-consistency.sh [--candidate]' ;;
esac
FAIL=0

# 1. Exactly one distinct version marker across tracked Markdown, excluding the changelog itself
#    (which legitimately lists every past version).
# Compare structural version markers, not historical narrative examples or fixture citations.
# The explicit README and maintainer headers are checked separately below when present.
rc=0
raw=$(git grep -hE '^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+([[:space:]*]|$)|^\| \*\*Framework version\*\* \| Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' -- '*.md' ':!framework/CHANGELOG.md') || rc=$?
[ "$rc" -le 1 ] || die 'check-version-consistency.sh: cannot inspect markers'
markers=$(printf '%s\n' "$raw" | grep -oE 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' | sort -u || true)
marker_count=$(printf '%s\n' "$markers" | sed '/^$/d' | wc -l | tr -d ' ')
if [ "$marker_count" -eq 1 ]; then
  printf 'PASS  version marker: %s\n' "$markers"
else
  printf 'FAIL  version marker: expected exactly one, found %s\n' "$marker_count" >&2
  [ -n "$markers" ] && printf '%s\n' "$markers" | sed 's/^/        /' >&2
  FAIL=1
fi

# 2. Every template carries its own version footer (framework-update reads it as a fallback).
missing_footers=''
for f in templates/*.md; do
  count=$(grep -cE '^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+([[:space:]*]|$)' "$f" || true)
  [ "$count" -eq 1 ] || missing_footers="$missing_footers$f"$'\n'
done
if [ -z "$missing_footers" ]; then
  printf 'PASS  template footers: all present\n'
else
  printf 'FAIL  template footers: missing or repeated in:\n' >&2
  printf '%s' "$missing_footers" | sed 's/^/        /' >&2
  FAIL=1
fi

# 3. No undated "Unreleased" heading left in the changelog before a release is tagged.
unreleased_count=$(grep -cE '^## \[.*Unreleased|^## \[[0-9]+\.[0-9]+\.[0-9]+\].*Unreleased' framework/CHANGELOG.md || true)
first_heading=$(grep -m1 '^## \[' framework/CHANGELOG.md || true)
if [ "$candidate" = yes ] && [ "$unreleased_count" -eq 1 ] &&
   printf '%s\n' "$first_heading" | grep -Eq '^## \[[0-9]+\.[0-9]+\.[0-9]+\] (–|-) Unreleased$'; then
  printf 'PASS  changelog: versioned unreleased candidate (not release-ready)\n'
elif [ "$unreleased_count" -eq 0 ]; then
  printf 'PASS  changelog: no Unreleased heading\n'
else
  printf 'FAIL  changelog: %s Unreleased heading(s) still present\n' "$unreleased_count" >&2
  FAIL=1
fi

# 4. The version marker is the newest version heading in the changelog. An "Unreleased" heading
#    carries no version, so a pending chore-only change still compares against the last release.
top_version=$(sed -nE 's/^## \[([0-9]+\.[0-9]+\.[0-9]+)\].*/\1/p' framework/CHANGELOG.md | head -n 1)
if [ "$marker_count" -ne 1 ]; then
  printf 'SKIP  changelog version: version marker is not unique\n'
elif [ "$markers" = "Clarity Framework v$top_version" ]; then
  printf 'PASS  changelog version: newest heading is %s\n' "$top_version"
else
  printf 'FAIL  changelog version: marker is %s, newest heading is %s\n' "$markers" "${top_version:-none}" >&2
  FAIL=1
fi

# Explicit version fields, when shipped, must match the canonical marker.
for path in README.md AGENTS.md; do
  [ -f "$path" ] || continue
  case "$path" in
    README.md) pattern='^\*\*Version:\*\* [0-9]+\.[0-9]+\.[0-9]+' ;;
    AGENTS.md) pattern='^\*\*Current version:\*\* [0-9]+\.[0-9]+\.[0-9]+' ;;
  esac
  values=$(grep -E "$pattern" "$path" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' || true)
  if [ -n "$values" ] && [ "$values" != "$top_version" ]; then
    printf 'FAIL  explicit version: %s differs from %s\n' "$path" "$top_version" >&2
    FAIL=1
  fi
done

# 5. Every dated heading below the newest is reachable as a tag or says it never was. The newest
#    heading is exempt because this check runs before its tag is created.
if [ -z "$(git tag -l 'v*')" ]; then
  printf 'SKIP  changelog tags: no v* tags in this clone (fetch tags to run this check)\n'
else
  untagged=''
  while IFS= read -r line; do
    case $line in *'never tagged'*) continue ;; esac
    version=$(printf '%s\n' "$line" | sed -nE 's/^## \[([0-9]+\.[0-9]+\.[0-9]+)\].*/\1/p')
    git rev-parse -q --verify "refs/tags/v$version" >/dev/null || untagged="$untagged$line"$'\n'
  done < <(grep -E '^## \[[0-9]+\.[0-9]+\.[0-9]+\]' framework/CHANGELOG.md | tail -n +2)
  if [ -z "$untagged" ]; then
    printf 'PASS  changelog tags: every older heading is tagged or marked never tagged\n'
  else
    printf 'FAIL  changelog tags: heading without a tag or a "never tagged" note:\n' >&2
    printf '%s' "$untagged" | sed 's/^/        /' >&2
    FAIL=1
  fi
fi

exit "$FAIL"
