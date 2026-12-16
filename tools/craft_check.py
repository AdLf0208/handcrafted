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


fails = []
if mode == "wrong":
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
