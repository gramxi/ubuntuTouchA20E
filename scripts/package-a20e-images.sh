#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
kernel_image="${KERNEL_IMAGE:-$root/dist/kernel-lineage-17.1_defconfig}"
ramdisk_image="${RAMDISK_IMAGE:-}"
recovery_kernel_image="${RECOVERY_KERNEL_IMAGE:-$kernel_image}"
recovery_ramdisk_image="${RECOVERY_RAMDISK_IMAGE:-}"
device_tree="${DEVICE_TREE_DIR:-$root/.sources/device_tree}"
recovery_dtbo="${RECOVERY_DTBO:-$device_tree/prebuilt/recovery_dtbo}"
output_dir="${OUTPUT_DIR:-$root/dist}"
boot_output="${BOOT_OUTPUT:-$output_dir/boot.img}"
recovery_output="${RECOVERY_OUTPUT:-$output_dir/recovery.img}"
boot_partition_size="${BOOT_PARTITION_SIZE:-37748736}"
recovery_partition_size="${RECOVERY_PARTITION_SIZE:-55574528}"
cmdline="${CMDLINE:-androidboot.hardware=exynos7884B androidboot.selinux=permissive}"
os_version="${OS_VERSION:-10}"
os_patch_level="${OS_PATCH_LEVEL:-2020-09-01}"

for input in "$kernel_image" "$recovery_dtbo"; do
  if [ ! -s "$input" ]; then
    echo "Required input is missing or empty: $input" >&2
    exit 1
  fi
done
for input in "$ramdisk_image" "$recovery_ramdisk_image"; do
  if [ -n "$input" ] && [ ! -s "$input" ]; then
    echo "Ramdisk is missing or empty: $input" >&2
    exit 1
  fi
done

mkdir -p "$output_dir"
common_args=(
  --recovery_dtbo "$recovery_dtbo"
  --header_version 1
  --board SRPSB12A003
  --pagesize 2048
  --base 0x10000000
  --kernel_offset 0x00008000
  --ramdisk_offset 0x01000000
  --tags_offset 0x00000100
  --cmdline "$cmdline"
  --os_version "$os_version"
  --os_patch_level "$os_patch_level"
)

package_image() {
  local output="$1"
  local kernel="$2"
  local ramdisk="$3"
  local args=(--kernel "$kernel" -o "$output" "${common_args[@]}")
  if [ -n "$ramdisk" ]; then
    args+=(--ramdisk "$ramdisk")
  fi
  python3 "$root/scripts/mkbootimg.py" "${args[@]}"
}

check_size() {
  local image="$1"
  local maximum="$2"
  local size
  size="$(stat -c %s "$image")"
  if [ "$size" -gt "$maximum" ]; then
    echo "$image is $size bytes; partition limit is $maximum bytes" >&2
    return 1
  fi
}

package_image "$boot_output" "$kernel_image" "$ramdisk_image"
check_size "$boot_output" "$boot_partition_size"

if [ -n "$recovery_ramdisk_image" ]; then
  package_image "$recovery_output" "$recovery_kernel_image" "$recovery_ramdisk_image"
  check_size "$recovery_output" "$recovery_partition_size"
fi

printf 'Created %s\n' "$boot_output"
if [ -n "$recovery_ramdisk_image" ]; then
  printf 'Created %s\n' "$recovery_output"
fi
