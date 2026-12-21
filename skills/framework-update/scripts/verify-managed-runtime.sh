#!/usr/bin/env bash

# Verify that Clarity-managed runtime skills were copied exactly from the pinned target release.
# For plan-driven-build and project-driver, also verify the required payload and optionally run the
# installed runtime's smoke tests.
#
# Read-only by default, so it also serves as a standalone check between updates: point --target-root
# at a checkout of the release the project records and run it with --smoke no in a project gate to
# catch an edited or half-copied managed skill before the next update does.
# Experimental local-only materialization is explicit, never replaces an existing directory,
# and must be run only against a separately authenticated source checkout with an exclusive writer.

set -euo pipefail

die() { printf '%s\n' "$1" >&2; exit 2; }

TARGET_ROOT=''
MANAGED_SKILLS=''
SMOKE=yes
LOCAL_ONLY_SKILLS=''
MATERIALIZE=no

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target-root) TARGET_ROOT="${2:-}"; shift 2 ;;
    --managed-skills) MANAGED_SKILLS="${2:-}"; shift 2 ;;
    --smoke) SMOKE="${2:-}"; shift 2 ;;
    --local-only-skills) LOCAL_ONLY_SKILLS="${2:-}"; shift 2 ;;
    --materialize-missing-local) MATERIALIZE="${2:-}"; shift 2 ;;
    *) die "verify-managed-runtime.sh: unknown argument '$1'" ;;
  esac
done

[ -n "$TARGET_ROOT" ] || die 'verify-managed-runtime.sh: --target-root is required'
[ -d "$TARGET_ROOT/skills" ] || die "verify-managed-runtime.sh: target skills directory missing: $TARGET_ROOT/skills"
TARGET_ROOT=$(CDPATH='' cd -- "$TARGET_ROOT" && pwd)
SELF=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)/$(basename -- "$0")
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) ||
  die 'verify-managed-runtime.sh: run from the project Git repository'
cd -- "$ROOT"
case "$SMOKE" in yes|no) ;; *) die 'verify-managed-runtime.sh: --smoke must be yes or no' ;; esac
case "$MATERIALIZE" in yes|no) ;; *) die 'verify-managed-runtime.sh: --materialize-missing-local must be yes or no' ;; esac

declare -a SKILLS=() LOCAL_ONLY=() MISSING=()
valid_csv() { [[ "$1" =~ ^[a-z0-9][a-z0-9-]*(,[a-z0-9][a-z0-9-]*)*$ ]]; }
if [ -n "$MANAGED_SKILLS" ]; then
  valid_csv "$MANAGED_SKILLS" || die 'verify-managed-runtime.sh: invalid managed skills list'
  IFS=',' read -r -a SKILLS <<< "$MANAGED_SKILLS"
fi
if [ -n "$LOCAL_ONLY_SKILLS" ]; then
  valid_csv "$LOCAL_ONLY_SKILLS" || die 'verify-managed-runtime.sh: invalid local-only skills list'
  IFS=',' read -r -a LOCAL_ONLY <<< "$LOCAL_ONLY_SKILLS"
fi

has_skill() {
  local wanted=$1 skill
  for skill in ${SKILLS[@]+"${SKILLS[@]}"}; do
    [ "$skill" = "$wanted" ] && return 0
  done
  return 1
}

is_local_only() {
  local wanted=$1 name
  for name in ${LOCAL_ONLY[@]+"${LOCAL_ONLY[@]}"}; do
    [ "$name" = "$wanted" ] && return 0
  done
  return 1
}
seen=','
for skill in ${SKILLS[@]+"${SKILLS[@]}"}; do
  case "$seen" in *",$skill,"*) die "RUNTIME-VERIFY: duplicate managed skill $skill" ;; esac
  seen="$seen$skill,"
done
seen=','
for skill in ${LOCAL_ONLY[@]+"${LOCAL_ONLY[@]}"}; do
  has_skill "$skill" || die "RUNTIME-VERIFY: local-only skill not declared managed: $skill"
  case "$seen" in *",$skill,"*) die "RUNTIME-VERIFY: duplicate local-only skill $skill" ;; esac
  seen="$seen$skill,"
