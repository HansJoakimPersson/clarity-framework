#!/usr/bin/env bash

# Persistent continuation state for project-driver.
# Normal successful checkpoints return CONTINUE. A user-facing question is valid only when
# 'authorize' has issued an open HUMAN_GATE token for a Reserved action.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

SKILLDIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
AUTHORITY="$SKILLDIR/scripts/authority.sh"
STATE_ROOT=${CLARITY_MISSION_DIR:-docs/plans/.runs/project-driver-mission}
STATE="$STATE_ROOT/active.tsv"
GOAL="$STATE_ROOT/goal.txt"
GATES="$STATE_ROOT/gates"
LOCK_DIR="$STATE_ROOT/runner.lock"
CONTROL_LOCK="$STATE_ROOT/controller.lock"
umask 077

pending_gate_record_tmp=''
pending_gate_reason_tmp=''
pending_gate_record_path=''
pending_gate_reason_path=''
pending_gate_record_published=0
pending_gate_reason_published=0

cleanup_controller_lock() {
  local gate_published=$pending_gate_record_published reason_published=$pending_gate_reason_published
  if [ -n "$pending_gate_record_tmp" ] && [ -e "$pending_gate_record_tmp" ] &&
     [ -n "$pending_gate_record_path" ] && [ -e "$pending_gate_record_path" ] &&
     [ "$pending_gate_record_tmp" -ef "$pending_gate_record_path" ]; then
    gate_published=1
  fi
  if [ -n "$pending_gate_reason_tmp" ] && [ -e "$pending_gate_reason_tmp" ] &&
     [ -n "$pending_gate_reason_path" ] && [ -e "$pending_gate_reason_path" ] &&
     [ "$pending_gate_reason_tmp" -ef "$pending_gate_reason_path" ]; then
    reason_published=1
  fi
  [ -z "$pending_gate_record_tmp" ] || rm -f -- "$pending_gate_record_tmp" 2>/dev/null || true
  [ -z "$pending_gate_reason_tmp" ] || rm -f -- "$pending_gate_reason_tmp" 2>/dev/null || true
  if [ "$reason_published" = 1 ] && [ "$gate_published" != 1 ]; then
    rm -f -- "$pending_gate_reason_path" 2>/dev/null || true
  fi
  rmdir "$CONTROL_LOCK" 2>/dev/null || true
}

get_state() {
  local key=$1
  [ -r "$STATE" ] || return 1
  awk -F '\t' -v k="$key" '$1 == k { print substr($0, index($0, "\t") + 1); exit }' "$STATE"
}

