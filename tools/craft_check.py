#!/usr/bin/env python3
"""Craft each wood table in a real crafting table via ctl screen slots.

Pattern (upstream): row1 slots 100,101,102 = planks; row2: 103 = stick,
104 empty, 105 = stick. Result slot 200 must be handcrafted:<wood>_table x2,
and after taking it the ingredients must be gone. With WRONG_WOOD=1 the oak
pattern is filled with spruce planks and must craft a spruce table only if
SELFTEST... (see CHECK_MODE): mode 'wrong' asserts the result is NOT oak.
"""
import json
import subprocess
import sys

sock, ctl, x, y, z = sys.argv[1:6]
mode = sys.argv[6] if len(sys.argv) > 6 else "all"
WOODS = ["acacia", "bamboo", "birch", "cherry", "crimson", "dark_oak", "jungle",
         "mangrove", "oak", "spruce", "warped"]


def run(*args):
    out = subprocess.run([ctl, "--socket", sock, *args], text=True, capture_output=True)
    try:
        return json.loads(out.stdout)
    except json.JSONDecodeError:
        raise SystemExit(f"ctl {' '.join(args)}: {out.stdout}{out.stderr}")


def wait(t=3):
    run("wait", str(t))


def slots():
    s = run("screen")
    if "slots" not in s:
        raise SystemExit(f"no menu open: {s}")
    return s["slots"]


def find(item):
    for s in slots():
        if s.get("item") == item:
            return s["slot"]
    raise SystemExit(f"missing {item} in inventory slots {slots()}")


def place(item, targets):
    slot = find(item)
    run("click-slot", str(slot)); wait(1)
    for t in targets:
        run("click-slot", str(t), "right"); wait(1)
    run("click-slot", str(slot)); wait(2)


def result():
    st = [s for s in slots() if s["slot"] == 200]
    return st[0] if st and st[0].get("item") else None


def setup(items):
    try:
        run("close")
    except SystemExit:
        pass
    wait(3)
    run("setblock", x, y, z, "minecraft:air")
    run("setblock", x, y, z, "minecraft:crafting_table")
    wait(2)
    run("command", f"tp @s {float(x) - 0.5} {y} {float(z) + 0.5}")
    wait(3)
    run("command", "clear @s")
    for it, n in items:
        run("give", it, str(n))
    wait(3)
    run("interact", x, y, z)
    wait(5)


def craft(wood, planks_wood=None):
    pw = planks_wood or wood
    setup([(f"minecraft:{pw}_planks", 3), ("minecraft:stick", 2)])
    place(f"minecraft:{pw}_planks", [100, 101, 102])
    place("minecraft:stick", [103, 105])
    got = result()
    print(f"{pw} planks + 2 stick ->", json.dumps(got))
    return got


def craft_chair(wood, slab_wood=None, planks_wood=None):
    # Chair pattern (upstream): row1 slot100 = slab; row2 slots 103,104 =
    # planks; row3 slots 106,107 = sticks. Result slot 200 = 2 chairs.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{sw}_slab", 1), (f"minecraft:{pw}_planks", 2), ("minecraft:stick", 2)])
    place(f"minecraft:{sw}_slab", [100])
    place(f"minecraft:{pw}_planks", [103, 104])
    place("minecraft:stick", [106, 107])
    got = result()
    print(f"{sw} slab + {pw} planks + 2 stick ->", json.dumps(got))
    return got


def craft_bench(wood, slab_wood=None, planks_wood=None):
    # Bench pattern (upstream): row1 slots 100-102 = planks; row2 slots
    # 103-105 = slabs; row3 slots 106,108 = planks. Result slot 200 = 2 benches.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{pw}_planks", 5), (f"minecraft:{sw}_slab", 3)])
    place(f"minecraft:{pw}_planks", [100, 101, 102, 106, 108])
    place(f"minecraft:{sw}_slab", [103, 104, 105])
    got = result()
    print(f"{pw} planks + {sw} slabs ->", json.dumps(got))
    return got


def craft_dining_bench(wood, slab_wood=None, planks_wood=None):
    # Dining-bench pattern (upstream): row1 slots 100-102 = slabs; row2
    # slots 103,105 = planks. Result slot 200 = 2 dining benches.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{sw}_slab", 3), (f"minecraft:{pw}_planks", 2)])
    place(f"minecraft:{sw}_slab", [100, 101, 102])
    place(f"minecraft:{pw}_planks", [103, 105])
    got = result()
    print(f"{sw} slabs + {pw} planks ->", json.dumps(got))
    return got


def craft_corner_trim(wood, top_wood=None):
    # Corner-trim pattern (upstream): slots 100,103 = planks (upper rows);
    # slots 106,107,108 = planks (bottom row). Result slot 200 = 4 trims.
    # top_wood != wood fills the upper cells with another wood (control).
    tw = top_wood or wood
    if tw == wood:
        setup([(f"minecraft:{wood}_planks", 5)])
    else:
        setup([(f"minecraft:{tw}_planks", 2), (f"minecraft:{wood}_planks", 3)])
    place(f"minecraft:{tw}_planks", [100, 103] if tw != wood else [100, 103, 106, 107, 108])
    if tw != wood:
        place(f"minecraft:{wood}_planks", [106, 107, 108])
    got = result()
    print(f"{tw} upper + {wood} bottom planks ->", json.dumps(got))
    return got


