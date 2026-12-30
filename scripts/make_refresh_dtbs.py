#!/usr/bin/env python3
"""Split Image.gz-dtb into the kernel plus one DTB blob per refresh rate."""
import pathlib, struct, subprocess, sys, tempfile, zlib

RATES = (60, 65, 70, 80, 90, 100, "dyn")
# "dyn": panel runs at the highest rate here, the driver stretches VFP for the rest.
DYN_RATES = (60, 65, 90)
PANELS = ("tianma_fhd_nt36672a", "ebbg_fhd_ft8719")

image, out, tag = sys.argv[1:]
data = pathlib.Path(image).read_bytes()
# The kernel is relinked between the two GPU builds, so find where this image's
# own gzip stream ends instead of trusting the size of the last Image.gz.
dec = zlib.decompressobj(31)
dec.decompress(data)
assert dec.eof and dec.unused_data, "no DTB after the gzip stream"
size = len(data) - len(dec.unused_data)
out = pathlib.Path(out)
(out / "kernel").mkdir(parents=True, exist_ok=True)
(out / "dtb").mkdir(exist_ok=True)
if not (out / "kernel" / "Image.gz").exists():
    (out / "kernel" / "Image.gz").write_bytes(data[:size])

dtbs, pos = [], size
while pos < len(data):
    magic, length = struct.unpack(">II", data[pos:pos + 8])
    assert magic == 0xD00DFEED and length, "bad DTB at %d" % pos
    dtbs.append(data[pos:pos + length])
    pos += length

with tempfile.TemporaryDirectory() as tmp:
    f = pathlib.Path(tmp, "x.dtb")
    for rate in RATES:
        blob, hits = b"", set()
        for dtb in dtbs:
            f.write_bytes(dtb)
            for panel in PANELS:
                node = ("/soc/qcom,mdss_dsi_%s_video/"
                        "qcom,mdss-dsi-display-timings/timing@0" % panel)
                prop = [str(f), node, "qcom,mdss-dsi-panel-framerate"]
                hz = max(DYN_RATES) if rate == "dyn" else rate
                if subprocess.run(["fdtget", *prop], capture_output=True).returncode == 0:
                    subprocess.run(["fdtput", "-t", "u", *prop, str(hz)], check=True)
                    if rate == "dyn":
                        base = [str(f), "/soc/qcom,mdss_dsi_%s_video" % panel]
                        subprocess.run(["fdtput", *base, "qcom,mdss-dsi-pan-enable-dynamic-fps"], check=True)
                        subprocess.run(["fdtput", "-t", "s", *base, "qcom,mdss-dsi-pan-fps-update",
                                        "dfps_immediate_porch_mode_vfp"], check=True)
                        subprocess.run(["fdtput", "-t", "u", *base, "qcom,dsi-supported-dfps-list",
                                        *map(str, DYN_RATES)], check=True)
                    hits.add(panel)
            blob += f.read_bytes()
        assert hits == set(PANELS), "panel node missing: %s" % hits
        (out / "dtb" / ("%s-%s" % (tag, rate))).write_bytes(blob)
