#!/usr/bin/env bash
# Thin entry point from a separately trusted Clarity distribution or maintainer checkout.
# Never discover executable helpers in the consumer repository.
set -euo pipefail
die() { printf 'CLARITY BLOCKED: %s\n' "$*" >&2; exit 2; }
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
tool_root=$(CDPATH='' cd -- "$here/../.." && pwd -P)
runtime="$tool_root/skills/framework-update/scripts"
usage() {
  cat <<'HELP'
Clarity Framework CLI (experimental; optional)

Inspect a project (from its Git root):
  clarity next [--intent setup|update|diagnose|restore]
                                         Advisory user-journey entry and next action
  clarity context --starter NAME --profiles LIST
                                         Experimental read-only task context preview
  clarity context --suggest --task LIST  Advisory selection from committed root evidence and task boundaries
  clarity status                         Recorded project state; no trust inference
  clarity doctor                         Advisory local health report
  clarity resume [--remote NAME --ref refs/heads/BRANCH [--observe-remote]] [--evidence FILE]
                                         Read-only continuity observations
  clarity verify --source REPO           Authenticate and verify recorded skill payload

Explicit recovery and experimental placement:
  clarity restore --source REPO          Restore missing local skill copies
  clarity placement --source REPO --local-only-skills LIST [--apply]
                                         Preview or stage same-release placement
  clarity update --base-source REPO --target-source REPO --destination ABSENT_DIR
                                         Prepare isolated cross-release candidate
  clarity source NEW_REPO_DIR TAG        Prepare authenticated release source/cache

Framework maintainers only:
  clarity sync --remote NAME --branch NAME
                                         Explicit maintainer fast-forward synchronization
  clarity verify --framework [--evidence NEW_FILE]
                                         Framework maintainer deterministic suite

New project? Use authenticated clarity-bootstrap.
Existing project upgrade? Use authenticated framework-update; CLI update only prepares a candidate.
Source and evidence paths are absolute or relative to the project root (source command: current directory).
No automatic commit, push, release, approval, trust enrollment or live-client acceptance.
Use trusted owner release pins and CLARITY_VERIFY_RELEASE for consumer verification.
HELP
}
cmd=${1:-help}
[ "$#" -eq 0 ] || shift
no_args() { [ "$#" -eq 0 ] || die 'unexpected arguments'; }
case "$cmd" in
  help|-h|--help) no_args "$@"; usage; exit 0 ;;
  source) exec sh "$here/prepare-release-source.sh" "$@" ;;
  next) exec bash "$here/journey-preflight.sh" "$@" ;;
  context)
    if [ "$#" -eq 3 ] && [ "$1" = --suggest ] && [ "$2" = --task ]; then
      exec bash "$here/select-context.sh" --task "$3"
    fi
    [ "$#" -eq 4 ] && [ "$1" = --starter ] && [ "$3" = --profiles ] ||
      die 'context requires --starter NAME --profiles LIST'
    exec bash "$here/render-starters.sh" --preview "$2" --profiles "$4" ;;
  init) die 'use authenticated clarity-bootstrap; CLI does not automate project initialization' ;;
  status|doctor|verify|restore|placement|update|sync|resume) ;;
  *) die "unknown command: $cmd (use help)" ;;
esac
root=$(git rev-parse --show-toplevel 2>/dev/null) || die 'run inside a Git repository'
root=$(CDPATH='' cd -- "$root" && pwd -P)
case "$cmd" in
  restore|placement|update)
    [ "$root" = "$(pwd -P)" ] || die 'select the owning Git root before a runtime change' ;;
