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

device_tree="${DEVICE_TREE_DIR:-$root/.sources/device_tree}"
vendor_lineage="${VENDOR_LINEAGE_DIR:-$root/.sources/vendor_lineage}"
adb_root="$tmp/adb-root"
fake_bin="$tmp/bin"
mkdir -p "$adb_root/vendor/lib" "$adb_root/product/app/ImsSettings" "$fake_bin"
printf 'vendor blob\n' > "$adb_root/vendor/lib/libexample.so"
printf 'ims apk\n' > "$adb_root/product/app/ImsSettings/ImsSettings.apk"
printf 'vendor/lib/libexample.so\napp/ImsSettings/ImsSettings.apk\n' > "$tmp/adb-proprietary-files.txt"
cat > "$fake_bin/adb" <<'__ADB__'
#!/usr/bin/env bash
set -euo pipefail
if [ "${1:-}" = get-state ]; then
  printf 'device\n'
  exit 0
fi
if [ "${1:-}" = pull ]; then
  src="$2"
  dest="$3"
  if [ -f "$ADB_ROOT$src" ]; then
    mkdir -p "$(dirname "$dest")"
    cp "$ADB_ROOT$src" "$dest"
    exit 0
  fi
  exit 1
fi
exit 0
__ADB__
chmod +x "$fake_bin/adb"
(
  cd "$root"
  PATH="$fake_bin:$PATH" ADB_ROOT="$adb_root" DEVICE_TREE_DIR="$device_tree" VENDOR_LINEAGE_DIR="$vendor_lineage" PROPRIETARY_FILES="$tmp/adb-proprietary-files.txt" WORK_DIR="$tmp/work" ./scripts/extract-vendor-blobs.sh adb
)
printf 'ADB partition fallback self-test passed\n'
