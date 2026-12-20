#!/usr/bin/env bash
# Experimental, non-publishing cross-release upgrade preparation.
# Both release pin sets are supplied by the owner through a trusted environment.
# Only version-compatible active templates, unchanged managed names and recorded placement
# are handled automatically. The source project is never modified.
set -euo pipefail
umask 077
die() { printf 'UPGRADE BLOCKED: %s\n' "$*" >&2; exit 2; }
base_repo='' target_repo='' destination=''
while [ "$#" -gt 0 ]; do
  [ "$#" -ge 2 ] || die "missing argument for $1"
  case "$1" in
    --base-source) base_repo=$2 ;;
    --target-source) target_repo=$2 ;;
    --destination) destination=$2 ;;
    *) die "unknown argument $1" ;;
  esac
  shift 2
done
[ -d "$base_repo" ] && [ -d "$target_repo" ] || die 'two release Git repositories required'
case "$destination" in /*) ;; *) die 'absolute new destination required' ;; esac
base_repo=$(CDPATH='' cd -- "$base_repo" && pwd -P)
target_repo=$(CDPATH='' cd -- "$target_repo" && pwd -P)
parent=$(CDPATH='' cd -- "$(dirname -- "$destination")" && pwd -P) || die 'destination parent missing'
destination="$parent/$(basename -- "$destination")"
[ ! -e "$destination" ] && [ ! -L "$destination" ] || die 'destination must not exist'
root=$(git rev-parse --show-toplevel) || die 'run from a consumer Git repository'
root=$(CDPATH='' cd -- "$root" && pwd -P)
case "$destination/" in "$root/"*|"$base_repo/"*|"$target_repo/"*) die 'destination must be outside source repositories' ;; esac
[ -z "${GIT_INDEX_FILE:-}" ] && [ -z "${GIT_DIR:-}" ] && [ -z "${GIT_WORK_TREE:-}" ] ||
  die 'custom Git environment unsupported'
tools=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
auth=${CLARITY_VERIFY_RELEASE:-}
case "$auth" in /*) ;; *) die 'absolute trusted CLARITY_VERIFY_RELEASE required' ;; esac
[ -r "$auth" ] || die 'trusted verifier missing'
base_tag=${CLARITY_RELEASE_TAG:-}
target_tag=${CLARITY_TARGET_TAG:-}
target_oid=${CLARITY_TARGET_OBJECT:-}
target_signer=${CLARITY_TARGET_SIGNER:-}
export GIT_NO_REPLACE_OBJECTS=1
base_commit=$(sh "$auth" "$base_repo" "$base_tag") || die 'base authentication failed'
target_commit=$(CLARITY_RELEASE_OBJECT="$target_oid" CLARITY_RELEASE_SIGNER="$target_signer" \
  sh "$auth" "$target_repo" "$target_tag") || die 'target authentication failed'
# Strict forward release only. Compare decimal components without machine-integer overflow.
awk -v old="$base_tag" -v new="$target_tag" 'BEGIN {
  sub(/^v/,"",old); sub(/^v/,"",new); split(old,a,"."); split(new,b,".")
  for(i=1;i<=3;i++) {
    sub(/^0+/,"",a[i]); sub(/^0+/,"",b[i])
    if(length(a[i])!=length(b[i])) exit !(length(b[i])>length(a[i]))
    if("x"a[i]!="x"b[i]) exit !("x"b[i]>"x"a[i])
  }
  exit 1
}' || die 'target must be a newer stable release'
cd -- "$root"
ctx=docs/00-ai-context.md
status=$(git status --porcelain --untracked-files=all) || die 'cannot inspect consumer status'
[ -z "$status" ] || die 'clean consumer checkout required'
head=$(git rev-parse --verify HEAD) || die 'committed project baseline required'
# Reuse same-release placement preview for recorded provenance, full base payload,
# index/HEAD ownership and existing ignore rules. It does not write project files.
metadata="$tools/metadata.sh"
local_only=$(bash "$metadata" inventory "$ctx" local-only-skills no) || exit 2
managed=$(bash "$metadata" inventory "$ctx" skills yes) || exit 2
if [ -n "$managed" ]; then
  bash "$tools/runtime-placement.sh" --source "$base_repo" --local-only-skills "${local_only:-none}" ||
    die 'current recorded runtime not verified'
elif [ -n "$local_only" ]; then
  die 'local-only skills require a managed skill inventory'
fi
starter=$(bash "$metadata" field "$ctx" agents-starter yes) || exit 2
[[ "$starter" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die 'invalid starter'
case "$local_only" in none) local_only='' ;; esac
contains() { case ",$1," in *",$2,"*) return 0 ;; *) return 1 ;; esac; }
lab=$(mktemp -d)
cleanup() { rm -rf -- "$lab"; }
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
mkdir "$lab/base" "$lab/target"
# Only signed object bytes, never mutable source checkout files.
git -C "$base_repo" archive "$base_commit" -- skills agents templates | tar -x -C "$lab/base" ||
  die 'cannot extract base release'
git -C "$target_repo" archive "$target_commit" -- skills agents templates | tar -x -C "$lab/target" ||
  die 'cannot extract target release'
for source in "$lab/base" "$lab/target"; do
  special=$(find "$source" ! -type f ! -type d -print) || die 'cannot inspect signed payload'
  [ -z "$special" ] || die 'non-regular signed payload unsupported'
done
if [ "$starter" != none ]; then
  [ -f AGENTS.md ] && [ ! -L AGENTS.md ] && [ -f "$lab/target/agents/$starter.md" ] ||
    die 'starter missing or renamed'
  cmp -s AGENTS.md "$lab/base/agents/$starter.md" || die 'project starter differs from base'
  git show HEAD:AGENTS.md | cmp -s - AGENTS.md || die 'starter differs from HEAD'
fi
if [ "$starter" != none ]; then
  [ -f CLAUDE.md ] && [ ! -L CLAUDE.md ] &&
    printf '@AGENTS.md\n' | cmp -s - CLAUDE.md || die 'CLAUDE.md requires reconciliation'
  git show HEAD:CLAUDE.md | cmp -s - CLAUDE.md || die 'CLAUDE.md differs from HEAD'
fi
IFS=',' read -r -a skills <<< "$managed"
for name in "${skills[@]}"; do
  [ -f "$lab/target/skills/$name/SKILL.md" ] || die "managed name missing or renamed: $name"
done
# Conservative compatibility check. Active document structure must be identical except
# framework version markers; do not infer mappings or discard project-authored content.
normalize_template() {
  # Only the standard header and footer markers are normalized, never narrative text.
  sed -E '/^\| \*\*Framework version\*\* \| Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+ \|$/s/Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+/Clarity Framework VERSION/
    /^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+[[:space:]]/s/^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+/*Clarity Framework VERSION/' "$1"
}
[ -d docs ] && [ ! -L docs ] || die 'regular docs directory required'
docs_to_stamp=()
for file in docs/*.md; do
  [ -e "$file" ] || continue
  [ -f "$file" ] && [ ! -L "$file" ] || die "non-regular active document: $file"
  name=${file##*/}
  case "$name" in
    [0-9][0-9]-*.md)
      [ -f "$lab/base/templates/$name" ] && [ -f "$lab/target/templates/$name" ] ||
        die "DOCS_REVIEW_REQUIRED: unmapped or missing template $name"
      normalize_template "$lab/base/templates/$name" > "$lab/base.normal"
      normalize_template "$lab/target/templates/$name" > "$lab/target.normal"
      cmp -s "$lab/base.normal" "$lab/target.normal" ||
        die "DOCS_REVIEW_REQUIRED: template changed: $name"
      git show "HEAD:$file" | cmp -s - "$file" || die "active document differs from HEAD: $file"
      docs_to_stamp+=("$file")
      ;;
    *)
      # Ambiguous active version-bearing documents need the ordinary mapping procedure.
      if grep -Eq 'Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+' "$file"; then
        die "DOCS_REVIEW_REQUIRED: unmapped version-bearing document $file"
      fi
      ;;
  esac