esac
cd -- "$root"
maintainer=no
[ "$root" != "$tool_root" ] || maintainer=yes
case "$cmd" in
  resume) exec bash "$here/continuity.sh" "$@" ;;
  sync)
    [ "$maintainer" = yes ] || die 'sync is maintainer-only; use the consumer project synchronization contract'
    exec bash "$here/sync-local.sh" "$@" ;;
  verify)
    if [ "${1:-}" = --framework ]; then
      shift
      [ "$maintainer" = yes ] || die '--framework requires the trusted maintainer checkout'
      exec bash "$here/verify-local.sh" "$@"
    fi
    [ "$maintainer" = no ] || die 'use verify --framework in the maintainer checkout'
    [ "$#" -eq 2 ] && [ "$1" = --source ] || die 'verify requires --source REPO'
    exec bash "$runtime/runtime-placement.sh" --source "$2" --verify ;;
  restore)
    [ "$maintainer" = no ] || die 'consumer command'
    [ "$#" -eq 2 ] && [ "$1" = --source ] || die 'restore requires --source REPO'
    exec bash "$runtime/runtime-placement.sh" --source "$2" --restore ;;
  placement)
    [ "$maintainer" = no ] || die 'consumer command'
    # Do not let a placement invocation silently select restoration or verification.
    for arg in "$@"; do case "$arg" in --restore|--verify) die 'use the explicit command' ;; esac; done
    exec bash "$runtime/runtime-placement.sh" "$@" ;;
  update)
    [ "$maintainer" = no ] || die 'consumer command'
    exec bash "$runtime/runtime-upgrade.sh" "$@" ;;
esac
no_args "$@"
export GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
# Read-only status, not proof of installation or authorization. Output fixed keys and validated
# values only; never print origin URLs, credentials, raw configuration or arbitrary document text.
status=$(git -c core.fsmonitor=false status --porcelain --untracked-files=normal) || die 'cannot inspect worktree'
if [ -z "$status" ]; then dirty=clean; else dirty=dirty; fi
revision=$(git rev-parse --verify HEAD 2>/dev/null || printf unborn)
printf 'revision=%s\nworktree=%s\n' "$revision" "$dirty"
if [ "$maintainer" = yes ]; then
  printf 'kind=maintainer\nrelease_state=development-checkout\n'
else
  printf 'kind=consumer\n'
  ctx=docs/00-ai-context.md
  [ ! -L docs ] || die 'non-regular AI Context parent'
  if [ ! -e "$ctx" ] && [ ! -L "$ctx" ]; then
    printf 'profile=unknown\nrecord_state=missing\n'
    [ "$cmd" != doctor ] || printf 'NOTE: no canonical AI Context; use authenticated bootstrap or resolve document mapping\n'
    exit 0
  fi
  [ -f "$ctx" ] && [ ! -L "$ctx" ] && [ ! -L docs ] || die 'non-regular AI Context'
  metadata="$runtime/metadata.sh"
  managed=$(bash "$metadata" inventory "$ctx" skills yes) || exit 2
  local_only=$(bash "$metadata" inventory "$ctx" local-only-skills no) || exit 2
  if [ -n "$local_only" ]; then
    IFS=',' read -r -a names_array <<< "$local_only"
    for name in "${names_array[@]}"; do
      case ",$managed," in *",$name,"*) ;; *) die 'local-only name outside managed inventory' ;; esac
    done
  fi
  if [ -z "$managed" ]; then profile=none
  elif [ -z "$local_only" ]; then profile=embedded
  elif [ "$(printf '%s\n' "$managed" | tr ',' '\n' | sort)" = "$(printf '%s\n' "$local_only" | tr ',' '\n' | sort)" ]; then profile=external
  else profile=hybrid; fi
  version=$(bash "$metadata" version "$ctx") || exit 2
  provenance=$(bash "$metadata" provenance "$ctx") || exit 2
  printf 'version=%s\nprofile=%s\nmanaged=%s\nlocal_only=%s\nprovenance=%s\n' \
    "$version" "$profile" "${managed:-none}" "${local_only:-none}" "$provenance"
fi
if [ "$cmd" = doctor ]; then
  printf '%s\n' 'DIAGNOSTICS: advisory only; pair comparison does not authenticate release'
  exec sh "$tool_root/skills/plan-driven-build/project-health.sh"
fi
