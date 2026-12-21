#!/usr/bin/env bash
# Real, ephemeral OpenPGP keys. Never use the operator's keyring or project data.
set -euo pipefail
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd)
# Keep the synthetic keyring under a short pathname: gpg-agent uses Unix-domain
# sockets whose address length is limited, especially with macOS's long TMPDIR.
# mktemp creates a private directory; never use the owner's actual keyring.
umask 077
lab=$(mktemp -d /tmp/cf-gpg.XXXXXXXX)
cleanup() {
  if [ -d "$lab/gnupg" ]; then
    gpgconf --homedir "$lab/gnupg" --kill gpg-agent 2>/dev/null || true
  fi
  rm -rf -- "$lab"
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
export HOME="$lab/home" GNUPGHOME="$lab/gnupg" LC_ALL=C
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_NO_REPLACE_OBJECTS=1
mkdir -m 700 "$HOME" "$GNUPGHOME"
for skill in clarity-bootstrap framework-update; do
  awk '/^# clarity-verify-release:start$/{s=1; next} /^# clarity-verify-release:end$/{s=0; exit} s{print}' \
    "$root/skills/$skill/SKILL.md" > "$lab/$skill.sh"
  test -s "$lab/$skill.sh"
  sh -n "$lab/$skill.sh"
done
cmp "$lab/clarity-bootstrap.sh" "$lab/framework-update.sh"
awk '/^# clarity-verify-release:start$/{s=1; next} /^# clarity-verify-release:end$/{s=0; exit} s{print}' \
  "$root/framework/scripts/verify-release-source.sh" > "$lab/standalone.sh"
cmp "$lab/clarity-bootstrap.sh" "$lab/standalone.sh"
# shellcheck source=/dev/null
. "$lab/clarity-bootstrap.sh"
make_key() {
  local fingerprint
  # Explicitly handle failures even in command substitutions (which may clear errexit).
  if ! gpg --batch --pinentry-mode loopback --passphrase '' --quick-generate-key "$1" ed25519 sign 1d >"$lab/keygen.log" 2>&1; then
    printf 'FAIL: synthetic OpenPGP key generation (%s)\n' "$1" >&2
    cat "$lab/keygen.log" >&2
    return 1
  fi
  if ! gpg --batch --with-colons --list-keys "$1" >"$lab/key-list" 2>"$lab/key-list.err"; then
    printf 'FAIL: synthetic OpenPGP key listing (%s)\n' "$1" >&2
    cat "$lab/key-list.err" >&2
    return 1
  fi
  fingerprint=$(awk -F: '$1=="fpr" && !seen++ {print $10}' "$lab/key-list")
  printf '%s\n' "$fingerprint" | grep -Ex '[0-9A-F]{40}' >/dev/null || {
    printf 'FAIL: synthetic OpenPGP fingerprint missing or invalid (%s)\n' "$1" >&2
    return 1
  }
  printf '%s\n' "$fingerprint"
}
owner=$(make_key 'Synthetic Release Owner <owner@example.invalid>')
other=$(make_key 'Synthetic Other Signer <other@example.invalid>')
repo="$lab/repo"
git init -q "$repo"
git -C "$repo" config user.name 'Synthetic Owner'
git -C "$repo" config user.email owner@example.invalid
git -C "$repo" config commit.gpgsign false
git -C "$repo" config tag.gpgSign false
printf 'fixture\n' > "$repo/README.md"
git -C "$repo" add README.md
git -C "$repo" commit -qm fixture
commit=$(git -C "$repo" rev-parse HEAD)
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$owner" tag -s v1.0.0 -m 'Synthetic release'
tag=$(git -C "$repo" rev-parse refs/tags/v1.0.0)
export CLARITY_RELEASE_OBJECT="$tag" CLARITY_RELEASE_SIGNER="$owner"
test "$(clarity_verified_commit "$repo" v1.0.0)" = "$commit" || {
  printf 'FAIL: embedded verifier did not authenticate the synthetic release\n' >&2; exit 1
}
test "$(sh "$root/framework/scripts/verify-release-source.sh" "$repo" v1.0.0)" = "$commit" || {
  printf 'FAIL: standalone verifier did not authenticate the synthetic release\n' >&2; exit 1
}
printf 'PASS trusted signed tag (embedded and standalone verifier)\n'
# A downloaded repository must not select the executable that validates its signature.
printf '#!/bin/sh\nprintf invoked > "%s"\nexit 1\n' "$lab/untrusted-gpg-invoked" > "$lab/untrusted-gpg"
chmod +x "$lab/untrusted-gpg"
git -C "$repo" config gpg.program "$lab/untrusted-gpg"
git -C "$repo" config gpg.openpgp.program "$lab/untrusted-gpg"
test "$(clarity_verified_commit "$repo" v1.0.0)" = "$commit"
test "$(sh "$root/framework/scripts/verify-release-source.sh" "$repo" v1.0.0)" = "$commit"
test ! -e "$lab/untrusted-gpg-invoked"
git -C "$repo" config --unset gpg.program
git -C "$repo" config --unset gpg.openpgp.program
printf 'PASS source repository cannot override OpenPGP executable\n'
reject() {
  local label=$1 target=$2
  if clarity_verified_commit "$repo" "$target" > "$lab/out" 2>&1; then
    printf 'FAIL: %s\n' "$label" >&2; exit 1
  fi
  grep -F 'REJECT:' "$lab/out" >/dev/null
  printf 'PASS %s\n' "$label"
}
CLARITY_RELEASE_SIGNER=$other reject 'wrong enrolled signer' v1.0.0
CLARITY_RELEASE_OBJECT='' reject 'missing object pin' v1.0.0
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$other" tag -s v1.0.1 -m 'Different signer'
CLARITY_RELEASE_OBJECT=$(git -C "$repo" rev-parse refs/tags/v1.0.1) reject 'valid but untrusted signature' v1.0.1
git -C "$repo" tag -a v1.0.2 -m 'Unsigned annotated tag'
CLARITY_RELEASE_OBJECT=$(git -C "$repo" rev-parse refs/tags/v1.0.2) reject 'unsigned annotated tag' v1.0.2
git -C "$repo" tag v1.0.3
CLARITY_RELEASE_OBJECT=$commit reject 'lightweight tag' v1.0.3
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$owner" tag -f -s v1.0.0 -m 'Moved tag' >/dev/null
reject 'moved tag' v1.0.0
git -C "$repo" update-ref refs/tags/v1.0.0 "$tag"
git -C "$repo" update-ref refs/tags/v1.0.4 "$tag"
reject 'tag name alias' v1.0.4
git -C "$repo" cat-file tag "$tag" | sed 's/^Synthetic release$/Modified release/' > "$lab/tampered"
tampered=$(git -C "$repo" mktag < "$lab/tampered")
git -C "$repo" update-ref refs/tags/v1.0.0 "$tampered"
CLARITY_RELEASE_OBJECT=$tampered reject 'tampered signed message' v1.0.0
git -C "$repo" update-ref refs/tags/v1.0.0 "$tag"
test "$(clarity_verified_commit "$repo" v1.0.0)" = "$commit"
# Reuse the ephemeral signed fixture for cache tests (no production keys or network).
# Trusted fixture-only URL rewrite directs the canonical upstream to the local repository.
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.file://$repo.insteadOf"
export GIT_CONFIG_VALUE_0=https://github.com/HansJoakimPersson/clarity-framework
export CLARITY_RELEASE_CACHE="$lab/cache"
prepare="$root/framework/scripts/prepare-release-source.sh"
test "$(sh "$prepare" "$lab/fresh" v1.0.0)" = "$commit"
bundle="$CLARITY_RELEASE_CACHE/v1.0.0-$tag.bundle"
test -f "$bundle"
test "$(git -C "$lab/fresh" rev-parse --verify refs/tags/v1.0.0)" = "$tag"
test ! -e "$lab/fresh/README.md"
# Offline reuse is independent of the upstream and creates a fresh destination.
export CLARITY_RELEASE_OFFLINE=1
export GIT_CONFIG_VALUE_0=https://example.invalid/never-used
test "$(sh "$prepare" "$lab/offline" v1.0.0)" = "$commit"
git -C "$lab/offline" checkout -q --detach "$commit"
test "$(cat "$lab/offline/README.md")" = fixture
cache_reject() {
  local label=$1 dest=$2 version=$3
  if sh "$prepare" "$dest" "$version" > "$lab/cache.out" 2>&1; then
    printf 'FAIL cache: %s\n' "$label" >&2; exit 1
  fi
  grep -F 'SOURCE BLOCKED:' "$lab/cache.out" >/dev/null
  printf 'PASS cache: %s\n' "$label"
}
cache_reject 'offline miss' "$lab/miss" v1.0.9
CLARITY_RELEASE_SIGNER=$other cache_reject 'wrong signer on hit' "$lab/wrong-signer" v1.0.0
CLARITY_RELEASE_OBJECT='' cache_reject 'missing pin' "$lab/missing-pin" v1.0.0
cache_reject 'existing destination' "$lab/offline" v1.0.0
mv "$bundle" "$lab/saved.bundle"
printf 'not a bundle\n' > "$bundle"
cache_reject 'corrupt cache entry' "$lab/corrupt" v1.0.0
rm "$bundle"
ln -s "$lab/saved.bundle" "$bundle"
cache_reject 'symlink cache entry' "$lab/symlink" v1.0.0
rm "$bundle"
mv "$lab/saved.bundle" "$bundle"
test "$(sh "$prepare" "$lab/recovered" v1.0.0)" = "$commit"
printf 'PASS cache: authenticated fill and offline reuse, failed closed on invalid entries\n'
# Same-release profile migration and fresh clone restoration using signed synthetic skill objects.
unset CLARITY_RELEASE_CACHE CLARITY_RELEASE_OFFLINE GIT_CONFIG_COUNT GIT_CONFIG_KEY_0 GIT_CONFIG_VALUE_0
mkdir -p "$repo/skills/alpha/nested" "$repo/skills/beta" "$repo/agents" "$repo/templates"
# Exercise the actual generated standalone starter as a synthetic signed payload.
cp "$root/agents/generic.md" "$repo/agents/generic.md"
printf '# Context template\n\n*Clarity Framework v1.1.0 – AI Context*\n' > "$repo/templates/00-ai-context.md"
printf '# Requirements template\n\n*Clarity Framework v1.1.0 – Requirements*\n' > "$repo/templates/02-requirements.md"
printf 'alpha\n' > "$repo/skills/alpha/SKILL.md"
printf '#!/bin/sh\nexit 0\n' > "$repo/skills/alpha/nested/run.sh"
chmod +x "$repo/skills/alpha/nested/run.sh"
printf 'beta\n' > "$repo/skills/beta/SKILL.md"
git -C "$repo" add skills agents templates
git -C "$repo" commit -qm 'synthetic runtime release'
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$owner" tag -s v1.1.0 -m 'Runtime fixture'
export CLARITY_RELEASE_TAG=v1.1.0
export CLARITY_RELEASE_OBJECT
CLARITY_RELEASE_OBJECT=$(git -C "$repo" rev-parse refs/tags/v1.1.0)
export CLARITY_VERIFY_RELEASE="$root/framework/scripts/verify-release-source.sh"
runtime_commit=$(git -C "$repo" rev-parse HEAD)
cli="$root/framework/scripts/clarity.sh"
test "$(sh "$CLARITY_VERIFY_RELEASE" "$repo" "$CLARITY_RELEASE_TAG")" = "$runtime_commit"
mkdir "$lab/verified-setup"
git -C "$repo" archive "$runtime_commit" -- agents skills templates | tar -x -C "$lab/verified-setup"
# Deterministic installation/adoption fixture, not a live client executing the bootstrap skill.
# Reuse one authenticated source and preserve all pre-existing project content.
install_fixture() {
  local consumer=$1 runtime
  [ ! -e "$consumer/AGENTS.md" ] && [ ! -e "$consumer/CLAUDE.md" ] || return 2
  for runtime in .agents/skills .claude/skills; do
    [ ! -e "$consumer/$runtime/alpha" ] && [ ! -e "$consumer/$runtime/beta" ] || return 2
  done
  mkdir -p "$consumer/docs"
  [ ! -e "$consumer/docs/00-ai-context.md" ] || return 2
  cat > "$consumer/docs/00-ai-context.md" <<CTX
| **Framework version** | Clarity Framework v1.1.0 |
| **Framework source** | tag=$CLARITY_RELEASE_TAG; tag-object=$CLARITY_RELEASE_OBJECT; commit=$runtime_commit; signer=$owner |
agents-starter: generic
skills: alpha,beta
skill-paths: .agents/skills, .claude/skills
local-only-skills: none
CTX
  cp "$lab/verified-setup/agents/generic.md" "$consumer/AGENTS.md"
  printf '@AGENTS.md\n' > "$consumer/CLAUDE.md"
  for runtime in .agents/skills .claude/skills; do
    mkdir -p "$consumer/$runtime"
    cp -pR "$lab/verified-setup/skills/alpha" "$consumer/$runtime/"
    cp -pR "$lab/verified-setup/skills/beta" "$consumer/$runtime/"
  done
  git -C "$consumer" add docs/00-ai-context.md AGENTS.md CLAUDE.md .agents/skills/alpha .agents/skills/beta .claude/skills/alpha .claude/skills/beta
  git -C "$consumer" commit -qm 'fixture install'
  (cd "$consumer" && bash "$cli" verify --source "$repo") || return 2
  cmp "$consumer/AGENTS.md" "$lab/verified-setup/agents/generic.md"
}
new="$lab/new-consumer"
mkdir "$new"
git -C "$new" init -q
git -C "$new" config user.name Fixture
git -C "$new" config user.email fixture@example.invalid
(cd "$new" && bash "$cli" next) | grep -Fx 'journey=UJ-02'
printf '/.DS_Store\n' > "$new/.gitignore"
git -C "$new" add .gitignore
git -C "$new" commit -qm 'fixture baseline'
install_fixture "$new"
(cd "$new" && bash "$cli" next) | grep -Fx 'journey=UJ-05'
test ! -e "$new/.agents/preflight.sh"
test -z "$(git -C "$new" status --porcelain)"
# A second install refuses the occupied setup without replacing bytes.
if install_fixture "$new"; then exit 1; fi
test -z "$(git -C "$new" status --porcelain)"
printf 'PASS UJ-02 fixture: authenticated starter/payload, verified setup and continuation route\n'
project="$lab/consumer"
mkdir -p "$project/docs"
git -C "$project" init -q
git -C "$project" config user.name Fixture
git -C "$project" config user.email fixture@example.invalid
printf '# keep this rule\n/.DS_Store\n/local-config\n' > "$project/.gitignore"
printf 'existing application content\n' > "$project/product.txt"
printf '# Requirements\n\nProject-specific requirement.\nHistorical reference: Clarity Framework v1.1.0.\n\n*Clarity Framework v1.1.0 – Requirements*\n' > "$project/docs/02-requirements.md"
# The footer belongs to the synthetic release fixture; before adoption the document is unmanaged.
sed '/^\*Clarity Framework /d' "$project/docs/02-requirements.md" > "$lab/requirements-before"
cp "$lab/requirements-before" "$project/docs/02-requirements.md"
for runtime in .agents/skills .claude/skills; do
  mkdir -p "$project/$runtime/third-party"
  printf 'project-owned\n' > "$project/$runtime/third-party/SKILL.md"
done
git -C "$project" add .
git -C "$project" commit -qm 'existing product baseline'
adoption_base=$(git -C "$project" rev-parse HEAD)
(cd "$project" && bash "$cli" next) | grep -Fx 'journey=UJ-03'
install_fixture "$project"
git -C "$project" diff --quiet "$adoption_base" HEAD -- product.txt docs/02-requirements.md .gitignore .agents/skills/third-party .claude/skills/third-party
printf 'PASS UJ-03 fixture: authenticated adoption preserves product, requirements and third-party skills\n'
# The existing upgrade fixture uses versioned active docs. Add the verified version footer while
# preserving the original requirement. Then implement a bounded, observable product increment.
printf '*Clarity Framework v1.1.0 – Requirements*\n' >> "$project/docs/02-requirements.md"
printf 'ready\n' >> "$project/product.txt"
grep -Fx 'ready' "$project/product.txt" >/dev/null
git -C "$project" add docs/02-requirements.md product.txt
git -C "$project" commit -qm 'fixture product increment'
(cd "$project" && bash "$cli" verify --source "$repo")
git clone -q "$project" "$lab/resume-consumer"
(cd "$lab/resume-consumer" && bash "$cli" next) | grep -Fx 'journey=UJ-05'
(cd "$lab/resume-consumer" && bash "$cli" resume) > "$lab/resume.out"
grep -Fx "local_revision=$(git -C "$project" rev-parse HEAD)" "$lab/resume.out" >/dev/null
grep -Fx 'worktree=clean' "$lab/resume.out" >/dev/null
grep -Fx 'ownership=not-established' "$lab/resume.out" >/dev/null
grep -Fx 'ready' "$lab/resume-consumer/product.txt" >/dev/null
printf 'PASS UJ-04/05 fixture: bounded product change, exact-revision retrieval and advisory continuation\n'
# Retain the existing signed placement and upgrade matrix from the installed baseline.
placement="$root/skills/framework-update/scripts/runtime-placement.sh"
place() { (cd "$project" && bash "$placement" --source "$repo" "$@"); }
place --local-only-skills beta > "$lab/placement.out"
grep -F 'preview only' "$lab/placement.out" >/dev/null
test -z "$(git -C "$project" status --porcelain)"
CLARITY_RELEASE_SIGNER=$other place --local-only-skills beta --apply > "$lab/wrong-pin.out" 2>&1 && {
  printf 'FAIL placement: wrong signer accepted\n' >&2; exit 1;
}
place --local-only-skills beta --apply
test -f "$project/.agents/skills/beta/SKILL.md"
test -z "$(git -C "$project" ls-files -- .agents/skills/beta .claude/skills/beta)"
test "$(git -C "$project" diff --cached --name-only | wc -l | tr -d ' ')" = 4
git -C "$project" commit -qm hybrid
place --restore
git clone -q "$project" "$lab/consumer-clone"
test ! -e "$lab/consumer-clone/.agents/skills/beta"
# Mutable source checkout bytes must not be used, even when the source is signed.
printf 'uncommitted source change\n' > "$repo/skills/beta/SKILL.md"
(cd "$lab/consumer-clone" && bash "$placement" --source "$repo" --restore)
test "$(cat "$lab/consumer-clone/.agents/skills/beta/SKILL.md")" = beta
git -C "$repo" checkout -- skills/beta/SKILL.md
test -f "$lab/consumer-clone/.agents/skills/beta/SKILL.md"
test -z "$(git -C "$lab/consumer-clone" status --porcelain)"
# Project content inside a managed block is not assumed to be disposable.
awk '/^# clarity-local-only:end$/ { print "/other-project-file" } { print }' \
  "$project/.gitignore" > "$lab/edited-ignore"
cat "$lab/edited-ignore" > "$project/.gitignore"
git -C "$project" add .gitignore
git -C "$project" commit -qm 'unexpected ignore block entry'
if place --local-only-skills none --apply > "$lab/block-edit.out" 2>&1; then
  printf 'FAIL placement: unexpected ignore content accepted\n' >&2; exit 1
fi
grep -Fx '/other-project-file' "$project/.gitignore" >/dev/null
test -z "$(git -C "$project" status --porcelain)"
git -C "$project" revert --no-edit HEAD >/dev/null
# A conflicting independent ignore rule must fail before publication, leaving metadata unchanged.
printf '/.agents/skills/beta/\n' >> "$project/.gitignore"
git -C "$project" add .gitignore
git -C "$project" commit -qm 'independent ignore'
if place --local-only-skills none --apply > "$lab/conflict.out" 2>&1; then
  printf 'FAIL placement: conflicting ignore accepted\n' >&2; exit 1
fi
test -z "$(git -C "$project" status --porcelain)"
test -z "$(git -C "$project" ls-files -- .agents/skills/beta)"
test -f "$project/.agents/skills/beta/SKILL.md"
git -C "$project" revert --no-edit HEAD >/dev/null
printf 'unique change\n' >> "$project/.agents/skills/beta/SKILL.md"
if place --local-only-skills none --apply > "$lab/drift.out" 2>&1; then
  printf 'FAIL placement: modified runtime accepted\n' >&2; exit 1
fi
grep -F 'unique change' "$project/.agents/skills/beta/SKILL.md" >/dev/null
cp "$repo/skills/beta/SKILL.md" "$project/.agents/skills/beta/SKILL.md"
place --local-only-skills alpha,beta --apply
git -C "$project" commit -qm external
test -z "$(git -C "$project" ls-files -- .agents/skills/alpha .claude/skills/alpha)"
place --restore
place --local-only-skills none --apply
git -C "$project" commit -qm embedded-again
place --restore
test -x "$project/.agents/skills/alpha/nested/run.sh"
test "$(cat "$project/.claude/skills/third-party/SKILL.md")" = project-owned
grep -Fx '/local-config' "$project/.gitignore" >/dev/null
grep -Fx '/.DS_Store' "$project/.gitignore" >/dev/null
test -z "$(git -C "$project" status --porcelain)"
printf 'PASS placement: signed embedded/hybrid/external round trip, clone restore, conflict rollback and drift preservation\n'
# Cross-release candidate preparation with both authenticated pins, same names and
# version-only template changes. Verify all three placement profiles without modifying originals.
printf 'alpha v2\n' > "$repo/skills/alpha/SKILL.md"
printf 'beta v2\n' > "$repo/skills/beta/SKILL.md"
printf 'new payload\n' > "$repo/skills/beta/new.txt"
sed -E '1s/v[0-9]+\.[0-9]+$/v9.9/' "$lab/verified-setup/agents/generic.md" > "$repo/agents/generic.md"
for template in "$repo/templates/"*.md; do
  sed 's/v1\.1\.0/v1.2.0/' "$template" > "$lab/template"
  cat "$lab/template" > "$template"
done
git -C "$repo" add skills agents templates
git -C "$repo" commit -qm 'synthetic upgrade'
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$owner" tag -s v1.2.0 -m 'Upgrade fixture'
export CLARITY_TARGET_TAG=v1.2.0 CLARITY_TARGET_SIGNER="$owner"
export CLARITY_TARGET_OBJECT
CLARITY_TARGET_OBJECT=$(git -C "$repo" rev-parse refs/tags/v1.2.0)
upgrade="$root/skills/framework-update/scripts/runtime-upgrade.sh"
prepare_upgrade() { (cd "$project" && bash "$upgrade" --base-source "$repo" --target-source "$repo" --destination "$1"); }
for profile in none beta alpha,beta; do
  place --local-only-skills "$profile" --apply >/dev/null
  if ! git -C "$project" diff --cached --quiet; then git -C "$project" commit -qm "profile $profile"; fi
  original_head=$(git -C "$project" rev-parse HEAD)
  candidate="$lab/upgrade-$profile"
  prepare_upgrade "$candidate"
  test "$(git -C "$candidate" rev-parse HEAD)" = "$original_head"
  test -z "$(git -C "$candidate" remote)"
  test "$(git -C "$project" rev-parse HEAD)" = "$original_head"
  test -z "$(git -C "$project" status --porcelain)"
  test "$(cat "$project/.agents/skills/alpha/SKILL.md")" = alpha
  test "$(cat "$candidate/.agents/skills/alpha/SKILL.md")" = 'alpha v2'
  cmp "$candidate/AGENTS.md" "$repo/agents/generic.md"
  cmp "$candidate/product.txt" "$project/product.txt"
  grep -Fx 'ready' "$candidate/product.txt" >/dev/null
  test "$(cat "$candidate/.claude/skills/beta/new.txt")" = 'new payload'
  grep -Fx 'Project-specific requirement.' "$candidate/docs/02-requirements.md" >/dev/null
  grep -Fx 'Historical reference: Clarity Framework v1.1.0.' "$candidate/docs/02-requirements.md" >/dev/null
  grep -F 'Clarity Framework v1.2.0' "$candidate/docs/02-requirements.md" >/dev/null
  grep -F "tag-object=$CLARITY_TARGET_OBJECT;" "$candidate/docs/00-ai-context.md" >/dev/null
  test "$(cat "$candidate/.agents/skills/third-party/SKILL.md")" = project-owned
  case "$profile" in beta|alpha,beta)
    test -z "$(git -C "$candidate" ls-files -- .agents/skills/beta .claude/skills/beta)" ;;
  esac
  case "$profile" in alpha,beta)
    test -z "$(git -C "$candidate" ls-files -- .agents/skills/alpha .claude/skills/alpha)" ;;
  esac
  git -C "$candidate" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm upgrade
  (cd "$candidate" && CLARITY_RELEASE_TAG="$CLARITY_TARGET_TAG" \
    CLARITY_RELEASE_OBJECT="$CLARITY_TARGET_OBJECT" CLARITY_RELEASE_SIGNER="$CLARITY_TARGET_SIGNER" \
    bash "$placement" --source "$repo" --restore)
  test -z "$(git -C "$candidate" status --porcelain)"
  (cd "$candidate" && bash "$cli" next) | grep -Fx 'journey=UJ-05'
