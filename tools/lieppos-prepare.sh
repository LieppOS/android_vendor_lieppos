#!/usr/bin/env bash
#
# Prepare a LineageOS 24 tree for a LieppOS device build of one flavor.
# Run from the top of the Android tree (vendor/lieppos must be present there).
#
#   vendor/lieppos/tools/lieppos-prepare.sh <personal|semi|vanilla> [device dir]
#
# 1. Applies the platform patch series idempotently: first
#    vendor/lieppos/patches/lineage-24/<project>/*.patch, then, if a device dir
#    (e.g. device/ulefone/gq5012bf1) is given, <device dir>/patches/<project>/*.patch.
#    <project> is the tree path with '/' -> '_' (a leading platform_ is dropped).
#    The applied part of each series is skipped, the rest is applied in order;
#    a patch that neither is applied nor applies cleanly is an error.
# 2. Fetches and verifies the flavor's pinned prebuilts (tools/fetch-prebuilts.sh).
#
set -euo pipefail

FLAVOR=${1:-}
case "$FLAVOR" in personal|semi|vanilla) ;; *)
    echo "usage: $0 <personal|semi|vanilla> [device dir]" >&2; exit 2 ;;
esac
DEVICE_DIR=${2:-}

TOP=$(pwd)
VL="$TOP/vendor/lieppos"
[ -f "$VL/config/common_full_phone.mk" ] || { echo "run from the Android tree top (vendor/lieppos missing)" >&2; exit 1; }
export APKSIGNER_JAR="${APKSIGNER_JAR:-$TOP/prebuilts/sdk/tools/linux/lib/apksigner.jar}"

git_() { git -c safe.directory='*' "$@"; }

# --- 1. platform patches ------------------------------------------------------
# Whether the given patches are all applied to the work tree of project dir $1.
# Checked as a series, last patch first, on a scratch copy of the index: a later
# patch may change the context of an earlier one, so reverse-checking the
# earlier one alone against the work tree would wrongly fail.
series_applied() {
    local dir=$1; shift
    local idx f i ok=1 paths=()
    idx=$(mktemp)
    cp "$(git_ -C "$dir" rev-parse --path-format=absolute --git-path index)" "$idx"
    while IFS= read -r f; do
        if [ -e "$dir/$f" ] || git_ -C "$dir" ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then
            paths+=("$f")
        fi
    done < <(sed -n -e 's|^+++ b/||p' -e 's|^--- a/||p' "$@" | cut -f1 | sort -u)
    GIT_INDEX_FILE=$idx git_ -C "$dir" add -A -- "${paths[@]}" 2>/dev/null || ok=0
    for ((i = $#; i >= 1 && ok; i--)); do
        GIT_INDEX_FILE=$idx git_ -C "$dir" apply --cached -R "${!i}" 2>/dev/null || ok=0
    done
    rm -f "$idx"
    [ "$ok" = 1 ]
}

# Apply the series in patch dir $1 to its project: skip the longest applied
# prefix, apply the rest in order, fail on a patch that does not apply.
apply_series() {
    local dir=$1 project k p
    local patches=("$dir"*.patch)
    [ -f "${patches[0]}" ] || return 0
    project=$(basename "$dir" | sed -e 's/^platform_//' -e 's;_;/;g')
    [ -d "$TOP/$project" ] || { echo "patch target $project missing" >&2; exit 1; }
    for ((k = ${#patches[@]}; k > 0; k--)); do
        series_applied "$TOP/$project" "${patches[@]:0:k}" && break
    done
    for p in "${patches[@]:0:k}"; do
        echo "patch    applied  $project: $(basename "$p")"
    done
    for p in "${patches[@]:k}"; do
        if git_ -C "$TOP/$project" apply --check "$p" 2>/dev/null; then
            git_ -C "$TOP/$project" apply "$p"
            echo "patch    APPLIED  $project: $(basename "$p")"
        else
            echo "patch    CONFLICT $project: $(basename "$p")" >&2
            exit 1
        fi
    done
}

patch_dirs=("$VL/patches/lineage-24"/*/)
if [ -n "$DEVICE_DIR" ]; then
    [ -d "$TOP/$DEVICE_DIR" ] || { echo "device dir $DEVICE_DIR missing" >&2; exit 1; }
    [ -d "$TOP/$DEVICE_DIR/patches" ] && patch_dirs+=("$TOP/$DEVICE_DIR/patches"/*/)
fi
for dir in "${patch_dirs[@]}"; do
    [ -d "$dir" ] && apply_series "$dir"
done

# --- 2. prebuilts -------------------------------------------------------------
case "$FLAVOR" in
    personal|semi) "$VL/tools/fetch-prebuilts.sh" microg aurora ;;
esac
