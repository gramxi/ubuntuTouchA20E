#!/usr/bin/env python3
import struct
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: verify_boot_image.py IMAGE")

path = sys.argv[1]
with open(path, "rb") as image:
    header = image.read(1648)
    if len(header) != 1648:
        raise SystemExit(f"{path}: incomplete boot header")
    if header[:8] != b"ANDROID!":
        raise SystemExit(f"{path}: invalid boot magic")

    fields = struct.unpack_from("<10I", header, 8)
    kernel_size, kernel_addr, ramdisk_size, ramdisk_addr, second_size, _, tags_addr, page_size, header_version, _ = fields
    board = header[48:64].split(b"\0", 1)[0].decode("ascii")
    recovery_dtbo_size, recovery_dtbo_offset, header_size = struct.unpack_from("<IQI", header, 1632)

    if header_version != 1:
        raise SystemExit(f"{path}: expected header version 1, got {header_version}")
    if header_size != 1648:
        raise SystemExit(f"{path}: invalid header size {header_size}")
    if page_size != 2048:
        raise SystemExit(f"{path}: expected page size 2048, got {page_size}")
    if board != "SRPSB12A003":
        raise SystemExit(f"{path}: unexpected board {board}")
    if kernel_addr != 0x10008000 or tags_addr != 0x10000100:
        raise SystemExit(f"{path}: unexpected kernel or tags address")
    if ramdisk_size and ramdisk_addr != 0x11000000:
        raise SystemExit(f"{path}: unexpected ramdisk address")
    if not kernel_size or not recovery_dtbo_size:
        raise SystemExit(f"{path}: kernel and recovery DTBO are required")

    pages = lambda size: (size + page_size - 1) // page_size
    expected_dtbo_offset = page_size + pages(kernel_size) * page_size + pages(ramdisk_size) * page_size + pages(second_size) * page_size
    if recovery_dtbo_offset != expected_dtbo_offset:
        raise SystemExit(f"{path}: invalid recovery DTBO offset")

    image.seek(0, 2)
    image_size = image.tell()
    if recovery_dtbo_offset + recovery_dtbo_size > image_size:
        raise SystemExit(f"{path}: truncated recovery DTBO")

print(f"{path}: valid A20E boot header v1; kernel={kernel_size}, ramdisk={ramdisk_size}, recovery_dtbo={recovery_dtbo_size}")
