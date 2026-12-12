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
printf 'verify-release-source-test: ok\n'
