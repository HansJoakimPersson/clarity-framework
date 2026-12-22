#!/usr/bin/env sh

set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
PACKER="$SCRIPT_DIR/context-pack.sh"
TEST_ROOT=$(mktemp -d)
OUTSIDE=$(mktemp -d)
trap 'rm -rf "$TEST_ROOT" "$OUTSIDE"' EXIT HUP INT TERM

cd "$TEST_ROOT"
git init -q
git config user.name 'Clarity test'
git config user.email 'clarity-test@example.invalid'
mkdir -p docs/archive docs/plans

cat > docs/00-ai-context.md <<'EOF'
# AI Context

## Current status
Compact project state.
EOF

cat > docs/02-requirements.md <<'EOF'
# Requirements

## NFRs
Stable NFR content.

##### FR-017 · Export report

**Acceptance criteria:**
AC-017-1: export succeeds.

##### FR-018 · Another story

Do not include this.
EOF

cat > docs/large.md <<'EOF'
# Large
EOF
awk 'BEGIN { for (i=0; i<30000; i++) printf "x" }' >> docs/large.md

cat > docs/archive/old.md <<'EOF'
# Old
Cold history.
EOF

cat > docs/plans/test.md <<'EOF'
# Plan

## Context to read first

| Reference | Why |
| --- | --- |
| `AGENTS.md` | Runtime instructions |
| `docs/00-ai-context.md` | Orientation |
| `docs/02-requirements.md#FR-017` | Story contract |

## Steps
EOF

git add .
git commit -qm initial

sh "$PACKER" --plan docs/plans/test.md --out docs/plans/context.md > pack.out
grep -F 'Compact project state.' docs/plans/context.md >/dev/null
grep -F 'FR-017 · Export report' docs/plans/context.md >/dev/null
grep -F 'AC-017-1: export succeeds.' docs/plans/context.md >/dev/null
if grep -F 'FR-018 · Another story' docs/plans/context.md >/dev/null; then
  printf 'context-pack-test: selected section leaked into next story\n' >&2
  exit 1
fi
if grep -F 'AGENTS.md' docs/plans/context.md >/dev/null; then
  printf 'context-pack-test: runtime instructions were duplicated into the pack\n' >&2
  exit 1
fi
grep -F 'CONTEXT_PACK refs=2' pack.out >/dev/null

cat > docs/plans/large.md <<'EOF'
# Plan
## Context to read first
| Reference | Why |
| --- | --- |
| `docs/large.md` | Too large whole-file read |
## Steps
EOF
if sh "$PACKER" --plan docs/plans/large.md --out docs/plans/large-context.md 2> large.err; then
  printf 'context-pack-test: oversized whole-file reference should fail\n' >&2
  exit 1
fi
grep -F 'whole-file reference exceeds' large.err >/dev/null

cat > docs/plans/archive.md <<'EOF'
# Plan
## Context to read first
| Reference | Why |
| --- | --- |
| `docs/archive/old.md` | Cold history |
## Steps
EOF
if sh "$PACKER" --plan docs/plans/archive.md --out docs/plans/archive-context.md 2> archive.err; then
  printf 'context-pack-test: archive reference should fail\n' >&2
  exit 1
fi
grep -F 'cold context' archive.err >/dev/null

if sh "$PACKER" --plan docs/plans/test.md --out docs/plans/tiny.md --max-bytes 100 2> tiny.err; then
  printf 'context-pack-test: pack byte ceiling should fail\n' >&2
  exit 1
fi
grep -F 'context pack exceeds' tiny.err >/dev/null

# A planner cites what it sees: the exact heading, a GitHub-style slug, or the heading without the
# backticks a backticked reference cannot carry. All must resolve, the exact match must win over a
# looser one, and a `#` line inside a code fence is neither a heading nor a section boundary.
cat > docs/04-datamodell.md <<'EOF'
# Datamodell

## AI-arbetsflöde och roller
Not this one; the exact heading below must win.

## AI-arbetsflöde
Workflow section body.

```sh
# a shell comment, not a heading
echo still-in-section
```

#### `entity`, `entity_alias` och `entity_mention`
Entity tables body.

## Efteråt
Must not be included.
EOF

