#!/usr/bin/env bash
# Signs a release with your key and attaches the two files a helper VM installs:
# svm-vmhelper.tar.gz and svm-vmhelper.tar.gz.sig:   scripts/sign-release.sh v0.1.0
# The Release workflow runs it when a release is published. It also works by hand on your own
# computer, before or after publishing. A draft has no tag yet, so for one it signs main; publish
# that draft with main as its target.
# The key: ~/Projects/.credentials/svm-vmhelper/release-key (or set SIGNING_KEY to its path).
# Needs git, gh and ssh-keygen.
set -euo pipefail
cd "$(dirname "$0")/.."
tag="${1:-}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
    echo "Usage: scripts/sign-release.sh v0.1.0" >&2; exit 1
}
key="${SIGNING_KEY:-$HOME/Projects/.credentials/svm-vmhelper/release-key}"
[[ -f "$key" ]] || {
    echo "No signing key at $key" >&2; exit 1
}

git fetch -q --tags origin
if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    ref="refs/tags/$tag"
else
    ref="refs/remotes/origin/main" # a draft: publishing it puts the tag here
fi
[[ "v$(git show "$ref:VERSION" | tr -d '[:space:]')" == "$tag" ]] || {
    echo "VERSION in $ref isn't ${tag#v}" >&2; exit 1
}

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
git archive --format=tar.gz --prefix=svm-vmhelper/ -o "$out/svm-vmhelper.tar.gz" "$ref"
ssh-keygen -Y sign -f "$key" -n svm-vmhelper-release "$out/svm-vmhelper.tar.gz"
git show "$ref:release-signers" >"$out/signers"
ssh-keygen -Y verify -f "$out/signers" -I svm-vmhelper-release -n svm-vmhelper-release \
    -s "$out/svm-vmhelper.tar.gz.sig" <"$out/svm-vmhelper.tar.gz" \
    || {
        echo "That key isn't in release-signers of $ref: the helper VM would refuse it." >&2; exit 1
    }
gh release upload "$tag" "$out/svm-vmhelper.tar.gz" "$out/svm-vmhelper.tar.gz.sig"
echo "Signed and attached to $tag."
