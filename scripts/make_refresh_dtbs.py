#!/usr/bin/env python3
"""Split Image.gz-dtb into the kernel plus one DTB blob per refresh rate."""
import pathlib, struct, subprocess, sys, tempfile

RATES = (60, 63, 65, 67, 69)
PANELS = ("tianma_fhd_nt36672a", "ebbg_fhd_ft8719")

image, gz, out, tag = sys.argv[1:]
data = pathlib.Path(image).read_bytes()
size = pathlib.Path(gz).stat().st_size
out = pathlib.Path(out)
(out / "kernel").mkdir(parents=True, exist_ok=True)
(out / "dtb").mkdir(exist_ok=True)
(out / "kernel" / tag).write_bytes(data[:size])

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
                if subprocess.run(["fdtget", *prop], capture_output=True).returncode == 0:
                    subprocess.run(["fdtput", "-t", "u", *prop, str(rate)], check=True)
                    hits.add(panel)
            blob += f.read_bytes()
        assert hits == set(PANELS), "panel node missing: %s" % hits
        (out / "dtb" / ("%s-%d" % (tag, rate))).write_bytes(blob)
