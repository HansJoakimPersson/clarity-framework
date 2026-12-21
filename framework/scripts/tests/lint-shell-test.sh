#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
LINTER="$SCRIPT_DIR/lint-shell.sh"
TEST_ROOT=$(mktemp -d)
trap 'rm -rf -- "$TEST_ROOT"' EXIT HUP INT TERM

# A minimal PATH containing only real system tools the script itself needs, so each scenario
# below controls solely whether a `shellcheck` is resolvable — never what else is on the host.
BASE_BIN="$TEST_ROOT/base-bin"
mkdir -p "$BASE_BIN"
for tool in bash git sed cat wc tr mktemp mkdir rm chmod command sh env; do
  path=$(command -v "$tool" 2>/dev/null) || continue
  ln -sf "$path" "$BASE_BIN/$tool"
done

make_repo() {
  local name=$1 script_body=$2
  local repo="$TEST_ROOT/$name"
  mkdir -p "$repo/scripts"
  git -C "$repo" init -q
  git -C "$repo" config user.name 'Clarity test'
  git -C "$repo" config user.email 'clarity-test@example.invalid'
  printf '%s' "$script_body" > "$repo/scripts/sample.sh"
  chmod +x "$repo/scripts/sample.sh"
  git -C "$repo" add .
  git -C "$repo" commit -qm initial
  printf '%s\n' "$repo"
}

clean_repo=$(make_repo clean-script '#!/usr/bin/env bash
set -euo pipefail
printf "hello\n"
')

# Scenario 1: no shellcheck on PATH at all -> SKIP, exit 0.
(cd "$clean_repo" && PATH="$BASE_BIN" "$LINTER" > "$TEST_ROOT/skip.out" 2>&1)
grep -qF 'SKIP  shellcheck not installed' "$TEST_ROOT/skip.out"

# A stub checks argument boundaries and the empty-repository path even without real ShellCheck.
# This is a wrapper test, not a substitute for the real linter checks below.
STUB_BIN="$TEST_ROOT/stub-bin"
mkdir -p "$STUB_BIN"
cat > "$STUB_BIN/shellcheck" <<'STUB'
#!/usr/bin/env bash
set -eu
[ "$#" -eq 3 ]
[ "$1" = --severity=warning ]
[ "$2" = scripts/sample.sh ]
[ "$3" = 'scripts/with space.sh' ]
STUB
chmod +x "$STUB_BIN/shellcheck"
cp "$clean_repo/scripts/sample.sh" "$clean_repo/scripts/with space.sh"
git -C "$clean_repo" add 'scripts/with space.sh'
(cd "$clean_repo" && PATH="$STUB_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/args.out" 2>&1)
grep -qF 'PASS  lint-shell: 2 script(s) clean' "$TEST_ROOT/args.out"
mkdir -p "$TEST_ROOT/empty-repo"
git -C "$TEST_ROOT/empty-repo" init -q
(cd "$TEST_ROOT/empty-repo" && PATH="$STUB_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/empty.out" 2>&1)
grep -qF 'PASS  lint-shell: no tracked *.sh files' "$TEST_ROOT/empty.out"

if ! command -v shellcheck >/dev/null 2>&1; then
  printf '%s\n' 'lint-shell-test: shellcheck not installed on this machine, skipping PASS/FAIL scenarios'
  printf '%s\n' 'lint-shell-test: ok (partial)'
  exit 0
fi

SHELLCHECK_BIN="$TEST_ROOT/shellcheck-bin"
mkdir -p "$SHELLCHECK_BIN"
ln -sf "$(command -v shellcheck)" "$SHELLCHECK_BIN/shellcheck"

# Scenario 2: shellcheck present, script is clean -> PASS, exit 0.
(cd "$clean_repo" && PATH="$SHELLCHECK_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/pass.out" 2>&1)
grep -qF 'PASS  lint-shell' "$TEST_ROOT/pass.out"

# Scenario 3: shellcheck present, script has a real defect -> FAIL, non-zero exit.
dirty_repo=$(make_repo dirty-script '#!/usr/bin/env bash
cd /tmp
rm -rf "$dir"/*
')
if (cd "$dirty_repo" && PATH="$SHELLCHECK_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/fail.out" 2>&1); then
  printf '%s\n' 'expected shellcheck to flag the unset $dir expansion' >&2
  exit 1
fi
grep -qF 'FAIL  lint-shell' "$TEST_ROOT/fail.out"

# Keep the ShellCheck classes found in the local stabilization run covered. The
# warning-producing forms must fail, while equivalent quoted/here-string forms pass.
warning_repo=$(make_repo shellcheck-warning-classes '#!/usr/bin/env bash
set -euo pipefail
revision=fixture head=fixture dirty=dirty
if [ "$revision" = "$head" ] && [ "$dirty" = clean ]; then state=matching-revision-reported
elif [ "$revision" = "$head" ]; then state=dirty-source-not-covered
else state=other-revision; fi
mode=write
value=SKIP
if printf "%s\\n" "$value" | grep -q "^SKIP  "; then
  printf "%s %s\\n" "$state" "$mode"
fi
')
if (cd "$warning_repo" && PATH="$SHELLCHECK_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/warnings.out" 2>&1); then
  printf '%s\n' 'expected ShellCheck to flag the three stabilization warning classes' >&2
  exit 1
fi
expected_codes='SC2100 SC2209'
shellcheck_version=$(shellcheck --version | sed -n 's/^version: //p')
shellcheck_major=${shellcheck_version%%.*}
shellcheck_rest=${shellcheck_version#*.}
shellcheck_minor=${shellcheck_rest%%.*}
if [ "$shellcheck_major" -gt 0 ] || { [ "$shellcheck_major" -eq 0 ] && [ "$shellcheck_minor" -ge 12 ]; }; then
  expected_codes="$expected_codes SC2337"
fi
for code in $expected_codes; do
  grep -qF "$code" "$TEST_ROOT/warnings.out" || {
    printf 'expected %s in ShellCheck regression output\n' "$code" >&2
    exit 1
  }
done
cat > "$warning_repo/scripts/sample.sh" <<'FIXED'
#!/usr/bin/env bash
set -euo pipefail
state='ref-not-found'
mode='write'
value=SKIP
if grep -q '^SKIP  ' <<< "$value"; then
  printf '%s %s\n' "$state" "$mode"
fi
FIXED
(cd "$warning_repo" && PATH="$SHELLCHECK_BIN:$BASE_BIN" "$LINTER" > "$TEST_ROOT/fixed.out" 2>&1)
grep -qF 'PASS  lint-shell: 1 script(s) clean' "$TEST_ROOT/fixed.out"

printf '%s\n' 'lint-shell-test: ok'
