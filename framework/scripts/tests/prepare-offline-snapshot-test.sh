#!/usr/bin/env bash
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
mkdir "$lab/original" "$lab/extracted"
git -C "$lab/original" init -q --template=''
printf 'sample\n' > "$lab/original/README.md"
mkdir "$lab/original/sub"
printf '#!/bin/sh\nexit 0\n' > "$lab/original/sub/file with spaces.sh"
chmod +x "$lab/original/sub/file with spaces.sh"
printf 'hidden\n' > "$lab/original/.hidden"
git -C "$lab/original" add -- .
tree=$(git -C "$lab/original" write-tree)
git -C "$lab/original" archive "$tree" | tar -xf - -C "$lab/extracted"
prepare() { bash "$here/prepare-offline-snapshot.sh" --source "$lab/extracted" --tree "$tree" --destination "$1"; }
prepare "$lab/result" > "$lab/result.txt"
grep -Fxq "source_tree=$tree" "$lab/result.txt"
grep -Fxq 'release_provenance=not-established' "$lab/result.txt"
[ "$(git -C "$lab/result" rev-parse 'HEAD^{tree}')" = "$tree" ]
[ "$(git -C "$lab/result" rev-list --count HEAD)" = 1 ]
[ -z "$(git -C "$lab/result" status --porcelain)" ]
[ -x "$lab/result/sub/file with spaces.sh" ]
[ -f "$lab/result/.hidden" ]
reject() { if prepare "$1" > "$lab/rejected" 2>&1; then exit 1; fi; }
reject "$lab/result"
printf 'tampered\n' >> "$lab/extracted/README.md"
reject "$lab/tampered"; test ! -e "$lab/tampered"
grep -Fq 'tree mismatch' "$lab/rejected"
cp "$lab/original/README.md" "$lab/extracted/README.md"
chmod -x "$lab/extracted/sub/file with spaces.sh"
reject "$lab/mode"; test ! -e "$lab/mode"
chmod +x "$lab/extracted/sub/file with spaces.sh"
ln -s README.md "$lab/extracted/link"
reject "$lab/symbolic"; test ! -e "$lab/symbolic"
rm "$lab/extracted/link"
mkdir "$lab/extracted/.git"
reject "$lab/gitdir"; test ! -e "$lab/gitdir"
rmdir "$lab/extracted/.git"
reject "$lab/extracted/inside"; test ! -e "$lab/extracted/inside"
prepare "$lab/second" > "$lab/second.txt"
[ "$(git -C "$lab/result" rev-parse HEAD)" = "$(git -C "$lab/second" rev-parse HEAD)" ]
printf 'prepare-offline-snapshot-test: ok\n'