done
# Check NUL-delimited traversal results before using them on all supported Bash versions.
umask 077
scratch=$(mktemp -d)
manifest="$scratch/files"
staging=''
cleanup() {
  [ -z "$staging" ] || rm -rf -- "$staging"
  rm -rf -- "$scratch"
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
list_payload() {
  find "$1" -type f -print0 > "$manifest" || die "RUNTIME-VERIFY: cannot enumerate payload: $1"
}
ignored() {
  local rc=0
  git check-ignore -q --no-index -- "$1" || rc=$?
  case "$rc" in 0) return 0 ;; 1) return 1 ;;
    *) die "RUNTIME-VERIFY: cannot determine Git ignore status: $1" ;;
  esac
}
check_regular_tree() {
  local dir=$1 special
  special=$(find "$dir" ! -type f ! -type d -print) || die "RUNTIME-VERIFY: cannot inspect $dir"
  [ -z "$special" ] || die "RUNTIME-VERIFY: non-regular payload in $dir"
}
check_payload_modes() {
  local source=$1 installed=$2 target_file rel installed_file
  list_payload "$source"
  while IFS= read -r -d '' target_file; do
    rel=${target_file#"$source/"}
    installed_file="$installed/$rel"
    if [ -x "$target_file" ]; then
      [ -x "$installed_file" ] || die "RUNTIME-VERIFY: executable bit lost: $installed_file"
    else
      [ ! -x "$installed_file" ] || die "RUNTIME-VERIFY: unexpected executable bit: $installed_file"
    fi
  done < "$manifest"
}
# Experimental local-only materialization: preflight every declared path before copying anything.
# The caller must supply a separately authenticated source checkout. Never infer ownership from
# ignore rules or delete/overwrite existing files. Verification remains read-only by default.
for skill in ${SKILLS[@]+"${SKILLS[@]}"}; do
  source="$TARGET_ROOT/skills/$skill"
  [ -d "$source" ] && [ ! -L "$source" ] && [ ! -L "$TARGET_ROOT/skills" ] ||
    die "RUNTIME-VERIFY: managed skill '$skill' is missing or not a regular directory"
  check_regular_tree "$source"
  [ -f "$source/SKILL.md" ] || die "RUNTIME-VERIFY: target skill missing SKILL.md: $skill"
  # A release whose updater declares the shared metadata reader must actually include it.
  # Older authenticated payloads remain valid without a helper they never declared.
  if [ "$skill" = framework-update ] && grep -Fq 'scripts/metadata.sh' "$source/SKILL.md"; then
    [ -f "$source/scripts/metadata.sh" ] && [ -x "$source/scripts/metadata.sh" ] ||
      die 'RUNTIME-VERIFY: declared metadata reader missing or non-executable'
  fi
  list_payload "$source"

  for runtime_root in .agents/skills .claude/skills; do
    installed="$runtime_root/$skill"
    parent=${runtime_root%/*}
    for path in "$parent" "$runtime_root" "$installed"; do
      [ ! -L "$path" ] || die "RUNTIME-VERIFY: symlink in runtime path: $path"
      [ ! -e "$path" ] || [ -d "$path" ] || die "RUNTIME-VERIFY: non-directory runtime path: $path"
    done
    if is_local_only "$skill"; then
      tracked=$(git ls-files -- "$installed") || die 'RUNTIME-VERIFY: cannot inspect index'
      [ -z "$tracked" ] || die "RUNTIME-VERIFY: local-only skill tracked in index: $installed"
      if git rev-parse --verify HEAD >/dev/null 2>&1; then
        committed=$(git ls-tree -r --name-only HEAD -- "$installed") || die 'RUNTIME-VERIFY: cannot inspect HEAD'
        [ -z "$committed" ] || die "RUNTIME-VERIFY: local-only skill tracked in HEAD: $installed"
      fi
      ignored "$installed/" || die "RUNTIME-VERIFY: local-only directory not ignored: $installed"
      while IFS= read -r -d '' target_file; do
        rel=${target_file#"$TARGET_ROOT/skills/$skill/"}
        ignored "$installed/$rel" ||
          die "RUNTIME-VERIFY: local-only file not ignored: $installed/$rel"
      done < "$manifest"
      if [ ! -d "$installed" ] && [ "$MATERIALIZE" = yes ]; then
        MISSING+=("$installed")
        continue
      fi
    fi
    [ -d "$installed" ] || die "RUNTIME-VERIFY: missing installed skill: $installed"
    check_regular_tree "$installed"
    if ! diff -qr -x .DS_Store "$source" "$installed" >/dev/null; then
      printf 'RUNTIME-VERIFY: installed %s differs from target release at %s\n' "$skill" "$installed" >&2
      diff -qr -x .DS_Store "$TARGET_ROOT/skills/$skill" "$installed" >&2 || true
      if find "$installed" -type f -name '* [0-9]*' 2>/dev/null | grep -E ' [0-9]+(\.[^/ ]+)*$' >/dev/null; then
        printf '%s\n' 'RUNTIME-VERIFY: hint: a file name ending in a space and a number may be a sync-conflict copy. Compare and preserve unique content before owner-authorized cleanup.' >&2
      fi
      exit 2
    fi

    check_payload_modes "$source" "$installed"
    while IFS= read -r -d '' target_file; do
      rel=${target_file#"$TARGET_ROOT/skills/$skill/"}
      installed_file="$installed/$rel"
      if ! is_local_only "$skill" && ignored "$installed_file"; then
        die "RUNTIME-VERIFY: managed runtime file is ignored by Git: $installed_file"
      fi
    done < "$manifest"
  done
done

if [ "${MISSING[0]+set}" = set ]; then
  for installed in "${MISSING[@]}"; do
    skill=${installed##*/}
    parent=${installed%/*}
    mkdir -p -- "$parent"
    # Exclusive project writer is required. Stage a whole copy on the same filesystem;
    # copy failures and ordinary interruptions never expose a partial installed skill.
    staging=$(mktemp -d "$parent/.clarity-stage.$skill.XXXXXXXX") || die 'RUNTIME-MATERIALIZE: cannot stage copy'
    cp -pR "$TARGET_ROOT/skills/$skill/." "$staging/" || die 'RUNTIME-MATERIALIZE: copy failed before installation'
    check_regular_tree "$staging"
    diff -qr "$TARGET_ROOT/skills/$skill" "$staging" >/dev/null ||
      die 'RUNTIME-MATERIALIZE: staged copy differs from source'
    check_payload_modes "$TARGET_ROOT/skills/$skill" "$staging"
    [ ! -e "$installed" ] && [ ! -L "$installed" ] ||
      die "RUNTIME-VERIFY: destination appeared during materialization: $installed"
    mv -- "$staging" "$installed" || die 'RUNTIME-MATERIALIZE: cannot publish staged directory'
    staging=''
    printf 'RUNTIME-MATERIALIZE: created %s\n' "$installed"
  done
  cleanup
  trap - EXIT HUP INT TERM
  # Repeat the complete read-only verification against the installed copies.
  exec bash "$SELF" --target-root "$TARGET_ROOT" --managed-skills "$MANAGED_SKILLS" \
    --local-only-skills "$LOCAL_ONLY_SKILLS" --smoke "$SMOKE"
fi

if has_skill plan-driven-build; then
  required_plan_driver=(
    SKILL.md
    reference.md
    setup.md
    plan-template.md
    journal-template.md
    dispatch.sh
    background-supervisor.sh
    dispatch-health.sh
    dispatch-tail.sh
    context-pack.sh
    evidence.sh
    project-health.sh
    usage.awk
    prompts/1-plan.txt
    prompts/2-review.txt
    prompts/3-revise.txt
    prompts/4-build.txt
    prompts/5-verification.txt
    tests/dispatch-test.sh
    tests/context-pack-test.sh
    tests/tools-test.sh
  )
  for rel in "${required_plan_driver[@]}"; do
    for runtime_root in .agents/skills .claude/skills; do
      [ -f "$runtime_root/plan-driven-build/$rel" ] ||
        die "RUNTIME-VERIFY: plan-driven-build payload missing: $runtime_root/plan-driven-build/$rel"
    done
  done
  # dispatch.sh is invoked by path, so a copy that lost its mode fails at the first dispatch.
  for runtime_root in .agents/skills .claude/skills; do
    [ -x "$runtime_root/plan-driven-build/dispatch.sh" ] ||
      die "RUNTIME-VERIFY: not executable: $runtime_root/plan-driven-build/dispatch.sh (copy with cp -R, or chmod +x)"
  done

  if [ "$SMOKE" = yes ]; then
    sh .agents/skills/plan-driven-build/tests/dispatch-test.sh
    sh .agents/skills/plan-driven-build/tests/context-pack-test.sh
    sh .agents/skills/plan-driven-build/tests/tools-test.sh
  fi
fi

if has_skill project-driver; then
  required_project_driver=(
    SKILL.md
    scripts/authority.sh
    scripts/select-workflow.sh
    scripts/mission-control.sh
    scripts/mission-runner.sh
    prompts/mission-cycle.txt
    prompts/mission-completion-audit.txt
    tests/authority-test.sh
    tests/select-workflow-test.sh
    tests/mission-control-test.sh
    tests/mission-runner-test.sh
  )
  for rel in "${required_project_driver[@]}"; do
    for runtime_root in .agents/skills .claude/skills; do
      [ -f "$runtime_root/project-driver/$rel" ] ||
        die "RUNTIME-VERIFY: project-driver payload missing: $runtime_root/project-driver/$rel"
    done
  done

  if [ "$SMOKE" = yes ]; then
    bash .agents/skills/project-driver/tests/authority-test.sh
    sh .agents/skills/project-driver/tests/select-workflow-test.sh
    bash .agents/skills/project-driver/tests/mission-control-test.sh
    bash .agents/skills/project-driver/tests/mission-runner-test.sh
  fi
fi

[ -z "$LOCAL_ONLY_SKILLS" ] || printf 'RUNTIME-VERIFY: local_only_skills=%s\n' "$LOCAL_ONLY_SKILLS"
printf 'RUNTIME-VERIFY: ok managed_skills=%s smoke=%s\n' "${MANAGED_SKILLS:-none}" "$SMOKE"
