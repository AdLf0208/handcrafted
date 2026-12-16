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
each in thin/medium/wide/thick):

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
| counter | `@@@` / `#/#` (calcite, planks, chest tag) | 3 |
| cupboard | `###` / `#/#` / `###` (planks, chest tag) | 3 |
| pot (terracotta base) | `##`/`##`, `##`/`##`/`##`, `# #`/`# #`/` # `, `# #`/`# #`/`###` (terracotta) | 3 |
| pot (finishes) | shapeless: glazed terracotta or gold block + the matching terracotta pot | 1 |

The `handcrafted:chests` item tag is shipped as the jar defines it
(`minecraft:chest` plus an optional `#c:chests`).

## What this port does not implement

- The upstream blocks' connecting/colour states (`color`, `facing`, `shape`,
  `type`, `waterlogged`, `trim`, `half`, ...): each port block is a single
  state on its wood's planks template.
- Container behaviour (menus/screens) for the storage-shaped pieces; the
  port ships the blocks and their recipes only.
- The remaining families (trophies, cushions, crockery, stone trims).

## Installing

Build the package and drop it in the launcher's mods folder:

```sh
cargo horizon-mod build          # writes target/horizon-mod/handcrafted.hmod
```

## Layout

- `src/runtime.rs` - the pure furniture rules (ids, patterns, yields) and
  their unit tests; `src/lib.rs` - the `Hooks` implementation (empty so far).
- `horizon-mod.toml` - the package manifest (pin: Horizon `7ec3f5b`, mixins
  `e59da909`).
- `tools/gen_assets.py` - the asset generator; `tools/craft_check.py` - the
  in-game craft assertions; `tools/e2e.sh` - the end-to-end harness.
- `RECEIPT.md` - the delivered package's digest and verification;
  `CONTENT.md` - the content inventory; `notes.md` - the slice history.