done
printf 'PASS UJ-07 fixture: new starter, product preservation, authenticated restoration and continuation\n'
# Wrong signer, downgrade and changed templates fail before a candidate is created.
if CLARITY_TARGET_SIGNER="$other" prepare_upgrade "$lab/bad-upgrade" > "$lab/bad-upgrade.out" 2>&1; then
  printf 'FAIL upgrade: wrong signer accepted\n' >&2; exit 1
fi
test ! -e "$lab/bad-upgrade"
if CLARITY_TARGET_TAG="$CLARITY_RELEASE_TAG" CLARITY_TARGET_OBJECT="$CLARITY_RELEASE_OBJECT" \
  prepare_upgrade "$lab/same-upgrade" > "$lab/same-upgrade.out" 2>&1; then
  printf 'FAIL upgrade: non-forward release accepted\n' >&2; exit 1
fi
test ! -e "$lab/same-upgrade"
# A narrative version reference is not a framework marker and must not be normalized away.
printf '\nPrior example: Clarity Framework v1.3.0.\n' >> "$repo/templates/02-requirements.md"
git -C "$repo" add templates
git -C "$repo" commit -qm 'synthetic structural change'
git -C "$repo" -c gpg.format=openpgp -c "user.signingkey=$owner" tag -s v1.3.0 -m 'Structural fixture'
structural_object=$(git -C "$repo" rev-parse refs/tags/v1.3.0)
if CLARITY_TARGET_TAG=v1.3.0 CLARITY_TARGET_OBJECT="$structural_object" \
  prepare_upgrade "$lab/structural-upgrade" > "$lab/structural-upgrade.out" 2>&1; then
  printf 'FAIL upgrade: structural migration silently accepted\n' >&2; exit 1
