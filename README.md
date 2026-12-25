# Handcrafted

A Horizon port of [Handcrafted](https://github.com/terrarium-earth/Handcrafted) by
Terrarium Earth: wooden furniture for every wood type. ATM10 ships
`handcrafted-neoforge-1.21.1-4.0.3`.

- **Upstream licence:** the Terrarium Licence. Its code (data files, build
  scripts, Java/Kotlin sources, `mods.toml`) is MIT; everything that is not
  Code is All Rights Reserved, so the upstream textures, models and lang are
  not redistributed. This port regenerates every asset procedurally
  (`tools/gen_assets.py`, reproducible with `--check`) from an invented
  palette: zero jar-derived asset bytes.
- **Upstream:** <https://github.com/terrarium-earth/Handcrafted>

## What this port implements

Thirteen furniture families in all eleven woods (acacia, bamboo, birch, cherry,
crimson, dark_oak, jungle, mangrove, oak, spruce, warped), each with its
shaped crafting recipe, block declaration, loot table and generated assets,
plus the pot family (16 pots: terracotta, white glazed, blue glazed and golden,
each in thin/medium/wide/thick), the stone trim family (24 trims: twelve
stone materials - andesite, blackstone, bricks, calcite, deepslate, diorite,
dripstone, granite, quartz, red sandstone, sandstone, stone - each in corner
and pillar form), the trophy family (19 mob heads as decorative blocks) and
the crockery family (15 pieces - bowl, cup and plate in terracotta, white,
blue, yellow and wood - stacking 1..6 by a click with the same piece, plus 5
combos whose block entity stores one displayed item).
The seven storage-shaped families (desk, side table, nightstand, shelf,
drawer, counter, cupboard) share upstream's one 27-slot container block
entity, opened as the vanilla 9x3 chest menu with the chest's own 9x3 slot
grid on screen, the block's `open` state follows the viewers (the first
viewer opens it, the last close shuts it, a second viewer keeps it open), a
hopper reaches every slot from every face (in and out, as upstream's plain
`Container` answers a hopper: one above pushes in, one below pulls out), and
a comparator beside any of them reads the container's vanilla signal (the
block-entity tick publishes it, so a contents change wakes the comparators
beside it as upstream's `setChanged` does), and the crockery combos' one
display slot answers a comparator the same way (the one-slot container
signal, published by the combo's block-entity tick, so a stored or taken item
wakes the comparators beside it):

| family | recipe | yield |
|---|---|---|
| table | `###` / `/ /` (planks, sticks) | 2 |
| chair | `- ` / `##` / `//` (slab, planks, sticks) | 2 |
| bench | `###` / `---` / `# #` (planks, slabs) | 2 |
| dining bench | `---` / `# #` (slabs, planks) | 2 |
| corner trim | `#  ` / `#  ` / `###` (planks) | 4 |
| pillar trim | `#` / `#` / `#` (planks) | 4 |
| desk | `---` / `#/#` (slabs, planks, chest tag) | 2 |
| side table | `---` / `#/#` / `# #` (slabs, planks, chest tag) | 2 |
| nightstand | `###` / `#/#` (planks, chest tag) | 2 |
| shelf | `---` / `#/#` / `---` (slabs, planks, chest tag) | 2 |
| drawer | `#/#` / `---` / `---` (planks, slabs, chest tag) | 2 |
| counter | `@@@` / `#/#` (calcite, chest tag) | 3 |
| cupboard | `###` / `#/#` / `###` (planks, chest tag) | 3 |
| pot (terracotta base) | `##`/`##`, `##`/`##`/`##`, `# #`/`# #`/` # `, `# #`/`# #`/`###` (terracotta) | 3 |
| pot (finishes) | shapeless: glazed terracotta or gold block + the matching terracotta pot | 1 |
| stone corner trim | `#  ` / `#  ` / `###` (the material block) | 4 |
| stone pillar trim | `#` / `#` / `#` (the material block) | 4 |
| wall trophy | `###` / `#/#` / `###` (planks tag around the mob's item) | 1 |
| statue trophy | ` # ` / `#/#` / `# #` (stone around the mob's item) | 1 |
| hanging trophy | `@@@` / `/#/` (chain, planks tag, membrane) | 1 |
| crockery (terracotta) | `# #`/` # ` (bowl), `#`/`#` (cup), `###` (plate), terracotta | 3 |
| crockery (wood) | same patterns on wooden slabs (bowl also binds planks) | 3 |
| crockery (dyes) | shapeless: dye + the terracotta piece | 1 |
| crockery combo | shapeless: cup + plate (terracotta, wood), or dye + terracotta combo | 1 |

The `handcrafted:chests` item tag is shipped as the jar defines it
(`minecraft:chest` plus an optional `#c:chests`), and so are the
`handcrafted:corner_trims` / `handcrafted:pillar_trims` block and item tags
(all eleven woods plus all twelve stone materials), the trophy tags
(`trophies`, `wall_trophies`, `statue_trophies`, `hanging_trophies`) and the
crockery tags (`crockery`, `crockery_combos`, block and item each).

## What this port does not implement

- The upstream blocks' connecting/colour states (`color`, `facing`, `shape`,
  `type`, `waterlogged`, `trim`, `half`, ...): each port block is a single
  state on its wood's planks template (the stone trims on their material
  block), except the storage-shaped pieces, whose barrel template carries
  only its `facing`/`open` states.
- The storage pieces' menu is the vanilla 9x3 chest menu over the shared
  27-slot container (the chest's slot grid laid out on screen); their
  automation faces are a hopper's plain-container view, not upstream's
  per-block `WorldlyContainer`-style rules (upstream has none either - its
  `ContainerBlockEntity` is a plain `Container`).
- Cushions: `blocked(no-seat-entity-surface)`. Upstream's `CushionBlock` is a
  `SittableBlock` that spawns a `Seat` entity and mounts the player; this pin
  has no seat hook or Part, content entity types copy only a thrown projectile
  or a fixed set of living mobs, and general entity types are registration/tick
  only, so the seat cannot be expressed.
- Crockery deviations: the pieces carry the upstream `pieces` 1..6 stacking
  state (a click with the same piece stacks it up to six, the shape grows with
  the stack and the loot drops the stack's size), but not `facing` or
  `waterlogged`; the combo's stored item is not drawn on the block (no client
  renderer; the slot, its interactions and its drops are ported).

## Installing

Build the package and drop it in the launcher's mods folder:

```sh
cargo horizon-mod build          # writes target/horizon-mod/handcrafted.hmod
```

## Layout

- `src/runtime.rs` - the pure furniture rules (ids, patterns, yields, stack
  cap, the storage block table, the container comparator signal, the hopper
  access view) and their
  unit tests; `src/support.rs` - the game glue (the crockery combo's block
  entity, its Part, click and drops, the piece stacking click, and the storage
  families' shared 27-slot container with its comparator output, and the
  combos' one-slot comparator output); `src/lib.rs` - the `Hooks`
  implementation wiring them.
- `horizon-mod.toml` - the package manifest (pin: Horizon `ee172b7`, mixins
  `4b21053b`, game 26.4.1).
- `tools/gen_assets.py` - the asset generator; `tools/craft_check.py` - the
  in-game craft assertions; `tools/e2e.sh` - the end-to-end harness.
- `RECEIPT.md` - the delivered package's digest and verification;
  `CONTENT.md` - the content inventory; `notes.md` - the slice history.
- `LICENSE` / `LICENSE-NOTICE.md` - the package's MIT licence and its
  provenance (both shipped inside the archive).
