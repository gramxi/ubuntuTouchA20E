#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
output="$tmp/vendor/samsung/a20e"
mkdir -p "$output/proprietary/vendor/lib"
printf 'vendor/lib/libexample.so\n' > "$tmp/proprietary-files.txt"
printf 'blob\n' > "$output/proprietary/vendor/lib/libexample.so"
for file in Android.bp Android.mk BoardConfigVendor.mk a20e-vendor.mk; do
  printf '' > "$output/$file"
done

LINEAGE_ROOT="$tmp" PROPRIETARY_FILES="$tmp/proprietary-files.txt" "$root/scripts/validate-vendor-blobs.sh"
rm "$output/proprietary/vendor/lib/libexample.so"
if LINEAGE_ROOT="$tmp" PROPRIETARY_FILES="$tmp/proprietary-files.txt" "$root/scripts/validate-vendor-blobs.sh" >/dev/null 2>&1; then
  echo 'Validator accepted an incomplete vendor output' >&2
  exit 1
fi
printf 'Vendor blob validation self-test passed\n'
