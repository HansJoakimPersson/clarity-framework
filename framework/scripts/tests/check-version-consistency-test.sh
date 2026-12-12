#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
CHECKER="$SCRIPT_DIR/check-version-consistency.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

make_repo() {
  local name=$1
  local repo="$TEST_ROOT/$name"
  mkdir -p "$repo/templates" "$repo/framework"
  git -C "$repo" init -q
  git -C "$repo" config user.name 'Clarity test'
  git -C "$repo" config user.email 'clarity-test@example.invalid'
  printf '# Project\n\n*Clarity Framework v1.2.3*\n' > "$repo/README.md"
  printf '# Template\n\nBody.\n\n*Clarity Framework v1.2.3*\n' > "$repo/templates/01-a.md"
  printf '# Template\n\nBody.\n\n*Clarity Framework v1.2.3*\n' > "$repo/templates/02-b.md"
  printf '# CHANGELOG\n\n## [1.2.3] - 2026-01-01\n\n- Initial\n' > "$repo/framework/CHANGELOG.md"
  git -C "$repo" add .
  git -C "$repo" commit -qm initial
  printf '%s\n' "$repo"
}

run_checker() {
  local repo=$1; shift
  (cd "$repo" && "$CHECKER" "$@")
}

good_repo=$(make_repo consistent)
run_checker "$good_repo" > "$TEST_ROOT/good.out"
grep -qF 'PASS  version marker: Clarity Framework v1.2.3' "$TEST_ROOT/good.out"
grep -qF 'PASS  template footers: all present' "$TEST_ROOT/good.out"
grep -qF 'PASS  changelog: no Unreleased heading' "$TEST_ROOT/good.out"

drift_repo=$(make_repo version-drift)
printf '# Project\n\n*Clarity Framework v1.2.4*\n' > "$drift_repo/README.md"
if run_checker "$drift_repo" > "$TEST_ROOT/drift.out" 2>&1; then
  printf '%s\n' 'expected version-drift failure' >&2
  exit 1
fi
grep -qF 'FAIL  version marker' "$TEST_ROOT/drift.out"

missing_footer_repo=$(make_repo missing-footer)
printf '# Template\n\nNo footer.\n' > "$missing_footer_repo/templates/02-b.md"
if run_checker "$missing_footer_repo" > "$TEST_ROOT/footer.out" 2>&1; then
  printf '%s\n' 'expected missing-footer failure' >&2
  exit 1
fi
grep -qF 'FAIL  template footers' "$TEST_ROOT/footer.out"
grep -qF 'templates/02-b.md' "$TEST_ROOT/footer.out"

unreleased_repo=$(make_repo unreleased)
printf '# CHANGELOG\n\n## [Unreleased]\n\n- WIP\n\n## [1.2.3] - 2026-01-01\n\n- Initial\n' \
  > "$unreleased_repo/framework/CHANGELOG.md"
if run_checker "$unreleased_repo" > "$TEST_ROOT/unreleased.out" 2>&1; then
  printf '%s\n' 'expected unreleased-heading failure' >&2
  exit 1
fi
grep -qF 'FAIL  changelog' "$TEST_ROOT/unreleased.out"

grep -qF 'PASS  changelog version: newest heading is 1.2.3' "$TEST_ROOT/good.out"
grep -qF 'SKIP  changelog tags' "$TEST_ROOT/good.out"

ahead_repo=$(make_repo changelog-ahead)
printf '# CHANGELOG\n\n## [1.2.4] - 2026-01-02\n\n- Next\n\n## [1.2.3] - 2026-01-01\n\n- Initial\n' \
  > "$ahead_repo/framework/CHANGELOG.md"
if run_checker "$ahead_repo" > "$TEST_ROOT/ahead.out" 2>&1; then
  printf '%s\n' 'expected changelog-version failure' >&2
  exit 1
fi
grep -qF 'FAIL  changelog version: marker is Clarity Framework v1.2.3, newest heading is 1.2.4' \
  "$TEST_ROOT/ahead.out"

write_history() {
  printf '# CHANGELOG\n\n## [1.2.3] - 2026-01-03\n\n- Next\n\n%s\n\n- Middle\n\n## [1.2.1] - 2026-01-01\n\n- First\n' \
    "$2" > "$1/framework/CHANGELOG.md"
  git -C "$1" tag v1.2.1
}

untagged_repo=$(make_repo untagged-heading)
write_history "$untagged_repo" '## [1.2.2] - 2026-01-02'
if run_checker "$untagged_repo" > "$TEST_ROOT/untagged.out" 2>&1; then
  printf '%s\n' 'expected changelog-tags failure' >&2
  exit 1