pack_one() {
  cat > docs/plans/sel.md <<EOF
# Plan
## Context to read first
| Reference | Why |
| --- | --- |
| \`$1\` | selector under test |
## Steps
EOF
  sh "$PACKER" --plan docs/plans/sel.md --out docs/plans/sel-context.md >/dev/null
}

git add docs/04-datamodell.md

pack_one 'docs/04-datamodell.md#AI-arbetsflöde'
grep -F 'Workflow section body.' docs/plans/sel-context.md >/dev/null
grep -F 'echo still-in-section' docs/plans/sel-context.md >/dev/null
grep -F 'Entity tables body.' docs/plans/sel-context.md >/dev/null
if grep -F 'Not this one' docs/plans/sel-context.md >/dev/null; then
  printf 'context-pack-test: an exact heading must win over a longer one containing it\n' >&2; exit 1
fi
if grep -F 'Must not be included.' docs/plans/sel-context.md >/dev/null; then
  printf 'context-pack-test: section must end at the next heading of the same level\n' >&2; exit 1
fi

pack_one 'docs/04-datamodell.md#ai-arbetsflöde'
grep -F 'Workflow section body.' docs/plans/sel-context.md >/dev/null
if grep -F 'Not this one' docs/plans/sel-context.md >/dev/null; then
  printf 'context-pack-test: a slug must resolve to the heading it is the slug of\n' >&2; exit 1
fi

pack_one 'docs/04-datamodell.md#entity, entity_alias och entity_mention'
grep -F 'Entity tables body.' docs/plans/sel-context.md >/dev/null
if grep -F 'Workflow section body.' docs/plans/sel-context.md >/dev/null; then
  printf 'context-pack-test: a backtick-free selector must select only its own section\n' >&2; exit 1
fi

pack_one 'docs/04-datamodell.md#entity-entity_alias-och-entity_mention'
grep -F 'Entity tables body.' docs/plans/sel-context.md >/dev/null

cat > docs/plans/sel.md <<'EOF'
# Plan
## Context to read first
| Reference | Why |
| --- | --- |
| `docs/04-datamodell.md#no such heading` | missing |
## Steps
EOF
if sh "$PACKER" --plan docs/plans/sel.md --out docs/plans/sel-context.md 2> sel.err; then
  printf 'context-pack-test: an unknown selector should fail\n' >&2; exit 1
fi
grep -F 'heading selector not found' sel.err >/dev/null

# A context reference must not follow symlinks or open a special file.
printf '# Synthetic external marker\n' > "$OUTSIDE/marker.md"
ln -s "$OUTSIDE/marker.md" docs/external.md
ln -s "$OUTSIDE" docs/external-dir
ln -s archive docs/alias
mkfifo docs/synthetic-fifo
for ref in docs/external.md docs/external-dir/marker.md docs/alias/old.md docs/synthetic-fifo; do
  if pack_one "$ref" 2> unsafe.err; then
    printf 'context-pack-test: unsafe file accepted: %s\n' "$ref" >&2
    exit 1
  fi
  grep -E 'symbolic link in reference|not regular' unsafe.err >/dev/null
done
pack_one 'docs/00-ai-context.md'
grep -F 'Compact project state.' docs/plans/sel-context.md >/dev/null

# Never include untracked or hidden local files; a previous successful pack stays intact.
printf '# Private fixture\n' > docs/private.md
printf '# Hidden fixture\n' > .env.md
git add .env.md
for ref in docs/private.md .env.md .git/config; do
  if pack_one "$ref" 2> unsafe.err; then
    printf 'context-pack-test: private reference accepted: %s\n' "$ref" >&2
    exit 1
  fi
  grep -E 'not tracked|hidden path forbidden' unsafe.err >/dev/null
done
ln -s "$OUTSIDE" docs/plans/external-output
if sh "$PACKER" --plan docs/plans/test.md --out docs/plans/external-output/context.md 2> output.err; then
  printf 'context-pack-test: output through a symlinked directory should fail\n' >&2
  exit 1
fi
grep -F 'symbolic link in output path' output.err >/dev/null
test ! -e "$OUTSIDE/context.md"
printf '# Existing marker\n' > "$OUTSIDE/marker.md"
ln -s "$OUTSIDE/marker.md" docs/plans/linked-output.md
if sh "$PACKER" --plan docs/plans/test.md --out docs/plans/linked-output.md 2> output.err; then
  printf 'context-pack-test: symlink output should fail\n' >&2
  exit 1
fi
grep -F 'symbolic link output is forbidden' output.err >/dev/null
test "$(cat "$OUTSIDE/marker.md")" = '# Existing marker'
if sh "$PACKER" --plan docs/plans/test.md --out ../escaped-context.md 2> output.err; then
  printf 'context-pack-test: parent traversal output should fail\n' >&2
  exit 1
fi
grep -F 'unsafe output path' output.err >/dev/null
test ! -e "$OUTSIDE/../escaped-context.md"
cp docs/plans/test.md "$OUTSIDE/plan.before"
if sh "$PACKER" --plan docs/plans/test.md --out docs/plans/test.md 2> output.err; then
  printf 'context-pack-test: replacing the plan should fail\n' >&2
  exit 1
fi
grep -F 'output path collides with plan' output.err >/dev/null
cmp "$OUTSIDE/plan.before" docs/plans/test.md
cp docs/00-ai-context.md "$OUTSIDE/context.before"
if sh "$PACKER" --plan docs/plans/test.md --out docs/00-ai-context.md 2> output.err; then
  printf 'context-pack-test: replacing a context reference should fail\n' >&2
  exit 1
fi
grep -F 'output path is tracked' output.err >/dev/null
cmp "$OUTSIDE/context.before" docs/00-ai-context.md
printf '# User-owned note\nKeep this file.\n' > docs/plans/user-note.md
cp docs/plans/user-note.md "$OUTSIDE/user-note.before"
if sh "$PACKER" --plan docs/plans/test.md --out docs/plans/user-note.md 2> output.err; then
  printf 'context-pack-test: replacing an existing non-pack output should fail\n' >&2
  exit 1
fi
grep -F 'existing output is not a context pack' output.err >/dev/null
cmp "$OUTSIDE/user-note.before" docs/plans/user-note.md
printf '# Duplicate\n\n## Same\nfirst\n\n## Same\nsecond\n' > docs/duplicate.md
git add docs/duplicate.md
if pack_one 'docs/duplicate.md#Same' 2> ambiguous.err; then
  printf 'context-pack-test: ambiguous heading accepted\n' >&2
  exit 1
fi
grep -F 'ambiguous heading selector' ambiguous.err >/dev/null
pack_one 'docs/00-ai-context.md'
cp docs/plans/sel-context.md "$OUTSIDE/prior.md"
cat > docs/plans/sel.md <<'EOF'
# Plan
## Context to read first
| Reference | Why |
| --- | --- |
| `docs/large.md#Large` | Too large section |
## Steps
EOF
if sh "$PACKER" --plan docs/plans/sel.md --out docs/plans/sel-context.md --max-bytes 1024 2> section.err; then
  printf 'context-pack-test: oversized section accepted\n' >&2
  exit 1
fi
grep -F 'context pack exceeds' section.err >/dev/null
cmp "$OUTSIDE/prior.md" docs/plans/sel-context.md
printf 'context-pack-test: ok\n'
