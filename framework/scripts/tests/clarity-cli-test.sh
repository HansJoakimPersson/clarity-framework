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
# User-journey routing is local, advisory and independent of consumer executable files.
next_is() {
  local journey=$1; shift
  run next "$@" > "$lab/next"
  grep -Fx "journey=$journey" "$lab/next" >/dev/null
  grep -Fx 'trust=not-established' "$lab/next" >/dev/null
  grep -Fx 'publication_authority=not-established' "$lab/next" >/dev/null
  grep -Fx 'acceptance=not-established' "$lab/next" >/dev/null
}
next_is UJ-05
next_is UJ-07 --intent setup
next_is UJ-07 --intent update
next_is UJ-10 --intent diagnose
next_is UJ-10 --intent restore
sed 's/^local-only-skills:.*/local-only-skills: beta/' "$lab/context" > docs/00-ai-context.md
next_is UJ-11 --intent restore
grep -Fx 'reason=recorded-local-runtime' "$lab/next" >/dev/null
cp "$lab/context" docs/00-ai-context.md
test ! -e "$lab/executed"
printf 'skills: duplicate\n' >> docs/00-ai-context.md
next_is UJ-10
next_is UJ-10 --intent update
next_is UJ-10 --intent restore
cp "$lab/context" docs/00-ai-context.md
mkdir -p nested
(cd nested && next_is review && next_is review --intent restore)
(cd nested && reject 'select the owning Git root' restore --source "$lab/absent")
(cd nested && reject 'select the owning Git root' update --base-source "$lab/absent")
mkdir -p "$lab/new" "$lab/legacy/docs" "$lab/not-git"
git -C "$lab/new" init -q
git -C "$lab/legacy" init -q
(cd "$lab/new" && next_is UJ-02 && next_is UJ-10 --intent update && next_is UJ-10 --intent restore)
printf 'source\n' > "$lab/new/product"
(cd "$lab/new" && next_is UJ-03)
printf '*Clarity Framework v1.2.3*\n' > "$lab/legacy/docs/01-vision-scope.md"
(cd "$lab/legacy" && next_is UJ-07 && next_is UJ-07 --intent update && next_is UJ-10 --intent restore)
rm "$lab/legacy/docs/01-vision-scope.md"
rmdir "$lab/legacy/docs"
ln -s "$lab" "$lab/legacy/docs"
(cd "$lab/legacy" && next_is review)
(cd "$lab/legacy" && reject 'non-regular AI Context parent' status)
(cd "$lab/not-git" && next_is UJ-02 && test ! -e .git)
printf 'existing product\n' > "$lab/not-git/product.txt"
(cd "$lab/not-git" && next_is UJ-03 --intent setup && next_is UJ-10 --intent restore && test ! -e .git)
printf 'invalid Git pointer\n' > "$lab/not-git/.git"
(cd "$lab/not-git" && next_is review --intent setup)
reject 'unknown journey intent' next --intent unsupported
reject 'unexpected arguments' next --apply
printf 'clarity-cli-test: ok\n'
