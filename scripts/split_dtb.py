#!/usr/bin/env python3
"""Split Image.gz-dtb into the kernel (kernel/Image.gz) and its DTBs (dtb/<tag>)."""
import pathlib, sys, zlib

image, out, tag = sys.argv[1:]
data = pathlib.Path(image).read_bytes()
dec = zlib.decompressobj(31)
dec.decompress(data)
assert dec.eof and dec.unused_data[:4] == b"\xd0\x0d\xfe\xed", "no DTB after the gzip stream"
size = len(data) - len(dec.unused_data)
out = pathlib.Path(out)
(out / "kernel").mkdir(parents=True, exist_ok=True)
(out / "dtb").mkdir(exist_ok=True)
if not (out / "kernel" / "Image.gz").exists():
    (out / "kernel" / "Image.gz").write_bytes(data[:size])
(out / "dtb" / tag).write_bytes(data[size:])