def craft_pillar_trim(wood, top_wood=None):
    # Pillar-trim pattern (upstream): slots 100,103,106 = planks.
    # Result slot 200 = 4 pillar trims. top_wood fills slot100 only (control).
    tw = top_wood or wood
    if tw == wood:
        setup([(f"minecraft:{wood}_planks", 3)])
        place(f"minecraft:{wood}_planks", [100, 103, 106])
    else:
        setup([(f"minecraft:{tw}_planks", 1), (f"minecraft:{wood}_planks", 2)])
        place(f"minecraft:{tw}_planks", [100])
        place(f"minecraft:{wood}_planks", [103, 106])
    got = result()
    print(f"{tw} top + {wood} planks ->", json.dumps(got))
    return got


def craft_desk(wood, slab_wood=None, planks_wood=None, centre="minecraft:chest"):
    # Desk pattern (upstream): row1 slots 100-102 = slabs; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks. Result slot 200 = 2 desks.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{sw}_slab", 3), (f"minecraft:{pw}_planks", 2), (centre, 1)])
    place(f"minecraft:{sw}_slab", [100, 101, 102])
    place(f"minecraft:{pw}_planks", [103, 105])
    place(centre, [104])
    got = result()
    print(f"{sw} slabs + {pw} planks + {centre} ->", json.dumps(got))
    return got


def craft_side_table(wood, slab_wood=None, planks_wood=None, centre="minecraft:chest"):
    # Side-table pattern (upstream): row1 slots 100-102 = slabs; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks; row3 slots 106,108 = planks. Result slot 200 = 2 side tables.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{sw}_slab", 3), (f"minecraft:{pw}_planks", 4), (centre, 1)])
    place(f"minecraft:{sw}_slab", [100, 101, 102])
    place(f"minecraft:{pw}_planks", [103, 105, 106, 108])
    place(centre, [104])
    got = result()
    print(f"{sw} slabs + {pw} planks + {centre} ->", json.dumps(got))
    return got


def craft_nightstand(wood, planks_wood=None, centre="minecraft:chest"):
    # Nightstand pattern (upstream): row1 slots 100-102 = planks; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks. Result slot 200 = 2 nightstands.
    pw = planks_wood or wood
    setup([(f"minecraft:{pw}_planks", 5), (centre, 1)])
    place(f"minecraft:{pw}_planks", [100, 101, 102, 103, 105])
    place(centre, [104])
    got = result()
    print(f"{pw} planks + {centre} ->", json.dumps(got))
    return got


def craft_shelf(wood, slab_wood=None, planks_wood=None, centre="minecraft:chest"):
    # Shelf pattern (upstream): row1 slots 100-102 = slabs; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks; row3 slots 106-108 = slabs. Result slot 200 = 2 shelves.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{sw}_slab", 6), (f"minecraft:{pw}_planks", 2), (centre, 1)])
    place(f"minecraft:{sw}_slab", [100, 101, 102, 106, 107, 108])
    place(f"minecraft:{pw}_planks", [103, 105])
    place(centre, [104])
    got = result()
    print(f"{sw} slabs + {pw} planks + {centre} ->", json.dumps(got))
    return got


def craft_drawer(wood, slab_wood=None, planks_wood=None, centre="minecraft:chest"):
    # Drawer pattern (upstream): row1 slot100 = planks, slot101 =
    # handcrafted:chests tag (vanilla chest), slot102 = planks; row2 slots
    # 103-105 = slabs; row3 slots 106-108 = slabs. Result slot 200 = 2 drawers.
    sw = slab_wood or wood
    pw = planks_wood or wood
    setup([(f"minecraft:{pw}_planks", 2), (f"minecraft:{sw}_slab", 6), (centre, 1)])
    place(f"minecraft:{pw}_planks", [100, 102])
    place(centre, [101])
    place(f"minecraft:{sw}_slab", [103, 104, 105, 106, 107, 108])
    got = result()
    print(f"{pw} planks + {sw} slabs + {centre} ->", json.dumps(got))
    return got


def craft_counter(wood, planks_wood=None, top="minecraft:calcite"):
    # Counter pattern (upstream): row1 slots 100-102 = calcite; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks. Result slot 200 = 3 counters. `top` is the worktop material
    # (a slab in the wrong-material control).
    pw = planks_wood or wood
    setup([(top, 3), (f"minecraft:{pw}_planks", 2), ("minecraft:chest", 1)])
    place(top, [100, 101, 102])
    place(f"minecraft:{pw}_planks", [103, 105])
    place("minecraft:chest", [104])
    got = result()
    print(f"3 {top} + {pw} planks + minecraft:chest ->", json.dumps(got))
    return got


def craft_cupboard(wood, planks_wood=None, centre="minecraft:chest"):
    # Cupboard pattern (upstream): row1 slots 100-102 = planks; row2 slot103 =
    # planks, slot104 = handcrafted:chests tag (vanilla chest), slot105 =
    # planks; row3 slots 106-108 = planks. Result slot 200 = 3 cupboards.
    pw = planks_wood or wood
    setup([(f"minecraft:{pw}_planks", 8), (centre, 1)])
    place(f"minecraft:{pw}_planks", [100, 101, 102, 103, 105, 106, 107, 108])
    place(centre, [104])
    got = result()
    print(f"8 {pw} planks + {centre} ->", json.dumps(got))
    return got


