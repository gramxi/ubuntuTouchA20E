#!/usr/bin/env python3
import argparse
from pathlib import Path


def parse_destination(line):
    spec = line.split('|', 1)[0]
    if spec.startswith('-'):
        spec = spec[1:]
    rootfs = False
    if ';' in spec:
        spec, args = spec.split(';', 1)
        rootfs = args == 'rootfs'
    if ':' in spec:
        spec = spec.split(':', 1)[1]
    return spec.lstrip('/'), rootfs


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', required=True)
    parser.add_argument('--list', required=True, dest='file_list')
    args = parser.parse_args()

    root = Path(args.root)
    file_list = Path(args.file_list)
    vendor_dir = root / 'vendor/samsung/a20e'
    output_root = vendor_dir / 'proprietary'
    expected = set()

    for raw_line in file_list.read_text().splitlines():
        line = raw_line.strip()
        if not line or line.startswith('#'):
            continue
        destination, rootfs = parse_destination(line)
        if not destination:
            continue
        expected.add(output_root / ('rootfs' if rootfs else '') / destination)

    generated = [vendor_dir / name for name in ('Android.bp', 'Android.mk', 'BoardConfigVendor.mk', 'a20e-vendor.mk')]
    missing = sorted(path for path in expected if not path.exists())
    missing_generated = [path for path in generated if not path.exists()]

    if missing or missing_generated:
        for path in missing[:20]:
            print(f'Missing blob: {path}')
        if len(missing) > 20:
            print(f'... and {len(missing) - 20} more missing blobs')
        for path in missing_generated:
            print(f'Missing generated file: {path}')
        raise SystemExit(1)

    print(f'Validated {len(expected)} blob paths and {len(generated)} generated makefiles in {vendor_dir}')


if __name__ == '__main__':
    main()