fi
grep -qF 'FAIL  changelog tags' "$TEST_ROOT/untagged.out"
grep -qF '## [1.2.2] - 2026-01-02' "$TEST_ROOT/untagged.out"

# 1.2.3 has no tag in the two repos below; their PASS shows the newest heading is exempt.
marked_repo=$(make_repo marked-heading)
write_history "$marked_repo" '## [1.2.2] - 2026-01-02 *(never tagged; shipped in v1.2.3)*'
run_checker "$marked_repo" > "$TEST_ROOT/marked.out"
grep -qF 'PASS  changelog tags' "$TEST_ROOT/marked.out"

tagged_repo=$(make_repo tagged-heading)
write_history "$tagged_repo" '## [1.2.2] - 2026-01-02'
git -C "$tagged_repo" tag v1.2.2
run_checker "$tagged_repo" > "$TEST_ROOT/tagged.out"
grep -qF 'PASS  changelog tags' "$TEST_ROOT/tagged.out"

candidate_repo=$(make_repo candidate)
printf '# CHANGELOG\n\n## [1.2.3] – Unreleased\n\n- Candidate\n' > "$candidate_repo/framework/CHANGELOG.md"
run_checker "$candidate_repo" --candidate > "$TEST_ROOT/candidate.out"
grep -F 'versioned unreleased candidate (not release-ready)' "$TEST_ROOT/candidate.out" >/dev/null
if run_checker "$candidate_repo" > "$TEST_ROOT/candidate-release.out" 2>&1; then
  echo 'unreleased candidate passed release mode' >&2; exit 1
fi

ascii_candidate_repo=$(make_repo candidate-ascii-dash)
printf '# CHANGELOG\n\n## [1.2.3] - Unreleased\n\n- Candidate\n' > "$ascii_candidate_repo/framework/CHANGELOG.md"
run_checker "$ascii_candidate_repo" --candidate > "$TEST_ROOT/candidate-ascii.out"
grep -F 'versioned unreleased candidate (not release-ready)' "$TEST_ROOT/candidate-ascii.out" >/dev/null

malformed_candidate_repo=$(make_repo candidate-malformed)
printf '# CHANGELOG\n\n## [1.2.3] — Unreleased\n\n- Candidate\n' > "$malformed_candidate_repo/framework/CHANGELOG.md"
if run_checker "$malformed_candidate_repo" --candidate > "$TEST_ROOT/candidate-malformed.out" 2>&1; then
  echo 'malformed candidate heading passed' >&2; exit 1
fi
grep -F 'FAIL  changelog' "$TEST_ROOT/candidate-malformed.out" >/dev/null

repeated_candidate_repo=$(make_repo candidate-repeated-unreleased)
printf '# CHANGELOG\n\n## [1.2.3] - Unreleased\n\n- Candidate\n\n## [1.2.2] – Unreleased\n\n- Duplicate\n' \
  > "$repeated_candidate_repo/framework/CHANGELOG.md"
if run_checker "$repeated_candidate_repo" --candidate > "$TEST_ROOT/candidate-repeated.out" 2>&1; then
  echo 'repeated Unreleased headings passed candidate mode' >&2; exit 1
fi
grep -F 'FAIL  changelog: 2 Unreleased heading(s) still present' "$TEST_ROOT/candidate-repeated.out" >/dev/null

# Historical narrative may mention old releases; a structural marker may not drift.
printf '\nHistorical reference: Clarity Framework v1.0.0.\n' >> "$candidate_repo/README.md"
run_checker "$candidate_repo" --candidate >/dev/null
printf '\n**Version:** 1.2.4\n' >> "$candidate_repo/README.md"
if run_checker "$candidate_repo" --candidate > "$TEST_ROOT/explicit.out" 2>&1; then
  echo 'wrong explicit version passed' >&2; exit 1
fi
grep -F 'FAIL  explicit version' "$TEST_ROOT/explicit.out" >/dev/null
sed '/^\*\*Version:/d' "$candidate_repo/README.md" > "$TEST_ROOT/readme"
cat "$TEST_ROOT/readme" > "$candidate_repo/README.md"
printf '\n*Clarity Framework v1.2.3*\n' >> "$candidate_repo/templates/02-b.md"
if run_checker "$candidate_repo" --candidate > "$TEST_ROOT/duplicate.out" 2>&1; then
  echo 'repeated footer passed' >&2; exit 1
fi
grep -F 'missing or repeated' "$TEST_ROOT/duplicate.out" >/dev/null
if run_checker "$unreleased_repo" --candidate >/dev/null 2>&1; then
  echo 'unversioned unreleased passed candidate mode' >&2; exit 1
fi
printf '%s\n' 'check-version-consistency-test: ok'
