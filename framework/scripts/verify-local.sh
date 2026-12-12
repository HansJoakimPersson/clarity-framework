#!/usr/bin/env bash
# Canonical local/CI deterministic checks. Does not launch AI clients or publish changes.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
passed=0
failed=0
check() {
  printf '\nCHECK %s\n' "$*"
  if "$@"; then passed=$((passed + 1)); else failed=$((failed + 1)); fi
}
check sh skills/plan-driven-build/tests/dispatch-test.sh
check sh skills/plan-driven-build/tests/context-pack-test.sh
check sh skills/plan-driven-build/tests/tools-test.sh
check bash skills/project-driver/tests/authority-test.sh
check sh skills/project-driver/tests/select-workflow-test.sh
check bash skills/project-driver/tests/mission-control-test.sh
check bash skills/project-driver/tests/mission-runner-test.sh
check bash skills/framework-update/tests/check-update-scope-test.sh
check bash skills/framework-update/tests/inspect-project-test.sh
check bash skills/framework-update/tests/verify-managed-runtime-test.sh
check bash skills/framework-update/tests/runtime-replacement-test.sh
check bash skills/framework-update/tests/render-update-commit-test.sh
check bash framework/scripts/tests/check-version-consistency-test.sh
check bash framework/scripts/tests/verify-release-source-test.sh
check bash framework/scripts/tests/check-context-budgets-test.sh
check bash framework/scripts/check-context-budgets.sh
check bash framework/scripts/tests/check-skill-snippets-test.sh
check bash framework/scripts/check-skill-snippets.sh
check bash framework/scripts/tests/lint-shell-test.sh
check bash framework/scripts/lint-shell.sh
check bash framework/scripts/tests/sync-local-test.sh
check cmp templates/plan.md skills/plan-driven-build/plan-template.md
check bash framework/scripts/tests/clarity-cli-test.sh
check bash framework/acceptance/proportional-workflow/benchmark-test.sh
printf '\nVERIFY passed_commands=%s failed_commands=%s\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