POT_SIZES = ["thin", "medium", "wide", "thick"]
# Upstream shaped base patterns, as crafting-grid cells (slots 100-108).
POT_BASE_CELLS = {
    "thin": [[100, 101], [103, 104]],
    "medium": [[100, 101], [103, 104], [106, 107]],
    "wide": [[100, 102], [103, 105], [107]],
    "thick": [[100, 102], [103, 105], [106, 107, 108]],
}

# Stone trim materials and the vanilla block each is crafted from (jar).
STONE_TRIMS = ["andesite", "blackstone", "bricks", "calcite", "deepslate", "diorite",
               "dripstone", "granite", "quartz", "red_sandstone", "sandstone", "stone"]
STONE_BLOCKS = {"dripstone": "minecraft:dripstone_block", "quartz": "minecraft:quartz_block"}

# Trophy mobs (jar census: 19) with the jar's mounting split and centres.
TROPHY_MOBS = ["bear", "blaze", "creeper", "evoker", "fox", "goat", "phantom",
               "pillager", "pufferfish", "salmon", "silverfish", "skeleton_horse",
               "skeleton", "spider", "tropical_fish", "vindicator", "witch",
               "wither_skeleton", "wolf"]
TROPHY_STATUE = ["creeper", "evoker", "pillager", "skeleton", "vindicator", "witch"]
TROPHY_HANGING = ["phantom"]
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
# Crafting-grid cell for each pattern column (row-major slots 100-108).
CRAFT_SLOTS = [[100, 101, 102], [103, 104, 105], [106, 107, 108]]


def trophy_recipe(mob, centre=None):
    c = centre or TROPHY_CENTRES[mob]
    if mob in TROPHY_STATUE:
        return [" # ", "#/#", "# #"], {"#": "minecraft:stone", "/": c}
    if mob in TROPHY_HANGING:
        # 26.3 renamed 1.21.1's minecraft:chain to minecraft:iron_chain.
        return ["@@@", "/#/"], {"@": "minecraft:iron_chain",
                                "/": "minecraft:oak_planks", "#": c}
    return ["###", "#/#", "###"], {"#": "minecraft:oak_planks", "/": c}


def craft_trophy(mob, centre=None):
    pattern, keys = trophy_recipe(mob, centre)
    cells = {}
    for r, row in enumerate(pattern):
        for col, ch in enumerate(row):
            if ch != " ":
                cells.setdefault(ch, []).append(CRAFT_SLOTS[r][col])
    setup([(keys[ch], len(slots)) for ch, slots in cells.items()])
    for ch, slots in cells.items():
        place(keys[ch], slots)
    got = result()
    print(f"{mob}: " + " + ".join(f"{len(s)} {keys[ch]}" for ch, s in cells.items()) + " ->", json.dumps(got))
    return got


def stone_block(material):
    return STONE_BLOCKS.get(material, f"minecraft:{material}")


def craft_stone_corner(material):
    # Corner pattern (jar): slots 100,103 upper rows; 106,107,108 bottom row.
    block = stone_block(material)
    setup([(block, 5)])
    place(block, [100, 103, 106, 107, 108])
    got = result()
    print(f"5 {block} (corner) ->", json.dumps(got))
    return got


def craft_stone_pillar(material):
    # Pillar pattern (jar): slots 100,103,106 (one column).
    block = stone_block(material)
    setup([(block, 3)])
    place(block, [100, 103, 106])
    got = result()
    print(f"3 {block} (pillar) ->", json.dumps(got))
    return got


def craft_pot_base(size, material="minecraft:terracotta"):
    cells = POT_BASE_CELLS[size]
    need = sum(len(row) for row in cells)
    setup([(material, need)])
    place(material, [s for row in cells for s in row])
    got = result()
    print(f"{need} {material} ({size}) ->", json.dumps(got))
    return got


def craft_pot_upgrade(size, material):
    # Shapeless upgrade (upstream): finish material + the matching
    # terracotta pot -> 1 finished pot. Any two free cells work.
    setup([(material, 1), (f"handcrafted:terracotta_{size}_pot", 1)])
    place(material, [100])
    place(f"handcrafted:terracotta_{size}_pot", [101])
    got = result()
    print(f"{material} + terracotta_{size}_pot ->", json.dumps(got))
    return got


CROCKERY_COLOURS = ["terracotta", "white", "blue", "yellow", "wood"]
CROCKERY_KINDS = ["bowl", "cup", "plate"]
CROCKERY_DYES = {"white": "minecraft:white_dye", "blue": "minecraft:blue_dye",
                 "yellow": "minecraft:yellow_dye"}


def crockery_pattern(kind):
    # The jar's base patterns (`#` the base material, `/` planks for the bowl).
    return {"bowl": ["# #", " # "], "cup": ["#", "#"], "plate": ["###"]}[kind]


def pattern_cells(pattern):
    cells = {}
    for r, row in enumerate(pattern):
        for col, ch in enumerate(row):
            if ch != " ":
                cells.setdefault(ch, []).append(CRAFT_SLOTS[r][col])
    return cells


