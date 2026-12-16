# Handcrafted — port notes

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

Class content, tier machines (ledger). Slice 1 shape: data-tier table family
(declarations + shaped recipes + regenerated assets) in the flat native
package; no hooks needed yet (empty `Hooks`), kind `native-mod` from 0.1.0
because later families (cupboard etc.) will need code.

## Gate (2026-12-16, evidence/handcrafted/gate.log)
- Ledger: `handcrafted,Handcrafted,content,machines,LicenseRef-Terrarium-Licence,pending,P0,,`
- `licence-gate.py` exit 0 dispatchable; `dispatch-gate.py` exit 0 (not on main,
  first publication); `precheck-mod.py` exit 2 (rank-3 custom, terms read).
- Terrarium License v1 (upstream `LICENSE`): Code (data/, shaders, build
  scripts, java/kt, toml/mods.toml) = MIT; "Everything that is not defined as
  Code is All Rights Reserved" => textures/models/lang are assets-ARR.
- Jar: `handcrafted-neoforge-1.21.1-4.0.3.jar` (Modrinth pJmCFF0p),
  sha256 `6f2a776fb28ed07d370899814e5e711fbeebe31396097d78a3b550439b364948`,
  kept in `ports/_shared/licence-cache/`. mods.toml declares
  `license = "Terrarium Licence"`, version 4.0.3.
- Registry: `mods/handcrafted.toml` on horizon-mods main = HTTP 404 (first pub).
- Author repo `AdLf0208/handcrafted`: does not exist (`gh repo view` fails).
  Tier G skipped (no-repo); hosted leg `blocked(no author repo)`; licensed
  local fallback (no-repo form) used. Repo never created.

## Census (jar inventory only)
268 blockstates; 15 furniture families × 11 woods (acacia, bamboo, birch,
cherry, crimson, dark_oak, jungle, mangrove, oak, spruce, warped): bench,
chair, corner_trim, couch, counter, cupboard, desk, dining_bench, drawer,
fancy_bed, nightstand, pillar_trim, shelf, side_table, table. Plus trophies,
cushions, crockery, pots, stone trims. 317 recipe/advancement files.

## Slice 1 landed: table family × 11 woods
Recipe per wood (verified in jar for all 11): `###` / `/ /`, `#` =
`<wood>_planks`, `/` = stick, result 2× `handcrafted:<wood>_table`.
No chest tag / menu / block-entity needed, so pin surfaces are block
declaration (per-wood planks template), shaped recipe, place/readback.

## Assets: regenerated, zero jar bytes
`tools/gen_assets.py` synthesises 78 files (11 textures, models, blockstates,
items, lang, block declarations, recipes, loot tables) from an invented
palette. `--check` reproducible. Jar-byte-identical count = 0 (sha256
comparison over all 15,197 jar entries vs every generated file).

## Coverage
| family | status |
|---|---|
| table ×11 woods | tested (bind, place/readback, craft exact output+consumption; wrong-wood differential; SELFTEST inversion) |
| chair/bench/… (13 other wood families) | not ported (next slices) |
| cupboard/counter/drawer | not ported — needs container/menu + shape states |
| trophies/cushions/crockery/pots/trims | not ported |

Deviation: upstream table has connecting shape/colour states; slice 1 ships
a single-state table (top slab + 4 legs) with full-cube template collision.
Connective shapes are a later slice.

## Verification (no-repo fallback form)
Shared pin game (7ec3f5b) + `--dev-mod` content staging (same assets/data,
manifest without `[native]`; the native half is proven by
`cargo horizon-mod check/build`, empty Hooks). Hosted leg blocked above.
- `cargo test`: 3 passed (TDD red first: stubbed `table_id` failed 2 tests,
  then green). fmt/clippy -D warnings clean.
- e2e default: `PASS: 11/11 bound, 11/11 placed+readback, 11/11 crafted
  (2 tables, ingredients consumed), wrong-wood differential, unknown refused`
  EXIT:0 (evidence/handcrafted/e2e-default.log). Screenshot read-opened:
  PASS-VISUAL, 11 tinted tables visible, sha256 in log; PNG deleted locally.
- e2e SELFTEST=1: FAIL observed slot200=`handcrafted:oak_table` x2, EXIT:1
  (evidence/handcrafted/e2e-selftest.log).
- Package x2 deterministic: `handcrafted.hmod` 33,776 B sha256
  `9a82a59559ecbc0b5967142e8c45af2fd259a67ef895c133cb85aece89476209`, v0.1.0.

## Next slice
Chair family ×11 woods (recipe `- ` / `##` / `//`: slab, planks, sticks →
2× chair): prove in game by crafting acacia_chair exactly (output+consumed
quoted), placing it and reading back `handcrafted:acacia_chair`, plus a
spruce_chair differential and SELFTEST inversion naming observed slot200.
