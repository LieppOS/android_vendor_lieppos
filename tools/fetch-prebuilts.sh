#!/usr/bin/env bash
#
# Fetch and verify the pinned third-party prebuilts listed in
# vendor/lieppos/prebuilt/prebuilts.lock.
#
# Usage: vendor/lieppos/tools/fetch-prebuilts.sh <group>...   (e.g. microg aurora)
#
# A file is used only if its SHA-256 matches the lock file, and for APKs, if
# its signing certificate matches the pinned upstream signer as well. Already
# present files are re-verified, never trusted blindly. Failed downloads are
# deleted so the build cannot pick them up.
#
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"     # vendor/lieppos
LOCK="$HERE/prebuilt/prebuilts.lock"
TOP="$(cd "$HERE/../.." && pwd)"

[ $# -gt 0 ] || { echo "usage: $0 <group>..." >&2; exit 2; }

find_apksigner() {
    local c
    for c in "${APKSIGNER_JAR:-}" \
             "$TOP/prebuilts/sdk/tools/linux/lib/apksigner.jar" \
             "${ANDROID_BUILD_TOP:-/nonexistent}/prebuilts/sdk/tools/linux/lib/apksigner.jar"; do
        [ -n "$c" ] && [ -r "$c" ] && { echo "$c"; return 0; }
    done
    return 1
}

signer_of() {
    java -jar "$APKSIGNER" verify --print-certs "$1" 2>/dev/null \
        | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -n1
}

verify() {    # path sha256 signer -> 0 if valid
    local f=$1 want_sha=$2 want_signer=$3 got
    [ -f "$f" ] || return 1
    got=$(sha256sum "$f" | cut -d' ' -f1)
    if [ "$got" != "$want_sha" ]; then
        echo "  sha256 mismatch: $f" >&2
        echo "    expected $want_sha" >&2
        echo "    got      $got" >&2
        return 1
    fi
    if [ "$want_signer" != "-" ]; then
        got=$(signer_of "$f")
        if [ "$got" != "$want_signer" ]; then
            echo "  signer mismatch: $f" >&2
            echo "    expected $want_signer" >&2
            echo "    got      ${got:-<unsigned or invalid>}" >&2
            return 1
        fi
    fi
    return 0
}

APKSIGNER=""
rc=0
for group in "$@"; do
    found=0
    while read -r g path sha signer url; do
        [ -z "${g:-}" ] && continue
        case "$g" in \#*) continue ;; esac
        [ "$g" = "$group" ] || continue
        found=1
        if [ "$signer" != "-" ] && [ -z "$APKSIGNER" ]; then
            APKSIGNER=$(find_apksigner) || { echo "apksigner.jar not found (set APKSIGNER_JAR)" >&2; exit 1; }
        fi
        dest="$HERE/$path"
        if verify "$dest" "$sha" "$signer" 2>/dev/null; then
            echo "ok       $path"
            continue
        fi
        mkdir -p "$(dirname "$dest")"
        echo "fetch    $path"
        tmp="$dest.part"
        rm -f "$tmp"
        if ! curl -fL --retry 3 --proto '=https' --tlsv1.2 -sS -o "$tmp" "$url"; then
            echo "  download failed: $url" >&2
            rm -f "$tmp"; rc=1; continue
        fi
        if verify "$tmp" "$sha" "$signer"; then
            mv -f "$tmp" "$dest"
            echo "verified $path"
        else
            rm -f "$tmp" "$dest"; rc=1
        fi
    done < "$LOCK"
    [ "$found" = 1 ] || { echo "unknown group: $group" >&2; rc=1; }
done
exit $rc
