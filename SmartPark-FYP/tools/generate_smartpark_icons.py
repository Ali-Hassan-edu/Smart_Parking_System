"""Generate the navy and teal SmartPark launcher and web icons."""

import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAVY = (2, 22, 37, 255)
TEAL = (20, 125, 120, 255)
CLEAR = (0, 0, 0, 0)


def png(width, height, pixels):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = b"".join(
        b"\x00" + b"".join(bytes(pixels[y * width + x]) for x in range(width))
        for y in range(height)
    )
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def draw(size, transparent=False, inset=0.22):
    background = CLEAR if transparent else NAVY
    pixels = [background] * (size * size)
    left = int(size * 0.34)
    top = int(size * inset)
    bottom = int(size * (1 - inset))
    thick = max(2, int(size * 0.09))
    right = int(size * 0.68)

    def paint(x, y):
        if 0 <= x < size and 0 <= y < size:
            pixels[y * size + x] = TEAL

    for y in range(top, bottom):
        for x in range(left, left + thick):
            paint(x, y)
    for y in range(top, top + thick):
        for x in range(left, right):
            paint(x, y)
    mid = top + (bottom - top) // 2
    for y in range(mid - thick // 2, mid + thick // 2):
        for x in range(left, right - thick // 3):
            paint(x, y)
    for y in range(top, mid):
        for x in range(right - thick, right):
            paint(x, y)
    return pixels


def write(path, size, transparent=False, inset=0.22):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png(size, size, draw(size, transparent, inset)))


def main():
    android = ROOT / "apps/smartpark/android/app/src/main/res"
    for folder, size in {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }.items():
        write(android / folder / "ic_launcher.png", size)
    write(android / "drawable-nodpi" / "smartpark_mark.png", 192, transparent=True, inset=0.18)
    web = ROOT / "apps/smartpark/web"
    write(web / "favicon.png", 32, inset=0.16)
    write(web / "icons/Icon-192.png", 192)
    write(web / "icons/Icon-512.png", 512)
    write(web / "icons/Icon-maskable-192.png", 192, inset=0.30)
    write(web / "icons/Icon-maskable-512.png", 512, inset=0.30)


if __name__ == "__main__":
    main()
