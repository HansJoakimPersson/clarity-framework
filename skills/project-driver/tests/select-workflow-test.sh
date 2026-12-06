#!/usr/bin/env sh
set -eu
DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
ROUTE="$DIR/scripts/select-workflow.sh"
check() {
  expected=$1; shift
  result=$(sh "$ROUTE" "$@")
  [ "$result" = "$expected" ] || { printf 'route mismatch: %s\n' "$result" >&2; exit 1; }
}
blocked() {
  expected=$1; shift
  rc=0
  result=$(sh "$ROUTE" "$@") || rc=$?
  [ "$rc" -eq 20 ] && [ "$result" = "$expected" ]
}
# Neither documentation nor a many-step migration implies an agent runtime.
check 'decision=SELECT mode=direct reason=selected' simple auto unavailable unavailable optional allowed
check 'decision=SELECT mode=planned reason=selected' multi-step auto unavailable unavailable optional allowed
check 'decision=SELECT mode=planned reason=selected' multi-step auto ready ready optional allowed
check 'decision=SELECT mode=orchestrated reason=selected' multi-step orchestrated ready unavailable optional allowed
check 'decision=SELECT mode=persistent reason=selected' multi-step persistent ready ready required allowed
# Optional nested dispatch fails; authorized simpler work remains possible.
check 'decision=SELECT mode=planned reason=optional-mode-unavailable' multi-step orchestrated unavailable ready optional allowed
check 'decision=SELECT mode=planned reason=optional-mode-unavailable' multi-step persistent ready unavailable optional allowed
blocked 'decision=BLOCKED reason=required-mode-unavailable' multi-step persistent ready unavailable required allowed
blocked 'decision=BLOCKED reason=required-mode-unavailable' multi-step orchestrated unavailable ready required allowed
# Actual operation policy remains binding, independently of routing.
for mode in auto direct planned orchestrated persistent; do
  blocked 'decision=BLOCKED reason=operation-control' multi-step "$mode" ready ready optional blocked
done
rc=0
sh "$ROUTE" invalid auto ready ready optional allowed || rc=$?
[ "$rc" -eq 2 ]
printf '%s\n' 'select-workflow-test: ok'
