# Halium 10.0 scaffold for SM-A202F

## Kernel configuration

`config/a20e-halium-10.0.fragment` disables the Android P platform option and enables Android Q for the Exynos 7885 A20E kernel. Build the Halium kernel with:

```bash
./scripts/fetch-sources.sh
./scripts/build-a20e-halium.sh
```

The Halium build uses `ANDROID_MAJOR_VERSION=q` and writes to `dist-halium-10.0` by default. The existing `scripts/build-a20e.sh` path remains Android P by default.

## Device manifest

Initialize a Halium 10.0 source tree and add the device manifest:

```bash
repo init -u https://github.com/Halium/android -b halium-10.0 --depth=1
mkdir -p halium/devices/manifests
cp halium/samsung_a20e.xml halium/devices/manifests/
./halium/devices/setup samsung_a20e
```

The manifest pins the A20E device tree, universal7885 kernel, Samsung hardware repository, SLSI sepolicy repository, and LineageOS extraction-tools repository to the revisions used by this project.

## Vendor blobs

The manifest does not include proprietary blobs. After fetching the pinned sources, extract them from a matching SM-A202F Android 10 or LineageOS 17.1 system:

```bash
./scripts/fetch-sources.sh
./scripts/extract-vendor-blobs.sh /path/to/extracted/system
```

Use `./scripts/extract-vendor-blobs.sh adb` to extract from a connected device instead. ADB extraction tries `/system`, `/vendor`, `/product`, `/system_ext`, and `/odm` paths. The source must be `adb` or an extracted Android system directory; OTA zip images are not accepted by this wrapper. The script stages the device tree and LineageOS extraction tools in a temporary directory, extracts the blobs, and validates every path in `proprietary-files.txt` plus the generated vendor makefiles. The output location is printed at the end.

To validate an existing Halium tree without extracting again:

```bash
LINEAGE_ROOT=/path/to/halium ./scripts/validate-vendor-blobs.sh
```

`PROPRIETARY_FILES` can override the blob list for testing. Do not commit proprietary blobs to this repository.

## Remaining work

Halium device-specific board configuration, HAL integration, initramfs, rootfs, and final boot-image packaging still need to be completed. The scaffold does not produce a flashable Ubuntu Touch system by itself.