done
[ "${docs_to_stamp[0]+set}" = set ] || die 'no active document inventory'
status=$(git status --porcelain --untracked-files=all) || die 'cannot recheck consumer status'
[ "$(git rev-parse HEAD)" = "$head" ] && [ -z "$status" ] ||
  die 'consumer changed during preparation'
# No clone remote, no persistent worktree registration and no automatic commit.
# Keep any created candidate on failure for explicit inspection, never recursively delete it.
mkdir -- "$destination" || die 'cannot create candidate directory'
git init -q --template='' "$destination"
git -C "$destination" -c core.hooksPath=/dev/null fetch --quiet --no-tags --no-recurse-submodules "$root" "$head"
git -C "$destination" -c core.hooksPath=/dev/null checkout -q --detach "$head"
[ "$(git -C "$destination" rev-parse HEAD)" = "$head" ] || die 'candidate baseline mismatch'
(
  cd -- "$destination"
  stage=()
  for name in "${skills[@]}"; do
    for runtime in .agents/skills .claude/skills; do
      path="$runtime/$name"
      if contains "$local_only" "$name"; then
        [ ! -e "$path" ] && [ ! -L "$path" ] || die "unexpected local-only candidate path: $path"
      else
        # The candidate is a disposable copy of the clean verified baseline. Remove only
        # its known managed directories, never files in the original consumer.
        [ -d "$path" ] && [ ! -L "$path" ] || die "candidate embedded path missing: $path"
        diff -qr "$lab/base/skills/$name" "$path" >/dev/null || die "candidate baseline differs: $path"
        rm -rf -- "$path"
        mkdir -- "$path"
        cp -pR "$lab/target/skills/$name/." "$path/"
        stage+=("$path")
      fi
    done
  done
  if [ "$starter" != none ]; then
    cp -p "$lab/target/agents/$starter.md" AGENTS.md
    stage+=(AGENTS.md)
  fi
  # Only version markers and the exact source row change; never substitute throughout prose.
  for file in "${docs_to_stamp[@]}"; do
    # Only AI Context owns the release-source header. Duplicate or unexpected headers block.
    if [ "$file" = "$ctx" ]; then
      [ "$(grep -cF '| **Framework version** |' "$file" || true)" = 1 ] || die 'ambiguous framework version'
      [ "$(grep -cF '| **Framework source** |' "$file" || true)" = 1 ] || die 'ambiguous framework source'
      context=yes
    else
      context=no
    fi
    awk -v old="$base_tag" -v new="$target_tag" -v oid="$target_oid" \
        -v commit="$target_commit" -v signer="$target_signer" -v context="$context" '
      /^\| \*\*Framework version\*\* \|/ {
        if ($0!="| **Framework version** | Clarity Framework " old " |") exit 2
        print "| **Framework version** | Clarity Framework " new " |"; next
      }
      /^\| \*\*Framework source\*\* \|/ {
        if (context!="yes") exit 2
        print "| **Framework source** | tag=" new "; tag-object=" oid "; commit=" commit "; signer=" signer " |"; next
      }
      /^\*Clarity Framework v[0-9]+\.[0-9]+\.[0-9]+[[:space:]]/ {
        prefix="*Clarity Framework " old " "
        if (index($0,prefix)!=1) exit 2
        print "*Clarity Framework " new " " substr($0,length(prefix)+1); next
      }
      { print }
    ' "$file" > "$lab/stamped" || die "inconsistent version marker: $file"
    if ! cmp -s "$file" "$lab/stamped"; then
      cat "$lab/stamped" > "$file"
      stage+=("$file")
    fi
  done
  bash "$tools/verify-managed-runtime.sh" --target-root "$lab/target" \
    --managed-skills "$managed" --local-only-skills "$local_only" \
    --materialize-missing-local yes --smoke no || die 'target runtime verification failed'
  git add -A -- "${stage[@]}"
  # Validate staged bytes and mode against the authenticated payload, not only the worktree.
  for name in "${skills[@]}"; do
    for runtime in .agents/skills .claude/skills; do
      path="$runtime/$name"
      if contains "$local_only" "$name"; then
        [ -z "$(git ls-files -- "$path")" ] || die "local-only path staged: $path"
      else
        while IFS= read -r -d '' target; do
          rel=${target#"$lab/target/skills/$name/"}
          file="$path/$rel"
          git show ":$file" | cmp -s - "$target" || die "staged payload differs: $file"
          entry=$(git ls-files --stage -- "$file")
          if [ -x "$target" ]; then mode=100755; else mode=100644; fi
          [ "${entry%% *}" = "$mode" ] || die "staged mode differs: $file"
        done < <(find "$lab/target/skills/$name" -type f -print0)
      fi
    done
  done
  # Check the final staged path scope and exact metadata bytes. Git filters must not alter them.
  while IFS= read -r -d '' changed; do
    permitted=no
    for allowed in "${stage[@]}"; do
      case "$changed" in "$allowed"|"$allowed/"*) permitted=yes; break ;; esac
    done
    [ "$permitted" = yes ] || die "unexpected staged path: $changed"
  done < <(git diff --cached --name-only -z --no-renames)
  for file in "${docs_to_stamp[@]}"; do
    git show ":$file" | cmp -s - "$file" || die "staged document differs: $file"
  done
  if [ "$starter" != none ]; then
    git show :AGENTS.md | cmp -s - "$lab/target/agents/$starter.md" || die 'staged starter differs'
  fi
  unstaged=$(git diff --name-only) || die 'cannot inspect unstaged paths'
  untracked=$(git ls-files --others --exclude-standard) || die 'cannot inspect untracked paths'
  remotes=$(git remote) || die 'cannot inspect remotes'
  [ -z "$unstaged" ] || die 'candidate has unstaged tracked changes'
  [ -z "$untracked" ] || die 'candidate has unexpected untracked files'
  [ -z "$remotes" ] || die 'unexpected candidate remote'
  printf 'UPGRADE: staged candidate at %s\n' "$destination"
  printf 'UPGRADE: base=%s target=%s project=%s local-only=%s\n' "$base_commit" "$target_commit" "$head" "${local_only:-none}"
  git diff --cached --stat
)
printf '%s\n' 'UPGRADE: review candidate, run required checks, commit explicitly; original checkout unchanged'
