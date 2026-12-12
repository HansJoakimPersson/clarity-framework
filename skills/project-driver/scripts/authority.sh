#!/usr/bin/env bash

# Resolve one proposed action against Clarity's consequence-based authority model.
# Exit codes: 0 Delegated, 10 Orchestrator-only escalation, 20 Human gate (Reserved), 2 usage/config.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

ACTION=''
IMPACT='unknown'
POLICY='docs/00-ai-context.md'

while [ "$#" -gt 0 ]; do
  case "$1" in
    --action) ACTION="${2:-}"; shift 2 ;;
    --impact) IMPACT="${2:-}"; shift 2 ;;
    --policy) POLICY="${2:-}"; shift 2 ;;
    *) die "authority.sh: unknown argument '$1'" ;;
  esac
done

[ -n "$ACTION" ] || die 'authority.sh: --action is required'
[[ "$ACTION" =~ ^[a-z0-9][a-z0-9._-]*$ ]] || die "authority.sh: invalid action '$ACTION'"

case "$IMPACT" in
  unknown|reversible-local|external-reversible|architecture|security|cost|behavior|production|irreversible|credential|permission|economic) ;;
  *) die "authority.sh: invalid --impact '$IMPACT'" ;;
esac

matches() {
  local action=$1 pattern=$2 prefix
  case "$pattern" in
    *'.*')
      prefix=${pattern%\*}
      [[ "$action" == "$prefix"* ]]
      ;;
    *)
      [ "$action" = "$pattern" ]
      ;;
  esac
}

emit() {
  local class=$1 decision=$2 source=$3 code=$4
  printf 'AUTHORITY\tclass=%s\tdecision=%s\taction=%s\tsource=%s\n' \
    "$class" "$decision" "$ACTION" "$source"
  exit "$code"
}

# Reserved actions and high-consequence impacts are a classification floor.
# Project-editable policy may not lower that floor. This is workflow guidance,
# not proof that the caller or its classification is authentic.
DEFAULT_RESERVED=(
  production.deploy
  production.release
  production-data.delete
  migration.destructive
  credential.'.*'
  permission.'.*'
  economic.commitment
  git.push.protected-main
  git.merge.protected-main
  mission.material-intent-change
)
for pattern in "${DEFAULT_RESERVED[@]}"; do
  matches "$ACTION" "$pattern" && emit reserved HUMAN_GATE default 20
done
case "$IMPACT" in
  production|irreversible|credential|permission|economic)
    emit reserved HUMAN_GATE impact 20 ;;
esac

declare -a POLICY_DELEGATE=()
declare -a POLICY_ESCALATE=()
declare -a POLICY_RESERVE=()
UNKNOWN_REVERSIBLE='delegated'
UNKNOWN_EXTERNAL='escalation'

if [ -e "$POLICY" ] || [ -L "$POLICY" ]; then
  [ -f "$POLICY" ] && [ -r "$POLICY" ] && [ ! -L "$POLICY" ] ||
    die 'authority.sh: policy is not a readable regular file'
  # Validate the entire block before evaluating a non-Reserved action. No block is legacy
  # default policy; a partial, repeated or reversed block is invalid, not a default policy.
  policy_block=$(awk '
    /^<!-- clarity-authority:start -->$/ {
      if (inside || starts++) exit 2
      inside=1; next
    }
    /^<!-- clarity-authority:end -->$/ {
      if (!inside || ends++) exit 2
      inside=0; next
    }
    /<!--.*clarity-authority:(start|end)/ { exit 2 }
    inside { print }
    END { if (inside || starts!=ends) exit 2 }
  ' "$POLICY") || die 'authority.sh: malformed authority block'
  seen_scalars=','
  while IFS= read -r line; do
    line=${line%%#*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [ -n "$line" ] || continue
    case "$line" in *=*) ;; *) die 'authority.sh: malformed policy entry' ;; esac
    key=${line%%=*}
    value=${line#*=}
    value=${value#"${value%%[![:space:]]*}"}
    case "$key" in
      delegate|escalate|reserve)
        [[ "$value" =~ ^[a-z0-9][a-z0-9._-]*(\.\*)?$ ]] ||
          die 'authority.sh: invalid action pattern'
        case "$key" in
          delegate) POLICY_DELEGATE+=("$value") ;;
          escalate) POLICY_ESCALATE+=("$value") ;;
          reserve) POLICY_RESERVE+=("$value") ;;
        esac
        ;;
      mode|human_gate|unknown_reversible|unknown_external)
        case "$seen_scalars" in *",$key,"*) die "authority.sh: duplicate policy field $key" ;; esac
        seen_scalars="$seen_scalars$key,"
        case "$key:$value" in
          mode:autonomous|human_gate:reserved-only) ;;
          unknown_reversible:delegated|unknown_reversible:escalation|unknown_reversible:reserved)
            UNKNOWN_REVERSIBLE=$value ;;
          unknown_external:delegated|unknown_external:escalation|unknown_external:reserved)
            UNKNOWN_EXTERNAL=$value ;;
          *) die "authority.sh: invalid policy value for $key" ;;
        esac
        ;;
      *) die 'authority.sh: unknown policy field' ;;
    esac
  done <<< "$policy_block"
fi

# Bash 3.2 with nounset treats an empty array as unset.
for pattern in ${POLICY_RESERVE[@]+"${POLICY_RESERVE[@]}"}; do
  matches "$ACTION" "$pattern" && emit reserved HUMAN_GATE policy 20
done
for pattern in ${POLICY_ESCALATE[@]+"${POLICY_ESCALATE[@]}"}; do
  matches "$ACTION" "$pattern" && emit escalation ORCHESTRATOR policy 10
done
for pattern in ${POLICY_DELEGATE[@]+"${POLICY_DELEGATE[@]}"}; do
  matches "$ACTION" "$pattern" && emit delegated DELEGATED policy 0
done

DEFAULT_ESCALATION=(
  architecture.material-change
  product-scope.material-change
  dependency.new-external-service
  dependency.new-paid-service
  public-api.breaking-change
  security-boundary.change
  externally-visible-behavior.change
)
DEFAULT_DELEGATED=(
  code.'.*'
  tests.'.*'
  docs.'.*'
  git.commit
  git.worktree.'.*'
  git.branch.local
  git.merge.internal
  git.push.task-branch
  dependency.update-existing
  dependency.add-free-local
  migration.create-reversible
  network.dependency-resolution
  plan.'.*'
  debug.'.*'
  ci.fix
)

for pattern in "${DEFAULT_ESCALATION[@]}"; do
  matches "$ACTION" "$pattern" && emit escalation ORCHESTRATOR default 10
done
for pattern in "${DEFAULT_DELEGATED[@]}"; do
  matches "$ACTION" "$pattern" && emit delegated DELEGATED default 0
done

case "$IMPACT" in
  reversible-local)
    [ "$UNKNOWN_REVERSIBLE" = delegated ] && emit delegated DELEGATED fallback 0
    [ "$UNKNOWN_REVERSIBLE" = escalation ] && emit escalation ORCHESTRATOR fallback 10
    emit reserved HUMAN_GATE fallback 20
    ;;
  external-reversible|architecture|security|cost|behavior|unknown)
    [ "$UNKNOWN_EXTERNAL" = delegated ] && emit delegated DELEGATED fallback 0
    [ "$UNKNOWN_EXTERNAL" = reserved ] && emit reserved HUMAN_GATE fallback 20
    emit escalation ORCHESTRATOR fallback 10
    ;;
esac
