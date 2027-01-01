#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export KERNEL_DEFCONFIG=lineage-17.1_defconfig
export ANDROID_MAJOR_VERSION="${ANDROID_MAJOR_VERSION:-p}"

"$root/scripts/build-kernel.sh"

build_dir="${BUILD_DIR:-$root/build/kernel}"
output_dir="${OUTPUT_DIR:-$root/dist}"
dtbo_dir="$build_dir/arch/arm64/boot/dts/exynos/dtbo"

cp "$dtbo_dir/exynos7884B-a20e_eur_open_00.dtbo" "$output_dir/"
cp "$dtbo_dir/exynos7884B-a20e_eur_open_03.dtbo" "$output_dir/"
