#!/usr/bin/env python3
"""Regenerate every Handcrafted slice-1 decided asset procedurally.

Upstream textures/models/lang are All Rights Reserved (Terrarium Licence,
Non-Code), so NOTHING is read from the jar here: colours are chosen below,
pixels are synthesised deterministically (seeded per wood), and models/lang/
recipes are written from the table-family rules in src/runtime.rs.
`--check` regenerates in memory and fails if any file on disk differs.
"""
import hashlib
import json
import random
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WOODS = ["acacia", "bamboo", "birch", "cherry", "crimson", "dark_oak", "jungle",
         "mangrove", "oak", "spruce", "warped"]
# Invented base plank colours (our palette, not sampled from the jar).
PALETTE = {
    "acacia": (168, 92, 50), "bamboo": (196, 176, 96), "birch": (214, 196, 150),
    "cherry": (216, 164, 140), "crimson": (140, 40, 48), "dark_oak": (88, 62, 34),
    "jungle": (170, 128, 66), "mangrove": (120, 74, 52), "oak": (178, 144, 88),
    "spruce": (106, 82, 50), "warped": (64, 128, 128),
}
DISPLAY = {w: w.replace("_", " ").title() for w in WOODS}


def png_rgb16(pixels):
    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)
    raw = b"".join(b"\x00" + b"".join(bytes(px) for px in row) for row in pixels)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 16, 16, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def table_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-table-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def face(tex="#wood"):
    return {"texture": tex, "uv": [0, 0, 16, 16]}


def box(frm, to):
    return {"from": frm, "to": to, "faces": {d: face() for d in
            ("north", "south", "east", "west", "up", "down")}}


def model():
    legs = [box([1, 0, 1], [3, 14, 3]), box([13, 0, 1], [15, 14, 3]),
            box([1, 0, 13], [3, 14, 13]), box([13, 0, 13], [15, 14, 13])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None}, "elements": [box([0, 14, 0], [16, 16, 16])] + legs}


def files():
    out = {}
    lang = {}
    a = ROOT / "assets/handcrafted"
    d = ROOT / "data/handcrafted"
    for w in WOODS:
        t = f"{w}_table"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Table"
        m = model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = table_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks", "/": "minecraft:stick"},
            "pattern": ["###", "/ /"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    out[a / "lang/en_us.json"] = (json.dumps(lang, indent=2, sort_keys=True) + "\n").encode()
    return out


def main():
    gen = files()
    if "--check" in sys.argv:
        bad = [str(p.relative_to(ROOT)) for p, b in gen.items()
               if not p.exists() or p.read_bytes() != b]
        if bad:
            print("STALE:\n" + "\n".join(bad)); return 1
        print(f"gen_assets --check ok: {len(gen)} files reproducible")
        return 0
    for p, b in gen.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(b)
    print(f"generated {len(gen)} files")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
