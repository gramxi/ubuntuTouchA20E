#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lineage_root="${LINEAGE_ROOT:-}"
prop_list="${PROPRIETARY_FILES:-}"

if [ -z "$lineage_root" ]; then
  echo 'Set LINEAGE_ROOT to the staged or Halium source root' >&2
  exit 1
fi
if [ -z "$prop_list" ]; then
  device_tree="${DEVICE_TREE_DIR:-$root/.sources/device_tree}"
  prop_list="$device_tree/proprietary-files.txt"
fi

python3 "$root/scripts/validate_vendor_blobs.py" --root "$lineage_root" --list "$prop_list"
