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
  clarity next                           Advisory user-journey entry and next action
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
  next) no_args "$@"; exec bash "$here/journey-preflight.sh" ;;
  init) die 'use authenticated clarity-bootstrap; CLI does not automate project initialization' ;;
  status|doctor|verify|restore|placement|update|sync|resume) ;;
  *) die "unknown command: $cmd (use help)" ;;
esac
root=$(git rev-parse --show-toplevel 2>/dev/null) || die 'run inside a Git repository'
root=$(CDPATH='' cd -- "$root" && pwd -P)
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
  field() {
    local name=$1 required=$2 count
    count=$(awk -v prefix="$name:" 'index($0,prefix)==1 {n++} END {print n+0}' "$ctx")
    [ "$count" -le 1 ] || die "ambiguous $name"
    [ "$required" = no ] || [ "$count" -eq 1 ] || die "missing $name"
    sed -n "s/^$name:[[:blank:]]*//p" "$ctx" | sed -E 's/[[:blank:]]*,[[:blank:]]*/,/g; s/[[:blank:]]*$//'
  }
  csv() {
    case "$1" in ''|none) printf ''; return ;; esac
    [[ "$1" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]] || die 'invalid inventory'
    [ -z "$(printf '%s\n' "$1" | tr ',' '\n' | sort | uniq -d)" ] || die 'duplicate inventory entry'
    printf '%s' "$1"
  }
  names=$(field skills yes) || exit 2
  managed=$(csv "$names") || exit 2
  names=$(field local-only-skills no) || exit 2
  local_only=$(csv "$names") || exit 2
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
  count=$(grep -cF '| **Framework version** |' "$ctx" || true)
  [ "$count" -eq 1 ] || die 'missing or ambiguous framework version'
  version=$(sed -nE 's/^\| \*\*Framework version\*\* \| Clarity Framework (v[0-9]+\.[0-9]+\.[0-9]+) \|$/\1/p' "$ctx")
  [ -n "$version" ] || die 'invalid recorded version'
  source_count=$(grep -cF '| **Framework source** |' "$ctx" || true)
  [ "$source_count" -le 1 ] || die 'ambiguous framework source'
  provenance=missing
  if [ "$source_count" -eq 1 ]; then
    if grep -Eq '^\| \*\*Framework source\*\* \| tag=v[0-9]+\.[0-9]+\.[0-9]+; tag-object=[0-9a-f]{40}; commit=[0-9a-f]{40}; signer=[0-9A-F]{40} \|$' "$ctx"; then
      source_tag=$(sed -nE 's/^\| \*\*Framework source\*\* \| tag=(v[0-9]+\.[0-9]+\.[0-9]+);.*/\1/p' "$ctx")
      [ "$source_tag" = "$version" ] || die 'recorded tag and version differ'
      provenance=recorded-not-authenticated
    else provenance=legacy-or-unfilled; fi
  fi
  printf 'version=%s\nprofile=%s\nmanaged=%s\nlocal_only=%s\nprovenance=%s\n' \
    "$version" "$profile" "${managed:-none}" "${local_only:-none}" "$provenance"
fi
if [ "$cmd" = doctor ]; then
  printf '%s\n' 'DIAGNOSTICS: advisory only; pair comparison does not authenticate release'
  exec sh "$tool_root/skills/plan-driven-build/project-health.sh"
fi