def craft_crockery(colour, kind):
    # The jar's recipes: terracotta and wooden-slab shaped bases, dye upgrades
    # of the terracotta piece (shapeless).
    dye = CROCKERY_DYES.get(colour)
    if dye is not None:
        base = f"handcrafted:terracotta_{kind}"
        setup([(dye, 1), (base, 1)])
        place(dye, [100])
        place(base, [101])
        used = [dye, base]
    else:
        # The jar's wood_bowl recipe is "# #" / " / " (planks in the centre),
        # the other shapes use the shared base pattern.
        pattern = ["# #", " / "] if colour == "wood" and kind == "bowl" else crockery_pattern(kind)
        cells = pattern_cells(pattern)
        if colour == "terracotta":
            give = [("minecraft:terracotta", cells["#"])]
        else:
            give = [("minecraft:oak_slab", cells["#"])]
            if "/" in cells:
                give.append(("minecraft:oak_planks", cells["/"]))
        setup([(it, len(slots)) for it, slots in give])
        for it, slots in give:
            place(it, slots)
        used = [it for it, _ in give]
    got = result()
    print(f"{colour} {kind} ->", json.dumps(got))
    return got, used


def craft_crockery_combo(colour):
    if colour == "terracotta":
        items = [("handcrafted:terracotta_cup", 1), ("handcrafted:terracotta_plate", 1)]
    elif colour == "wood":
        items = [("handcrafted:wood_cup", 1), ("handcrafted:wood_plate", 1)]
    else:
        items = [(CROCKERY_DYES[colour], 1), ("handcrafted:terracotta_crockery_combo", 1)]
    setup(items)
    for n, (it, _) in enumerate(items):
        place(it, [100 + n])
    got = result()
    print(f"{colour} combo ->", json.dumps(got))
    return got, [it for it, _ in items]


fails = []
if mode == "cupboard-all":
    for w in WOODS:
        got = craft_cupboard(w)
        want = f"handcrafted:{w}_cupboard"
        if not got or got.get("item") != want or got.get("count") != 3:
            fails.append(f"{w}: expected 3 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 3:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 8 planks + chest consumed, 3 {want} in inventory")
elif mode == "cupboard-wrong":
    got = craft_cupboard("oak", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_cupboard":
        fails.append(f"cupboard-wrong: spruce planks crafted {got}, expected spruce_cupboard")
    else:
        print("cupboard differential ok: spruce planks made spruce_cupboard, not oak_cupboard")
elif mode == "cupboard-control":
    got = craft_cupboard("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"cupboard-control: stick centre crafted {got}, expected empty result")
    else:
        print("cupboard wrong-material control ok: stick centre -> empty result slot")
elif mode == "cupboard-selftest":
    got = craft_cupboard("oak")
    if not got or got.get("item") != "handcrafted:spruce_cupboard" or got.get("count") != 3:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_cupboard x3)")
elif mode == "crockery-all":
    for colour in CROCKERY_COLOURS:
        for kind in CROCKERY_KINDS:
            got, used = craft_crockery(colour, kind)
            want = f"handcrafted:{colour}_{kind}"
            count = 1 if colour in CROCKERY_DYES else 3
            if not got or got.get("item") != want or got.get("count") != count:
                fails.append(f"{want}: expected {count} at slot200, got {got}")
                continue
            run("click-slot", "200"); wait(4)
            inv = run("inventory").get("counts", {})
            if inv.get(want, 0) < count:
                fails.append(f"{want}: crafted but inventory has {inv.get(want,0)}")
            left = {it: inv.get(it, 0) for it in used if inv.get(it, 0)}
            if left:
                fails.append(f"{want}: ingredients not consumed {left}")
            else:
                print(f"{colour} {kind}: {' + '.join(used)} consumed, {count} {want} in inventory")
elif mode == "crockery-diff":
    # The dye upgrade needs the terracotta piece: an already-dyed bowl crafts
    # nothing with another dye.
    setup([("minecraft:white_dye", 1), ("handcrafted:blue_bowl", 1)])
    place("minecraft:white_dye", [100])
    place("handcrafted:blue_bowl", [101])
    got = result()
    if got is not None:
        fails.append(f"crockery differential: white dye + blue_bowl crafted {got}, expected empty")
    else:
        print("crockery differential ok: white dye + blue_bowl -> empty (terracotta base required)")
elif mode == "crockery-combos":
    for colour in CROCKERY_COLOURS:
        got, used = craft_crockery_combo(colour)
        want = f"handcrafted:{colour}_crockery_combo"
        if not got or got.get("item") != want or got.get("count") != 1:
            fails.append(f"{want}: expected 1 at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 1:
            fails.append(f"{want}: crafted but inventory has {inv.get(want,0)}")
        left = {it: inv.get(it, 0) for it in used if inv.get(it, 0)}
        if left:
            fails.append(f"{want}: ingredients not consumed {left}")
        else:
            print(f"{colour} combo: {' + '.join(used)} consumed, 1 {want} in inventory")
elif mode == "crockery-combo-control":
    setup([("handcrafted:terracotta_cup", 2)])
    place("handcrafted:terracotta_cup", [100, 101])
    got = result()
    if got is not None:
        fails.append(f"combo control: cup + cup crafted {got}, expected empty")
    else:
        print("combo wrong-material control ok: cup + cup -> empty result slot")
elif mode == "selftest-all":
    # The inverted leg: every assertion names what was observed and carries
    # the workflow's inversion marker. It must exit 1.
    got = craft_cupboard("oak")
    if not got or got.get("item") != "handcrafted:spruce_cupboard" or got.get("count") != 3:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_cupboard x3) (selftest, must fail)")
    got = craft_pot_base("medium")
    if not got or got.get("item") != "handcrafted:blue_glazed_medium_pot" or got.get("count") != 3:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted blue_glazed_medium_pot x3) (selftest, must fail)")
    got = craft_stone_corner("andesite")
    if not got or got.get("item") != "handcrafted:granite_corner_trim" or got.get("count") != 4:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted granite_corner_trim x4) (selftest, must fail)")
    got = craft_trophy("creeper")
    if not got or got.get("item") != "handcrafted:skeleton_trophy" or got.get("count") != 1:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted skeleton_trophy x1) (selftest, must fail)")
    got, _ = craft_crockery("white", "bowl")
    if not got or got.get("item") != "handcrafted:blue_bowl" or got.get("count") != 1:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted blue_bowl x1) (selftest, must fail)")
