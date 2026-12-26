#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
root=$PWD
checkout="$root/.work/gearmulator"
patch="$root/patches/gearmulator.patch"
upstream=${GEARMULATOR_URL:-https://github.com/dsp56300/gearmulator.git}
revision=e95533538aedddf03661bdb653dfe5c3c0f50f9e

case "$1" in
    fetch)
        if [[ ! -e "$checkout" ]]; then
            git clone --no-checkout "$upstream" "$checkout"
            git -C "$checkout" checkout --detach "$revision"
        fi
        ;;
    patch) ;;
    *) exit 2 ;;
esac

if [[ ! -e "$checkout/.git" ]] || [[ $(git -C "$checkout" rev-parse HEAD) != "$revision" ]]; then
    echo "Expected Gearmulator at $revision in $checkout. Move the existing checkout aside and retry." >&2
    exit 1
fi

if [[ "$1" == fetch ]]; then
    git -C "$checkout" submodule update --init --recursive
elif git -C "$checkout" apply --reverse --check "$patch" 2>/dev/null; then
    echo "Gearmulator patch already applied."
else
    git -C "$checkout" diff --quiet --ignore-submodules=none &&
        git -C "$checkout" diff --cached --quiet --ignore-submodules=none || {
        echo "Checkout has other tracked changes; refusing to apply the patch." >&2
        exit 1
    }
    git -C "$checkout" apply --check --whitespace=error "$patch"
    git -C "$checkout" apply --whitespace=error "$patch"
fi
