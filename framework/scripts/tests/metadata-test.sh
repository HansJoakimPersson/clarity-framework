#!/usr/bin/env bash
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd -P)
reader="$root/skills/framework-update/scripts/metadata.sh"
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
cd "$lab"
ctx="$lab/context.md"
cat > "$ctx" <<'CTX'
| **Framework version** | Clarity Framework v1.2.3 |
| **Framework source** | tag=v1.2.3; tag-object=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa; commit=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb; signer=CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC |
agents-starter: generic
skills: alpha , beta
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
CTX
cp "$ctx" "$lab/base"
read_metadata() { bash "$reader" "$@"; }
reject() {
  local rc=0
  read_metadata "$@" > "$lab/reject" 2>&1 || rc=$?
  [ "$rc" -eq 2 ] || { cat "$lab/reject" >&2; exit 1; }
}
[ "$(read_metadata inventory "$ctx" skills yes)" = alpha,beta ]
[ -z "$(read_metadata inventory "$ctx" local-only-skills no)" ]
[ "$(read_metadata field "$ctx" skill-paths yes)" = .agents/skills,.claude/skills ]
[ "$(read_metadata version "$ctx")" = v1.2.3 ]
[ "$(read_metadata provenance "$ctx")" = recorded-not-authenticated ]
read_metadata source "$ctx" | grep -F 'tag=v1.2.3;' >/dev/null
for bad in 'al pha,beta' 'alpha,alpha' 'alpha,,beta' 'none,beta' 'alpha/' 'alpha, beta' '$(touch injected)'; do
  reject csv "$bad"
done
test ! -e "$lab/injected"
printf 'skills: alpha\n' >> "$ctx"
reject inventory "$ctx" skills yes
cp "$lab/base" "$ctx"
sed '/^skills:/d' "$lab/base" > "$ctx"
reject inventory "$ctx" skills yes
[ -z "$(read_metadata inventory "$ctx" skills no)" ]
sed '/^| \*\*Framework source\*\* |/d' "$lab/base" > "$ctx"
[ "$(read_metadata provenance "$ctx")" = missing ]
reject source "$ctx"
sed 's/tag=v1.2.3/tag=v1.2.4/' "$lab/base" > "$ctx"
reject provenance "$ctx"
cp "$lab/base" "$ctx"
grep -F '| **Framework version** |' "$lab/base" >> "$ctx"
reject version "$ctx"
cp "$lab/base" "$ctx"
grep -F '| **Framework source** |' "$lab/base" >> "$ctx"
reject provenance "$ctx"
ln -s "$ctx" "$lab/link.md"
reject inventory "$lab/link.md" skills yes
printf 'metadata-test: ok\n'
