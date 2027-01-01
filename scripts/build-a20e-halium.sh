#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ANDROID_MAJOR_VERSION=q
export KERNEL_CONFIG_FRAGMENT="$root/config/a20e-halium-10.0.fragment"
export BUILD_DIR="${BUILD_DIR:-$root/build/kernel-halium-10.0}"
export OUTPUT_DIR="${OUTPUT_DIR:-$root/dist-halium-10.0}"
export KERNEL_IMAGE_NAME=kernel-halium-10.0

"$root/scripts/build-a20e.sh"
