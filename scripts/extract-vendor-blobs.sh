#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
device_tree="${DEVICE_TREE_DIR:-$root/.sources/device_tree}"
vendor_lineage="${VENDOR_LINEAGE_DIR:-$root/.sources/vendor_lineage}"
source="${1:-adb}"
prop_list="${PROPRIETARY_FILES:-$device_tree/proprietary-files.txt}"

device_tree="$(realpath "$device_tree")"
vendor_lineage="$(realpath "$vendor_lineage")"
prop_list="$(realpath "$prop_list")"

for required in "$device_tree/extract-files.sh" "$device_tree/setup-makefiles.sh" "$device_tree/proprietary-files.txt" "$vendor_lineage/build/tools/extract_utils.sh" "$prop_list"; do
  if [ ! -f "$required" ]; then
    echo "Required file is missing: $required" >&2
    exit 1
  fi
done

if [ "$source" = adb ]; then
  if ! command -v adb >/dev/null 2>&1 || ! adb get-state >/dev/null 2>&1; then
    echo 'No adb device is online' >&2
    exit 1
  fi
  if ! command -v git >/dev/null 2>&1; then
    echo 'git is required for ADB extraction' >&2
    exit 1
  fi
else
  if [ ! -d "$source" ]; then
    echo 'Source must be adb or an extracted Android system directory' >&2
    exit 1
  fi
  source="$(realpath "$source")"
fi

work_root="${WORK_DIR:-/tmp}"
mkdir -p "$work_root"
stage="$(mktemp -d "$work_root/a20e-vendor.XXXXXX")"
mkdir -p "$stage/device/samsung/a20e" "$stage/vendor"
(
  cd "$device_tree"
  tar --exclude=.git -cf - .
) | (
  cd "$stage/device/samsung/a20e"
  tar -xf -
)
if [ "$source" = adb ]; then
  mkdir -p "$stage/vendor/lineage/build/tools"
  cp "$vendor_lineage/build/tools/extract_utils.sh" "$stage/vendor/lineage/build/tools/extract_utils.sh"
  git -C "$stage/vendor/lineage" apply --unidiff-zero "$root/patches/adb-vendor-paths.patch"
else
  ln -s "$vendor_lineage" "$stage/vendor/lineage"
fi
chmod +x "$stage/device/samsung/a20e/extract-files.sh" "$stage/device/samsung/a20e/setup-makefiles.sh"
if [ "$prop_list" != "$device_tree/proprietary-files.txt" ]; then
  cp "$prop_list" "$stage/device/samsung/a20e/proprietary-files.txt"
fi

(
  cd "$stage"
  ./device/samsung/a20e/extract-files.sh "$source"
)
LINEAGE_ROOT="$stage" PROPRIETARY_FILES="$stage/device/samsung/a20e/proprietary-files.txt" "$root/scripts/validate-vendor-blobs.sh"
printf 'Vendor blobs extracted to %s\n' "$stage/vendor/samsung/a20e"