elif mode == "pot-selftest":
    got = craft_pot_base("medium")
    if not got or got.get("item") != "handcrafted:blue_glazed_medium_pot" or got.get("count") != 3:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted blue_glazed_medium_pot x3)")
elif mode == "pot-all":
    for s in POT_SIZES:
        got = craft_pot_base(s)
        want = f"handcrafted:terracotta_{s}_pot"
        if not got or got.get("item") != want or got.get("count") != 3:
            fails.append(f"terracotta {s}: expected 3 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 3:
            fails.append(f"{s}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get("minecraft:terracotta", 0) != 0:
            fails.append(f"{s}: terracotta not consumed ({inv.get('minecraft:terracotta',0)})")
        else:
            print(f"{s}: terracotta consumed, 3 {want} in inventory")
    upgrades = [("white_glazed", "minecraft:white_glazed_terracotta"),
                ("blue_glazed", "minecraft:blue_glazed_terracotta"),
                ("golden", "minecraft:gold_block")]
    for s in POT_SIZES:
        for m, mat in upgrades:
            got = craft_pot_upgrade(s, mat)
            want = f"handcrafted:{m}_{s}_pot"
            if not got or got.get("item") != want or got.get("count") != 1:
                fails.append(f"upgrade {m} {s}: expected 1 {want} at slot200, got {got}")
                continue
            run("click-slot", "200"); wait(4)
            inv = run("inventory").get("counts", {})
            if inv.get(want, 0) < 1:
                fails.append(f"{m} {s}: crafted {want} reached inventory as {inv.get(want,0)}")
            if inv.get(mat, 0) != 0 or inv.get(f"handcrafted:terracotta_{s}_pot", 0) != 0:
                fails.append(f"{m} {s}: ingredients not consumed finish={inv.get(mat,0)} base={inv.get(f'handcrafted:terracotta_{s}_pot',0)}")
            else:
                print(f"{m} {s}: {mat} + terracotta pot consumed, 1 {want} in inventory")
elif mode == "pot-wrong":
    # Differential: the finish material decides the result, not the base pot.
    got = craft_pot_upgrade("medium", "minecraft:white_glazed_terracotta")
    if not got or got.get("item") != "handcrafted:white_glazed_medium_pot":
        fails.append(f"pot-wrong: white glaze crafted {got}, expected white_glazed_medium_pot")
    else:
        print("pot differential ok: white glaze made white_glazed_medium_pot, not blue_glazed_medium_pot")
elif mode == "pot-control":
    # Wrong material in the base pattern: dirt (no 2x2 vanilla recipe) -> empty.
    got = craft_pot_base("thin", material="minecraft:dirt")
    if got is not None:
        fails.append(f"pot-control: dirt instead of terracotta crafted {got}, expected empty result")
    else:
        print("pot wrong-material control ok: dirt instead of terracotta -> empty result slot")
elif mode == "stone-corner-all":
    for m in STONE_TRIMS:
        got = craft_stone_corner(m)
        want = f"handcrafted:{m}_corner_trim"
        if not got or got.get("item") != want or got.get("count") != 4:
            fails.append(f"{m} corner: expected 4 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 4:
            fails.append(f"{m} corner: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(stone_block(m), 0) != 0:
            fails.append(f"{m} corner: material not consumed ({inv.get(stone_block(m),0)})")
        else:
            print(f"{m}: 5 material consumed, 4 {want} in inventory")
elif mode == "stone-pillar-all":
    for m in STONE_TRIMS:
        got = craft_stone_pillar(m)
        want = f"handcrafted:{m}_pillar_trim"
        if not got or got.get("item") != want or got.get("count") != 4:
            fails.append(f"{m} pillar: expected 4 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 4:
            fails.append(f"{m} pillar: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(stone_block(m), 0) != 0:
            fails.append(f"{m} pillar: material not consumed ({inv.get(stone_block(m),0)})")
        else:
            print(f"{m}: 3 material consumed, 4 {want} in inventory")
elif mode == "stone-wrong":
    # Differential: granite material crafts granite, not andesite.
    got = craft_stone_corner("granite")
    if not got or got.get("item") != "handcrafted:granite_corner_trim":
        fails.append(f"stone-wrong: granite crafted {got}, expected granite_corner_trim")
    else:
        print("stone differential ok: granite made granite_corner_trim, not andesite_corner_trim")
elif mode == "stone-control":
    # Wrong material mix: the corner pattern wants five of one block.
    setup([("minecraft:andesite", 2), ("minecraft:diorite", 3)])
    place("minecraft:andesite", [100, 103])
    place("minecraft:diorite", [106, 107, 108])
    got = result()
    print("2 andesite + 3 diorite ->", json.dumps(got))
    if got is not None:
        fails.append(f"stone-control: mixed andesite+diorite crafted {got}, expected empty result")
    else:
        print("stone wrong-material control ok: mixed andesite+diorite -> empty result slot")
elif mode == "stone-selftest":
    got = craft_stone_corner("andesite")
    if not got or got.get("item") != "handcrafted:granite_corner_trim" or got.get("count") != 4:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted granite_corner_trim x4) (selftest, must fail)")
elif mode == "trophy-all":
    for mob in TROPHY_MOBS:
        got = craft_trophy(mob)
        want = f"handcrafted:{mob}_trophy"
        if not got or got.get("item") != want or got.get("count") != 1:
            fails.append(f"{mob}: expected 1 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 1:
            fails.append(f"{mob}: crafted {want} reached inventory as {inv.get(want,0)}")
        _, keys = trophy_recipe(mob)
        left = {k: inv.get(k, 0) for k in keys.values() if inv.get(k, 0) != 0}
        if left:
            fails.append(f"{mob}: ingredients not consumed {left}")
        else:
            print(f"{mob}: ingredients consumed, 1 {want} in inventory")
elif mode == "trophy-diff":
    # Same stone ring, another head: the centre decides.
    got = craft_trophy("creeper", centre="minecraft:skeleton_skull")
    if not got or got.get("item") != "handcrafted:skeleton_trophy":
        fails.append(f"trophy-diff: skeleton skull in the creeper ring crafted {got}, expected skeleton_trophy")
    else:
        print("trophy differential ok: the centre decided - skeleton skull made skeleton_trophy, not creeper_trophy")
elif mode == "trophy-control":
    got = craft_trophy("creeper", centre="minecraft:stick")
    if got is not None:
        fails.append(f"trophy-control: stick centre crafted {got}, expected empty result")
    else:
        print("trophy wrong-material control ok: stick centre -> empty result slot")
elif mode == "drawer-all":
    for w in WOODS:
        got = craft_drawer(w)
        want = f"handcrafted:{w}_drawer"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 6 slabs + 2 planks + chest consumed, 2 {want} in inventory")
elif mode == "drawer-wrong":
    got = craft_drawer("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_drawer":
        fails.append(f"drawer-wrong: spruce slabs+planks+chest crafted {got}, expected spruce_drawer")
    else:
        print("drawer differential ok: spruce slabs+planks made spruce_drawer, not oak_drawer")
elif mode == "drawer-control":
    got = craft_drawer("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"drawer-control: stick centre crafted {got}, expected empty result")
    else:
        print("drawer wrong-material control ok: stick centre -> empty result slot")
elif mode == "drawer-selftest":
    got = craft_drawer("oak")
    if not got or got.get("item") != "handcrafted:spruce_drawer" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_drawer x2)")
elif mode == "counter-all":
    for w in WOODS:
        got = craft_counter(w)
        want = f"handcrafted:{w}_counter"
        if not got or got.get("item") != want or got.get("count") != 3:
            fails.append(f"{w}: expected 3 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 3:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get("minecraft:calcite", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed calcite={inv.get('minecraft:calcite',0)} planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 3 calcite + 2 planks + chest consumed, 3 {want} in inventory")
elif mode == "counter-wrong":
    got = craft_counter("oak", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_counter":
        fails.append(f"counter-wrong: spruce planks crafted {got}, expected spruce_counter")
    else:
        print("counter differential ok: spruce planks made spruce_counter, not oak_counter")
elif mode == "counter-control":
    # Spruce slab, not oak: an oak slab over oak planks around a chest is the
    # desk recipe (2 desks) and the first hosted run caught exactly that. A
    # slab that matches no family proves the top row must be calcite.
    got = craft_counter("oak", top="minecraft:spruce_slab")
    if got is not None:
        fails.append(f"counter-control: slab instead of calcite crafted {got}, expected empty result")
    else:
        print("counter wrong-material control ok: spruce slab instead of calcite -> empty result slot")
elif mode == "counter-selftest":
    got = craft_counter("oak")
    if not got or got.get("item") != "handcrafted:spruce_counter" or got.get("count") != 3:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_counter x3)")
elif mode == "shelf-all":
    for w in WOODS:
        got = craft_shelf(w)
        want = f"handcrafted:{w}_shelf"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 6 slabs + 2 planks + chest consumed, 2 {want} in inventory")
elif mode == "shelf-wrong":
    got = craft_shelf("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_shelf":
        fails.append(f"shelf-wrong: spruce slabs+planks+chest crafted {got}, expected spruce_shelf")
    else:
        print("shelf differential ok: spruce slabs+planks made spruce_shelf, not oak_shelf")
elif mode == "shelf-control":
    got = craft_shelf("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"shelf-control: stick centre crafted {got}, expected empty result")
    else:
        print("shelf wrong-material control ok: stick centre -> empty result slot")
elif mode == "shelf-selftest":
    got = craft_shelf("oak")
    if not got or got.get("item") != "handcrafted:spruce_shelf" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_shelf x2)")
elif mode == "desk-all":
    for w in WOODS:
        got = craft_desk(w)
        want = f"handcrafted:{w}_desk"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 3 slabs + 2 planks + chest consumed, 2 {want} in inventory")
elif mode == "desk-wrong":
    got = craft_desk("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_desk":
        fails.append(f"desk-wrong: spruce slabs+planks+chest crafted {got}, expected spruce_desk")
    else:
        print("desk differential ok: spruce slabs+planks made spruce_desk, not oak_desk")
elif mode == "desk-control":
    got = craft_desk("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"desk-control: stick centre crafted {got}, expected empty result")
    else:
        print("desk wrong-material control ok: stick centre -> empty result slot")
elif mode == "desk-selftest":
    got = craft_desk("oak")
    if not got or got.get("item") != "handcrafted:spruce_desk" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_desk x2)")
elif mode == "sidetable-all":
    for w in WOODS:
        got = craft_side_table(w)
        want = f"handcrafted:{w}_side_table"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 3 slabs + 4 planks + chest consumed, 2 {want} in inventory")
elif mode == "sidetable-wrong":
    got = craft_side_table("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_side_table":
        fails.append(f"sidetable-wrong: spruce slabs+planks+chest crafted {got}, expected spruce_side_table")
    else:
        print("side-table differential ok: spruce slabs+planks made spruce_side_table, not oak_side_table")
elif mode == "sidetable-control":
    got = craft_side_table("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"sidetable-control: stick centre crafted {got}, expected empty result")
    else:
        print("side-table wrong-material control ok: stick centre -> empty result slot")
elif mode == "sidetable-selftest":
    got = craft_side_table("oak")
    if not got or got.get("item") != "handcrafted:spruce_side_table" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_side_table x2)")
elif mode == "nightstand-selftest":
    got = craft_nightstand("oak")
    if not got or got.get("item") != "handcrafted:spruce_nightstand" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_nightstand x2)")
elif mode == "nightstand-all":
    for w in WOODS:
        got = craft_nightstand(w)
        want = f"handcrafted:{w}_nightstand"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:chest", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)} chest={inv.get('minecraft:chest',0)}")
        else:
            print(f"{w}: 5 planks + chest consumed, 2 {want} in inventory")
elif mode == "nightstand-wrong":
    got = craft_nightstand("oak", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_nightstand":
        fails.append(f"nightstand-wrong: spruce planks+chest crafted {got}, expected spruce_nightstand")
    else:
        print("nightstand differential ok: spruce planks made spruce_nightstand, not oak_nightstand")
elif mode == "nightstand-control":
    got = craft_nightstand("oak", centre="minecraft:stick")
    if got is not None:
        fails.append(f"nightstand-control: stick centre crafted {got}, expected empty result")
    else:
        print("nightstand wrong-material control ok: stick centre -> empty result slot")
elif mode == "pillar-all":
    for w in WOODS:
        got = craft_pillar_trim(w)
        want = f"handcrafted:{w}_pillar_trim"
        if not got or got.get("item") != want or got.get("count") != 4:
            fails.append(f"{w}: expected 4 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 4:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)}")
        else:
            print(f"{w}: 3 planks consumed, 4 {want} in inventory")
elif mode == "pillar-wrong":
    got = craft_pillar_trim("spruce")
    if not got or got.get("item") != "handcrafted:spruce_pillar_trim":
        fails.append(f"pillar-wrong: spruce planks crafted {got}, expected spruce_pillar_trim")
    else:
        print("pillar differential ok: spruce planks made spruce_pillar_trim, not oak_pillar_trim")
elif mode == "pillar-control":
    got = craft_pillar_trim("oak", top_wood="acacia")
    if got is not None:
        fails.append(f"pillar-control: mixed acacia+oak planks crafted {got}, expected empty result")
    else:
        print("pillar wrong-material control ok: mixed-wood planks -> empty result slot")
elif mode == "pillar-selftest":
    got = craft_pillar_trim("oak")
    if not got or got.get("item") != "handcrafted:spruce_pillar_trim" or got.get("count") != 4:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_pillar_trim x4)")
elif mode == "trim-all":
    for w in WOODS:
        got = craft_corner_trim(w)
        want = f"handcrafted:{w}_corner_trim"
        if not got or got.get("item") != want or got.get("count") != 4:
            fails.append(f"{w}: expected 4 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 4:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)}")
        else:
            print(f"{w}: 5 planks consumed, 4 {want} in inventory")
elif mode == "trim-wrong":
    got = craft_corner_trim("spruce")
    if not got or got.get("item") != "handcrafted:spruce_corner_trim":
        fails.append(f"trim-wrong: spruce planks crafted {got}, expected spruce_corner_trim")
    else:
        print("trim differential ok: spruce planks made spruce_corner_trim, not oak_corner_trim")
elif mode == "trim-control":
    got = craft_corner_trim("oak", top_wood="acacia")
    if got is not None:
        fails.append(f"trim-control: mixed acacia+oak planks crafted {got}, expected empty result")
    else:
        print("trim wrong-material control ok: mixed-wood planks -> empty result slot")
elif mode == "trim-selftest":
    got = craft_corner_trim("oak")
    if not got or got.get("item") != "handcrafted:spruce_corner_trim" or got.get("count") != 4:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_corner_trim x4)")
elif mode == "dining-all":
    for w in WOODS:
        got = craft_dining_bench(w)
        want = f"handcrafted:{w}_dining_bench"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)}")
        else:
            print(f"{w}: 3 slabs + 2 planks consumed, 2 {want} in inventory")
elif mode == "dining-wrong":
    got = craft_dining_bench("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_dining_bench":
        fails.append(f"dining-wrong: spruce slabs+planks crafted {got}, expected spruce_dining_bench")
    else:
        print("dining-bench differential ok: spruce slabs+planks made spruce_dining_bench, not oak_dining_bench")
elif mode == "dining-control":
    got = craft_dining_bench("oak", slab_wood="acacia", planks_wood="oak")
    if got is not None:
        fails.append(f"dining-control: acacia slabs + oak planks crafted {got}, expected empty result")
    else:
        print("dining-bench wrong-material control ok: acacia slabs + oak planks -> empty result slot")
elif mode == "dining-selftest":
    got = craft_dining_bench("oak")
    if not got or got.get("item") != "handcrafted:spruce_dining_bench" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_dining_bench x2)")
elif mode == "bench-all":
    for w in WOODS:
        got = craft_bench(w)
        want = f"handcrafted:{w}_bench"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get(f"minecraft:{w}_slab", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)} slab={inv.get(f'minecraft:{w}_slab',0)}")
        else:
            print(f"{w}: 5 planks + 3 slabs consumed, 2 {want} in inventory")
elif mode == "bench-wrong":
    got = craft_bench("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_bench":
        fails.append(f"bench-wrong: spruce planks+slabs crafted {got}, expected spruce_bench")
    else:
        print("bench differential ok: spruce planks+slabs made spruce_bench, not oak_bench")
elif mode == "bench-control":
    got = craft_bench("oak", slab_wood="acacia", planks_wood="oak")
    if got is not None:
        fails.append(f"bench-control: oak planks + acacia slabs crafted {got}, expected empty result")
    else:
        print("bench wrong-material control ok: oak planks + acacia slabs -> empty result slot")
elif mode == "bench-selftest":
    got = craft_bench("oak")
    if not got or got.get("item") != "handcrafted:spruce_bench" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_bench x2)")
elif mode == "chair-all":
    for w in WOODS:
        got = craft_chair(w)
        want = f"handcrafted:{w}_chair"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_slab", 0) != 0 or inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:stick", 0) != 0:
            fails.append(f"{w}: ingredients not consumed slab={inv.get(f'minecraft:{w}_slab',0)} planks={inv.get(f'minecraft:{w}_planks',0)} stick={inv.get('minecraft:stick',0)}")
        else:
            print(f"{w}: 1 slab + 2 planks + 2 sticks consumed, 2 {want} in inventory")
elif mode == "chair-wrong":
    got = craft_chair("oak", slab_wood="spruce", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_chair":
        fails.append(f"chair-wrong: spruce slab+planks crafted {got}, expected spruce_chair")
    else:
        print("chair differential ok: spruce slab+planks made spruce_chair, not oak_chair")
elif mode == "chair-control":
    got = craft_chair("oak", slab_wood="acacia", planks_wood="oak")
    if got is not None:
        fails.append(f"chair-control: mixed acacia slab + oak planks crafted {got}, expected empty result")
    else:
        print("chair wrong-material control ok: acacia slab + oak planks -> empty result slot")
elif mode == "chair-selftest":
    got = craft_chair("oak")
    if not got or got.get("item") != "handcrafted:spruce_chair" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_chair x2)")
elif mode == "wrong":
    got = craft("oak", planks_wood="spruce")
    if not got or got.get("item") != "handcrafted:spruce_table":
        fails.append(f"wrong-wood: spruce planks crafted {got}, expected spruce_table")
    else:
        print("wrong-wood differential ok: spruce planks made spruce_table, not oak_table")
elif mode == "selftest":
    got = craft("oak")
    if not got or got.get("item") != "handcrafted:spruce_table" or got.get("count") != 2:
        fails.append(f"SELFTEST observed slot200={got} (expected inverted spruce_table x2)")
else:
    for w in WOODS:
        got = craft(w)
        want = f"handcrafted:{w}_table"
        if not got or got.get("item") != want or got.get("count") != 2:
            fails.append(f"{w}: expected 2 {want} at slot200, got {got}")
            continue
        run("click-slot", "200"); wait(4)
        inv = run("inventory").get("counts", {})
        if inv.get(want, 0) < 2:
            fails.append(f"{w}: crafted {want} reached inventory as {inv.get(want,0)}")
        if inv.get(f"minecraft:{w}_planks", 0) != 0 or inv.get("minecraft:stick", 0) != 0:
            fails.append(f"{w}: ingredients not consumed planks={inv.get(f'minecraft:{w}_planks',0)} stick={inv.get('minecraft:stick',0)}")
        else:
            print(f"{w}: 3 planks + 2 sticks consumed, 2 {want} in inventory")

run("close")
if fails:
    for f in fails:
        print(f"FAIL: {f}", file=sys.stderr)
    raise SystemExit(1)
print("craft_check PASS")
