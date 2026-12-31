# Ubuntu Touch kernel for Samsung Galaxy A20E

Build automation for the Samsung Galaxy A20E (SM-A202F), using the LineageOS 17.1 `universal7885` kernel and A20E device tree as the baseline.

## Status

- Pinned kernel, device-tree, and GCC 6.3.1 toolchain sources
- Out-of-tree arm64 kernel builds
- Kernel images only; this is not yet a complete Ubuntu Touch port or flashable system image

## Quick start

```bash
./scripts/fetch-sources.sh
KERNEL_DEFCONFIG=lineage-17.1_defconfig ANDROID_MAJOR_VERSION=p ./scripts/build-kernel.sh
```

The build writes `arch/arm64/boot/Image` under `build/kernel` and copies it to `dist`.

Set `JOBS` to control parallelism, or override `KERNEL_SOURCE`, `TOOLCHAIN_DIR`, `BUILD_DIR`, and `OUTPUT_DIR` for a custom layout.

## GitHub Actions

The `kernel-build` workflow can be started manually with a defconfig and Android major version. It uploads the resulting kernel image as a workflow artifact.
