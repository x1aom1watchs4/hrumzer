#!/usr/bin/env python3
"""Generate the required 192x192 TERMINAL launcher icon using only stdlib."""
import math
import struct
import zlib
from pathlib import Path

SIZE = 192
pixels = bytearray()
for y in range(SIZE):
    pixels.append(0)  # PNG filter: None
    for x in range(SIZE):
        dx, dy = x - 95.5, y - 95.5
        d = math.sqrt(dx * dx + dy * dy)
        if d <= 76:
            rgba = (0, 0, 0, 255)
        elif d <= 82:
            rgba = (80, 220, 130, 255)
        else:
            rgba = (0, 0, 0, 255)
        # Simple centered T glyph, avoiding external fonts.
        if 62 <= x <= 129 and 66 <= y <= 79:
            rgba = (255, 255, 255, 255)
        elif 89 <= x <= 102 and 77 <= y <= 127:
            rgba = (255, 255, 255, 255)
        pixels.extend(rgba)

def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)

png = b"\x89PNG\r\n\x1a\n"
png += chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(bytes(pixels), 9))
png += chunk(b"IEND", b"")

out = Path(__file__).resolve().parents[1] / "src" / "common" / "icon.png"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_bytes(png)
print(f"Generated {out} ({len(png)} bytes)")
