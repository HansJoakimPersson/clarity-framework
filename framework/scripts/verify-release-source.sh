#!/usr/bin/env sh
# Trusted owner-side verifier. Never execute a copy from an unverified checkout.
# Usage: CLARITY_RELEASE_OBJECT=... CLARITY_RELEASE_SIGNER=... sh verify-release-source.sh REPO TAG
set -eu
[ "$#" -eq 2 ] || { printf '%s\n' 'Usage: verify-release-source.sh REPO TAG' >&2; exit 2; }

# clarity-verify-release:start
# Run from the trusted owner environment, never from downloaded project code.
clarity_verified_commit() (
  set -eu
  reject() { printf 'REJECT: %s\n' "$*" >&2; exit 1; }
  repo=$1
  tag=$2
  oid=${CLARITY_RELEASE_OBJECT:-}
  signer=${CLARITY_RELEASE_SIGNER:-}
  printf '%s\n' "$tag" | grep -Ex 'v[0-9]+\.[0-9]+\.[0-9]+' >/dev/null || reject 'stable tag pin required'
  printf '%s\n' "$oid" | grep -Ex '[0-9a-f]{40}' >/dev/null || reject 'full tag-object pin required'
  printf '%s\n' "$signer" | grep -Ex '[0-9A-F]{40}' >/dev/null || reject 'enrolled OpenPGP fingerprint required'
  export GIT_NO_REPLACE_OBJECTS=1
  actual=$(git -C "$repo" rev-parse --verify "refs/tags/$tag") || reject 'tag missing'
  [ "$actual" = "$oid" ] || reject 'tag ref differs from owner pin'
  [ "$(git -C "$repo" cat-file -t "$oid")" = tag ] || reject 'annotated tag required'
  raw=$(git -C "$repo" cat-file tag "$oid") || reject 'tag unreadable'
  commit=$(printf '%s\n' "$raw" | sed -n '1s/^object //p')
  printf '%s\n' "$commit" | grep -Ex '[0-9a-f]{40}' >/dev/null || reject 'invalid target'
  [ "$(printf '%s\n' "$raw" | sed -n '2p')" = 'type commit' ] || reject 'direct commit required'
  [ "$(printf '%s\n' "$raw" | sed -n '3p')" = "tag $tag" ] || reject 'embedded tag name differs'
  [ "$(git -C "$repo" cat-file -t "$commit")" = commit ] || reject 'commit missing'
  status=$(git -C "$repo" -c gpg.format=openpgp -c gpg.program=gpg -c gpg.openpgp.program=gpg verify-tag --raw "$oid" 2>&1) || reject 'signature invalid or key unavailable'
  printf '%s\n' "$status" | awk -v expected="$signer" '
    $1=="[GNUPG:]" && $2 ~ /^(BADSIG|ERRSIG|NO_PUBKEY|REVKEYSIG|EXPKEYSIG|EXPSIG|KEYEXPIRED|SIGEXPIRED|FAILURE)$/ { bad=1 }
    $1=="[GNUPG:]" && $2=="VALIDSIG" {
      n++; if (NF >= 12 && $12==expected) valid++
      else if (NF==11 && $3==expected) valid++
    }
    END { exit !(bad != 1 && n==1 && valid==1) }
  ' || reject 'signature does not match enrolled primary fingerprint'
  printf '%s\n' "$commit"
)
# clarity-verify-release:end

clarity_verified_commit "$1" "$2"