fi
grep -F 'DOCS_REVIEW_REQUIRED:' "$lab/structural-upgrade.out" >/dev/null
test ! -e "$lab/structural-upgrade"
test -z "$(git -C "$project" status --porcelain)"
printf 'PASS upgrade: signed two-release candidates for all profiles, original unchanged, structural and trust guards\n'
# Documentation-only consumers intentionally have no starter and no managed runtime. A structural
# upgrade must still stamp their active AI Context and retain the user's independent project files.
docs_project="$lab/documentation-only"
mkdir -p "$docs_project/docs"
git -C "$docs_project" init -q
git -C "$docs_project" config user.name Fixture
git -C "$docs_project" config user.email fixture@example.invalid
printf '/.DS_Store\n' > "$docs_project/.gitignore"
cat > "$docs_project/docs/00-ai-context.md" <<CTX
| **Framework version** | Clarity Framework v1.1.0 |
| **Framework source** | tag=v1.1.0; tag-object=$CLARITY_RELEASE_OBJECT; commit=$runtime_commit; signer=$owner |
agents-starter: none
skills: none
skill-paths: .agents/skills, .claude/skills
CTX
printf 'User-owned instructions.\n' > "$docs_project/README.md"
git -C "$docs_project" add .gitignore docs/00-ai-context.md README.md
git -C "$docs_project" commit -qm 'documentation-only baseline'
docs_head=$(git -C "$docs_project" rev-parse HEAD)
docs_candidate="$lab/documentation-only-upgrade"
(cd "$docs_project" && bash "$upgrade" --base-source "$repo" --target-source "$repo" \
  --destination "$docs_candidate")
