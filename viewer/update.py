#!/usr/bin/env python3
"""Put the current case parts and screenshots into dongle-housing.html.

Run ../build.sh first if you changed a printed part, then: python3 viewer/update.py
Needs openscad (nix shell nixpkgs#openscad). Screenshots are screens/*.png, in the
order of the page's Screen menu.
"""
import base64, json, pathlib, re, struct, subprocess, tempfile

here = pathlib.Path(__file__).resolve().parent
root = here.parent
page = here / "dongle-housing.html"

def mesh(path):
    v = re.findall(r"vertex (\S+) (\S+) (\S+)", pathlib.Path(path).read_text())
    return base64.b64encode(b"".join(struct.pack("<3f", *map(float, p)) for p in v)).decode()

def printed(name):
    return mesh(root / "stl" / f"monitor-{name}.stl")

def part(name):  # parts that are only drawn, or need to be in place rather than on the print bed
    with tempfile.TemporaryDirectory() as d:
        out = f"{d}/p.stl"
        subprocess.run(["openscad", "-q", "-o", out, "-D", f'part="{name}"', str(root / "monitor.scad")], check=True)
        return mesh(out)

meshes = {
    "det": part("details"), "fr": part("centered_frame_placed"), "cb": printed("centered_bezel"),
    "kb": printed("keyboard_stand"), "sm": printed("small_keyboard_stand"),
    "shell": part("shell_upright"), "bezel": printed("bezel"), "stand": printed("stand"),
    "display": part("display"), "xiao": part("xiao"),
}
shots = ["data:image/png;base64," + base64.b64encode(p.read_bytes()).decode()
         for p in sorted((here / "screens").glob("*.png"))]

html = page.read_text()
html, a = re.subn(r"const M=\{[^}]*\}", lambda _: "const M=" + json.dumps(meshes), html)
html, b = re.subn(r"SHOTS=\[[^\]]*\]", lambda _: "SHOTS=" + json.dumps(shots), html)
assert a == b == 1, "the page's data was not found"
page.write_text(html)
print(f"updated {page.name}: {len(meshes)} parts, {len(shots)} screens")
