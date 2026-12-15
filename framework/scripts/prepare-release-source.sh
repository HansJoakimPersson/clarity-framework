#!/usr/bin/env sh
# Trusted owner-side source preparation; never run from an unauthenticated checkout.
# Usage: prepare-release-source.sh NEW_REPO_DIR TAG
# Optional CLARITY_RELEASE_CACHE: owner-controlled absolute directory of Git bundles.
# CLARITY_RELEASE_OFFLINE=1 requires an existing bundle. No trust is inferred from cache files.
set -eu
umask 077
die() { printf 'SOURCE BLOCKED: %s\n' "$*" >&2; exit 2; }
[ "$#" -eq 2 ] || die 'usage: prepare-release-source.sh NEW_REPO_DIR TAG'
dest=$1
tag=$2
oid=${CLARITY_RELEASE_OBJECT:-}
signer=${CLARITY_RELEASE_SIGNER:-}
cache=${CLARITY_RELEASE_CACHE:-}
offline=${CLARITY_RELEASE_OFFLINE:-0}
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
verify="$here/verify-release-source.sh"
[ -r "$verify" ] || die 'trusted colocated verifier missing'
printf '%s\n' "$tag" | grep -Ex 'v[0-9]+\.[0-9]+\.[0-9]+' >/dev/null || die 'stable tag pin required'
printf '%s\n' "$oid" | grep -Ex '[0-9a-f]{40}' >/dev/null || die 'full tag-object pin required'
printf '%s\n' "$signer" | grep -Ex '[0-9A-F]{40}' >/dev/null || die 'enrolled OpenPGP fingerprint required'
case "$offline" in 0|1) ;; *) die 'CLARITY_RELEASE_OFFLINE must be 0 or 1' ;; esac
bundle=''
source='https://github.com/HansJoakimPersson/clarity-framework'
if [ -n "$cache" ]; then
  case "$cache" in /*) ;; *) die 'cache directory must be absolute' ;; esac
  [ ! -L "$cache" ] || die 'cache root must not be a symlink'
  mkdir -p -- "$cache" || die 'cannot create cache root'
  [ -d "$cache" ] && [ -n "$(find "$cache" -prune -user "$(id -u)" -print)" ] || die 'cache root must be owner-controlled'
  bundle="$cache/$tag-$oid.bundle"
  [ ! -L "$bundle" ] || die 'cache entry must not be a symlink'
  if [ -e "$bundle" ]; then
    [ -f "$bundle" ] && [ -n "$(find "$bundle" -prune -user "$(id -u)" -print)" ] || die 'cache entry must be an owner-controlled regular file'
    source=$bundle
  fi
fi
[ "$offline" = 0 ] || [ "$source" = "$bundle" ] || die 'offline cache miss'
# Caller owns the parent temporary directory and cleanup. Refuse an existing destination.
mkdir -- "$dest" || die 'destination must be new'
export GIT_NO_REPLACE_OBJECTS=1
git init -q --template='' "$dest" || die 'cannot initialize destination'
ref="refs/tags/$tag"
git -C "$dest" -c core.hooksPath=/dev/null fetch --quiet --no-tags --no-recurse-submodules \
  "$source" "$ref:$ref" || die 'pinned source fetch failed (no alternate source tried)'
commit=$(sh "$verify" "$dest" "$tag") || die 'release authentication failed'
if [ -n "$bundle" ] && [ "$source" != "$bundle" ]; then
  # Only authenticated objects are cached. Hard-link publication is atomic and never replaces
  # an existing entry; a concurrent writer may win. No shared writable checkout is reused.
  staging=$(mktemp -d "$cache/.stage.XXXXXXXX") || die 'cannot stage cache entry'
  trap 'rm -rf -- "$staging"' EXIT
  trap 'exit 130' HUP INT TERM
  git -C "$dest" bundle create "$staging/release.bundle" "$ref" || die 'cannot create bundle'
  if ! ln "$staging/release.bundle" "$bundle" 2>/dev/null; then
    [ -f "$bundle" ] && [ ! -L "$bundle" ] && [ -n "$(find "$bundle" -prune -user "$(id -u)" -print)" ] || die 'cannot publish cache entry'
    printf '%s\n' 'SOURCE: concurrent cache entry retained; it will be authenticated on reuse' >&2
  fi
fi
printf '%s\n' "$commit"