test "$(git -C "$docs_candidate" rev-parse HEAD)" = "$docs_head"
test "$(git -C "$docs_project" rev-parse HEAD)" = "$docs_head"
test ! -e "$docs_project/AGENTS.md" && test ! -e "$docs_project/CLAUDE.md"
test ! -e "$docs_candidate/AGENTS.md" && test ! -e "$docs_candidate/CLAUDE.md"
grep -F 'Clarity Framework v1.2.0' "$docs_candidate/docs/00-ai-context.md" >/dev/null
grep -F "tag-object=$CLARITY_TARGET_OBJECT;" "$docs_candidate/docs/00-ai-context.md" >/dev/null
grep -Fx 'User-owned instructions.' "$docs_candidate/README.md" >/dev/null
test -z "$(git -C "$docs_candidate" remote)"
printf 'PASS upgrade: documentation-only consumer without starter or managed skills\n'
# Exercise the common entry point with the real signed fixture, not a stub.
cli="$root/framework/scripts/clarity.sh"
# A hybrid clone has authentic files but a staged removal of an embedded path is not a
# verified Embedded placement. Unrelated dirty application files do not block verification.
(cd "$lab/consumer-clone" && bash "$cli" verify --source "$repo")
git -C "$lab/consumer-clone" rm --cached .agents/skills/alpha/SKILL.md >/dev/null
if (cd "$lab/consumer-clone" && bash "$cli" verify --source "$repo") > "$lab/cli-index" 2>&1; then
  printf 'FAIL CLI: staged embedded removal accepted\n' >&2; exit 1
