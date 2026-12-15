#!/usr/bin/env bash
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd -P)
cli="$root/framework/scripts/clarity.sh"
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
trap 'exit 130' HUP INT TERM
bash "$cli" help > "$lab/help"
grep -F 'clarity update' "$lab/help" >/dev/null
grep -F 'New project? Use authenticated clarity-bootstrap.' "$lab/help" >/dev/null
grep -F 'CLI update only prepares a candidate' "$lab/help" >/dev/null
mkdir -p "$lab/project/docs"
git -C "$lab/project" init -q
git -C "$lab/project" config user.name Fixture
git -C "$lab/project" config user.email fixture@example.invalid
cd "$lab/project"
run() { bash "$cli" "$@"; }
reject() {
  local expected=$1; shift
  local rc=0
  run "$@" > "$lab/reject" 2>&1 || rc=$?
  [ "$rc" -eq 2 ] || { cat "$lab/reject" >&2; exit 1; }
  grep -F "$expected" "$lab/reject" >/dev/null
}
run status > "$lab/missing"
grep -Fx 'record_state=missing' "$lab/missing" >/dev/null
cat > docs/00-ai-context.md <<'CTX'
| **Framework version** | Clarity Framework v1.2.3 |
| **Framework source** | tag=v1.2.3; tag-object=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa; commit=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb; signer=CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC |
skills: alpha,beta
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
CTX
cp docs/00-ai-context.md "$lab/context"
git add .
git commit -qm fixture
for pair in none:embedded beta:hybrid beta,alpha:external; do
  sed "s/^local-only-skills:.*/local-only-skills: ${pair%:*}/" "$lab/context" > docs/00-ai-context.md
  run status > "$lab/status"
  grep -Fx "profile=${pair##*:}" "$lab/status" >/dev/null
  grep -Fx 'provenance=recorded-not-authenticated' "$lab/status" >/dev/null
done
sed 's/^skills:.*/skills: alpha , beta /' "$lab/context" > docs/00-ai-context.md
run status > "$lab/spaced"
grep -Fx 'managed=alpha,beta' "$lab/spaced" >/dev/null
sed 's/^skills:.*/skills: al pha,beta/' "$lab/context" > docs/00-ai-context.md
reject 'invalid inventory' status
cp "$lab/context" docs/00-ai-context.md
run doctor > "$lab/doctor"
grep -F 'advisory only' "$lab/doctor" >/dev/null
grep -F 'managed skill alpha missing' "$lab/doctor" >/dev/null
test -z "$(git status --porcelain)"
reject 'maintainer-only' sync
reject 'requires the trusted maintainer' verify --framework
reject 'requires --source' verify
reject 'unknown command' unknown
reject 'use authenticated clarity-bootstrap' init
printf 'local-only-skills: beta\n' >> docs/00-ai-context.md
reject 'ambiguous local-only-skills' status
sed 's/^local-only-skills:.*/local-only-skills: third-party/' "$lab/context" > docs/00-ai-context.md
reject 'outside managed inventory' status
sed 's/tag=v1.2.3/tag=v1.2.4/' "$lab/context" > docs/00-ai-context.md
reject 'tag and version differ' status
cp "$lab/context" docs/00-ai-context.md
mkdir -p .agents/skills/framework-update/scripts
printf '#!/bin/sh\nprintf compromised > "%s"\n' "$lab/executed" > .agents/skills/framework-update/scripts/runtime-placement.sh
reject 'use the explicit command' placement --restore
# A missing authenticated source must fail in the trusted helper, not execute project code.
reject 'release Git repository' restore --source "$lab/absent"
test ! -e "$lab/executed"
printf 'clarity-cli-test: ok\n'
