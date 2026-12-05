#!/usr/bin/env bash

# Automates AGENTS.md's release-verification steps: a single version marker across tracked
# Markdown, no template missing its version footer, and no undated ("Unreleased") CHANGELOG
# heading left before a release. It also checks that the marker matches the newest changelog
# heading and that every older heading has a tag or a "never tagged" note. Run before tagging.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die 'check-version-consistency.sh: run from a Git repository'
cd -- "$REPO_ROOT"

FAIL=0

# 1. Exactly one distinct version marker across tracked Markdown, excluding the changelog itself
#    (which legitimately lists every past version).
markers=$(git grep -hoE 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' -- '*.md' ':!framework/CHANGELOG.md' | sort -u)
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
  grep -q '^\*Clarity Framework v' "$f" || missing_footers="$missing_footers$f"$'\n'
done
if [ -z "$missing_footers" ]; then
  printf 'PASS  template footers: all present\n'
else
  printf 'FAIL  template footers: missing from:\n' >&2
  printf '%s' "$missing_footers" | sed 's/^/        /' >&2
  FAIL=1
fi

# 3. No undated "Unreleased" heading left in the changelog before a release is tagged.
unreleased_count=$(grep -c 'Unreleased' framework/CHANGELOG.md || true)
if [ "$unreleased_count" -eq 0 ]; then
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