fi
grep -F 'embedded index differs from HEAD' "$lab/cli-index" >/dev/null
git -C "$lab/consumer-clone" restore --staged -- .agents/skills/alpha/SKILL.md
printf 'local work\n' > "$lab/consumer-clone/unrelated.txt"
(cd "$lab/consumer-clone" && bash "$cli" verify --source "$repo")
test "$(cat "$lab/consumer-clone/unrelated.txt")" = 'local work'
# A committed deletion with identical bytes still present on disk must also fail.
git -C "$lab/consumer-clone" rm --cached .agents/skills/alpha/SKILL.md >/dev/null
git -C "$lab/consumer-clone" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm 'incomplete embedded fixture'
if (cd "$lab/consumer-clone" && bash "$cli" verify --source "$repo") > "$lab/cli-head" 2>&1; then
  printf 'FAIL CLI: incomplete committed embedded payload accepted\n' >&2; exit 1
fi
grep -F 'committed payload inventory differs' "$lab/cli-head" >/dev/null
test -f "$lab/consumer-clone/.agents/skills/alpha/SKILL.md"
(cd "$project" && bash "$cli" status) > "$lab/cli-status"
grep -Fx 'profile=external' "$lab/cli-status" >/dev/null
(cd "$project" && bash "$cli" verify --source "$repo") > "$lab/cli-verify"
grep -F 'authenticated recorded skill payload verified' "$lab/cli-verify" >/dev/null
# A fresh clone lacks local-only skills: verify must not install them.
git clone -q "$project" "$lab/cli-clone"
if (cd "$lab/cli-clone" && bash "$cli" verify --source "$repo") > "$lab/cli-missing" 2>&1; then
  printf 'FAIL CLI: missing runtime passed verification\n' >&2; exit 1
fi
test ! -e "$lab/cli-clone/.agents/skills/alpha"
(cd "$lab/cli-clone" && bash "$cli" restore --source "$repo")
(cd "$lab/cli-clone" && bash "$cli" verify --source "$repo")
test -z "$(git -C "$lab/cli-clone" status --porcelain)"
(cd "$project" && bash "$cli" update --base-source "$repo" --target-source "$repo" --destination "$lab/cli-upgrade")
test -z "$(git -C "$lab/cli-upgrade" remote)"
printf 'PASS CLI: authenticated verify, explicit restoration and candidate preparation\n'
printf 'verify-release-source-test: ok\n'
