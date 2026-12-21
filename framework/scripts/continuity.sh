#!/usr/bin/env bash
# Read-only Git observations. Never authorize publication or ownership from these observations.
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
export GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1
die() { printf 'CONTINUITY BLOCKED: %s\n' "$*" >&2; exit 2; }
remote='' ref='' evidence='' observe=no
cached_relation=not-known observed_relation=not-known remote_state=not-selected
owner_markers=unknown evidence_state=not-supplied outcome=not-supplied
while [ "$#" -gt 0 ]; do
  case "$1" in
    --remote) [ "$#" -ge 2 ] || die 'missing remote'; remote=$2; shift 2 ;;
    --ref) [ "$#" -ge 2 ] || die 'missing ref'; ref=$2; shift 2 ;;
    --evidence) [ "$#" -ge 2 ] || die 'missing evidence'; evidence=$2; shift 2 ;;
    --observe-remote) observe=yes; shift ;;
    *) die 'unknown argument' ;;
  esac
done
if [ -n "$remote" ] || [ -n "$ref" ]; then
  [[ "$remote" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die 'invalid remote name'
  case "$ref" in refs/heads/*) ;; *) die 'exact refs/heads/ branch required' ;; esac
  git check-ref-format "$ref" || die 'invalid ref'
  git remote get-url "$remote" >/dev/null 2>&1 || die 'unknown configured remote'
elif [ "$observe" = yes ]; then die 'observation requires explicit --remote and --ref'; fi
root=$(git rev-parse --show-toplevel) || die 'run in a Git repository'
cd -- "$root"
head=$(git rev-parse --verify HEAD 2>/dev/null || printf unborn)
branch=$(git symbolic-ref --quiet --short HEAD || printf detached)
status=$(git -c core.fsmonitor=false status --porcelain --untracked-files=all) || die 'cannot inspect worktree'
if [ -z "$status" ]; then dirty=clean; else dirty=dirty; fi
stashes=$(git stash list --format='%H' | wc -l | tr -d '[:space:]') || die 'cannot inspect stashes'
worktrees=$(git worktree list --porcelain | awk '/^worktree /{n++} END{print n+0}') || die 'cannot inspect worktrees'
printf 'local_revision=%s\nlocal_branch=%s\nworktree=%s\nstashes=%s\nworktrees=%s\n' "$head" "$branch" "$dirty" "$stashes" "$worktrees"
relation() {
  local other=$1 counts left right
  if [ "$head" = unborn ] || ! git cat-file -e "$other^{commit}" 2>/dev/null; then printf unknown; return; fi
  if [ "$head" = "$other" ]; then printf equal; return; fi
  if [ "$(git rev-parse --is-shallow-repository)" = true ]; then printf unknown-shallow; return; fi
  counts=$(git rev-list --left-right --count "$head...$other") || die 'cannot compare history'
  read -r left right <<< "$counts"
  if [ "$right" = 0 ]; then printf local-ahead
  elif [ "$left" = 0 ]; then printf local-behind
  else printf diverged; fi
}
if [ -z "$remote" ]; then
  remotes=$(git remote) || die 'cannot inspect remotes'
  if [ -z "$remotes" ]; then remote_state=none; else remote_state=target-not-selected; fi
  printf 'remote_state=%s\n' "$remote_state"
else
  printf 'remote=%s\nremote_ref=%s\n' "$remote" "$ref"
  # Only the conventional tracking ref is examined, not an arbitrary custom fetch refspec.
  cached=$(git rev-parse --verify "refs/remotes/$remote/${ref#refs/heads/}^{commit}" 2>/dev/null || printf unknown)
  printf 'cached_revision=%s\n' "$cached"
  if [ "$cached" != unknown ]; then
    rel=$(relation "$cached") || die 'cannot compare cached ref'
    cached_relation=$rel
    printf 'cached_relation=%s\n' "$cached_relation"
  fi
  if [ "$observe" = yes ]; then
    rc=0
    answer=$(GIT_TERMINAL_PROMPT=0 git ls-remote --exit-code --refs "$remote" "$ref" 2>/dev/null) || rc=$?
    case "$rc" in
      0)
        observed=$(printf '%s\n' "$answer" | awk -v ref="$ref" '$2==ref {n++; sha=$1} END{if(n==1) print sha}')
        [[ "$observed" =~ ^[0-9a-f]{40}$ ]] || die 'ambiguous remote response'
        rel=$(relation "$observed") || die 'cannot compare observed ref'
        remote_state=observed
        observed_relation=$rel
        printf 'remote_state=observed\nobserved_revision=%s\nobserved_relation=%s\n' "$observed" "$observed_relation"
        ;;
      2) remote_state='ref-not-found'; printf 'remote_state=ref-not-found\n' ;;
      *) remote_state='unavailable'; printf 'remote_state=unavailable\n' ;;
    esac
  else remote_state='not-observed'; printf 'remote_state=not-observed\n'; fi
fi
# Existing owner-maintained prose record; no new mandate format and no authorization inference.
context=docs/00-ai-context.md
mandate=missing
record_state=unknown
if [ -f "$context" ] && [ ! -L "$context" ] && [ ! -L docs ]; then
  if git show "HEAD:$context" 2>/dev/null | cmp -s - "$context"; then record_state=matches-head
  else record_state=uncommitted-or-untracked; fi
  mandate=$(awk '
    /^\*\*Development synchronization \(/ {n++; inside=1; next}
    inside && (/^$/ || /^<!--/ || /^\*\*/) {inside=0}
    inside && /\140status: / {
      # Count every marker, including two contradictory values on one line.
      line=$0
      count+=gsub(/\140status: /,"",line)
      if ($0 ~ /\140status: revoked\140/) state="revoked"
      else if ($0 ~ /\140status: not-authorized\140/) state="not-authorized"
      else if ($0 ~ /\140status: authorized\140/) state="recorded-authorized-review-required"
      else state="unresolved"
    }
    END {
      if(n==0) print "missing"
      else if(n!=1 || count!=1) print "ambiguous"
      else print state
    }' "$context")
elif [ -e "$context" ] || [ -L "$context" ] || [ -L docs ]; then mandate=ambiguous; fi
printf 'mandate_record=%s\nmandate_record_state=%s\npublication_authority=not-established\n' "$mandate" "$record_state"
# Missing markers do not exclude remote agents, custom state roots or live owners.
if [ -L docs/plans ] || [ -L docs/plans/.runs ] || [ -L docs ]; then
  printf 'owner_markers=unknown\n'
elif [ -d docs/plans/.runs ]; then
  locks=$(find docs/plans/.runs -name runner.lock -prune -print0 | tr -cd '\000' | wc -c | tr -d '[:space:]') || die 'cannot inspect runner markers'
  owner_markers=$locks
  printf 'owner_markers=%s\n' "$owner_markers"
else owner_markers=0; printf 'owner_markers=0\n'; fi
printf 'ownership=not-established\n'
if [ -z "$evidence" ]; then printf 'verification_evidence=not-supplied\n'
else
  command -v jq >/dev/null || die 'jq required for evidence inspection'
  [ -f "$evidence" ] && [ ! -L "$evidence" ] || die 'regular evidence file required'
  command -v python3 >/dev/null || die 'Python 3 required for duplicate-key evidence validation'
  # jq keeps one value when an object repeats a key. Reject ambiguous evidence before jq
  # validates its schema or reports a revision relationship.
  python3 - "$evidence" <<'PY' || die 'invalid deterministic evidence contract'
import json
import sys

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate object key")
        result[key] = value
    return result

try:
    with open(sys.argv[1], "r", encoding="utf-8") as source:
        json.load(source, object_pairs_hook=unique_object)
except (OSError, UnicodeError, ValueError):
    sys.exit(1)
PY
  jq -es '
    length==1 and (.[0] |
    .schema==1 and .kind=="framework-deterministic" and
    (.revision|type=="string" and test("^[0-9a-f]{40}$")) and
    (.source_state=="unchanged" or .source_state=="changed") and
    (.checks|type=="array" and length>0 and all(.[]; (.command|type=="string") and (.outcome=="pass" or .outcome=="fail" or .outcome=="skip"))) and
    (.passed==([.checks[]|select(.outcome=="pass")]|length)) and
    (.failed==([.checks[]|select(.outcome=="fail")]|length)) and
    (.skipped==([.checks[]|select(.outcome=="skip")]|length)) and
    (.outcome==(if .source_state=="changed" then "source-changed" elif .failed>0 then "fail" elif .skipped>0 then "partial" else "pass" end)))
  ' "$evidence" >/dev/null || die 'invalid deterministic evidence contract'
  revision=$(jq -er '.revision' "$evidence")
  outcome=$(jq -er '.outcome' "$evidence")
  printf 'evidence_revision=%s\nevidence_reported_outcome=%s\n' "$revision" "$outcome"
  if [ "$outcome" = source-changed ]; then evidence_state=changed-source-not-covered
  elif [ "$revision" = "$head" ] && [ "$dirty" = clean ]; then
    if jq -e --rawfile manifest "$here/verification-manifest.txt" '.checks | map(.command) == ($manifest | split("\n") | map(select(length>0)))' "$evidence" >/dev/null; then
      evidence_state=matching-revision-reported
    else
      evidence_state=matching-revision-incomplete-or-different-inventory
    fi
  elif [ "$revision" = "$head" ]; then evidence_state='dirty-source-not-covered'
  else evidence_state='other-revision'; fi
  printf 'verification_evidence=%s\n' "$evidence_state"
fi
printf 'evidence_publication=not-established\nacceptance=not-established\n'
# Fixed, non-authorizing review flags. Emit all observations, not only the highest-priority one.
# A cached relation is historical; an observed relation takes precedence when known.
review() { printf 'review=%s\n' "$1"; }
if [ "$owner_markers" != 0 ]; then review reconcile-possible-live-owner; fi
if [ "$branch" = detached ] || [ "$head" = unborn ]; then review select-intended-revision; fi
if [ "$dirty" = dirty ]; then review preserve-and-reconcile-dirty-work; fi
if [ "$stashes" -gt 0 ]; then review inspect-stashed-work; fi
if [ "$worktrees" -gt 1 ]; then review inspect-other-worktrees; fi
case "$remote_state" in
  observed) relation_for_review=$observed_relation ;;
  *) relation_for_review=$cached_relation ;;
esac
case "$relation_for_review" in
  diverged) review reconcile-both-histories ;;
  local-behind) review inspect-incoming-changes-before-editing ;;
  local-ahead) review preserve-local-commits-and-check-publication-scope ;;
  unknown*) review history-relation-not-established ;;
esac
case "$remote_state" in
  unavailable|ref-not-found) review remote-target-not-confirmed ;;
  not-observed|target-not-selected) review remote-not-observed ;;
esac
case "$evidence_state" in
  matching-revision-reported)
    [ "$outcome" = pass ] || review inspect-failed-or-skipped-checks ;;
  not-supplied) review locate-applicable-verification-evidence ;;
  *) review verification-not-current-or-incomplete ;;
esac
case "$mandate" in
  ambiguous|revoked|recorded-authorized-review-required) review review-mandate-provenance-and-scope ;;
esac
printf '%s\n' 'next_action=Review the existing objective and all applicable review flags; reconcile ownership and partial work, then select the next authorized acceptance criterion.' 
printf '%s\n' 'CONTINUITY: review objective, mandate provenance, blockers, live owners and evidence before overlapping work or publication.'
