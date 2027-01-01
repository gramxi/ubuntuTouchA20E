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

The manifest pins the A20E device tree, universal7885 kernel, Samsung hardware repository, and SLSI sepolicy repository to the revisions used by this project.

## Vendor blobs

The manifest does not include proprietary blobs. Extract them from matching SM-A202F Android 10 or LineageOS 17.1 firmware using the A20E device tree's `proprietary-files.txt` and `extract-files.sh`. Place the extracted files under `vendor/samsung/a20e` in the Halium source tree. Do not commit proprietary blobs to this repository.

## Remaining work

Halium device-specific board configuration, HAL integration, initramfs, rootfs, and final boot-image packaging still need to be completed. The scaffold does not produce a flashable Ubuntu Touch system by itself.
