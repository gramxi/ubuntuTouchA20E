# Ubuntu Touch for Samsung Galaxy A20E

Build automation for the Samsung Galaxy A20E (SM-A202F), using the LineageOS 17.1 `universal7885` kernel and A20E device tree as the baseline.

## Status

- Pinned kernel, device-tree, GCC 6.3.1 toolchain, and mkbootimg sources
- Out-of-tree arm64 kernel builds using `lineage-17.1_defconfig`
- Android P compatibility for the kernel's sdcardfs Kconfig
- Kernel image and European A20E DTBO variants
- Kernel, DTBO, and boot/recovery image packaging
- Halium 10.0/Q configuration and A20E device manifest scaffold
- Vendor-blob extraction and validation tooling
- A complete Ubuntu Touch system image is not yet available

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

## Boot and recovery images

After building the kernel, package images with a matching ramdisk:

```bash
RAMDISK_IMAGE=/path/to/ramdisk.cpio.gz \
RECOVERY_RAMDISK_IMAGE=/path/to/recovery-ramdisk.cpio.gz \
./scripts/package-a20e-images.sh
```

This writes `dist/boot.img` and `dist/recovery.img` using the A20E header version, board, addresses, command line, and recovery DTBO. The ramdisk arguments are optional; omitting `RAMDISK_IMAGE` matches the device tree's system-as-root configuration. A ramdisk must come from a compatible Android or Ubuntu Touch port and is not included here.

The packager enforces the 37,748,736-byte boot and 55,574,528-byte recovery partition limits. Override `BOOT_PARTITION_SIZE` or `RECOVERY_PARTITION_SIZE` only for a different layout. Use `python3 scripts/verify_boot_image.py dist/boot.img` to validate the header and layout.

Images made with a test ramdisk are for format validation only and are not flashable Ubuntu Touch images.

## Halium 10.0 scaffold

The [Halium 10.0 scaffold](halium/README.md) adds an Android Q kernel configuration fragment and an A20E device manifest. Build the Halium kernel with:

```bash
./scripts/fetch-sources.sh
./scripts/build-a20e-halium.sh
```

The existing `scripts/build-a20e.sh` path remains Android P by default. The Halium scaffold does not include proprietary blobs or a complete Ubuntu Touch rootfs. See the [vendor-blob instructions](halium/README.md#vendor-blobs) for extraction and validation.

## GitHub Actions

The `kernel-build` workflow runs on pushes and pull requests, and can also be started manually. It uploads the kernel and DTBO files as the `a20e-kernel` artifact and validates boot/recovery packaging with a synthetic ramdisk.
