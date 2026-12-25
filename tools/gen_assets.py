#!/usr/bin/env python3
"""Regenerate every Handcrafted decided asset (slices 1-17: tables, chairs,
benches, dining benches, corner trims, pillar trims, desks, side tables,
nightstands, shelves, drawers, counters, cupboards, pots, stone trims,
trophies, crockery) procedurally.

Upstream textures/models/lang are All Rights Reserved (Terrarium Licence,
Non-Code), so NOTHING is read from the jar here: colours are chosen below,
pixels are synthesised deterministically (seeded per wood/material/mob), and models/lang/
recipes are written from the table/chair/bench/dining-bench/corner-trim/
pillar-trim/desk/side-table/nightstand/shelf/drawer/counter/cupboard/pot/stone-trim/
trophy rules in src/runtime.rs. `--check` regenerates in memory and fails if any
file on disk differs.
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
# The seven storage-shaped families whose blocks open the shared 27-slot
# container (upstream's one ContainerBlockEntity). Their block declaration uses
# the barrel template - this pin's 27-slot menu-opening block - so its facing x
# open states are all written, each drawing the family's one model.
STORAGE_FAMILIES = ["desk", "side_table", "nightstand", "shelf", "drawer", "counter", "cupboard"]
DIRECTIONS = ["down", "up", "north", "south", "west", "east"]


def storage_blockstate(model):
    return {"variants": {
        f"facing={facing},open={open_}": {"model": model}
        for facing in DIRECTIONS
        for open_ in ("false", "true")
    }}


def storage_block_declaration():
    return {"template": "minecraft:barrel", "item": True}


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


def chair_texture(wood):
    # Same invented palette/algorithm as the tables, distinct seeded pixels.
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-chair-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def bench_texture(wood):
    # Same invented palette/algorithm as the tables/chairs, distinct pixels.
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-bench-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def dining_bench_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-dining-bench-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def corner_trim_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-corner-trim-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def pillar_trim_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-pillar-trim-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def desk_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-desk-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def side_table_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-side-table-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def nightstand_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-nightstand-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def shelf_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-shelf-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def drawer_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-drawer-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def counter_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-counter-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def cupboard_texture(wood):
    base = PALETTE[wood]
    rng = random.Random(f"handcrafted-cupboard-{wood}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


POT_MATERIALS = ["terracotta", "white_glazed", "blue_glazed", "golden"]
POT_SIZES = ["thin", "medium", "wide", "thick"]
# Invented clay/glaze colours (our palette, not sampled from the jar).
POT_PALETTE = {
    "terracotta": (176, 94, 60), "white_glazed": (222, 222, 214),
    "blue_glazed": (58, 92, 160), "golden": (212, 168, 48),
}
POT_DISPLAY = {"terracotta": "Terracotta", "white_glazed": "White Glazed",
               "blue_glazed": "Blue Glazed", "golden": "Golden"}
POT_SIZE_DISPLAY = {"thin": "Thin", "medium": "Medium", "wide": "Wide", "thick": "Thick"}
# Shaped base patterns and the shapeless upgrade finish (jar recipes).
POT_BASE_PATTERN = {"thin": ["##", "##"], "medium": ["##", "##", "##"],
                    "wide": ["# #", "# #", " # "], "thick": ["# #", "# #", "###"]}
POT_FINISH = {"white_glazed": "minecraft:white_glazed_terracotta",
              "blue_glazed": "minecraft:blue_glazed_terracotta",
              "golden": "minecraft:gold_block"}
# Outline/collision bounding box per size, in block units (one block = 1, the
# pin's schema), from the upstream PotBlock shape unions (16ths / 16).
POT_SHAPES = {"thin": [0.25, 0, 0.25, 0.75, 0.875, 0.75],
              "medium": [0.125, 0, 0.125, 0.875, 0.75, 0.875],
              "wide": [0.0625, 0, 0.0625, 0.9375, 0.5, 0.9375],
              "thick": [0.125, 0, 0.125, 0.875, 0.875, 0.875]}

# Stone trim materials (jar: 12 materials x corner + pillar) and the vanilla
# block each is crafted from. Invented stone colours, our palette.
STONE_TRIMS = {
    "andesite": ("minecraft:andesite", (120, 120, 124)),
    "blackstone": ("minecraft:blackstone", (48, 44, 48)),
    "bricks": ("minecraft:bricks", (150, 84, 70)),
    "calcite": ("minecraft:calcite", (218, 220, 212)),
    "deepslate": ("minecraft:deepslate", (72, 72, 78)),
    "diorite": ("minecraft:diorite", (198, 198, 200)),
    "dripstone": ("minecraft:dripstone_block", (150, 112, 96)),
    "granite": ("minecraft:granite", (158, 112, 92)),
    "quartz": ("minecraft:quartz_block", (230, 226, 216)),
    "red_sandstone": ("minecraft:red_sandstone", (176, 96, 64)),
    "sandstone": ("minecraft:sandstone", (216, 196, 150)),
    "stone": ("minecraft:stone", (128, 128, 128)),
}
STONE_DISPLAY = {m: m.replace("_", " ").title() for m in STONE_TRIMS}
# The jar's tag order (its registry order): stone, sandstone, red_sandstone
# last. Tag order carries no meaning; it mirrors the upstream files.
STONE_TAG_ORDER = ["andesite", "blackstone", "bricks", "calcite", "deepslate",
                   "diorite", "dripstone", "granite", "quartz", "stone",
                   "sandstone", "red_sandstone"]

# Trophy mobs (jar census: 19) and their mounting styles, from the jar's
# block tags (12 wall, 6 statue, 1 hanging). Invented palette colours, our
# own, never sampled from the jar.
TROPHY_MOBS = ["bear", "blaze", "creeper", "evoker", "fox", "goat", "phantom",
               "pillager", "pufferfish", "salmon", "silverfish", "skeleton_horse",
               "skeleton", "spider", "tropical_fish", "vindicator", "witch",
               "wither_skeleton", "wolf"]
TROPHY_STATUE = ["creeper", "evoker", "pillager", "skeleton", "vindicator", "witch"]
TROPHY_HANGING = ["phantom"]
# The jar's own tag order (wall list, phantom, statue list).
TROPHY_TAG_ORDER = ["bear", "blaze", "fox", "goat", "pufferfish", "salmon",
                    "silverfish", "skeleton_horse", "spider", "tropical_fish",
                    "wither_skeleton", "wolf", "phantom", "creeper", "skeleton",
                    "evoker", "pillager", "vindicator", "witch"]
TROPHY_CENTRES = {
    "bear": "minecraft:cod", "blaze": "minecraft:blaze_rod",
    "creeper": "minecraft:creeper_head", "evoker": "minecraft:totem_of_undying",
    "fox": "minecraft:sweet_berries", "goat": "minecraft:goat_horn",
    "phantom": "minecraft:phantom_membrane", "pillager": "minecraft:crossbow",
    "pufferfish": "minecraft:pufferfish", "salmon": "minecraft:salmon",
    "silverfish": "minecraft:chiseled_stone_bricks",
    "skeleton_horse": "minecraft:saddle", "skeleton": "minecraft:skeleton_skull",
    "spider": "minecraft:spider_eye", "tropical_fish": "minecraft:tropical_fish",
    "vindicator": "minecraft:iron_axe", "witch": "minecraft:glass_bottle",
    "wither_skeleton": "minecraft:wither_skeleton_skull", "wolf": "minecraft:bone",
}
TROPHY_PALETTE = {
    "bear": (140, 90, 50), "blaze": (220, 160, 40), "creeper": (90, 170, 70),
    "evoker": (120, 120, 130), "fox": (200, 120, 50), "goat": (200, 190, 170),
    "phantom": (100, 130, 150), "pillager": (90, 90, 100),
    "pufferfish": (220, 200, 80), "salmon": (200, 110, 100),
    "silverfish": (170, 175, 180), "skeleton_horse": (225, 220, 205),
    "skeleton": (225, 220, 205), "spider": (60, 55, 60),
    "tropical_fish": (230, 140, 60), "vindicator": (110, 110, 120),
    "witch": (140, 90, 160), "wither_skeleton": (70, 65, 60),
    "wolf": (150, 145, 140),
}
TROPHY_DISPLAY = {m: m.replace("_", " ").title() for m in TROPHY_MOBS}
# Outline/collision bounding boxes (block units, one block = 1 - the pin's
# schema: content-mods.md "Boxes are [...] in block units (one block is 1)")
# = the generated model unions: wall plaque board+head, statue
# base+column+head+cap, hanging chain+board+head.
TROPHY_SHAPES = {"wall": [0, 0.125, 0, 1, 0.875, 0.4375],
                 "statue": [0.125, 0, 0.125, 0.875, 0.9375, 0.875],
                 "hanging": [0, 0.25, 0, 1, 1, 0.5625]}

# Crockery: 15 pieces (5 finishes x bowl/cup/plate) + 5 combos sharing one
# block-entity type. Invented ceramic palette, our own.
CROCKERY_COLOURS = ["terracotta", "white", "blue", "yellow", "wood"]
CROCKERY_KINDS = ["bowl", "cup", "plate"]
CROCKERY_PALETTE = {
    "terracotta": (176, 112, 88), "white": (226, 226, 218),
    "blue": (72, 104, 168), "yellow": (214, 186, 72), "wood": (150, 116, 72),
}
CROCKERY_DISPLAY = {c: c.replace("_", " ").title() for c in CROCKERY_COLOURS}
KIND_DISPLAY = {"bowl": "Bowl", "cup": "Cup", "plate": "Plate"}
# The jar's own tag order (pieces by kind, then the combos).
CROCKERY_TAG_ORDER = [
    "white_cup", "yellow_cup", "blue_cup", "wood_cup", "terracotta_cup",
    "white_plate", "yellow_plate", "blue_plate", "wood_plate", "terracotta_plate",
    "white_bowl", "yellow_bowl", "blue_bowl", "wood_bowl", "terracotta_bowl",
    "white_crockery_combo", "yellow_crockery_combo", "blue_crockery_combo",
    "wood_crockery_combo", "terracotta_crockery_combo",
]
CROCKERY_COMBO_TAG_ORDER = ["white", "yellow", "blue", "wood", "terracotta"]
# Upstream's `piecesName` for the stack sizes 1..6 (model file suffixes).
PIECES_NAMES = ["single", "double", "triple", "quadruple", "quintuple", "sextuple"]
# Outline/collision boxes (block units) = the generated model unions.
CROCKERY_SHAPES = {"bowl": [0.125, 0, 0.125, 0.875, 0.125, 0.875],
                   "cup": [0.3125, 0, 0.3125, 0.6875, 0.1875, 0.6875],
                   "plate": [0.0625, 0, 0.0625, 0.9375, 0.0625, 0.9375]}
CROCKERY_COMBO_SHAPE = [0, 0, 0, 1, 0.1875, 1]


def crockery_base_material(colour):
    # The shaped base material of a finish (none for the dye finishes).
    return {"terracotta": "minecraft:terracotta",
            "wood": "#minecraft:wooden_slabs"}.get(colour)


def crockery_dye(colour):
    return {"white": "minecraft:white_dye", "blue": "minecraft:blue_dye",
            "yellow": "minecraft:yellow_dye"}.get(colour)


def crockery_base_pattern(kind):
    return {"bowl": ["# #", " # "], "cup": ["#", "#"], "plate": ["###"]}[kind]



def trophy_style(mob):
    if mob in TROPHY_STATUE:
        return "statue"
    if mob in TROPHY_HANGING:
        return "hanging"
    return "wall"


def trophy_template(mob):
    # The recipe's structural material: stone statues, plank-mounted plaques.
    return "minecraft:stone" if trophy_style(mob) == "statue" else "minecraft:oak_planks"


def trophy_recipe(mob):
    centre = TROPHY_CENTRES[mob]
    style = trophy_style(mob)
    if style == "statue":
        return [" # ", "#/#", "# #"], {"#": "minecraft:stone", "/": centre}
    if style == "hanging":
        # 26.3 renamed 1.21.1's minecraft:chain to minecraft:iron_chain.
        return ["@@@", "/#/"], {"@": "minecraft:iron_chain",
                                "/": "#minecraft:planks", "#": centre}
    return ["###", "#/#", "###"], {"#": "#minecraft:planks", "/": centre}


def stone_trim_texture(material, kind):
    base = STONE_TRIMS[material][1]
    rng = random.Random(f"handcrafted-{kind}-trim-{material}")
    rows = []
    for y in range(16):
        band = y // 4
        row = []
        for x in range(16):
            v = rng.randint(-10, 10) - (14 if y % 4 == 3 else 0) - (6 if (x + band * 5) % 16 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def trophy_texture(mob):
    base = TROPHY_PALETTE[mob]
    rng = random.Random(f"handcrafted-trophy-{mob}")
    rows = []
    for y in range(16):
        row = []
        for x in range(16):
            v = rng.randint(-12, 12) - (18 if y % 5 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def crockery_texture(colour, kind):
    base = CROCKERY_PALETTE[colour]
    rng = random.Random(f"handcrafted-crockery-{colour}-{kind}")
    rows = []
    for y in range(16):
        row = []
        for x in range(16):
            v = rng.randint(-9, 9) - (12 if (x + y) % 7 == 0 else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def crockery_piece_model(kind, pieces=1):
    # A shallow dish, a small beaker or a flat plate, inside one block; each
    # further piece of the stack sits one model unit higher (upstream PIECES
    # 1..6, the shape growing one pixel per piece).
    body = {
        "bowl": [box([3, 0, 3], [13, 1, 13]), box([2, 1, 2], [14, 2, 14])],
        "cup": [box([5, 0, 5], [11, 3, 11])],
        "plate": [box([1, 0, 1], [15, 1, 15])],
    }[kind]
    elements = []
    for layer in range(pieces):
        for e in body:
            shifted = dict(e)
            shifted["from"] = [e["from"][0], e["from"][1] + layer, e["from"][2]]
            shifted["to"] = [e["to"][0], e["to"][1] + layer, e["to"][2]]
            elements.append(shifted)
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None}, "elements": elements}


def crockery_piece_shape(kind, pieces=1):
    # The outline/collision box of a stack: the base box, one pixel taller
    # per further piece (upstream SHAPE_1..6).
    b = CROCKERY_SHAPES[kind]
    return [b[0], b[1], b[2], b[3], round(b[4] + (pieces - 1) / 16, 4), b[5]]


def crockery_piece_loot(t):
    # The jar's table in the 26.3 spelling: the stack's size sets the drop
    # count, then an explosion decays it (`modifier`, function `type`).
    functions = [{
        "add": False,
        "conditions": [{"type": "minecraft:block_state_property",
                        "block": f"handcrafted:{t}",
                        "properties": {"pieces": str(n)}}],
        "count": float(n), "type": "minecraft:set_count",
    } for n in range(2, 7)]
    functions.append({"type": "minecraft:explosion_decay"})
    return {"type": "minecraft:block",
            "pools": [{"bonus_rolls": 0.0,
                       "entries": [{"type": "minecraft:item", "modifier": functions,
                                    "name": f"handcrafted:{t}"}],
                       "rolls": 1.0}],
            "random_sequence": f"handcrafted:blocks/{t}"}


def crockery_combo_model():
    # A low tray with a raised rim, the display surface of the stored piece.
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 0, 0], [16, 2, 16]), box([0, 2, 0], [16, 3, 1]),
                         box([0, 2, 15], [16, 3, 16]), box([0, 2, 1], [1, 3, 15]),
                         box([15, 2, 1], [16, 3, 15])]}


def trophy_wall_model():
    # A wall plaque: back board, mounted head and a small brow plate.
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 2, 0], [16, 14, 2]), box([4, 4, 2], [12, 12, 7]),
                         box([2, 12, 1], [14, 14, 3])]}


def trophy_statue_model():
    # A floor statue: base, plinth, head and cap, all inside one block.
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([2, 0, 2], [14, 3, 14]), box([5, 3, 5], [11, 6, 11]),
                         box([3, 6, 3], [13, 14, 13]), box([4, 14, 4], [12, 15, 12])]}


def trophy_hanging_model():
    # A ceiling hanger: chain, board and head.
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([7, 13, 7], [9, 16, 9]), box([0, 4, 0], [16, 13, 2]),
                         box([4, 6, 2], [12, 12, 6])]}


def trophy_model(style):
    return {"wall": trophy_wall_model, "statue": trophy_statue_model,
            "hanging": trophy_hanging_model}[style]()


def pot_texture(material):
    base = POT_PALETTE[material]
    rng = random.Random(f"handcrafted-pot-{material}")
    rows = []
    for y in range(16):
        row = []
        for x in range(16):
            v = rng.randint(-8, 8) - (10 if y in (3, 4, 11, 12) else 0)
            row.append(tuple(max(0, min(255, c + v)) for c in base))
        rows.append(row)
    return png_rgb16(rows)


def pot_model(size):
    # A vase: body, neck and lip, sized like the upstream PotSize shapes.
    body, neck, lip = {
        "thin": (([4, 0, 4], [12, 11, 12]), ([6, 11, 6], [10, 12, 10]), ([5, 12, 5], [11, 14, 11])),
        "medium": (([2, 0, 2], [14, 9, 14]), ([4, 9, 4], [12, 10, 12]), ([3, 10, 3], [13, 12, 13])),
        "wide": (([1, 0, 1], [15, 5, 15]), ([3, 5, 3], [13, 6, 13]), ([2, 6, 2], [14, 8, 14])),
        "thick": (([2, 0, 2], [14, 11, 14]), ([4, 11, 4], [12, 12, 12]), ([3, 12, 3], [13, 14, 13])),
    }[size]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box(*body), box(*neck), box(*lip)]}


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


def chair_model():
    legs = [box([1, 0, 1], [3, 9, 3]), box([13, 0, 1], [15, 9, 3]),
            box([1, 0, 13], [3, 9, 15]), box([13, 0, 13], [15, 9, 15])]
    posts = [box([1, 11, 13], [3, 16, 15]), box([13, 11, 13], [15, 16, 15])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 9, 0], [16, 11, 16]), box([0, 14, 13], [16, 16, 15])] + legs + posts}


def bench_model():
    legs = [box([1, 0, 4], [3, 10, 12]), box([13, 0, 4], [15, 10, 12])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 10, 3], [16, 12, 13]), box([3, 2, 7], [13, 4, 9])] + legs}


def dining_bench_model():
    legs = [box([1, 0, 4], [3, 10, 6]), box([13, 0, 4], [15, 10, 6]),
            box([1, 0, 10], [3, 10, 12]), box([13, 0, 10], [15, 10, 12])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 10, 3], [16, 12, 13]), box([3, 3, 7], [13, 5, 9])] + legs}


def corner_trim_model():
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([1, 0, 1], [5, 16, 5]), box([0, 14, 0], [6, 16, 6]),
                         box([0, 0, 0], [6, 2, 6])]}


def pillar_trim_model():
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([4, 0, 4], [12, 16, 12]), box([3, 0, 3], [13, 2, 13]),
                         box([3, 14, 3], [13, 16, 13])]}


def desk_model():
    legs = [box([1, 0, 3], [5, 12, 13]), box([11, 0, 3], [15, 12, 13])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([0, 12, 2], [16, 14, 14]), box([6, 8, 12], [10, 12, 14])] + legs}


def side_table_model():
    # A small table: square top on one centred pedestal with a foot.
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [box([2, 12, 2], [14, 14, 14]), box([6, 2, 6], [10, 12, 10]),
                         box([5, 0, 5], [11, 2, 11])]}


def nightstand_model():
    # A bedside cabinet: wide top over a body with a drawer front and feet.
    base = box([1, 2, 4], [15, 10, 12])
    top = box([0, 10, 3], [16, 12, 13])
    drawer = box([3, 4, 3], [13, 8, 4])
    feet = [box([2, 0, 5], [4, 2, 7]), box([12, 0, 5], [14, 2, 7])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [base, top, drawer] + feet}


def shelf_model():
    # An open shelf unit: top/middle/bottom boards between two side panels.
    sides = [box([0, 0, 2], [2, 16, 14]), box([14, 0, 2], [16, 16, 14])]
    boards = [box([0, 14, 2], [16, 16, 14]), box([0, 7, 2], [16, 9, 14]),
              box([0, 0, 2], [16, 2, 14])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None}, "elements": boards + sides}


def drawer_model():
    # A chest of drawers: wide top over a body with three drawer fronts and feet.
    body = box([1, 3, 3], [15, 12, 13])
    top = box([0, 12, 2], [16, 14, 14])
    fronts = [box([2, 9, 2], [14, 11, 3]), box([2, 6, 2], [14, 8, 3]),
              box([2, 3, 2], [14, 5, 3])]
    feet = [box([2, 0, 4], [4, 3, 6]), box([12, 0, 4], [14, 3, 6])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [body, top] + fronts + feet}


def counter_model():
    # A kitchen counter: overhanging worktop over a panelled cabinet body
    # with a toe kick.
    top = box([0, 14, 0], [16, 16, 16])
    body = box([1, 2, 1], [15, 14, 15])
    kick = box([2, 0, 3], [14, 2, 13])
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [top, body, kick]}


def cupboard_model():
    # A tall cupboard: wide top over a cabinet body with two door fronts,
    # a centre stile and feet.
    top = box([0, 14, 1], [16, 16, 15])
    body = box([1, 2, 2], [15, 14, 14])
    doors = [box([2, 3, 1], [7, 13, 2]), box([9, 3, 1], [14, 13, 2])]
    stile = box([7, 2, 1], [9, 14, 2])
    feet = [box([1, 0, 3], [3, 2, 5]), box([13, 0, 3], [15, 2, 5])]
    return {"parent": "minecraft:block/block", "ambientocclusion": False,
            "textures": {"wood": None, "particle": None},
            "elements": [top, body, stile] + doors + feet}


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
    for w in WOODS:
        t = f"{w}_chair"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Chair"
        m = chair_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = chair_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab", "/": "minecraft:stick"},
            "pattern": ["- ", "##", "//"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_bench"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Bench"
        m = bench_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = bench_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab"},
            "pattern": ["###", "---", "# #"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_dining_bench"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Dining Bench"
        m = dining_bench_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = dining_bench_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab"},
            "pattern": ["---", "# #"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_corner_trim"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Corner Trim"
        m = corner_trim_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = corner_trim_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks"},
            "pattern": ["#  ", "#  ", "###"],
            "result": {"id": f"handcrafted:{t}", "count": 4},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_pillar_trim"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Pillar Trim"
        m = pillar_trim_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = pillar_trim_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": f"minecraft:{w}_planks", "item": True}, indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": {"#": f"minecraft:{w}_planks"},
            "pattern": ["#", "#", "#"],
            "result": {"id": f"handcrafted:{t}", "count": 4},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_desk"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Desk"
        m = desk_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = desk_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is written as the `#tag` string: the
            # canonical tag-ingredient spelling Horizon's recipe parser
            # resolves (the jar's `{"tag": ...}` object is NeoForge's extra
            # spelling and parses as an invalid ingredient here).
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab",
                    "/": "#handcrafted:chests"},
            "pattern": ["---", "#/#"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_side_table"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Side Table"
        m = side_table_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = side_table_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes).
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab",
                    "/": "#handcrafted:chests"},
            "pattern": ["---", "#/#", "# #"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_nightstand"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Nightstand"
        m = nightstand_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = nightstand_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes).
            "key": {"#": f"minecraft:{w}_planks", "/": "#handcrafted:chests"},
            "pattern": ["###", "#/#"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_shelf"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Shelf"
        m = shelf_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = shelf_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes).
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab",
                    "/": "#handcrafted:chests"},
            "pattern": ["---", "#/#", "---"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_drawer"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Drawer"
        m = drawer_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = drawer_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes).
            "key": {"#": f"minecraft:{w}_planks", "-": f"minecraft:{w}_slab",
                    "/": "#handcrafted:chests"},
            "pattern": ["#/#", "---", "---"],
            "result": {"id": f"handcrafted:{t}", "count": 2},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_counter"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Counter"
        m = counter_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = counter_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes). `@` is the
            # first non-wood ingredient (calcite, upstream's worktop default).
            "key": {"#": f"minecraft:{w}_planks", "@": "minecraft:calcite",
                    "/": "#handcrafted:chests"},
            "pattern": ["@@@", "#/#"],
            "result": {"id": f"handcrafted:{t}", "count": 3},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for w in WOODS:
        t = f"{w}_cupboard"
        lang[f"block.handcrafted.{t}"] = f"{DISPLAY[w]} Cupboard"
        m = cupboard_model()
        m["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = cupboard_texture(w)
        out[a / f"models/block/{t}.json"] = (json.dumps(m, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            storage_blockstate(f"handcrafted:block/{t}"), indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            storage_block_declaration(), indent=2) + "\n").encode()
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            # The chest-tag centre is the `#tag` string (the spelling the pin's
            # recipe parser resolves; see the desk slice notes).
            "key": {"#": f"minecraft:{w}_planks", "/": "#handcrafted:chests"},
            "pattern": ["###", "#/#", "###"],
            "result": {"id": f"handcrafted:{t}", "count": 3},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    for m in POT_MATERIALS:
        for s in POT_SIZES:
            t = f"{m}_{s}_pot"
            lang[f"block.handcrafted.{t}"] = f"{POT_DISPLAY[m]} {POT_SIZE_DISPLAY[s]} Pot"
            pm = pot_model(s)
            pm["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
            out[a / f"textures/block/{t}.png"] = pot_texture(m)
            out[a / f"models/block/{t}.json"] = (json.dumps(pm, indent=2) + "\n").encode()
            out[a / f"blockstates/{t}.json"] = (json.dumps(
                {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
            out[a / "items" / f"{t}.json"] = (json.dumps(
                {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
            shape = POT_SHAPES[s]
            out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
                {"template": "minecraft:terracotta", "item": True,
                 "shapes": {"default": [shape]},
                 "collision_shapes": {"default": [shape]}}, indent=2) + "\n").encode()
            if m == "terracotta":
                out[d / "recipe" / f"{t}.json"] = (json.dumps({
                    "key": {"#": "minecraft:terracotta"},
                    "pattern": POT_BASE_PATTERN[s],
                    "result": {"id": f"handcrafted:{t}", "count": 3},
                    "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
            else:
                out[d / "recipe" / f"{t}.json"] = (json.dumps({
                    "ingredients": [POT_FINISH[m], f"handcrafted:terracotta_{s}_pot"],
                    "result": {"id": f"handcrafted:{t}", "count": 1},
                    "type": "minecraft:crafting_shapeless"}, indent=2) + "\n").encode()
            out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
                "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                           "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
                indent=2) + "\n").encode()
    # Stone trims: 12 materials x corner + pillar, `#` = the material block.
    for m, (material_block, _) in STONE_TRIMS.items():
        for kind, pattern, model_fn in (
                ("corner", ["#  ", "#  ", "###"], corner_trim_model),
                ("pillar", ["#", "#", "#"], pillar_trim_model)):
            t = f"{m}_{kind}_trim"
            lang[f"block.handcrafted.{t}"] = f"{STONE_DISPLAY[m]} {kind.title()} Trim"
            mo = model_fn()
            mo["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
            out[a / f"textures/block/{t}.png"] = stone_trim_texture(m, kind)
            out[a / f"models/block/{t}.json"] = (json.dumps(mo, indent=2) + "\n").encode()
            out[a / f"blockstates/{t}.json"] = (json.dumps(
                {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
            out[a / "items" / f"{t}.json"] = (json.dumps(
                {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
            out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
                {"template": material_block, "item": True}, indent=2) + "\n").encode()
            out[d / "recipe" / f"{t}.json"] = (json.dumps({
                "key": {"#": material_block},
                "pattern": pattern,
                "result": {"id": f"handcrafted:{t}", "count": 4},
                "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
            out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
                "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                           "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
                indent=2) + "\n").encode()
    # Trophies: 19 mob heads (12 wall plaques, 6 statues, 1 hanging), each
    # declared on the recipe's structural template with a partial shape.
    for mob in TROPHY_MOBS:
        t = f"{mob}_trophy"
        style = trophy_style(mob)
        lang[f"block.handcrafted.{t}"] = f"{TROPHY_DISPLAY[mob]} Trophy"
        mo = trophy_model(style)
        mo["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = trophy_texture(mob)
        out[a / f"models/block/{t}.json"] = (json.dumps(mo, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        shape = TROPHY_SHAPES[style]
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": trophy_template(mob), "item": True,
             "shapes": {"default": [shape]},
             "collision_shapes": {"default": [shape]}}, indent=2) + "\n").encode()
        pattern, keys = trophy_recipe(mob)
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "key": keys, "pattern": pattern,
            "result": {"id": f"handcrafted:{t}", "count": 1},
            "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    # Crockery: 15 piece blocks with the upstream `pieces` 1..6 stacking state
    # (the facing and waterlogged variants are a recorded deviation) and the
    # five combos whose one display slot is the native block entity
    # (src/support.rs).
    for colour in CROCKERY_COLOURS:
        for kind in CROCKERY_KINDS:
            t = f"{colour}_{kind}"
            lang[f"block.handcrafted.{t}"] = f"{CROCKERY_DISPLAY[colour]} {KIND_DISPLAY[kind]}"
            out[a / f"textures/block/{t}.png"] = crockery_texture(colour, kind)
            variants = {}
            for n in range(1, 7):
                suffix = "" if n == 1 else f"_{PIECES_NAMES[n - 1]}"
                mo = crockery_piece_model(kind, n)
                mo["textures"] = {"wood": f"handcrafted:block/{t}",
                                  "particle": f"handcrafted:block/{t}"}
                out[a / f"models/block/{t}{suffix}.json"] = (json.dumps(mo, indent=2) + "\n").encode()
                variants[f"pieces={n}"] = {"model": f"handcrafted:block/{t}{suffix}"}
            out[a / f"blockstates/{t}.json"] = (json.dumps(
                {"variants": variants}, indent=2) + "\n").encode()
            out[a / "items" / f"{t}.json"] = (json.dumps(
                {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}},
                indent=2) + "\n").encode()
            shape_table = {
                "properties": ["pieces"],
                "values": {str(n): [crockery_piece_shape(kind, n)] for n in range(1, 7)},
                "default": [crockery_piece_shape(kind)],
            }
            out[d / "horizon/block" / f"{t}.json"] = (json.dumps({
                "template": "minecraft:oak_planks", "item": True,
                "state_properties": {"pieces": {"type": "enum",
                                                "values": [str(n) for n in range(1, 7)]}},
                "default_state": {"pieces": "1"},
                "shapes": shape_table,
                "collision_shapes": shape_table}, indent=2) + "\n").encode()
            dye = crockery_dye(colour)
            if dye is not None:
                out[d / "recipe" / f"{t}.json"] = (json.dumps({
                    "ingredients": [dye, f"handcrafted:terracotta_{kind}"],
                    "result": {"id": f"handcrafted:{t}", "count": 1},
                    "type": "minecraft:crafting_shapeless"}, indent=2) + "\n").encode()
            else:
                key = {"#": crockery_base_material(colour)}
                pattern = crockery_base_pattern(kind)
                if colour == "wood" and kind == "bowl":
                    # The jar's wood_bowl recipe puts planks in the centre
                    # cell ("# #" / " / "), not a slab; the key must be used.
                    key["/"] = "#minecraft:planks"
                    pattern = ["# #", " / "]
                out[d / "recipe" / f"{t}.json"] = (json.dumps({
                    "key": key, "pattern": pattern,
                    "result": {"id": f"handcrafted:{t}", "count": 3},
                    "type": "minecraft:crafting_shaped"}, indent=2) + "\n").encode()
            out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps(
                crockery_piece_loot(t), indent=2) + "\n").encode()
    for colour in CROCKERY_COLOURS:
        t = f"{colour}_crockery_combo"
        lang[f"block.handcrafted.{t}"] = f"{CROCKERY_DISPLAY[colour]} Crockery Combo"
        mo = crockery_combo_model()
        mo["textures"] = {"wood": f"handcrafted:block/{t}", "particle": f"handcrafted:block/{t}"}
        out[a / f"textures/block/{t}.png"] = crockery_texture(colour, "combo")
        out[a / f"models/block/{t}.json"] = (json.dumps(mo, indent=2) + "\n").encode()
        out[a / f"blockstates/{t}.json"] = (json.dumps(
            {"variants": {"": {"model": f"handcrafted:block/{t}"}}}, indent=2) + "\n").encode()
        out[a / "items" / f"{t}.json"] = (json.dumps(
            {"model": {"type": "minecraft:model", "model": f"handcrafted:block/{t}"}}, indent=2) + "\n").encode()
        out[d / "horizon/block" / f"{t}.json"] = (json.dumps(
            {"template": "minecraft:terracotta", "item": True,
             "shapes": {"default": [CROCKERY_COMBO_SHAPE]},
             "collision_shapes": {"default": [CROCKERY_COMBO_SHAPE]}}, indent=2) + "\n").encode()
        if colour == "terracotta":
            ingredients = ["handcrafted:terracotta_cup", "handcrafted:terracotta_plate"]
        elif colour == "wood":
            ingredients = ["handcrafted:wood_cup", "handcrafted:wood_plate"]
        else:
            ingredients = [crockery_dye(colour), "handcrafted:terracotta_crockery_combo"]
        out[d / "recipe" / f"{t}.json"] = (json.dumps({
            "ingredients": ingredients,
            "result": {"id": f"handcrafted:{t}", "count": 1},
            "type": "minecraft:crafting_shapeless"}, indent=2) + "\n").encode()
        out[d / "loot_table/blocks" / f"{t}.json"] = (json.dumps({
            "pools": [{"condition": {"type": "minecraft:survives_explosion"}, "rolls": 1,
                       "entries": [{"name": f"handcrafted:{t}", "type": "minecraft:item"}]}]},
            indent=2) + "\n").encode()
    # Crockery tags (jar definitions: all 20, and the five combos).
    crockery_values = [f"handcrafted:{x}" for x in CROCKERY_TAG_ORDER]
    out[d / "tags/block/crockery.json"] = (json.dumps({"values": crockery_values}, indent=2) + "\n").encode()
    out[d / "tags/item/crockery.json"] = (json.dumps({"values": crockery_values}, indent=2) + "\n").encode()
    combo_values = [f"handcrafted:{c}_crockery_combo" for c in CROCKERY_COMBO_TAG_ORDER]
    out[d / "tags/block/crockery_combos.json"] = (json.dumps({"values": combo_values}, indent=2) + "\n").encode()
    out[d / "tags/item/crockery_combos.json"] = (json.dumps({"values": combo_values}, indent=2) + "\n").encode()
    # Trophy tags (jar definitions: all 19, plus the three style tags).
    trophy_values = [f"handcrafted:{m}_trophy" for m in TROPHY_TAG_ORDER]
    out[d / "tags/block/trophies.json"] = (json.dumps({"values": trophy_values}, indent=2) + "\n").encode()
    out[d / "tags/item/trophies.json"] = (json.dumps({"values": trophy_values}, indent=2) + "\n").encode()
    out[d / "tags/block/wall_trophies.json"] = (json.dumps(
        {"values": [f"handcrafted:{m}_trophy" for m in TROPHY_MOBS
                    if trophy_style(m) == "wall"]}, indent=2) + "\n").encode()
    out[d / "tags/block/statue_trophies.json"] = (json.dumps(
        {"values": [f"handcrafted:{m}_trophy" for m in TROPHY_STATUE]}, indent=2) + "\n").encode()
    out[d / "tags/block/hanging_trophies.json"] = (json.dumps(
        {"values": [f"handcrafted:{m}_trophy" for m in TROPHY_HANGING]}, indent=2) + "\n").encode()
    # Trim tags (jar definitions: all 11 woods + all 12 stone materials).
    for kind in ("corner", "pillar"):
        values = ([f"handcrafted:{w}_{kind}_trim" for w in WOODS]
                  + [f"handcrafted:{m}_{kind}_trim" for m in STONE_TAG_ORDER])
        body = (json.dumps({"values": values}, indent=2) + "\n").encode()
        out[d / f"tags/block/{kind}_trims.json"] = body
        out[d / f"tags/item/{kind}_trims.json"] = body
    # Mineable tags (jar data/minecraft/tags/block/mineable/{axe,pickaxe}.json,
    # restricted to the blocks this port ships). Without them a mod block is
    # not "the correct tool for drops": a requires_tool template drops nothing.
    wood_families = ("table", "chair", "bench", "dining_bench", "corner_trim",
                     "pillar_trim", "desk", "side_table", "nightstand", "shelf",
                     "drawer", "counter", "cupboard")
    axe = [f"handcrafted:{w}_{f}" for w in WOODS for f in wood_families]
    axe += [f"handcrafted:{m}_trophy" for m in TROPHY_MOBS if trophy_style(m) != "statue"]
    pickaxe = ([f"handcrafted:{m}_{s}_pot" for m in POT_MATERIALS for s in POT_SIZES]
               + [f"handcrafted:{m}_{k}_trim" for m in STONE_TAG_ORDER for k in ("corner", "pillar")]
               + [f"handcrafted:{m}_trophy" for m in TROPHY_STATUE]
               + [f"handcrafted:{c}_crockery_combo" for c in CROCKERY_COLOURS])
    mineable = d.parent / "minecraft/tags/block/mineable"
    out[mineable / "axe.json"] = (json.dumps({"values": axe}, indent=2) + "\n").encode()
    out[mineable / "pickaxe.json"] = (json.dumps({"values": pickaxe}, indent=2) + "\n").encode()
    # Chest tag (jar data/handcrafted/tags/item/chests.json definition):
    # vanilla chest plus an optional common-tag reference.
    out[d / "tags/item/chests.json"] = (json.dumps({
        "values": ["minecraft:chest", {"id": "#c:chests", "required": False}]},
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
