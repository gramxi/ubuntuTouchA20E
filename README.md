# Ubuntu Touch kernel for Samsung Galaxy A20E

Build automation for the Samsung Galaxy A20E (SM-A202F), using the LineageOS 17.1 `universal7885` kernel and A20E device tree as the baseline.

## Status

- Pinned kernel, device-tree, and GCC 6.3.1 toolchain sources
- Out-of-tree arm64 kernel builds using `lineage-17.1_defconfig`
- Android P compatibility for the kernel's sdcardfs Kconfig
- Kernel image and European A20E DTBO variants
- Kernel images only; this is not yet a complete Ubuntu Touch port or flashable system image

## Quick start

```bash
./scripts/fetch-sources.sh
./scripts/build-a20e.sh
```

The build writes the kernel under `build/kernel` and copies the following files to `dist`:

- `kernel-lineage-17.1_defconfig`
- `exynos7884B-a20e_eur_open_00.dtbo`
- `exynos7884B-a20e_eur_open_03.dtbo`

Set `JOBS` to control parallelism, or override `KERNEL_SOURCE`, `TOOLCHAIN_DIR`, `BUILD_DIR`, and `OUTPUT_DIR` for a custom layout. The build uses `HOST_EXTRACFLAGS=-fcommon` and `KCFLAGS=-Wno-error -D__ANDROID__` by default for compatibility with modern host tools, the legacy kernel sources, and Android-specific kernel code. It builds the explicit `Image modules dtbs` targets, avoiding the kernel's legacy Python 2 `dtbo.img` packer.

## GitHub Actions

The `kernel-build` workflow runs on pushes and pull requests, and can also be started manually. It uploads the kernel and DTBO files as the `a20e-kernel` artifact.