active_goal_file() {
  local goal_name mission_id goal_path goal_fields
  goal_fields=$(awk -F '\t' '$1 == "goal_file" { count++; if (NF != 2) malformed=1 }
    END { if (malformed) print "malformed"; else print count+0 }' "$STATE")
  if [ "$goal_fields" = 0 ]; then
    printf '%s\n' "$GOAL"
    return 0
  fi
  [ "$goal_fields" = 1 ] || die 'mission-control.sh: active mission has an invalid goal_file field'
  goal_name=$(get_state goal_file)
  [ -n "$goal_name" ] || die 'mission-control.sh: active mission has an empty goal_file'
  mission_id=$(get_state id)
  case "$goal_name" in
    "goal.$mission_id."????????) ;;
    *) die 'mission-control.sh: active mission has an invalid goal_file' ;;
  esac
  case "$goal_name" in */*) die 'mission-control.sh: active mission goal_file must be a basename' ;; esac
  goal_path="$STATE_ROOT/$goal_name"
  [ -f "$goal_path" ] && [ ! -L "$goal_path" ] ||
    die 'mission-control.sh: active mission goal record is missing or unsafe'
  printf '%s\n' "$goal_path"
}

put_state() {
  local key=$1 value=$2 tmp
  tmp=$(mktemp "$STATE.tmp.XXXXXXXX") || die 'mission-control.sh: cannot create state staging file'
  awk -F '\t' -v k="$key" '$1 != k { print }' "$STATE" > "$tmp"
  printf '%s\t%s\n' "$key" "$value" >> "$tmp"
  mv -- "$tmp" "$STATE"
}

drop_state() {
  local key=$1 tmp
  tmp=$(mktemp "$STATE.tmp.XXXXXXXX") || die 'mission-control.sh: cannot create state staging file'
  awk -F '\t' -v k="$key" '$1 != k { print }' "$STATE" > "$tmp"
  mv -- "$tmp" "$STATE"
}

require_cycle_mission() {
  local current_mission
  [ -n "${CLARITY_MISSION_ID:-}" ] || return 0
  [ -r "$STATE" ] || die 'mission-control.sh: runner-owned cycle has no active mission state'
  current_mission=$(get_state id)
  [ "$CLARITY_MISSION_ID" = "$current_mission" ] ||
    die "mission-control.sh: cycle belongs to mission $CLARITY_MISSION_ID, active mission is $current_mission"
}

require_runner_finalize() {
  local declared_pid lock_pid lock_mission current_mission
  [ "${CLARITY_MISSION_RUNNER_FINALIZE:-0}" = 1 ] ||
    die 'mission-control.sh: only Mission Runner may finalize lifecycle state'
  declared_pid=${CLARITY_MISSION_RUNNER_PID:-}
  case "$declared_pid" in ''|*[!0-9]*) die 'mission-control.sh: runner finalize is missing a valid runner PID' ;; esac
  [ -r "$LOCK_DIR/pid" ] || die 'mission-control.sh: runner finalize has no live ownership lock'
  lock_pid=$(cat "$LOCK_DIR/pid" 2>/dev/null || true)
  lock_mission=$(awk -F '\t' '$1 == "mission_id" { print $2; exit }' "$LOCK_DIR/owner.tsv" 2>/dev/null || true)
  current_mission=$(get_state id)
  [ "$declared_pid" = "$lock_pid" ] ||
    die "mission-control.sh: runner finalize PID $declared_pid does not own the lock ($lock_pid)"
  [ "$PPID" = "$lock_pid" ] ||
    die "mission-control.sh: finalize caller PID $PPID is not the runner owner $lock_pid"
  [ "$lock_mission" = "$current_mission" ] ||
    die "mission-control.sh: runner lock belongs to mission ${lock_mission:-unknown}, active mission is $current_mission"
}

running_status() {
  case "$1" in active|completion-pending) return 0 ;; *) return 1 ;; esac
}

require_active() {
  [ -r "$STATE" ] || die 'mission-control.sh: no active mission'
  require_cycle_mission
  status=$(get_state status)
  running_status "$status" || die "mission-control.sh: mission is not active (status=$status)"
}

require_gate_for_active_mission() {
  local gate_file=$1 gate_mission current_mission
  [ -r "$gate_file" ] || die "mission-control.sh: unknown gate '$gate_file'"
  gate_mission=$(awk -F '\t' '$1 == "mission_id" { print $2; exit }' "$gate_file")
  current_mission=$(get_state id)
  [ -n "$gate_mission" ] || die "mission-control.sh: gate has no mission_id: $gate_file"
  [ "$gate_mission" = "$current_mission" ] ||
    die "mission-control.sh: gate belongs to mission $gate_mission, active mission is $current_mission"
}

bool() {
  case "$1" in yes|no) ;; *) die "mission-control.sh: expected yes or no, got '$1'" ;; esac
}

command=${1:-}
[ -n "$command" ] || die 'mission-control.sh: command required'
shift

# Serialize cooperating controller writers, including gate resolutions. Do not recover
# abandoned locks automatically. Read-only status remains available for diagnosis.
case "$command" in
  start|authorize|resolve-gate|checkpoint|finalize-completion-request|discard-completion-request|confirm-completion|finalize-completion-audit)
    mkdir -p -- "$STATE_ROOT"
    if ! mkdir "$CONTROL_LOCK" 2>/dev/null; then
      die 'mission-control.sh: controller busy or unresolved lock; inspect before recovery'
    fi
    trap cleanup_controller_lock EXIT
    trap 'exit 130' HUP INT TERM
    ;;
  status) ;;
  *) die "mission-control.sh: unknown command '$command'" ;;
esac

case "$command" in
  start)
    goal=''
    mode='until-complete'
    deadline=''
    gate_policy='reserved-only'
    replace='no'
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --goal) goal="${2:-}"; shift 2 ;;
        --mode) mode="${2:-}"; shift 2 ;;
        --deadline-epoch) deadline="${2:-}"; shift 2 ;;
        --human-gate-policy) gate_policy="${2:-}"; shift 2 ;;
        --replace) replace='yes'; shift ;;
        *) die "mission-control.sh start: unknown argument '$1'" ;;
      esac
    done
    [ -n "$goal" ] || die 'mission-control.sh start: --goal is required'
    case "$mode" in until-complete|until-deadline|until-complete-or-deadline) ;; *) die "mission-control.sh start: invalid mode '$mode'" ;; esac
    if [ -n "${CLARITY_MISSION_ID:-}" ]; then
      [ -r "$STATE" ] || die 'mission-control.sh start: runner-owned cycle may not create a mission'
      require_cycle_mission
      [ "$replace" != yes ] || die 'mission-control.sh start: runner-owned cycle may not replace the active mission'
    fi
    [ "$gate_policy" = reserved-only ] || die 'mission-control.sh start: only reserved-only human gates are supported'
    if [ "$mode" != until-complete ]; then
      [[ "$deadline" =~ ^[0-9]+$ ]] || die 'mission-control.sh start: deadline mode requires --deadline-epoch'
    fi

    if [ -r "$STATE" ] && running_status "$(get_state status || true)" && [ "$replace" != yes ]; then
      stored_goal_path=$(active_goal_file)
      stored_goal=$(cat "$stored_goal_path" 2>/dev/null || true)
      if [ -n "$stored_goal" ] && [ "$stored_goal" != "$goal" ]; then
        printf 'MISSION\tdecision=GOAL_CONFLICT\tid=%s\tstatus=%s\n' "$(get_state id)" "$(get_state status)" >&2
        exit 40
      fi
      printf 'MISSION\tdecision=RESUME\tid=%s\tmode=%s\tstatus=%s\n'         "$(get_state id)" "$(get_state mode)" "$(get_state status)"
      exit 0
    fi

    # A runner may initialize its own mission after acquiring the runner lock.
    # An external caller must not replace/create a mission under an unresolved owner.
    if [ -e "$LOCK_DIR" ] || [ -L "$LOCK_DIR" ]; then
      owner_pid=$(cat "$LOCK_DIR/pid" 2>/dev/null || true)
      [ "$replace" != yes ] && [ "$owner_pid" = "$PPID" ] ||
        die 'mission-control.sh: existing runner ownership blocks mission replacement or creation'
    fi
    mkdir -p -- "$GATES"
    id="$(date -u +%Y%m%dT%H%M%SZ)-$$"
    goal_path=$(mktemp "$STATE_ROOT/goal.$id.XXXXXXXX") || die 'mission-control.sh: cannot create goal record'
    goal_file=${goal_path##*/}
    state_tmp=$(mktemp "$STATE.tmp.XXXXXXXX") || {
      rm -f -- "$goal_path"
      die 'mission-control.sh: cannot create state staging file'
    }
    {
      printf 'id\t%s\n' "$id"
      printf 'goal_file\t%s\n' "$goal_file"
      printf 'status\tactive\n'
      printf 'mode\t%s\n' "$mode"
      printf 'started_epoch\t%s\n' "$(date +%s)"
      printf 'deadline_epoch\t%s\n' "$deadline"
      printf 'human_gate_policy\t%s\n' "$gate_policy"
    } > "$state_tmp"
    printf '%s\n' "$goal" > "$goal_path"
    if ! mv -- "$state_tmp" "$STATE"; then
      rm -f -- "$state_tmp" "$goal_path"
      die 'mission-control.sh: cannot publish active mission state; prior mission remains active'
    fi
    printf 'MISSION\tdecision=STARTED\tid=%s\tmode=%s\n' "$id" "$mode"
    ;;

  status)
    [ -r "$STATE" ] || { printf '%s\n' 'MISSION decision=NONE'; exit 0; }
    printf 'MISSION\tid=%s\tstatus=%s\tmode=%s\thuman_gate_policy=%s\n' \
      "$(get_state id)" "$(get_state status)" "$(get_state mode)" "$(get_state human_gate_policy)"
    ;;

  authorize)
    require_active
    action=''
    impact='unknown'
    reason=''
    policy='docs/00-ai-context.md'
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --action) action="${2:-}"; shift 2 ;;
        --impact) impact="${2:-}"; shift 2 ;;
        --reason) reason="${2:-}"; shift 2 ;;
        --policy) policy="${2:-}"; shift 2 ;;
        *) die "mission-control.sh authorize: unknown argument '$1'" ;;
      esac
    done
    [ -n "$action" ] || die 'mission-control.sh authorize: --action is required'

    set +e
    auth=$(bash "$AUTHORITY" --action "$action" --impact "$impact" --policy "$policy")
    rc=$?
    set -e

    case "$rc" in
      0)
        printf '%s\n' "$auth"
        ;;
      10)
        printf '%s\n' "$auth"
        printf 'MISSION\tdecision=ORCHESTRATOR\taction=%s\n' "$action"
        exit 10
        ;;
      20)
        mkdir -p -- "$GATES"
        gate_id="HG-$(date -u +%Y%m%dT%H%M%SZ)-$$"
        pending_gate_record_path="$GATES/$gate_id.tsv"
        pending_gate_reason_path="$GATES/$gate_id.reason.txt"
        pending_gate_reason_tmp=$(mktemp "$GATES/.reason.$gate_id.XXXXXXXX") ||
          die 'mission-control.sh authorize: cannot stage gate reason'
        pending_gate_record_tmp=$(mktemp "$GATES/.gate.$gate_id.XXXXXXXX") ||
          die 'mission-control.sh authorize: cannot stage gate record'
        printf '%s\n' "$reason" > "$pending_gate_reason_tmp"
        {
          printf 'id\t%s\n' "$gate_id"
          printf 'status\topen\n'
          printf 'action\t%s\n' "$action"
          printf 'impact\t%s\n' "$impact"
          printf 'mission_id\t%s\n' "$(get_state id)"
        } > "$pending_gate_record_tmp"
        if ! ln "$pending_gate_reason_tmp" "$pending_gate_reason_path"; then
          die 'mission-control.sh authorize: cannot publish gate reason'
        fi
        pending_gate_reason_published=1
        rm -f -- "$pending_gate_reason_tmp"
        pending_gate_reason_tmp=''
        if ! ln "$pending_gate_record_tmp" "$pending_gate_record_path"; then
          die 'mission-control.sh authorize: cannot publish gate record'
        fi
        pending_gate_record_published=1
        rm -f -- "$pending_gate_record_tmp"
        pending_gate_record_tmp=''
        printf '%s\n' "$auth"
        printf 'MISSION\tdecision=HUMAN_GATE\tgate_id=%s\taction=%s\n' "$gate_id" "$action"
        exit 20
        ;;
      *)
        printf '%s\n' "$auth" >&2
        exit "$rc"
        ;;
    esac
    ;;

  resolve-gate)
    require_active
    gate=''
    resolution=''
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --gate) gate="${2:-}"; shift 2 ;;
        --resolution) resolution="${2:-}"; shift 2 ;;
        *) die "mission-control.sh resolve-gate: unknown argument '$1'" ;;
      esac
    done
    [[ "$gate" =~ ^HG-[a-zA-Z0-9-]+$ ]] || die 'mission-control.sh resolve-gate: invalid gate ID'
    case "$resolution" in approved|declined) ;; *) die 'mission-control.sh resolve-gate: --resolution must be approved or declined' ;; esac
    gate_file="$GATES/$gate.tsv"
    [ -r "$gate_file" ] || die "mission-control.sh resolve-gate: unknown gate '$gate'"
    require_gate_for_active_mission "$gate_file"
    gate_status=$(awk -F '\t' '$1 == "status" { print $2; exit }' "$gate_file")
    [ "$gate_status" = open ] || die "mission-control.sh resolve-gate: gate '$gate' is not open"
    # A per-gate claim is permanent for this gate ID, independent of the transient
    # controller mutex. Even a contender that read an outdated open record cannot
    # acquire the same claim after the first resolver releases the controller lock.
    # An interruption after claiming is deliberately unresolved, never retried.
    claim="$gate_file.resolution"
    if ! mkdir "$claim" 2>/dev/null; then
      die "mission-control.sh resolve-gate: gate '$gate' resolution already claimed; inspect before recovery"
    fi
    # Publish a complete decision with a no-replacement hard link, not a redirection
    # that could truncate an existing decision. Keep the claim if anything fails.
    decision_tmp=$(mktemp "$GATES/.decision.XXXXXXXX") ||
      die 'mission-control.sh resolve-gate: cannot stage decision; claim retained'
    printf 'gate_id\t%s\nmission_id\t%s\nresolution\t%s\n' "$gate" "$(get_state id)" "$resolution" > "$decision_tmp"
    if ! ln "$decision_tmp" "$claim/decision.tsv"; then
      rm -f -- "$decision_tmp"
      # A valid existing decision is an explicit competing-resolution rejection,
      # not a successful retry. An invalid or unavailable decision is unresolved.
      existing="$claim/decision.tsv"
      if [ -f "$existing" ] && [ ! -L "$existing" ] &&
         awk -F '\t' -v gate="$gate" -v mission="$(get_state id)" '
           NF != 2 { bad=1 }
           $1=="gate_id" { g++; if ($2!=gate) bad=1; next }
           $1=="mission_id" { m++; if ($2!=mission) bad=1; next }
           $1=="resolution" { r++; if ($2!="approved" && $2!="declined") bad=1; next }
           { bad=1 }
           END { exit !(g==1 && m==1 && r==1 && !bad) }
         ' "$existing"; then
        die 'mission-control.sh resolve-gate: resolution already published; claim retained'
      fi
      die 'mission-control.sh resolve-gate: decision already exists or could not be published; claim retained'
    fi
    cmp -s "$decision_tmp" "$claim/decision.tsv" ||
      die 'mission-control.sh resolve-gate: inconsistent decision publication; claim retained'
    rm -f -- "$decision_tmp"
    tmp=$(mktemp "$gate_file.tmp.XXXXXXXX") || die 'mission-control.sh: cannot stage gate resolution'
    awk -F '\t' '$1 != "status" && $1 != "resolution" { print }' "$gate_file" > "$tmp"
    printf 'status\tclosed\nresolution\t%s\n' "$resolution" >> "$tmp"
    if ! mv -- "$tmp" "$gate_file"; then
      if ! rm -f -- "$tmp"; then
        die "mission-control.sh resolve-gate: cannot publish gate record; claim retained and staging file remains at $tmp"
      fi
      die 'mission-control.sh resolve-gate: cannot publish gate record; decision claim retained'
    fi
    # A successful report must agree with the committed gate record and the retained claim.
    if ! grep -Fxq "$(printf 'resolution\t%s' "$resolution")" "$claim/decision.tsv" ||
       ! grep -Fxq "$(printf 'resolution\t%s' "$resolution")" "$gate_file"; then
      die 'mission-control.sh resolve-gate: inconsistent gate record; claim retained'
    fi
    printf 'MISSION\tdecision=GATE_RESOLVED\tgate_id=%s\tresolution=%s\n' "$gate" "$resolution"
    ;;

  checkpoint)
    require_active
    project_complete='no'
    ready_work='no'
    recoverable='no'
    gate='none'
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --project-complete) project_complete="${2:-}"; shift 2 ;;
        --ready-work) ready_work="${2:-}"; shift 2 ;;
        --recoverable) recoverable="${2:-}"; shift 2 ;;
        --gate) gate="${2:-}"; shift 2 ;;
        *) die "mission-control.sh checkpoint: unknown argument '$1'" ;;
      esac
    done
    bool "$project_complete"
    bool "$ready_work"
    bool "$recoverable"

    if [ "$project_complete" = yes ]; then
      [ -n "${CLARITY_MISSION_CYCLE:-}" ] ||
        die 'mission-control.sh: mission completion must be requested by a runner-owned work cycle'
      [ "${CLARITY_MISSION_COMPLETION_AUDIT:-0}" != 1 ] ||
        die 'mission-control.sh: completion audit must use confirm-completion, not checkpoint --project-complete yes'
      [[ "$CLARITY_MISSION_CYCLE" =~ ^[0-9]+$ ]] || die 'mission-control.sh: invalid cycle ID'
      put_state completion_requested_by_cycle "$CLARITY_MISSION_CYCLE"
      put_state completion_requested_epoch "$(date +%s)"
      printf 'MISSION\tdecision=COMPLETION_REQUESTED\tid=%s\tcycle=%s\n'         "$(get_state id)" "$CLARITY_MISSION_CYCLE"
      exit 0
    fi

    mode=$(get_state mode)
    deadline=$(get_state deadline_epoch)
    if [ "$mode" != until-complete ] && [ -n "$deadline" ] && [ "$(date +%s)" -ge "$deadline" ]; then
      put_state status deadline-reached
      printf 'MISSION\tdecision=STOP_DEADLINE\tid=%s\n' "$(get_state id)"
      exit 30
    fi

    if [ "$gate" != none ]; then
      [[ "$gate" =~ ^HG-[a-zA-Z0-9-]+$ ]] || die 'mission-control.sh checkpoint: invalid gate ID'
      gate_file="$GATES/$gate.tsv"
      [ -r "$gate_file" ] || die "mission-control.sh checkpoint: unknown gate '$gate'"
      require_gate_for_active_mission "$gate_file"
      gate_status=$(awk -F '\t' '$1 == "status" { print $2; exit }' "$gate_file")
      [ "$gate_status" = open ] || die "mission-control.sh checkpoint: gate '$gate' is not open"
      printf 'MISSION\tdecision=HUMAN_GATE\tgate_id=%s\n' "$gate"
      exit 20
    fi

    if [ "$ready_work" = yes ]; then
      printf 'MISSION\tdecision=CONTINUE\treason=ready-work\n'
      exit 0
    fi

    if [ "$recoverable" = yes ]; then
      printf 'MISSION\tdecision=CONTINUE\treason=recovery\n'
      exit 0
    fi

    put_state status blocked
    printf 'MISSION\tdecision=STOP_BLOCKED\tid=%s\n' "$(get_state id)"
    exit 30
    ;;

  finalize-completion-request)
    [ -r "$STATE" ] || die 'mission-control.sh finalize-completion-request: no mission state'
    require_cycle_mission
    require_runner_finalize
    [ "$(get_state status)" = active ] ||
      die "mission-control.sh finalize-completion-request: mission is not active (status=$(get_state status))"

    cycle=''
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --cycle) cycle="${2:-}"; shift 2 ;;
        *) die "mission-control.sh finalize-completion-request: unknown argument '$1'" ;;
      esac
    done
    [ -n "$cycle" ] || die 'mission-control.sh finalize-completion-request: --cycle is required'
    requested_cycle=$(get_state completion_requested_by_cycle 2>/dev/null || true)
    [ "$requested_cycle" = "$cycle" ] ||
      die "mission-control.sh finalize-completion-request: completion request belongs to cycle ${requested_cycle:-none}, not $cycle"
    put_state status completion-pending
    put_state completion_request_finalized_by_cycle "$cycle"
    printf 'MISSION\tdecision=COMPLETION_PENDING\tid=%s\tcycle=%s\n' "$(get_state id)" "$cycle"
    ;;

  discard-completion-request)
    [ -r "$STATE" ] || die 'mission-control.sh discard-completion-request: no mission state'
    require_cycle_mission
    require_runner_finalize
    cycle=''
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --cycle) cycle="${2:-}"; shift 2 ;;
        *) die "mission-control.sh discard-completion-request: unknown argument '$1'" ;;
      esac
    done
    [ -n "$cycle" ] || die 'mission-control.sh discard-completion-request: --cycle is required'
    requested_cycle=$(get_state completion_requested_by_cycle 2>/dev/null || true)
    if [ "$requested_cycle" = "$cycle" ]; then
      drop_state completion_requested_by_cycle
      drop_state completion_requested_epoch
      drop_state completion_request_finalized_by_cycle
    fi
    printf 'MISSION\tdecision=COMPLETION_REQUEST_DISCARDED\tid=%s\tcycle=%s\n' "$(get_state id)" "$cycle"
    ;;

  confirm-completion)
    [ -r "$STATE" ] || die 'mission-control.sh confirm-completion: no mission state'
    require_cycle_mission
    [ "$(get_state status)" = completion-pending ] ||
      die "mission-control.sh confirm-completion: mission is not completion-pending (status=$(get_state status))"
    [ "${CLARITY_MISSION_COMPLETION_AUDIT:-0}" = 1 ] ||
      die 'mission-control.sh confirm-completion: only a runner-owned completion audit may confirm completion'

    result=''
    reason=''
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --result) result="${2:-}"; shift 2 ;;
        --reason) reason="${2:-}"; shift 2 ;;
        *) die "mission-control.sh confirm-completion: unknown argument '$1'" ;;
      esac
    done
    case "$result" in complete|continue) ;; *)
      die 'mission-control.sh confirm-completion: --result must be complete or continue' ;;
    esac

    [[ "${CLARITY_MISSION_CYCLE:-}" =~ ^[0-9]+$ ]] || die 'mission-control.sh: invalid audit cycle ID'
    mkdir -p -- "$STATE_ROOT"
    printf '%s\n' "$reason" > "$STATE_ROOT/completion-audit-reason.txt"
    put_state completion_audit_result "$result"
    put_state completion_audited_epoch "$(date +%s)"
    put_state completion_audited_by_cycle "${CLARITY_MISSION_CYCLE:-audit}"
    printf 'MISSION\tdecision=AUDIT_RECORDED\tid=%s\tresult=%s\tcycle=%s\n'       "$(get_state id)" "$result" "${CLARITY_MISSION_CYCLE:-audit}"
    ;;

  finalize-completion-audit)
    [ -r "$STATE" ] || die 'mission-control.sh finalize-completion-audit: no mission state'
    require_cycle_mission
    require_runner_finalize
    [ "$(get_state status)" = completion-pending ] ||
      die "mission-control.sh finalize-completion-audit: mission is not completion-pending (status=$(get_state status))"

    cycle=''
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --cycle) cycle="${2:-}"; shift 2 ;;
        *) die "mission-control.sh finalize-completion-audit: unknown argument '$1'" ;;
      esac
    done
    [ -n "$cycle" ] || die 'mission-control.sh finalize-completion-audit: --cycle is required'

    audited_cycle=$(get_state completion_audited_by_cycle)
    [ "$audited_cycle" = "$cycle" ] ||
      die "mission-control.sh finalize-completion-audit: recorded audit belongs to cycle $audited_cycle, not $cycle"
    result=$(get_state completion_audit_result)
    case "$result" in
      complete)
        put_state status completed
        printf 'MISSION\tdecision=COMPLETE_CONFIRMED\tid=%s\tcycle=%s\n' "$(get_state id)" "$cycle"
        ;;
      continue)
        put_state status active
        drop_state completion_requested_by_cycle
        drop_state completion_requested_epoch
        drop_state completion_request_finalized_by_cycle
        drop_state completion_audit_result
        drop_state completion_audited_epoch
        drop_state completion_audited_by_cycle
        printf 'MISSION\tdecision=CONTINUE_AFTER_AUDIT\tid=%s\tcycle=%s\n' "$(get_state id)" "$cycle"
        ;;
      *)
        die "mission-control.sh finalize-completion-audit: invalid recorded result '$result'"
        ;;
    esac
    ;;

  *)
    die "mission-control.sh: unknown command '$command'"
    ;;
esac
