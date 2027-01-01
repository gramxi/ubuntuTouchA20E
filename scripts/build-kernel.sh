#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
: "${KERNEL_DEFCONFIG:?Set KERNEL_DEFCONFIG}"
: "${ANDROID_MAJOR_VERSION:?Set ANDROID_MAJOR_VERSION}"

kernel_source="${KERNEL_SOURCE:-$root/.sources/kernel}"
toolchain="${TOOLCHAIN_DIR:-$root/.sources/toolchain}"
build_dir="${BUILD_DIR:-$root/build/kernel}"
output_dir="${OUTPUT_DIR:-$root/dist}"
jobs="${JOBS:-$(nproc)}"
cross_compile="${CROSS_COMPILE:-$toolchain/bin/aarch64-linux-gnu-}"
config_fragment="${KERNEL_CONFIG_FRAGMENT:-}"
image_name="${KERNEL_IMAGE_NAME:-kernel-$KERNEL_DEFCONFIG}"

export ANDROID_MAJOR_VERSION
export HOST_EXTRACFLAGS="${HOST_EXTRACFLAGS:--fcommon}"
export KCFLAGS="${KCFLAGS:--Wno-error} -D__ANDROID__"
mkdir -p "$build_dir" "$output_dir"

make -C "$kernel_source" O="$build_dir" ARCH=arm64 CROSS_COMPILE="$cross_compile" "$KERNEL_DEFCONFIG"
if [ -n "$config_fragment" ]; then
  (
    cd "$kernel_source"
    ./scripts/kconfig/merge_config.sh -m -O "$build_dir" "$build_dir/.config" "$config_fragment"
  )
fi
make -C "$kernel_source" O="$build_dir" ARCH=arm64 CROSS_COMPILE="$cross_compile" olddefconfig
make -C "$kernel_source" O="$build_dir" ARCH=arm64 CROSS_COMPILE="$cross_compile" -j"$jobs" Image modules dtbs
cp "$build_dir/arch/arm64/boot/Image" "$output_dir/$image_name"
