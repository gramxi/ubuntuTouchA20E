#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
kernel_source="${KERNEL_SOURCE:-$root/.sources/kernel}"
toolchain="${TOOLCHAIN_DIR:-$root/.sources/toolchain}"
fragment="$root/config/a20e-halium-10.0.fragment"
manifest="$root/halium/samsung_a20e.xml"

python3 -c 'import sys, xml.etree.ElementTree as ET; ET.parse(sys.argv[1])' "$manifest"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp "$kernel_source/arch/arm64/configs/lineage-17.1_defconfig" "$tmp/base.config"
(
  cd "$kernel_source"
  ./scripts/kconfig/merge_config.sh -m -O "$tmp" "$tmp/base.config" "$fragment"
)
export ANDROID_MAJOR_VERSION=q
make -C "$kernel_source" O="$tmp" ARCH=arm64 CROSS_COMPILE="$toolchain/bin/aarch64-linux-gnu-" olddefconfig
grep -q '^CONFIG_SOC_EXYNOS7885_ANDROID_VERSION_Q=y$' "$tmp/.config"
if grep -q '^CONFIG_SOC_EXYNOS7885_ANDROID_VERSION_P=y$' "$tmp/.config"; then
  echo 'Android P is still enabled in the Halium configuration' >&2
  exit 1
fi
grep -q '^CONFIG_MACH_EXYNOS7885_A20E_OPEN=y$' "$tmp/.config"
