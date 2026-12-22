#!/usr/bin/env bash
set -euo pipefail
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
lab=$(mktemp -d)
trap 'rm -rf -- "$lab"' EXIT
umask 077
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
chmod a-x "$lab/extracted/sub/file with spaces.sh"
reject "$lab/mode"; test ! -e "$lab/mode"
chmod a+x "$lab/extracted/sub/file with spaces.sh"
ln -s README.md "$lab/extracted/link"
reject "$lab/symbolic"; test ! -e "$lab/symbolic"
rm "$lab/extracted/link"
mkdir "$lab/extracted/.git"
reject "$lab/gitdir"; test ! -e "$lab/gitdir"
rmdir "$lab/extracted/.git"
reject "$lab/extracted/inside"; test ! -e "$lab/extracted/inside"
prepare "$lab/second" > "$lab/second.txt"
[ "$(git -C "$lab/result" rev-parse HEAD)" = "$(git -C "$lab/second" rev-parse HEAD)" ]
# A destination created after the initial absence check must not receive a nested checkout.
mkdir "$lab/bin"
cat > "$lab/bin/mkdir" <<'EOF'
#!/usr/bin/env bash
if [ "${RACE_MODE:-}" = mkdir ] && [ "${1:-}" = "${RACE_DEST:-}" ]; then
  /bin/mkdir "$RACE_DEST"
  printf 'preserve this file\n' > "$RACE_DEST/owner-note"
fi
exec /bin/mkdir "$@"
EOF
chmod +x "$lab/bin/mkdir"
race_dest=$(CDPATH='' cd -- "$lab" && pwd -P)/raced
if env RACE_MODE=mkdir RACE_DEST="$race_dest" PATH="$lab/bin:$PATH" bash "$here/prepare-offline-snapshot.sh" \
  --source "$lab/extracted" --tree "$tree" --destination "$lab/raced" > "$lab/race-output" 2>&1; then
  printf 'destination race unexpectedly succeeded\n' >&2
  exit 1
fi
grep -Fq 'destination appeared during verification' "$lab/race-output"
grep -Fxq 'preserve this file' "$lab/raced/owner-note"
[ ! -e "$lab/raced/.git" ] && [ ! -e "$lab/raced/repo/.git" ]
# A failed copy reports and preserves the reserved partial destination for inspection.
cat > "$lab/bin/cp" <<'EOF'
#!/usr/bin/env bash
if [ "${RACE_MODE:-}" = cp ] && [ "${3%/}" = "${RACE_DEST:-}" ]; then
  /bin/cp "$@"
  exit 1
fi
exec /bin/cp "$@"
EOF
chmod +x "$lab/bin/cp"
partial_dest=$(CDPATH='' cd -- "$lab" && pwd -P)/partial
if env RACE_MODE=cp RACE_DEST="$partial_dest" PATH="$lab/bin:$PATH" bash "$here/prepare-offline-snapshot.sh" \
  --source "$lab/extracted" --tree "$tree" --destination "$lab/partial" > "$lab/partial-output" 2>&1; then
  printf 'failed copy unexpectedly succeeded\n' >&2
  exit 1
fi
grep -Fq 'OFFLINE SNAPSHOT INCOMPLETE: inspect destination before reuse or removal:' "$lab/partial-output" || {
  cat "$lab/partial-output" >&2
  exit 1
}
grep -Fq "$partial_dest" "$lab/partial-output" || { cat "$lab/partial-output" >&2; exit 1; }
[ -d "$lab/partial/.git" ]
grep -Fq 'checkout=' "$lab/partial-output" && exit 1
printf 'prepare-offline-snapshot-test: ok\n'
