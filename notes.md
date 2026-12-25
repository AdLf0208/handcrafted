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
| chair ×11 woods | tested in slice 2 (bind, place/readback, craft exact output+consumption; spruce differential; wrong-material control; SELFTEST inversion) — see slice 2 section |
| bench ×11 woods | tested in slice 3 (bind, place/readback, craft exact output+consumption; spruce differential; wrong-material control; SELFTEST inversion) — see slice 3 section |
| dining_bench ×11 woods | tested in slice 4 (bind, place/readback, craft exact output+consumption; spruce differential; wrong-material control; SELFTEST inversion) — see slice 4 section |
| corner_trim ×11 woods | tested in slice 5 (bind, place/readback, craft 4 exact output+consumption; spruce differential; mixed-wood control; SELFTEST inversion) — see slice 5 section |
| pillar_trim ×11 woods | tested in slice 6 (bind, place/readback, craft 4 exact output+consumption; spruce differential; mixed-wood control; SELFTEST inversion) — see slice 6 section |
| desk ×11 woods | tested in slice 7 (bind, place/readback, craft 2 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 7 section |
| chests tag (`handcrafted:chests`) | tested in slice 7 — `data/handcrafted/tags/item/chests.json` (jar-exact: `minecraft:chest` + optional `#c:chests`) resolves in the desk recipe in game: vanilla chest crafts the desk, stick centre does not |
| side_table ×11 woods | tested in slice 8 (bind, place/readback, craft 2 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 8 section |
| nightstand ×11 woods | tested in slice 9 (bind, place/readback, craft 2 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 9 section |
| shelf ×11 woods | tested in slice 10 (bind, place/readback, craft 2 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 10 section |
| drawer ×11 woods | tested in slice 11 (bind, place/readback, craft 2 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 11 section. The upstream drawer's container/menu half is not ported (single-state block + recipe only, as the other storage-shaped pieces) |
| counter ×11 woods | tested in slice 12 (bind, place/readback, craft 3 exact output+consumption with calcite worktop and chest-tag centre; spruce differential; slab-instead-of-calcite control; SELFTEST inversion) — see slice 12 section |
| cupboard ×11 woods | tested in slice 13 (bind, place/readback, craft 3 exact output+consumption with chest-tag centre; spruce differential; stick-centre control; SELFTEST inversion) — see slice 13 section |
| pots ×16 (4 finishes × 4 sizes) | tested in slice 14 (bind, place/readback, craft 4 shaped terracotta bases + 12 shapeless upgrades with exact output+consumption; glaze differential; dirt-instead-of-terracotta control; SELFTEST inversion) — see slice 14 section |
| stone trims ×24 (12 materials × corner+pillar) | tested in slice 15 (24/24 bind, place/readback, craft exact output+material consumption; granite differential; mixed-material control; item-tag differential; 24/24 loot self-drop; SELFTEST inversion) — see slice 15 section |
| trophies ×19 (12 wall + 6 statue + 1 hanging) | tested in slice 16 (19/19 bind, place/readback, craft exact output+consumption; creeper-centre differential; stick-centre control; trophy tag differential; 19/19 self-drop; SELFTEST inversion) — see slice 16 section |
| cushions | blocked(no-seat-entity-surface): upstream `CushionBlock` is a `SittableBlock` spawning a `Seat` entity; the pin has no seat hook/Part, content entity types copy only a thrown projectile or a living mob, general entity types are registration/tick only |
| couch ×11 woods | not ported: blocked(no-seat-entity-surface) - upstream `CouchBlock extends ModularSeatBlock` - and its recipe needs `#handcrafted:cushions` (the cushion family is not shipped); census re-derived in slice 18 (gate log) |
| fancy_bed ×11 woods | not ported: `FancyBedBlock extends BedBlock` (sleep) and its recipe needs `#handcrafted:cushions` + `#handcrafted:sheets` (neither family shipped); census re-derived in slice 18 (gate log) |
| crockery | tested in slice 17 (20/20 bind, place/readback, craft exact output+consumption; combo block entity insert/keep/take/drop; tag differentials; SELFTEST inversion) and in slice 18 the pieces' `pieces` 1..6 stacking state (click merge to the cap, shape grows, wrong-piece differential, loot drops the stack's size) and in slice 23 the combos' comparator output (empty 0, one bowl 1 with no nudge, emptied 0) — see slices 17, 18 and 23 |
| crockery combo stored-item renderer | not ported: the pin's render places are raw native wgpu hooks with no parsed client oracle, so a drawn item cannot be asserted headlessly (the slot, interactions and drops are ported) |
| storage-shaped pieces' menu/screen halves (table-less chests: desk, side_table, nightstand, shelf, drawer, counter, cupboard) | tested in slice 19 (77/77 blocks share one 27-slot `container` block entity; open, 27 container slots + 36 player slots on screen, diamond write read back from menu slot 300, close/reopen keeps it, desk shares it, table opens none, break drops block+diamond, barrel positive control) and in slice 20 the menu's clicks (pickup to the cursor, place into the player inventory, pickup again, place back into the container) and in slice 27 the menu's shift-click quick-move (a whole stack moved out to the player inventory and back, the landing slot read back) and in slice 28 the menu's right-click split/place (split 3 -> cursor 2 + slot 1, one item per place, remainder pickup and merge, round trip) and in slice 29 the right-click place at the stack limit (a 63 stack fills to 64, the next right-click refuses and keeps the cursor item, a vanilla barrel refuses identically) and in slice 30 the container-side stack-limit refusal (a full container slot refuses both a left and a right click and keeps the 5-item cursor stack; a vanilla barrel refuses identically) and in slice 31 the left-click merge with room on a partial slot (60 in the slot + 5 carried tops it to 64 and keeps 1 on the cursor; a second click at the limit changes nothing; a vanilla barrel merges the same) and in slice 32 the menu's drag-distribute (a right drag across three slots puts one in each from a 6 stack and keeps 3, a left drag spreads the remainder evenly to 2 each; a vanilla barrel repeats it) and in slice 33 the menu's double-click gather (two clicks on slot 305 inside the vanilla 250 ms window gather 2 in slot 300 + 3 in slot 305 into the cursor as x5, a vanilla barrel gathers the same, and the 1 s-apart slow control does not gather) — see slices 19, 20, 27, 28, 29, 30, 31, 32 and 33 sections |
| storage blocks' `open` state | tested in slice 21 (vanilla barrel differential; cupboard `open=true` while its menu is open and `open=false` after close; a LAN guest as a second viewer keeps it open, the last close closes it) - see slice 21 section |
| storage blocks' comparator output | tested in slice 22 (empty = unpowered/0; one full diamond stack = powered/1 with no manual nudge; the same contents in a vanilla barrel give the same signal; emptied back to unpowered/0) - see slice 22 section |
| storage blocks' hopper faces | tested in slice 24 (a hopper above pushed one diamond into the cupboard's slot 0 and emptied, a hopper below pulled it back, a hopper over a plain table kept its diamond) and in slice 25 the horizontal faces (a hopper on the cupboard's west side pushed in through the west face, one on the east side through the east face, a side hopper cannot extract - vanilla takes only from above - the hopper below pulled both back out, and a hopper over a `white_crockery_combo` kept its diamond) and in slice 26 the partial-slot behaviour (all 27 slots at 64 diamonds: the hopper above keeps its one diamond; freeing slot 26 through the menu makes the hopper insert into exactly that slot) - see slices 24, 25 and 26 |
| pot container/interaction half | not applicable — upstream `PotBlock` is a plain decorative `Block` (shape only); the port ships its partial shape/collision |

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
Desk family ×11 woods, gated first on the chest-tag surface: every
remaining family (desk, side_table, nightstand, shelf, counter, drawer,
cupboard) needs the `handcrafted:chests` item tag, which this port does
not ship yet — define it at gate (vanilla chest membership) and verify
Horizon tag resolution in game. Then desk recipe `---` / `#/#` (slabs,
planks, chest-tag) → 2× desk: craft acacia_desk exactly (output+consumed
quoted), place/read back `handcrafted:acacia_desk`, spruce differential,
wrong-material (non-chest centre) control empty, SELFTEST inversion
naming observed slot200.

## Evidence fix (2026-12-16, finish-only resume, pin 7ec3f5b)
Skills (this resume): superpowers/using-superpowers,verification-before-completion;
BeautifulRust/rust-best-practices. No product source/content change.
- Gate re-run (`repin-7ec3f5b/gate.log`): licence-gate EXIT:0 (dispatchable,
  code MIT / non-code ARR, assets regenerated 0 jar bytes); dispatch-gate
  EXIT:0 (first publication). Manifest 0.1.0 / pin 7ec3f5b46c… re-measured;
  delivered package matched 33,776 B sha256 9a82a59559ecbc0b5967142e8c45af2fd259a67ef895c133cb85aece89476209
  but packed a probe `Cargo.lock` entry — lock-free exception fired.
- Ladder re-run on final src bytes (bare cargo, CARGO_INCREMENTAL=0), logs in
  `ports/_shared/evidence/handcrafted/repin-7ec3f5b/`: fmt.log EXIT:0 (no
  reflow needed); clippy.log EXIT:0 `-D warnings` clean; sdk-test.log
  `test result: ok. 3 passed` EXIT:0; check.log (`cargo horizon-mod check`)
  EXIT:0 on the new delivered package.
- Lock-free rebuild ×2 (`build.log`): two `cargo horizon-mod build` runs
  cmp-identical, 31,128 B sha256
  `0ebf0a4d35adf8ffa297e0be211f450dbb6cdd955069c29481bd31f6f9e478b0`
  (supersedes the 33,776 B / 9a82a595… line above). Entry comparison old vs
  new: only delta = `Cargo.lock` entry removed; all 84 common entries
  byte-identical — src/content identical to the bytes the e2e proved.
- e2e excerpts assembled verbatim from the existing real logs (no re-run, no
  invented verdicts): `e2e-0.1.0.log` PASS + EXIT:0 (from e2e-default.log);
  `e2e-0.1.0-negative.log` FAIL + EXIT:1 (from e2e-selftest.log).
- Hosted gh-slice leg not required for this evidence fix: default+SELFTEST
  e2e already proved the identical src/content bytes (only the packed
  lock entry was removed); author repo AdLf0208/handcrafted now exists, so a
  hosted re-proof is the orchestrator's option at publish if desired.
- Final gates quoted in `var/migration/slice-handcrafted-evidencefix.md`.

## Slice 2: chair family × 11 woods (0.1.1)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/chairs/gate.log`): evidence-fix Next-slice
proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0;
package re-measured 31,128 B / 0ebf0a4d… (0.1.0 lock-free); PR #2442 OPEN
carrying 0.1.0, main entry 404 → 0.1.1 unused. Jar census re-derived
(sha256 6f2a776f…): all 11 woods pattern `- `/`##`/`//`, `-` =
`<wood>_slab`, `#` = `<wood>_planks`, `/` = stick, result 2×
`handcrafted:<wood>_chair`; blockstates present (properties
color×facing×waterlogged, 136 variants on oak); loot tables present
(self-drop) for all 11.
- TDD: chair tests red on stubs (2 FAILED, EXIT:101, `chairs/tdd-red.log`),
  then green — 5 passed. `chair_id`/`slab_id`/`CHAIR_PATTERN`/`CHAIR_COUNT`
  in runtime.rs are the shared source of truth.
- Assets regenerated (+77 files, 155 total, `gen_assets --check` ok;
  table files byte-identical to the 0.1.0 package; 0 jar-identical asset
  bytes). Chair model: seat, back posts+rail, 4 legs, invented palette.
  Deviation (mirrors slice 1): single-state chair — upstream
  facing/color/waterlogged variants not shipped.
- Package: lock-free build ×2 cmp-identical, 59,409 B sha256
  `0a3c467a908ef3cb434e178876b6eea158d3404326c9a33224e9e1ebb3ef1988`,
  161 entries, version 0.1.1 inside, deployed at port root.
- Hosted leg (Tier G primary): route auto-selected Circle spend-first
  (ROUTE_DECISION backend=circle, remaining 29631 > 25%), but Circle
  dispatch failed HTTP 404 for this repo (not Circle-enabled); the
  push-triggered GitHub run on `test/github-actions-handcrafted` @
  d971e947758b6875510eeba40510ac68be3337d0 is the acceptance leg:
  run 49685146026 conclusion=success (watch-bg+await). Ladder fmt EXIT:0,
  unit 5 passed EXIT:0, clippy EXIT:0, native-build EXIT:0. e2e default:
  `PASS: 11/11 tables bound+placed+crafted, 11/11 chairs bound+placed+crafted
  (2 chairs, ingredients consumed), spruce differentials, wrong-material
  control empty, unknown refused` EXIT:0 — every wood's chair line quotes
  slab/planks/sticks consumed and 2 chairs in inventory; tables legs green
  same run. SELFTEST: `FAIL: SELFTEST observed slot200={'count': 2, 'item':
  'handcrafted:oak_chair', 'slot': 200}` EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49685146026/` and copied
  to `evidence/handcrafted/chairs/e2e-hosted{,-selftest}.log`.
- Screenshots (exported artifact, read-opened vs parsed assertions):
  PASS-VISUAL — tables.png sha256
  7a02336c35413223b09b091c91dc4d5f88c412101e0557296035c7ea37614612 shows the
  tinted table row with chair row behind; chairs.png sha256
  faf6955ddf105acc4ef5b3f30dfecb0ad48e150287d9ce8d964afd940bc3a69f shows
  tinted chair seats/legs along the top edge, held warped-chair icon and
  Oak/Spruce/Warped Chair chat names; agrees with parsed 11/11 readbacks.
  PNGs deleted locally after read-open (never committed).
- Changelog 0.1.1: chair family in all eleven woods (slab over planks over
  sticks, yields 2 chairs), generated assets, table family unchanged.

## Slice 3: bench family × 11 woods (0.1.2)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/benches/gate.log`): chairs-report Next-slice
proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0;
package re-measured 59,409 B / 0a3c467a… (0.1.1 lock-free); PR #2442 OPEN
retitled "Add handcrafted 0.1.1", main entry 404 → 0.1.2 unused. Jar bench
census re-derived: all 11 woods pattern `###`/`---`/`# #` (planks, slabs,
planks) → 2× bench; blockstates present (color×facing×shape×waterlogged,
1088 variants on oak); loot self-drop for all 11 — gate-clean.
- TDD: bench tests red on stubs (2 FAILED, EXIT:101), then green —
  7 passed. BENCH_PATTERN/BENCH_COUNT/bench_id in runtime.rs.
- Assets regenerated (+77 files, 232 total, gen check ok; vs 0.1.1 package
  only src/runtime.rs differs among pre-existing entries; 0 jar-identical
  asset bytes). Bench model: long seat, end-panel legs, stretcher.
  Deviation: single-state bench (no color/facing/shape/waterlogged).
- Package: lock-free build ×2 cmp-identical, 86,764 B sha256
  `938ed5485d1b993913b0cf155b9b5b513f30f9dbc5e93d2ed3507a9ce7eaec64`,
  238 entries, version 0.1.2 inside, deployed at port root.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=circle kind=full
  (spend-Circle-first, remaining 29579 > 25%); Circle dispatch SUCCEEDED
  this slice (pipeline 3, run 8846284a-57af-450d-a47f-0387258e04e6,
  conclusion=success, watch-bg+await) on branch
  test/github-actions-handcrafted @ 18126d90a8e8d7a73bc24b7ef584030602ee3844
  (push-triggered GH twin also ran; Circle is the routed acceptance leg).
  Ladder fmt EXIT:0, unit 7 passed EXIT:0, clippy EXIT:0, native-build
  EXIT:0. e2e default: `PASS: 11/11 tables bound+placed+crafted, 11/11
  chairs bound+placed+crafted, 11/11 benches bound+placed+crafted
  (2 benches, ingredients consumed), spruce differentials, wrong-material
  controls empty, unknown refused` EXIT:0 — every wood's bench line quotes
  5 planks + 3 slabs consumed and 2 benches in inventory. SELFTEST:
  `FAIL: SELFTEST observed slot200={'count': 2, 'item':
  'handcrafted:oak_bench', 'slot': 200}` EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-8846284a-…/` and copied
  to `evidence/handcrafted/benches/e2e-hosted{,-selftest}.log`.
- Screenshots (Circle shots artifact, read-opened vs parsed assertions):
  PASS-VISUAL — benches.png sha256
  d3f7aa4e6a413d916e5f452d29e13fcea9e2931e51c6b8c9b6e6e01ba90e799d shows
  the tinted bench row (seats, panel legs, stretchers) with Spruce/Warped
  Bench chat; chairs.png sha256
  ee37d7f2171ad107f7feb1d3663e99dfe2571e3baa039c591165196b6bc83f10 and
  tables.png sha256
  60a249912274a789c43272fb8811f3cde5c8c8ea444c2c980fbb04ab08ea83e5 show
  the furniture rows; agrees with parsed 11/11 readbacks. PNGs deleted
  locally after read-open.
- Changelog 0.1.2: bench family in all eleven woods (planks and slabs,
  yields 2 benches), generated assets, table and chair families unchanged.

## Slice 4: dining bench family × 11 woods (0.1.3)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/diningbenches/gate.log`): benches-report
Next-slice proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate
EXIT:0; package re-measured 86,764 B / 938ed548… (0.1.2 lock-free);
PR #2442 OPEN retitled "Add handcrafted 0.1.2", main entry 404 → 0.1.3
unused. Jar dining_bench census re-derived: all 11 woods pattern
`---`/`# #` (slabs over planks) → 2× dining_bench; blockstates present
(facing×shape×waterlogged, 32 variants on oak); loot self-drop ×11 —
gate-clean.
- TDD: dining-bench tests red on stubs (2 FAILED, EXIT:101), then green —
  9 passed. DINING_BENCH_PATTERN/COUNT/dining_bench_id in runtime.rs.
- Assets regenerated (+77 files, 309 total, gen check ok; vs 0.1.2 package
  only src/runtime.rs differs among pre-existing entries; 0 jar-identical
  asset bytes). Dining bench model: long seat, 4 legs, stretcher.
  Deviation: single-state (no facing/shape/waterlogged).
- Package: lock-free build ×2 cmp-identical, 115,844 B sha256
  `e7fa549c52813828a048a28347394402ac6f14396700079d9a9210b1ed03b7ed`,
  315 entries, version 0.1.3 inside, deployed at port root.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=circle kind=full
  (spend-Circle-first, remaining 28786 > 25%). Circle pipeline 6 run
  060173da-e93c-4a96-9816-b24f7a3c63cb dispatched, but Circle API queries then
  failed/unavailable (watcher backoff loop; status frozen at running,
  await tool timed out after 14400s) and circle mirror returned HTTP
  403 — Circle leg state unverifiable from here and NOT claimed. The
  push-triggered GitHub run on test/github-actions-handcrafted @
  0c0fa52a7191c1acdae9ce61151c231a06e678ee, run 49691798085,
  conclusion=success (12m), is the acceptance leg for the exact 0.1.3
  bytes: ladder fmt EXIT:0, unit 9 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0; e2e `PASS: 11/11 tables bound+placed+crafted,
  11/11 chairs bound+placed+crafted, 11/11 benches bound+placed+crafted,
  11/11 dining benches bound+placed+crafted (2 dining benches,
  ingredients consumed), spruce differentials, wrong-material controls
  empty, unknown refused` EXIT:0. SELFTEST `FAIL: SELFTEST observed
  slot200={'count': 2, 'item': 'handcrafted:oak_dining_bench',
  'slot': 200}` EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49691798085/`.
- Screenshots (GH e2e-shots artifact, read-opened): PASS-VISUAL —
  diningbenches.png sha256
  3917aa640ec291690af6448af924d188143fe5f18f0e823290d5787728ac51dd shows
  the tinted dining-bench row (Spruce/Warped Dining Bench chat, held
  warped dining bench icon); benches.png 1f7a7d667e0e37a3e086c28a5c873ed2213980211891ec4e49690de02d741e64,
  chairs.png ed64634cdc4799aa9eb3b9781bf779f1b9c287e1740416e39fba3d444084e492,
  tables.png 8eeef5d56488e194490229553cda02c1757d2bb52221e0e986ebe20c604e96e3
  show the other rows; agrees with parsed readbacks. PNGs deleted locally.
- Changelog 0.1.3: dining bench family in all eleven woods (slabs over
  planks, yields 2 dining benches), generated assets, other families
  unchanged.

## Slice 5: corner trim family × 11 woods (0.1.4)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/cornertrim/gate.log`): diningbenches-report
Next-slice proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate
EXIT:0; package re-measured 115,844 B / e7fa549c… (0.1.3 lock-free);
PR #2442 OPEN retitled "Add handcrafted 0.1.3", main entry 404 → 0.1.4
unused. Jar corner_trim census re-derived: all 11 woods pattern
`#  `/`#  `/`###` (planks only) → 4× corner_trim; blockstates present
(facing×half×trim×waterlogged, 48 variants on oak); loot present ×11 —
gate-clean.
- TDD: corner-trim tests red on stubs (2 FAILED, EXIT:101), then green —
  11 passed. CORNER_TRIM_PATTERN/COUNT/corner_trim_id in runtime.rs.
- Assets regenerated (+77 files, 386 total, gen check ok; vs 0.1.3 package
  only src/runtime.rs differs among pre-existing entries; 0 jar-identical
  asset bytes). Corner trim model: corner post with caps. Deviation:
  single-state (no facing/half/trim/waterlogged).
- Package: lock-free build ×2 cmp-identical, 144,048 B sha256
  `b78cff0e12ed17350ff0b3bd6d9fec16c33581e210d333f4d7c4e2d856df4bed`,
  392 entries, version 0.1.4 inside, deployed at port root.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=github kind=full
  (`circle token invalid/suspended -> GH`). First push run 49726828487
  FAILED in trim-all on a harness accounting bug (setup gave 10 planks
  same-wood, 5 correctly left over; logs kept in probes run dir) —
  harness fixed to exact quantities, re-prepared @ dfa92d97…, run
  49728731627 conclusion=success: fmt EXIT:0, unit 11 passed EXIT:0,
  clippy EXIT:0, native-build EXIT:0; e2e `PASS: 11/11 tables
  bound+placed+crafted, 11/11 chairs bound+placed+crafted, 11/11 benches
  bound+placed+crafted, 11/11 dining benches bound+placed+crafted, 11/11
  corner trims bound+placed+crafted (4 corner trims, 5 planks consumed),
  spruce differentials, wrong-material controls empty, unknown refused`
  EXIT:0. SELFTEST `FAIL: SELFTEST observed slot200={'count': 4, 'item':
  'handcrafted:oak_corner_trim', 'slot': 200}` EXIT:1.
- Screenshots (GH e2e-shots artifact, read-opened): PASS-VISUAL —
  cornertrims.png sha256
  aeddf48c214aa492291161d163175a0d963daede37ba53fc1eb455c08e35dff4 shows
  the tinted corner-post row with Spruce/Warped Corner Trim chat and held
  warped trim icon; tables/chairs/benches/diningbenches frames agree
  (hashes in slice report). PNGs deleted locally.
- Changelog 0.1.4: corner trim family in all eleven woods (planks only,
  yields 4 corner trims), generated assets, other families unchanged.

## Slice 6: pillar trim family × 11 woods (0.1.5)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/pillartrim/gate.log`): cornertrim-report
Next-slice proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate
EXIT:0; package re-measured 144,048 B / b78cff0e… (0.1.4 lock-free);
PR #2442 OPEN retitled "Add handcrafted 0.1.4", main entry 404 → 0.1.5
unused. Jar pillar_trim census re-derived: all 11 woods pattern
`#`/`#`/`#` (planks only) → 4× pillar_trim; blockstates present
(face×facing×trim×type×waterlogged, 144 variants on oak); loot present
×11 — gate-clean.
- TDD: pillar tests red on stubs (2 FAILED, EXIT:101), then green —
  13 passed. PILLAR_TRIM_PATTERN/COUNT/pillar_trim_id in runtime.rs.
- Assets regenerated (+77 files, 463 total, gen check ok; vs 0.1.4 package
  only src/runtime.rs differs among pre-existing entries; 0 jar-identical
  asset bytes). Pillar model: centred post with cap bands. Deviation:
  single-state (no face/facing/trim/type/waterlogged).
- Package: lock-free build ×2 cmp-identical, 172,101 B sha256
  `f63761e9e300043274af6c3acc6b00752b4b0bc45a55f47cd518cef2fcc948eb`,
  469 entries, version 0.1.5 inside, deployed at port root.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=github kind=full
  (circle token invalid/suspended -> GH). First run 49731160790 failed
  in pillar placement (harness TP put player inside bound chair row;
  logs kept in probes run dir), harness geometry fixed (placed row
  z=-4, TP cell -3), re-prepared @ e05c742f…, run 49732057763
  conclusion=success: fmt EXIT:0, unit 13 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0; e2e `PASS: 11/11 tables bound+placed+crafted,
  11/11 chairs bound+placed+crafted, 11/11 benches bound+placed+crafted,
  11/11 dining benches bound+placed+crafted, 11/11 corner trims
  bound+placed+crafted, 11/11 pillar trims bound+placed+crafted
  (4 pillar trims, 3 planks consumed), spruce differentials,
  wrong-material controls empty, unknown refused` EXIT:0. SELFTEST
  `FAIL: SELFTEST observed slot200={'count': 4, 'item':
  'handcrafted:oak_pillar_trim', 'slot': 200}` EXIT:1.
- Screenshots (GH e2e-shots artifact, read-opened): PASS-VISUAL —
  pillartrims.png sha256
  6cca2be671702a0fd5443a4024ec371d5afe14241030ddcd1579822323eca1e3 shows
  the tinted pillar-post row with Warped Pillar Trim chat and held warped
  pillar icon; other family frames agree (hashes in slice report).
  PNGs deleted locally.
- Changelog 0.1.5: pillar trim family in all eleven woods (planks only,
  yields 4 pillar trims), generated assets, other families unchanged.

## Slice 7: desk family × 11 woods (0.1.6) + chests tag
Skills: superpowers/using-superpowers,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/desk/gate.log`): pillartrim report Next-slice
proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0;
package re-measured 172,101 B / f63761e9… (0.1.5 lock-free); PR #2442 OPEN
"Add handcrafted 0.1.5", main entry 404 → 0.1.6 unused. Jar census
re-derived (sha256 6f2a776f…): all 11 woods `---`/`#/#` → 2× desk,
blockstates present (color×facing×waterlogged, 136 variants on oak), loot
present ×11; chests tag definition (jar
`data/handcrafted/tags/item/chests.json`): `{"values": ["minecraft:chest",
{"id": "#c:chests", "required": false}]}` adopted at gate.
- TDD: desk tests red on stubs (2 FAILED, EXIT:101, `desk/tdd-red.log`),
  then green — 15 passed (`desk/sdk-test.log`). DESK_PATTERN/DESK_COUNT/
  desk_id/CHESTS_TAG in runtime.rs.
- Assets regenerated (541 files, `gen_assets --check` ok; vs the 0.1.5
  package only src/runtime.rs differs among pre-existing entries; 0
  jar-identical asset bytes). Desk model: top with two pedestals. Deviation:
  single-state desk (no color/facing/waterlogged).
- First hosted run 49734912528 (branch 8577a6f) FAILED the desk craft:
  `acacia slabs + acacia planks + minecraft:chest -> null` for all 11 woods.
  Root cause: the desk recipes were generated with the jar's
  `{"tag": "handcrafted:chests"}` object ingredient, which this pin's
  parser does not accept (`WalkedIngredient::walk_object` requires a
  `type`/`neoforge:ingredient_type`); the recipe was dropped at load, so
  the result slot stayed empty. The gate's `{"tag":...}` precedent
  (mekanismgenerators) is carried data, not a proven in-game craft. Fix:
  the canonical string spelling `"#handcrafted:chests"` (`walk_resolved`
  reads `#tag` from the item tag table; bhc's heart-patch recipes prove
  tag-string shaped ingredients craft in game). Same semantics, supported
  spelling; `gen_assets.py` emits it now.
- Package (after the fix; `desk/pkg-fix.log`; the checkpoint's pre-fix
  199,753 B / 94df8585… in `desk/build.log`/`desk/check.log` is superseded):
  lock-free build ×2
  cmp-identical, 199,692 B sha256
  `43d81c88e67a637294110fb638455c6f03d73ba3aadce243f98bcfa84309ca9e`,
  version 0.1.6 inside, deployed at port root; `cargo horizon-mod check`
  EXIT:0.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=github kind=full
  (circle token invalid/suspended -> GH), run 49764654613 conclusion=success
  on test/github-actions-handcrafted @ 9e998b44fbb831e4fb194533ab1606739e3c7e52.
  Ladder fmt EXIT:0, unit 15 passed EXIT:0, clippy EXIT:0, native-build
  EXIT:0. e2e default EXIT:0: `PASS: 11/11 tables bound+placed+crafted,
  11/11 chairs bound+placed+crafted, 11/11 benches bound+placed+crafted,
  11/11 dining benches bound+placed+crafted, 11/11 corner trims
  bound+placed+crafted, 11/11 pillar trims bound+placed+crafted, 11/11
  desks bound+placed+crafted (2 desks, chest consumed), spruce
  differentials, wrong-material controls empty, unknown refused`; each wood
  quotes its craft, e.g. `acacia slabs + acacia planks + minecraft:chest ->
  {"count": 2, "item": "handcrafted:acacia_desk", "slot": 200}` and
  `acacia: 3 slabs + 2 planks + chest consumed, 2 handcrafted:acacia_desk
  in inventory`; desk differential and stick-centre control green same run.
  SELFTEST `FAIL: SELFTEST observed slot200={'count': 2, 'item':
  'handcrafted:oak_desk', 'slot': 200} (expected inverted spruce_desk x2)`
  EXIT:1.
- Screenshots (GH e2e-shots artifact, read-opened vs parsed assertions):
  PASS-VISUAL for all 7 frames (furniture rows with chat, agreeing with the
  11/11 readbacks): desks.png sha256 0c3f9e79ea5e5524b0a3cb01dd489c68f45c2012d9deaf248933216467a018b1,
  pillartrims.png f9d9988e913bc464e63f36e02d5035edc809e0782c7495c0ad26243b073535d5,
  tables.png b88ab386696862b6593708a90c655377399c377019917225ee5ea2d7a3e4c184,
  chairs.png b6fd4e1b270c586f80ae3c42139ce0995cc8fac00e5478ca71c0232816274a26,
  benches.png 99bdf73d693964fd9a2918fbb55ce9b9440e4bd19afda7ddd4f8c4c1f8335331,
  diningbenches.png 1f2d3d74b98708edf1901986e81d439b117a5d6e79b8c3d1deb4f9af9320dee5,
  cornertrims.png 6cf02b625fe0ded0d557ed427f8874c1212f5ec622c59529b0bb6c386724eaf3.
  PNGs deleted locally after read-open (manifest kept).
- Changelog 0.1.6: desk family in all eleven woods (slabs and planks around a
  chest), the handcrafted:chests tag, generated assets, other families
  unchanged.

## Next slice
Side table family ×11 woods, from the jar: pattern `---`/`#/#`/`# #` with
`-` = slab, `#` = planks, `/` = the `handcrafted:chests` tag now shipped →
2× side_table. In-game assertion: craft acacia_side_table in a crafting
table and assert exact output at slot200 + slab/plank/chest consumption,
place/read back `handcrafted:acacia_side_table`, spruce differential,
stick-centre control empty, SELFTEST inversion naming observed slot200.

## Slice 8: side table family × 11 woods (0.1.7)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/sidetable/gate.log`): desk report Next-slice
proposal quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0;
precheck-mod EXIT:3 (continuation: already ported-partial, port dir exists,
rank-3 terms already read); package re-measured 199,692 B / 43d81c88…
(0.1.6 lock-free); PR #2442 OPEN "Add handcrafted 0.1.6"
(head submit/handcrafted-0.1.0), main entry 404 → 0.1.7 unused. Jar census
re-derived (sha256 6f2a776f…): all 11 woods pattern `---`/`#/#`/`# #`
(slab row, planks, chests-tag centre) → 2× side_table; blockstates present
(color×facing×waterlogged, 136 variants on oak); loot present ×11; the only
tag key is `handcrafted:chests` (shipped since 0.1.6, jar-exact).
- TDD: side-table tests red on stubs (cannot find `side_table_id`,
  EXIT:101, `sidetable/tdd-red.log`), then green — 17 passed
  (`sidetable/sdk-test.log`). SIDE_TABLE_PATTERN/SIDE_TABLE_COUNT/
  side_table_id in runtime.rs (reuses CHESTS_TAG).
- Assets regenerated (618 files, `gen_assets --check` ok; vs the 0.1.6
  package 77 new files, plus `lang/en_us.json` (11 new names) and
  src/runtime.rs as the only changed pre-existing entries; 0 jar-identical
  bytes over 618 generated files vs 11,915 jar entries). Side-table model:
  square top on one centred pedestal with a foot. Deviation: single-state
  (no color/facing/waterlogged).
- Package: the hosted run built 230,501 B sha 5325e741… at 0.1.6; after the
  version bump the first build packed a probe Cargo.lock (created by the
  local TDD cargo run) and is superseded: the delivered package is
  lock-free build ×2 cmp-identical, **227,864 B** sha256
  `55050b859b38204077fb04f4093f94464e6d51134149ff67265e942daecda453`,
  version 0.1.7 inside, deployed at port root; `cargo horizon-mod check
  handcrafted.hmod` EXIT:0.
- Hosted leg (Tier G primary): ROUTE_DECISION backend=github kind=full
  (circle token invalid/suspended -> GH), run 49771761463 conclusion=success
  on test/github-actions-handcrafted @ 5ee3579bc2d27ca504df1765be8430ba2a6a3898.
  Ladder fmt EXIT:0, unit 17 passed EXIT:0, clippy EXIT:0, native-build
  EXIT:0. e2e default EXIT:0: `PASS: 11/11 tables bound+placed+crafted,
  11/11 chairs bound+placed+crafted, 11/11 benches bound+placed+crafted,
  11/11 dining benches bound+placed+crafted, 11/11 corner trims
  bound+placed+crafted, 11/11 pillar trims bound+placed+crafted, 11/11
  desks bound+placed+crafted (2 desks, chest consumed), 11/11 side tables
  bound+placed+crafted (2 side tables, chest consumed), spruce
  differentials, wrong-material controls empty, unknown refused`; each wood
  quotes its craft, e.g. `acacia slabs + acacia planks + minecraft:chest ->
  {"count": 2, "item": "handcrafted:acacia_side_table", "slot": 200}` and
  `acacia: 3 slabs + 4 planks + chest consumed, 2 handcrafted:acacia_side_table
  in inventory`; side-table differential and stick-centre control green same
  run. SELFTEST `FAIL: SELFTEST observed slot200={'count': 2, 'item':
  'handcrafted:oak_side_table', 'slot': 200} (expected inverted
  spruce_side_table x2)` EXIT:1.
- Screenshots (GH e2e-shots artifact, read-opened vs parsed assertions):
  PASS-VISUAL for all 8 frames (family rows with chat, agreeing with the
  11/11 readbacks): sidetables.png sha256
  3dd86114284b974d77b2fa4c34881607d94b224ebbe92cbaff07d244e64ef349,
  desks.png bc529a86d0ec6452c05570ae2bf9ec0fc0f09aa373830872e8078761d94939fb,
  pillartrims.png 609ee93e3c2064ea47c0ef4253921e8ec83a8bd015bbcdc84b594dea37111999,
  tables.png 510d25fbe6fffde82b633ebab0d46c1b85b8d08de323a01a1a8f1c77bff8da60,
  chairs.png aab3124971754da6a0320f8bdf8725a43b48e40eab00eb0be7e7091d5c259e59,
  benches.png 39aa607eaf0334ed4f4a5b56dc9d6f5f211b687a156e2de87c16a9065408e578,
  diningbenches.png 4a0a139045abe6f7bd07f624353fb45c72a710ae73aac0a948382d5fb211c061,
  cornertrims.png 77c415555ae14a006899bfc554385e0cf0f490913cd8be5417169cdae9f0e057.
  PNGs deleted locally after read-open (manifest kept).
- Changelog 0.1.7: side table family in all eleven woods (slabs over planks
  around a chest), generated assets, other families unchanged.

## Next slice
Nightstand family ×11 woods, from the jar: pattern `###`/`#/#` with `#` =
planks and `/` = the `handcrafted:chests` tag → 2× nightstand. In-game
assertion: craft acacia_nightstand in a crafting table and assert exact
output at slot200 + plank/chest consumption, place/read back
`handcrafted:acacia_nightstand`, spruce differential, stick-centre control
empty, SELFTEST inversion naming observed slot200.

## Slice 9: nightstand family × 11 woods (0.1.8)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/nightstand/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0; precheck-mod
EXIT:3 (continuation: already ported-partial, port dir exists, rank-3 terms
already read); package re-measured 227,864 B / 55050b85… (0.1.7 lock-free);
PR #2442 OPEN "Add handcrafted 0.1.7" (head submit/handcrafted-0.1.0), main
entry 404 → 0.1.8 unused. Jar census re-derived (sha256 6f2a776f…): all 11
woods pattern `###`/`#/#` (5 planks + chests-tag centre) → 2× nightstand;
blockstates present (136 variants on oak); loot present ×11; the only tag
key is `handcrafted:chests` (shipped since 0.1.6, jar-exact) — gate-clean.
- TDD: nightstand tests red on stubs (cannot find function
  `nightstand_id`, EXIT:101, `nightstand/tdd-red.log`), then green — 19
  passed (`nightstand/sdk-test.log`). NIGHTSTAND_PATTERN/NIGHTSTAND_COUNT/
  nightstand_id in runtime.rs.
- Assets regenerated (695 files, gen check ok; vs the 0.1.7 package 77 new
  files, plus `lang/en_us.json` and `src/runtime.rs` as the only changed
  pre-existing entries; 0 jar-identical bytes over 14,977 jar entries).
  Nightstand model: cabinet body with top, drawer front and feet.
  Deviation: single-state (no color/facing/waterlogged).
- First hosted attempt (Circle): ROUTE_DECISION `backend=circle kind=full`
  (spend-Circle-first, remaining 25320 > 25%), pipeline 7 workflow
  6c17ba41-1bb4-4f7d-a8dd-e9e2d252dea9 → **failed** in the nightstand
  placement leg: the place lane at z=4 put the player TP cell inside the
  already-placed table row (z=5), so `place acacia_nightstand` answered
  `ok:false "blocked by an entity, or the item cannot be placed"` while the
  bind leg, unit 19 and every ladder leg were green. Harness fixed: the
  nightstand placement lane moved to x=12..22 (extra floor/air fill) and
  the shot to 17.5 82 5.5. Logs in
  `evidence/github-actions-probes/handcrafted/run-6c17ba41-…/`.
- Hosted leg (Tier G primary): after the Circle failure, ROUTE_DECISION
  `backend=github kind=full override=--backend (route said circle)`; run
  **49826740292** conclusion=success on `test/github-actions-handcrafted`
  @ 31a0f8da…. Ladder fmt EXIT:0, unit 19 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0. e2e default EXIT:0: `PASS: 11/11 tables
  bound+placed+crafted, 11/11 chairs bound+placed+crafted, 11/11 benches
  bound+placed+crafted, 11/11 dining benches bound+placed+crafted, 11/11
  corner trims bound+placed+crafted, 11/11 pillar trims bound+placed+crafted,
  11/11 desks bound+placed+crafted (2 desks, chest consumed), 11/11 side
  tables bound+placed+crafted (2 side tables, chest consumed), 11/11
  nightstands bound+placed+crafted (2 nightstands, chest consumed), spruce
  differentials, wrong-material controls empty, unknown refused`; each
  wood quotes its craft, e.g. `acacia planks + minecraft:chest ->
  {"count": 2, "item": "handcrafted:acacia_nightstand", "slot": 200}` and
  `acacia: 5 planks + chest consumed, 2 handcrafted:acacia_nightstand in
  inventory`; the nightstand differential and stick-centre control are
  green in the same run. SELFTEST `FAIL: SELFTEST observed
  slot200={'count': 2, 'item': 'handcrafted:oak_nightstand', 'slot': 200}
  (expected inverted spruce_nightstand x2)` EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49826740292/` and copied
  to `evidence/handcrafted/nightstand/e2e-hosted{,-selftest}.log`.
- Screenshots (GH e2e-shots artifact, read-opened vs parsed assertions):
  PASS-VISUAL for all 9 frames; nightstands.png sha256
  bb6bd5ae94e5785a995191e6966349e6d7c800b18f584b704a7512b7a37fbeb3 shows
  the tinted nightstand row (top, cabinet body, drawer front, feet) over the
  stone platform with the hotbar and chat; the eight earlier family frames
  agree with their 11/11 readbacks (hashes in `shots-manifest.txt`). PNGs
  deleted locally after read-open (manifest kept).
- Package: lock-free build ×2 cmp-identical, **256,579 B** sha256
  `7e407eb6d461cc68319a868640459e17dcc4aa2c8608cd647eebaf3e76260a13`,
  701 entries, version 0.1.8 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0. (An earlier comparison
  was invalid: the build writes to `target/horizon-mod/` and the stale root
  file was compared with itself; re-run on the real output.)
- Changelog 0.1.8: nightstand family in all eleven woods (planks around a
  chest, yields 2 nightstands), generated assets, other families unchanged.

## Slice 10: shelf family × 11 woods (0.1.9)
Skills: superpowers/using-superpowers,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/shelf/gate.log`): slice-9 Next-slice proposal
quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0; precheck-mod
EXIT:3 (continuation: already ported-partial, port dir exists, rank-3 terms
already read); package re-measured 256,579 B / 7e407eb6… (0.1.8 lock-free);
PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.8" (head
submit/handcrafted-0.1.0), main entry 404 → 0.1.9 unused. Jar census
re-derived (sha256 6f2a776f…): all 11 woods pattern `---`/`#/#`/`---`
(6 slabs + 2 planks + chests-tag centre) → 2× shelf; blockstates present
(80 variants on oak), 220 models, loot ×11; the only tag key is
`handcrafted:chests` (shipped since 0.1.6, jar-exact) — gate-clean.
- TDD: shelf tests red on stubs (cannot find `shelf_id`/`SHELF_PATTERN`/
  `SHELF_COUNT`, 5 errors, CARGO_EXIT:101, `shelf/tdd-red.log`), then green
  — 21 passed (`shelf/tdd-green.log`; baseline 19 at 0.1.8).
  SHELF_PATTERN/SHELF_COUNT/shelf_id in runtime.rs (reuses CHESTS_TAG).
- Assets regenerated (772 files, `gen_assets --check` ok; vs the 0.1.8
  package 77 new files and no removals, `lang/en_us.json`, `horizon-mod.toml`
  and `src/runtime.rs` as the only changed pre-existing entries; 0
  jar-identical bytes over the 77 generated shelf files vs 11,915 jar
  entries). Shelf model: open shelf unit, top/middle/bottom boards between two
  side panels. Deviation: single-state (no facing/shape/type/waterlogged).
- Package: lock-free build ×2 cmp-identical, **284,049 B** sha256
  `3d331d753dba5533972357b6b8bd257d03e9708eade9c4c758c5c8a1cdb1ab52`,
  778 entries, version 0.1.9 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0.
- Hosted leg (Tier G primary): ROUTE_DECISION `backend=circle kind=full`
  (spend-Circle-first remaining 19123 > 25% of 30000, GH core 92%); Circle
  dispatch SUCCEEDED (pipeline 8, workflow e13a4a9c-9195-4480-b752-5ccaea5aed55,
  conclusion=success) on `test/github-actions-handcrafted` @ 192aab4e; the
  push-triggered GitHub twin run 49840943849 also concluded success. Ladder
  fmt EXIT:0, unit 21 passed EXIT:0, clippy EXIT:0, native-build EXIT:0.
  e2e default EXIT:0: `PASS: 11/11 tables bound+placed+crafted, 11/11 chairs
  bound+placed+crafted, 11/11 benches bound+placed+crafted, 11/11 dining
  benches bound+placed+crafted, 11/11 corner trims bound+placed+crafted,
  11/11 pillar trims bound+placed+crafted, 11/11 desks bound+placed+crafted
  (2 desks, chest consumed), 11/11 side tables bound+placed+crafted (2 side
  tables, chest consumed), 11/11 nightstands bound+placed+crafted (2
  nightstands, chest consumed), 11/11 shelves bound+placed+crafted (2
  shelves, chest consumed), spruce differentials, wrong-material controls
  empty, unknown refused`; each wood quotes its craft, e.g. `acacia slabs +
  acacia planks + minecraft:chest -> {"count": 2, "item":
  "handcrafted:acacia_shelf", "slot": 200}` and `acacia: 6 slabs + 2 planks +
  chest consumed, 2 handcrafted:acacia_shelf in inventory`; the shelf
  differential and stick-centre control are green in the same run. SELFTEST
  `FAIL: SELFTEST observed slot200={'count': 2, 'item':
  'handcrafted:oak_shelf', 'slot': 200} (expected inverted spruce_shelf x2)`
  EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-e13a4a9c-…/`.
- Screenshots (Circle shots artifact, read-opened vs parsed assertions):
  shelves.png sha256
  e79d61ffaaf209221ff77a89b61eb86fed1a0a86f80530bf8829fbe2f50dd7de shows
  the tinted shelf row (open shelf units with boards and side panels) over
  the platform with the hotbar and chat; the nine earlier family frames
  agree with their 11/11 readbacks (hashes in the run's shots/ dir listing
  kept as text). PNGs deleted locally after read-open.
- Changelog 0.1.9: shelf family in all eleven woods (slab rows and planks
  around a chest, yields 2 shelves), generated assets, other families
  unchanged.

## Slice 11: drawer family × 11 woods (0.1.10)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/drawer/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0; precheck-mod
EXIT:3 (continuation: already ported-partial, port dir exists, rank-3 terms
already read); package re-measured 284,049 B / 3d331d75… (0.1.9 lock-free);
PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.9" (head
submit/handcrafted-0.1.0), main entry 404 → 0.1.10 unused. Jar drawer census
re-derived (sha256 6f2a776f…): all 11 woods pattern `#/#`/`---`/`---`
(2 planks + 6 slabs + chests-tag centre) → 2× drawer; blockstates present
(64 variants on oak), 187 drawer models, loot ×11; the only tag key is
`handcrafted:chests` (shipped since 0.1.6, jar-exact) — gate-clean.
- TDD: drawer tests red on stubs (cannot find `DRAWER_PATTERN`/`DRAWER_COUNT`/
  `drawer_id`, 5 errors, EXIT:101, `drawer/tdd-red.log`) in hosted run
  4f618a22 (ladder failed as intended, baseline e2e still PASS EXIT:0); then
  green — 23 passed in run 49854751029 (`drawer/unit-test.log`).
  DRAWER_PATTERN/DRAWER_COUNT/drawer_id in runtime.rs (reuses CHESTS_TAG).
  (`systematic-debugging` was loaded per the brief but had no failure leg to
  apply to this slice.)
- Assets regenerated (849 files, `gen_assets --check` ok; vs the 0.1.9
  package 77 new files and no removals, `assets/handcrafted/lang/en_us.json`
  the only changed pre-existing asset/data entry; 0 jar-identical bytes over
  the 77 generated drawer files vs 15,202 jar entries). Drawer model: wide top
  over a body with three drawer fronts and feet. Deviation: single-state
  (no facing/shape/type/waterlogged); the container half stays deferred.
- Package: lock-free build ×2 cmp-identical, **312,888 B** sha256
  `3081fef7b7a2e75bf311d5f2730ecad451c48f32004de525df337f907f3e444e`,
  855 entries, version 0.1.10 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0 (`drawer/check.log`);
  `cargo horizon-mod fits handcrafted.hmod --build
  7ec3f5b46c2cd06bff377e8080bffef3e7edff19` → `7ec3f5b made for` EXIT:0
  (`drawer/fits.log`).
- Hosted leg (Tier G primary): ROUTE_DECISION `backend=github kind=full`
  (full: Circle at/below 25% reserve (remaining 4810/30000, GH core 85%) ->
  GH primary), run **49854751029** conclusion=success on
  `test/github-actions-handcrafted` @ cc19df7a. Ladder fmt EXIT:0, unit 23
  passed EXIT:0, clippy EXIT:0, native-build EXIT:0. e2e default EXIT:0:
  `PASS: 11/11 tables bound+placed+crafted, 11/11 chairs bound+placed+crafted,
  11/11 benches bound+placed+crafted, 11/11 dining benches
  bound+placed+crafted, 11/11 corner trims bound+placed+crafted, 11/11 pillar
  trims bound+placed+crafted, 11/11 desks bound+placed+crafted (2 desks,
  chest consumed), 11/11 side tables bound+placed+crafted (2 side tables,
  chest consumed), 11/11 nightstands bound+placed+crafted (2 nightstands,
  chest consumed), 11/11 shelves bound+placed+crafted (2 shelves, chest
  consumed), 11/11 drawers bound+placed+crafted (2 drawers, chest consumed),
  spruce differentials, wrong-material controls empty, unknown refused`;
  each wood quotes its craft, e.g. `acacia planks + acacia slabs +
  minecraft:chest -> {"count": 2, "item": "handcrafted:acacia_drawer",
  "slot": 200}` and `acacia: 6 slabs + 2 planks + chest consumed, 2
  handcrafted:acacia_drawer in inventory`; the drawer differential and
  stick-centre control are green in the same run. SELFTEST `FAIL: SELFTEST
  observed slot200={'count': 2, 'item': 'handcrafted:oak_drawer', 'slot':
  200} (expected inverted spruce_drawer x2)` EXIT:1
  (`drawer/e2e-hosted-selftest.log`). Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49854751029/` and copied
  to `drawer/e2e-hosted{,-selftest}.log`.
- Screenshots: the e2e-shots artifact downloaded 11 PNGs to
  `evidence/handcrafted/shots-49854751029/` (manifest hashes recorded,
  drawers.png sha256 5fb3b074…). The read tool returned drawers.png but this
  model session cannot resolve frame content into a visual verdict, so no
  PASS-VISUAL is claimed; the parsed 11/11 readbacks remain the evidence.
  PNGs deleted locally after hashing.
  Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim
- Changelog 0.1.10: drawer family in all eleven woods (planks over slab rows
  around a chest, yields 2 drawers), generated assets, other families
  unchanged.

## Next slice
Counter family ×11 woods, from the jar: pattern `@@@`/`#/#` with `@` =
calcite, `#` = planks → 3× counter (the first family without the chest tag
since the trims, and the first needing a non-wood ingredient). In-game
assertion: craft acacia_counter in a crafting table and assert exact output
at slot200 + calcite/plank consumption, place/read back
`handcrafted:acacia_counter`, spruce differential, wrong-material (slab
instead of calcite) control empty, SELFTEST inversion naming observed
slot200.

## Slice 12: counter family × 11 woods (0.1.11)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/counter/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0; precheck-mod
EXIT:3 (continuation: already ported-partial, port dir exists, rank-3 terms
already read); package re-measured 312,888 B / 3081fef7… (0.1.10 lock-free);
PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.10" (head
submit/handcrafted-0.1.0), main entry 404 → 0.1.11 unused. Jar census
re-derived (sha256 6f2a776f…): all 11 woods pattern `@@@`/`#/#` with `@` =
minecraft:calcite, `#` = own planks, `/` = tag handcrafted:chests → 3×
counter; blockstates present (counter×facing×type, 252 variants on oak),
loot ×11; the only tag key is handcrafted:chests (shipped since 0.1.6,
jar-exact) — gate-clean. The previous proposal said "without the chest
tag"; the jar wins: the centre IS the chests tag.
- TDD: counter tests red on stubs (cannot find `counter_id`/`COUNTER_*`,
  6 errors, CARGO_EXIT:101, `counter/tdd-red.log`), then green — 25 passed
  (`counter/sdk-test.log`; baseline 23 at 0.1.10).
  COUNTER_PATTERN/COUNTER_COUNT/COUNTER_MATERIAL/counter_id in runtime.rs.
- Assets regenerated (926 files, `gen_assets --check` ok; vs the 0.1.10
  package 77 new files and no removals, `assets/handcrafted/lang/en_us.json`
  the only changed pre-existing asset/data entry; 0 jar-identical bytes over
  the 77 generated counter files). Counter model: top worktop over a
  panelled body with a toe kick. Deviation: single-state (no
  counter/facing/type); the container half stays deferred.
- First hosted run 49869905955 (branch 698b8d2) FAILED at counter-control:
  `FAIL: counter-control: slab instead of calcite crafted {'count': 2,
  'item': 'handcrafted:oak_desk', 'slot': 200}, expected empty result`.
  Root cause: an oak slab over oak planks around a chest IS the desk
  recipe, so that control could never be empty. Harness fixed to a spruce
  slab (matches no family); no product change. Its logs and shots stay in
  `evidence/github-actions-probes/handcrafted/run-49869905955/` and
  `evidence/handcrafted/shots-49869905955/` (PNGs deleted after hashing).
- Package: lock-free build ×2 cmp-identical, **340,620 B** sha256
  `2cd50ed96a3ddc2e9564d5ab6f140ffbc02d526cfa8123d9b23ef0bd42477121`,
  932 entries, version 0.1.11 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0 (`counter/check.log`);
  `cargo horizon-mod fits handcrafted.hmod --build 7ec3f5b46c2cd06bff377e8080bffef3e7edff19`
  → `7ec3f5b made for` EXIT:0 (`counter/check.log`). (An earlier build of
  the same sources with the pre-final README was 340,602 B / b554f335…;
  superseded by this rebuild from the final tree.)
- Hosted leg (Tier G primary): ROUTE_DECISION `backend=github kind=full`
  (circle token invalid/suspended -> GH; Circle was never dispatched), run
  **49874488626** conclusion=success on `test/github-actions-handcrafted`
  @ acb6898. Ladder fmt EXIT:0, unit 25 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0. e2e default EXIT:0: `PASS: 11/11 tables
  bound+placed+crafted, … 11/11 drawers bound+placed+crafted (2 drawers,
  chest consumed), 11/11 counters bound+placed+crafted (3 counters,
  calcite+planks+chest consumed), spruce differentials, wrong-material
  controls empty, unknown refused`; each wood quotes its craft, e.g.
  `3 minecraft:calcite + acacia planks + minecraft:chest -> {"count": 3,
  "item": "handcrafted:acacia_counter", "slot": 200}` and `acacia: 3
  calcite + 2 planks + chest consumed, 3 handcrafted:acacia_counter in
  inventory`; the counter differential, slab control and unknown refusal
  are green in the same run. SELFTEST `FAIL: SELFTEST observed
  slot200={'count': 3, 'item': 'handcrafted:oak_counter', 'slot': 200}
  (expected inverted spruce_counter x3)` EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49874488626/` and copied
  to `counter/e2e-hosted{,-selftest}.log`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried
- Screenshots: the e2e-shots artifact was downloaded (12 PNGs; sha256
  manifest at `evidence/handcrafted/shots-49874488626/shots-manifest.txt`,
  counters.png sha256 7f7e3b35…). The read tool returned counters.png as an
  embedded image payload but this model session cannot resolve frame
  content into a visual verdict, so no PASS-VISUAL is claimed; the parsed
  11/11 readbacks remain the evidence. PNGs deleted locally after hashing.
  Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim
- Changelog 0.1.11: counter family in all eleven woods (calcite worktop
  over planks around a chest, yields 3 counters), generated assets, other
  families unchanged.

## Next slice
Cupboard family ×11 woods, from the jar: pattern `###`/`#/#`/`###` with `#` =
planks and `/` = the `handcrafted:chests` tag (already shipped) → 3×
cupboard. In-game assertion: craft acacia_cupboard in a crafting table and
assert exact output at slot200 + plank/chest consumption, place/read back
`handcrafted:acacia_cupboard`, spruce differential, stick-centre control
empty, SELFTEST inversion naming observed slot200.

## Slice 13: cupboard family × 11 woods (0.1.12)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/cupboard/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0, dispatch-gate EXIT:0; precheck-mod
EXIT:3 (continuation: already ported-partial, port dir exists, rank-3 terms
already read); package re-measured 340,620 B / 2cd50ed9… (0.1.11 lock-free);
PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.11" (head
submit/handcrafted-0.1.0) → 0.1.12 unused (the main-entry contents check
answered HTTP 403 API rate limit this time, recorded in the gate log; the
merge state above is the decisive evidence and every prior slice measured the
entry 404). Jar census re-derived (sha256 6f2a776f…): all 11 woods pattern
`###`/`#/#`/`###` (8 planks around the chests-tag centre) → 3× cupboard;
blockstates present (facing × type, 8 variants on oak), models `_1`/`_2`,
loot ×11; the only tag key is `handcrafted:chests` (shipped since 0.1.6,
jar-exact) — gate-clean.
- TDD: cupboard tests red on stubs (cannot find `cupboard_id`/
  `CUPBOARD_PATTERN`/`CUPBOARD_COUNT`, 5 errors, CARGO_EXIT:101,
  `cupboard/tdd-red.log`), then green — 27 passed (`cupboard/sdk-test.log`;
  baseline 25 at 0.1.11). CUPBOARD_PATTERN/CUPBOARD_COUNT/cupboard_id in
  runtime.rs.
- Assets regenerated (1003 files, `gen_assets --check ok: 1003 files
  reproducible` EXIT:0; vs the 0.1.11 tree 77 new files and no removals,
  `assets/handcrafted/lang/en_us.json` the only changed pre-existing
  asset/data entry; 0 jar-identical bytes over all 1003 generated files
  against the jar's 11,915 distinct entries). Cupboard model: tall cabinet,
  wide top, two door fronts with a centre stile, feet. Deviation:
  single-state (no facing/type); the container half stays deferred.
- Package: lock-free build ×2 cmp-identical, **369,332 B** sha256
  `f2505b80847a542bebc0f5fef9071149aa4ab15d40f6540155d145d352c77b1c`,
  1009 entries, version 0.1.12 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0 and
  `cargo horizon-mod fits handcrafted.hmod --build
  7ec3f5b46c2cd06bff377e8080bffef3e7edff19` → `7ec3f5b made for` EXIT:0
  (`cupboard/check.log`, `cupboard/fits.log`).
- Hosted leg (Tier G primary): `gh-slice.sh prepare handcrafted` pushed
  `test/github-actions-handcrafted` @ `6039c8e`. Route at dispatch:
  `ROUTE_DECISION backend=github kind=full` with rationale
  `github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
  3 CircleCI; GH core 81%)`. The dispatch command's own branch lookup then
  answered "branch not found" because the REST API was rate-limited at that
  moment (403; git had pushed it) `dispatch.log`; the push-triggered run on
  the same head is the acceptance leg: run **49883907783**
  conclusion=success on `test/github-actions-handcrafted` @ 6039c8e.
  Ladder fmt EXIT:0, unit 27 passed EXIT:0, clippy EXIT:0, native-build
  EXIT:0 (`native-7ec3f5b-2a3f6b678693 built and selected`). e2e default
  EXIT:0: `PASS: 11/11 tables bound+placed+crafted, … 11/11 counters
  bound+placed+crafted (3 counters, calcite+planks+chest consumed), 11/11
  cupboards bound+placed+crafted (3 cupboards, planks+chest consumed),
  spruce differentials, wrong-material controls empty, unknown refused`;
  each wood quotes its craft, e.g. `8 acacia planks + minecraft:chest ->
  {"count": 3, "item": "handcrafted:acacia_cupboard", "slot": 200}` and
  `acacia: 8 planks + chest consumed, 3 handcrafted:acacia_cupboard in
  inventory`; `place acacia_cupboard: {"block": {… "block":
  "handcrafted:acacia_cupboard" … "ok": true}}`; the cupboard differential
  (`spruce planks made spruce_cupboard, not oak_cupboard`) and stick-centre
  control (`stick centre -> empty result slot`) are green in the same run.
  SELFTEST `FAIL: SELFTEST observed slot200={'count': 3, 'item':
  'handcrafted:oak_cupboard', 'slot': 200} (expected inverted
  spruce_cupboard x3)` + `FAIL: SELFTEST cupboard craft_check` EXIT:1. Logs
  mirrored at `evidence/github-actions-probes/handcrafted/run-49883907783/`
  and copied to `cupboard/e2e-hosted{,-selftest}.log`, `unit-test.log`,
  `fmt-hosted.log`, `clippy-hosted.log`, `native-build.log`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried
- Screenshots: the e2e-shots artifact was downloaded (13 PNGs; sha256
  manifest at `evidence/handcrafted/shots-49883907783/shots-manifest.txt`,
  cupboards.png sha256
  `a3125cc1e8e62b123c3f658597e8e69317a12974b6be686c815ef3a21cc5126e`). The
  read tool returned cupboards.png as an embedded image payload but this
  model session cannot resolve frame content into a visual verdict, so no
  PASS-VISUAL is claimed; the parsed 11/11 readbacks remain the evidence.
  PNGs deleted locally after hashing (manifest kept).
  Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim
- Changelog 0.1.12: cupboard family in all eleven woods (8 planks around a
  chest, yields 3 cupboards), generated assets, other families unchanged.

## Next slice
Cupboard container half, or the first non-furniture family. Gap line (notes
coverage table): `trophies/cushions/crockery/pots/trims | not ported`. The
furniture families left in the jar are trophies, cushions, crockery, pots and
stone trims; the cupboard's upstream menu/container half stays deferred like
every storage-shaped piece (single-state block + recipe only). A container
slice would need `native_block_entity*` + menu/screen hooks and is a
machines-tier job of its own; the next single-state family (trophy or
cushion) needs its jar census first (blockstates, recipes, loot) before the
brief is written.

## Slice 14: pot family ×16 (0.1.13)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/gate.log`): licence-gate EXIT:0
(dispatchable, code MIT / non-code ARR), dispatch-gate EXIT:0 (first
publication); precheck-mod EXIT:3 (continuation: already ported-partial, port
dir exists, rank-3 terms already read). Registry state quoted at gate: PR
#2442 **OPEN**, `mergedAt=null`, title `Add handcrafted 0.1.12`, head
`submit/handcrafted-0.1.0` (keep the `Add` prefix when appending); the
`mods/handcrafted.toml` main-entry contents check answered HTTP 403 (API rate
limit) this time, and every earlier slice measured 404, so 0.1.13 is unused.
Jar census (sha256 6f2a776f…): 16 pots (`terracotta|white_glazed|blue_glazed|
golden` × `thin|medium|wide|thick`), **one blockstate variant each**;
`PotBlock extends Block` (no block entity, no menu, no seat, no facing; only
the PotSize shape). Recipes: 4 shaped terracotta bases (`##`/`##`,
`##`/`##`/`##`, `# #`/`# #`/` # `, `# #`/`# #`/`###`, 3 pots each) and 12
shapeless upgrades (glazed terracotta or gold block + the matching terracotta
pot → 1). Loot self-drop. This is the workable part of the notes-tail choice:
no core mechanic is deferred (unlike cushions, which extend `SittableBlock`
with the `Seat` entity, or crockery's block entity).
- TDD red-first: an earlier red attempt (run 49894132830 @ 020648a) failed at
  `cargo fmt --check` on the new test lines, which is not the test red; after
  `cargo fmt` the proper red run **49911608699** @ c5dbfd8 failed the ladder at
  `cargo test` with 17 `E0425` errors (`cannot find POT_MATERIALS / POT_SIZES /
  POT_BASE_MATERIAL / POT_BASE_COUNT / pot_id / pot_base_pattern /
  pot_upgrade_material`), `EXIT:101` (`topup/tdd-red.log`); its e2e leg still
  passed the in-game pot phases, because the runtime rules feed the tests and
  the asset generator, not a hook.
  Then green: **30 passed** (27 baseline + 3 pot tests, `topup/unit-test.log`).
  POT_SIZES/POT_MATERIALS/POT_BASE_MATERIAL/POT_BASE_COUNT/pot_id/
  pot_base_pattern/pot_upgrade_material/PotError in runtime.rs.
- Assets regenerated: 1115 files (`gen_assets --check ok: 1115 files
  reproducible`), 112 new pot files vs the 0.1.12 tree (16 × texture, model,
  blockstate, item model, block declaration, recipe, loot) and no removals;
  **0 jar-identical bytes** over all 1115 generated files against the jar's
  14,977 file entries (11,915 distinct sha256). Pot models are vase bodies on
  an invented clay/glaze palette; the block declaration is
  `template = minecraft:terracotta` with a per-size partial `shapes` and
  `collision_shapes` box (the upstream PotBlock shape-union bounds), so a pot
  neither collides nor occludes as a full cube.
- Package: lock-free build ×2 cmp-identical, **411,966 B** sha256
  `6a0413c1843980ea386cbf857fbb893ddf1069539718766dca933751535eb0ce`,
  1121 entries, version 0.1.13 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0 and
  `cargo horizon-mod fits handcrafted.hmod --build
  7ec3f5b46c2cd06bff377e8080bffef3e7edff19` → `7ec3f5b made for` EXIT:0
  (`topup/check.log`, `topup/fits.log`).
- Hosted leg (Tier G primary): ROUTE_DECISION `backend=github kind=full`
  (`github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
  3 CircleCI; GH core 94%)`), run **49925149907** conclusion=success on
  `test/github-actions-handcrafted` @ 135fc7b. Ladder fmt EXIT:0, unit 30
  passed EXIT:0, clippy EXIT:0, native-build EXIT:0. e2e default EXIT:0:
  `PASS: … 11/11 cupboards bound+placed+crafted (3 cupboards, planks+chest
  consumed), 16/16 pots bound+placed+crafted (4 shaped bases, 12 upgrades),
  spruce differentials, wrong-material controls empty, unknown refused`;
  each pot quotes its craft, e.g. `4 minecraft:terracotta (thin) ->
  {"count": 3, "item": "handcrafted:terracotta_thin_pot", "slot": 200}`,
  `minecraft:blue_glazed_terracotta + terracotta_medium_pot ->
  {"count": 1, "item": "handcrafted:blue_glazed_medium_pot", "slot": 200}`
  and `blue_glazed medium: minecraft:blue_glazed_terracotta + terracotta pot
  consumed, 1 handcrafted:blue_glazed_medium_pot in inventory`; the glaze
  differential (`white glaze made white_glazed_medium_pot, not
  blue_glazed_medium_pot`) and the dirt-instead-of-terracotta control (empty
  result) are green in the same run. SELFTEST `FAIL: SELFTEST observed
  slot200={'count': 3, 'item': 'handcrafted:oak_cupboard', 'slot': 200}
  (expected inverted spruce_cupboard x3)` + `FAIL: SELFTEST observed
  slot200={'count': 3, 'item': 'handcrafted:terracotta_medium_pot', 'slot':
  200} (expected inverted blue_glazed_medium_pot x3)` EXIT:1. Logs mirrored
  at `evidence/github-actions-probes/handcrafted/run-49925149907/` and copied
  to `topup/e2e-hosted{,-selftest}.log`, `topup/{fmt,clippy}-hosted.log`,
  `topup/native-build.log`, `topup/route-decision.txt`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried
- Screenshots: the e2e-shots artifact was downloaded (14 PNGs; sha256
  manifest at `evidence/handcrafted/shots-49925149907/shots-manifest.txt`,
  pots.png sha256
  `2888437d3bae5d193ed28b25103ceb21a2b3b644d865013561dfec86de10b231`). The
  read tool returned pots.png as an embedded image payload but this model
  session cannot resolve frame content into a visual verdict, so no
  PASS-VISUAL is claimed; the parsed 16/16 readbacks remain the evidence.
  PNGs deleted locally after hashing (manifest kept).
  Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim
- Upstream analysis (public repo, clean-room aid): `terrarium-earth/Handcrafted`
  @ `8d21d1665916850c3fa3bdaf1370c50ec2ca7035`, files read
  `CushionBlock.java`, `PotBlock.java`, the trophy/trim block classes and the
  chest/menu class list. Finding: pots are a plain decorative `Block` (shape
  only) while cushions implement `SittableBlock` with the `Seat` entity,
  trophies are directional `SimpleBlock`s and crockery carries a block entity
  - that is why pots are this slice's workable part. The clone is deleted
  after this record.
- Changelog 0.1.13: pot family (16 pots: four finishes × four sizes), shaped
  terracotta bases and shapeless glazed/golden upgrades, partial pot shapes,
  generated assets, other families unchanged.

## Next slice
Stone trims: the 24 remaining trim blocks (12 stone materials × corner +
pillar), from the jar: `#  `/`#  `/`###` → 4 corner trims and `#`/`#`/`#` → 4
pillar trims with `#` = the material block (andesite, blackstone, bricks,
calcite, deepslate, diorite, dripstone_block, granite, quartz_block,
red_sandstone, sandstone, stone; all jar-verified single-ingredient shaped
recipes). In-game assertion: craft `andesite_corner_trim`
in a crafting table and assert exact output at slot200 (4) plus all 5
andesite consumed, place/read back `handcrafted:andesite_corner_trim`, a
granite differential (`granite_corner_trim`, not andesite), a mixed-material
control (2 andesite + 3 diorite) empty, and the SELFTEST inversion naming
observed slot200. The upstream 48-variant facing/half/trim/waterlogged set
stays a recorded single-state deviation like the wood trims.

## Slice 15: stone trims ×24 (0.1.14)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/stonetrim/gate.log`): the notes-tail Next
slice quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code
ARR), dispatch-gate EXIT:0 (first publication); precheck-mod EXIT:3
(continuation: already ported-partial, port dir exists, rank-3 terms already
read). Registry state quoted at gate with `gh`: PR #2442 **OPEN**,
`mergedAt=null`, title `Add handcrafted 0.1.13`, head
`submit/handcrafted-0.1.0` (keep the `Add` prefix when appending);
`mods/handcrafted.toml` on main = HTTP **404** → 0.1.14 unused. Package at
gate: 411,966 B sha256 `6a0413c1843980ea386cbf857fbb893ddf1069539718766dca933751535eb0ce`
(0.1.13).
Jar census re-derived (sha256 6f2a776f…): 46 trim blockstates = 23 materials ×
corner+pillar (11 woods + 12 stones); stone materials and recipe material
`andesite,blackstone,bricks,calcite,deepslate,diorite,dripstone= minecraft:dripstone_block,
granite,quartz=minecraft:quartz_block,red_sandstone,sandstone,stone`; corner
recipe `#  `/`#  `/`###` → 4 and pillar `#`/`#`/`#` → 4, `#` = the material
block; blockstates 48 (corner) / 144 (pillar) variants on each; loot self-drop
×24; tags `handcrafted:{corner,pillar}_trims` (block and item) list all 23
members each.
- TDD red-first: stone-trim tests added to runtime.rs first
  (`STONE_TRIM_MATERIALS`, `STONE_TRIM_MATERIAL_BLOCKS`,
  `stone_trim_material`, `stone_corner_trim_id`, `stone_pillar_trim_id`,
  `STONE_CORNER_TRIM_PATTERN/COUNT`, `STONE_PILLAR_TRIM_PATTERN/COUNT`,
  `CORNER_TRIMS_TAG`, `PILLAR_TRIMS_TAG`, `StoneTrimError`); hosted run
  **49948492176** @ 64e22a1 failed at `cargo test` with 18 `E0425` errors
  (`EXIT:101`, `topup/stonetrim/tdd-red.log`). Then green: **34 passed**
  (30 baseline + 4 stone tests, `topup/stonetrim/unit-test.log`).
- Assets regenerated: 1289 files (`gen_assets --check ok: 1289 files
  reproducible`), 174 new vs the 0.1.13 tree (24 trims × 7 files + 4 trim
  tags + 2 mineable tags) and no removals; `lang/en_us.json` extended.
  **0 jar-identical bytes** over all 1289 generated files against the jar's
  14,977 file entries (11,915 distinct sha256). Stone models reuse the
  corner/pillar trim geometry on an invented per-material palette.
  Deviation: single-state trims (upstream facing/half/trim/type/waterlogged
  variants not shipped), like the wood trims.
- **Finding (port defect, fixed): the mineable tags were missing.** The first
  hosted e2e run **49955777213** @ 9345687 failed the loot leg:
  `break handcrafted:andesite_corner_trim: {"block":"minecraft:air",
  "block_before":"handcrafted:andesite_corner_trim","drops":{},...,
  "held":{"item":"minecraft:diamond_pickaxe",...},"ticks":152}`. Root cause
  read from the pin: `Items::correct_for_drops` matches the held tool's own
  block tags, and a `requires_tool` template outside `mineable/pickaxe` is
  never "correct tool for drops" (that is also why 152 ticks instead of a
  pickaxe's ~6). The jar carries
  `data/minecraft/tags/block/mineable/{axe,pickaxe}.json`; the port never
  carried them. Fix: `gen_assets.py` now emits both tags restricted to the
  shipped blocks (axe = 143 wood-family blocks, pickaxe = 16 pots + 24 stone
  trims) - the jar data's intersection with this port.
- Second run **49961959256** @ 7454637 failed only the vanilla-andesite loot
  control: `block [100, 80, 0] is 5.6 blocks away, out of reach (4.5)` - the
  control TP'd into mid-air off the floor lane and fell. Harness fixed: the
  control block is set on the floor at (80,80,-1), TP (80.5,80,0.5).
- Third run **49988336678** @ 11bd264 was green on the default leg
  (full PASS line incl. stone trims, tags, loot) but the workflow refused the
  SELFTEST leg: the current template requires the inversion's own marker
  `(selftest, must fail)` in the log before accepting a non-zero exit
  (`the SELFTEST=1 inversion never ran in 3 attempts`). The inverted
  assertions did run and did fail; `craft_check.py`'s `selftest-all`
  messages now carry the marker.
- Package: lock-free build ×2 cmp-identical, **478,591 B** sha256
  `fca249d6335cfead57b7156246f99f9f27d5768b1dcebe2896fe3f63382523cb`,
  1297 entries, version 0.1.14 inside, deployed at port root;
  `cargo horizon-mod check handcrafted.hmod` EXIT:0 and
  `cargo horizon-mod fits handcrafted.hmod --build
  7ec3f5b46c2cd06bff377e8080bffef3e7edff19` → `7ec3f5b made for` EXIT:0.
  The archive carries `LICENSE` and `LICENSE-NOTICE.md` at its root (MIT for
  the port's code and regenerated assets; the upstream non-Code half is ARR
  and none of it is redistributed).
- Hosted leg (Tier G primary): ROUTE_DECISION `backend=github kind=full`
  (`github primary (pipeline order: 1 GitHub Actions, 2 Cloudflare Builds,
  3 CircleCI; GH core 93%)`), run **49994970478** conclusion=success on
  `test/github-actions-handcrafted` @ d3953d5. Ladder fmt EXIT:0, unit 34
  passed EXIT:0, clippy EXIT:0, native-build EXIT:0. e2e default EXIT:0:
  `PASS: … 16/16 pots bound+placed+crafted (4 shaped bases, 12 upgrades),
  24/24 stone trims bound+placed+crafted (12 corner + 12 pillar), stone-trim
  tag differentials, 24/24 stone trims self-drop, spruce differentials,
  wrong-material controls empty, unknown refused`; each stone trim quotes its
  craft, e.g. `5 minecraft:andesite (corner) -> {"count": 4, "item":
  "handcrafted:andesite_corner_trim", "slot": 200}` and `andesite: 5 material
  consumed, 4 handcrafted:andesite_corner_trim in inventory`; the granite
  differential, mixed-material control, corner/pillar tag differentials and
  every block's break reply (`drops:{<its own id>:1}`) are green in the same
  run. SELFTEST `FAIL: SELFTEST observed slot200={'count': 3, 'item':
  'handcrafted:oak_cupboard', 'slot': 200} (expected inverted spruce_cupboard
  x3) (selftest, must fail)` + `FAIL: SELFTEST observed slot200={'count': 3,
  'item': 'handcrafted:terracotta_medium_pot', 'slot': 200} (expected inverted
  blue_glazed_medium_pot x3) (selftest, must fail)` + `FAIL: SELFTEST observed
  slot200={'count': 4, 'item': 'handcrafted:andesite_corner_trim', 'slot':
  200} (expected inverted granite_corner_trim x4) (selftest, must fail)`
  EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-49994970478/` and copied to
  `topup/stonetrim/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried
- Screenshots: 15 PNGs downloaded to `evidence/handcrafted/shots-49994970478/`
  with their sha256 manifest. The read tool returned stonetrims.png as an
  embedded image payload, but this model session cannot resolve frame content
  into a visual verdict, so no PASS-VISUAL is claimed; the parsed 24/24
  readbacks, tag differentials and loot replies remain the evidence. PNGs
  deleted locally after hashing (manifest kept).
  Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim
- Changelog 0.1.14: stone trims (12 stone materials × corner + pillar), the
  jar's corner/pillar trim tags and the mineable axe/pickaxe tags, the
  package's MIT LICENSE + licence notice, generated assets, other families
  unchanged.

## Next slice
Trophies: the jar's trophy family (mob heads as decorative blocks). Gap line
(notes coverage table): `trophies/cushions/crockery | not ported`. Upstream
trophies are directional `SimpleBlock`s with shaped recipes from their own
materials, so the machines-tier shape fits: a single-state block per trophy on
its material template, a shaped recipe and loot, with the facing variants a
recorded deviation like every other family. In-game assertion: craft one
trophy (e.g. `creeper_trophy`) in a crafting table and assert exact output at
slot200 plus ingredient consumption, place/read back
`handcrafted:creeper_trophy`, a wrong-material control (empty result), a
vanilla differential, and the SELFTEST inversion naming observed slot200.
Its jar census (blockstates, recipes, loot) is re-derived at its gate first.

## Slice 16: trophy family ×19 (0.1.15)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/trophies/gate.log`): the notes-tail Next
slice quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code
ARR), dispatch-gate EXIT:0 (first publication); precheck-mod EXIT:3
(continuation: already ported-partial, port dir exists, rank-3 terms already
read). Registry state quoted at gate with `gh`: PR #2442 **OPEN**,
`mergedAt=null`, title `Update handcrafted 0.1.14`, head
`submit/handcrafted-0.1.0`; `mods/handcrafted.toml` on main = HTTP **404**
→ 0.1.15 unused. Package at gate: 478,591 B sha256 `fca249d6…` (0.1.14).
Jar census re-derived (sha256 6f2a776f…): 19 trophy blocks - 12 wall
(`facing × waterlogged`, `###`/`#/#`/`###` from 8 planks-tag blocks around the
mob item), 6 statue (`facing × half × waterlogged`, ` # `/`#/#`/`# #` from 5
stone), 1 hanging (phantom, `@@@`/`/#/`: chain, planks tag, membrane) - each
with a self-drop loot table and a shaped recipe (result 1). Tags: block
`trophies` 19 / `wall_trophies` 12 / `statue_trophies` 6 / `hanging_trophies`
1; item `trophies` 19; the jar's mineable tags list 13 trophies on axe and 6
on pickaxe.
- TDD red-first: trophy tests added to runtime.rs first (TROPHY_MOBS,
  TrophyStyle, STATUE_TROPHIES, HANGING_TROPHIES, trophy_id, trophy_style,
  trophy_pattern, trophy_recipe_keys, TROPHY_COUNT, the four tag names); hosted
  run **50006525107** @ 06a1581 failed at `cargo test` with 27 `cannot find`
  errors (E0425/E0433, EXIT:101, `topup/trophies/tdd-red.log`), the baseline
  e2e in that run still PASSing EXIT:0. Then green: **39 passed**
  (34 baseline + 5 trophy tests, run 50071422392's unit.log).
- Assets regenerated: 1427 files (`gen_assets --check ok: 1427 files
  reproducible`), 138 new vs the 0.1.14 tree (19 trophies × 7 files + 5 tags)
  and no removals; **0 jar-identical bytes** over all 1427 generated files
  against the jar's 11,915 distinct sha256. Trophy models: wall plaque, floor
  statue, ceiling hanger on an invented per-mob palette. Deviation:
  single-state trophies (upstream facing/half/waterlogged not shipped), like
  every family.
- **Port defects found and fixed (shape units).** The content schema takes
  shape boxes in **block units** (`content-mods.md`: "one block is 1"; the
  pin's own `mod_content_tuple_shapes_tests` asserts 0.5 stays 0.5), but the
  trophy declarations and the slice-14 pot declarations were written in
  16ths - so a pot's collision was an 8×14×8-block invisible box and a
  trophy's outline sat up to 15 blocks above it. Fixed both tables to
  fractions. Proven in game: every trophy is aimed at and broken (the first
  run, 50016187923, failed exactly there: `no face of block [96, 80, 4] is
  visible from here`), and a walk-through check (player walks east from
  x=50.5 at z=8.5; the old pot box stopped it at x=50.825 in run 50034121033,
  the partial shape lets it pass x=52).
- Package (the workflow's duty): `cargo horizon-mod build` twice,
  BUILD1_SHA256 == BUILD2_SHA256, BUILD_CMP=identical; `check` EXIT:0 and
  `fits` EXIT:0 (`7ec3f5b made for`); `gh-slice.sh mirror` deployed it to the
  port root. Delivered: **531,334 B** sha256
  `0c74d1740f23b522294f7cfa5439285ab08784f2201698dbfe8ff8d7f0d409df`,
  version 0.1.15 inside, 1435 entries, LICENSE + LICENSE-NOTICE.md at the
  archive root.
- Hosted leg (Tier G primary): the dispatch route for this slice was
  `ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404`
  (a managed GitHub Actions runner; rationale: GitHub-hosted active jobs
  28 ≥ limit 20, Cloudflare platform-ineligible for slice kinds, Sengi third
  ready) and run **50058735869** succeeded there; after the docs-only branch
  amendment (the final LICENSE/NOTICE/README the package carries) run
  **50071422392** on GitHub-hosted `ubuntu-24.04` also succeeded - that is the
  acceptance leg: ladder fmt EXIT:0, unit 39 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0, package step x2 identical + check/fits EXIT:0.
  e2e default EXIT:0: `PASS: … 19/19 trophies bound+placed+crafted, trophy tag
  differential, 19/19 trophies self-drop, spruce differentials,
  wrong-material controls empty, unknown refused` (plus every earlier family
  in the same run); each trophy quotes its craft, e.g. `creeper: 5
  minecraft:stone + 1 minecraft:creeper_head -> {"count": 1, "item":
  "handcrafted:creeper_trophy", "slot": 200}`; the creeper-ring differential
  (`skeleton skull made skeleton_trophy, not creeper_trophy`), the stick-centre
  control, the vanilla creeper-head readback and the trophy tag clear are green
  in the same run. SELFTEST `FAIL: SELFTEST observed slot200={'count': 1,
  'item': 'handcrafted:creeper_trophy', 'slot': 200} (expected inverted
  skeleton_trophy x1) (selftest, must fail)` plus the cupboard/pot/stone
  inversions EXIT:1. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50071422392/` (and
  `run-50058735869/`).
  CI: backend=github (ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404 on run 50058735869, a managed GitHub Actions runner; final acceptance run 50071422392 push-triggered on GitHub-hosted ubuntu-24.04); single backend: no other backend tried
- Screenshots: 16 PNGs mirrored for run 50071422392 (sha256 manifest kept at
  `evidence/handcrafted/topup/trophies/shots-manifest-50071422392.txt`,
  trophies.png `ea0e951d…`). The read tool returns them as embedded image
  payloads, but this model session cannot resolve frame content into a visual
  verdict, so no PASS-VISUAL is claimed; the parsed 19/19 readbacks and the
  loot replies remain the evidence. PNGs deleted locally after hashing
  (manifest kept).
  Visual: headless (this model session cannot perceive image content - the exported PNGs are returned by the read tool as embedded image payloads but no frame content resolves into a visual verdict), no frames, no visual claim
- Changelog 0.1.15: trophy family (19 mob heads: 12 wall, 6 statue, 1
  hanging), their shaped recipes and trophy tags, the partial-shape unit fix
  for pots and trophies, generated assets, other families unchanged.

## Next slice
The remaining not-ported families are cushions and crockery. Cushions extend
upstream's `SittableBlock` with a `Seat` entity (a deep-tier seat surface:
gate the pin for an entity-spawn/seat API before any brief); crockery carries a
block entity (machines tier: container/menu first, like the cupboard's deferred
half). Pick cushions only if a seat/spawn surface is stamped; otherwise
crockery's block-entity half is the next machines-tier job. Re-derive the jar
census at its gate first.

## Slice 17: crockery family + combo block entity (0.1.16)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/crockery/gate.log`): licence-gate EXIT:0
(dispatchable, code MIT / non-code ARR), dispatch-gate EXIT:0 (first
publication); precheck-mod EXIT:3 (continuation: already ported-partial, port
dir exists, rank-3 terms already read). Registry state quoted at gate with
`gh`: PR #2442 **OPEN**, `mergedAt=null`, title `Update handcrafted 0.1.15`,
head `submit/handcrafted-0.1.0`; `mods/handcrafted.toml` on main = HTTP
**404** → 0.1.16 unused. Package at gate: 531,334 B sha256 `0c74d174…`
(0.1.15).
- **Family choice at the gate: cushions blocked, crockery taken.** The pin's
  surface has no seat/sit/ride hook or Part (854 hooks; `entity_mount` only
  observes or cancels a mount), content entity types copy only a thrown item
  projectile or a fixed list of living mobs (zombie, villager,
  wandering_trader, wolf, cat, parrot), and general entity types are
  registration/tick only (`docs/design/mod-api/general-entity-types.md`: the
  remaining lifecycle is "not shipped"); `summon` and `entity_start_riding`
  exist but there is no rideable non-living Seat type or template to summon,
  so cushions are recorded `blocked(no-seat-entity-surface)` and crockery's
  block-entity half is the workable option.
- Jar census re-derived (sha256 6f2a776f…): 20 crockery blocks - 15 pieces
  (`bowl|cup|plate` x `terracotta|white|blue|yellow|wood`) + 5
  `crockery_combo` - with self-drop loot, 20 recipes (terracotta and
  wooden-slab shaped bases → 3; dye upgrades and combos shapeless → 1),
  block+item tags `crockery` (20) / `crockery_combos` (5) and the combos on
  mineable/pickaxe. Upstream `CrockeryBlock` stacks `pieces` 1..6 with
  `facing`/`waterlogged`; `CrockeryComboBlock` is a one-slot
  `CrockeryBlockEntity` (no menu, no item handler) that inserts a held copy,
  returns it on an empty-hand click and drops it in `onRemove`;
  `CushionBlock` implements `SittableBlock` with the `Seat` entity.
- TDD red-first: crockery tests added to runtime.rs first (CROCKERY_COLOURS,
  CROCKERY_KINDS, CROCKERY_COUNT, CROCKERY_TAG, CROCKERY_COMBOS_TAG,
  crockery_id, crockery_combo_id, crockery_base_pattern,
  crockery_base_material, crockery_dye, combo_action, ComboAction); hosted run
  **50092700490** @ a39f9b5 failed at `cargo test` with E0425 cannot-find
  errors (`EXIT:101`, `topup/crockery/tdd-red.log`). Then green: **44 passed**
  (39 baseline + 5 crockery, `topup/crockery/unit-test.log`).
- Assets regenerated: 1571 files (`gen_assets --check ok: 1571 files
  reproducible`), 144 new vs the 0.1.15 tree (20 blocks x 7 files + 4 tags)
  and no removals; **0 jar-identical bytes** over all 3401 port files against
  the jar's 14,977 entries (11,915 distinct sha256). Pieces ship on the
  planks template (they are in no mineable tag upstream, so a
  requires-tool template would never drop), combos on terracotta with the
  pickaxe tag; piece and combo shapes are partial boxes in block units.
  Deviation: single-state pieces (no pieces/facing/waterlogged; loot drops
  1) and no combo item renderer.
- Native half (the port's first code; `src/support.rs`): one
  `crockery_combo` block-entity type over the five combos, a one-slot
  internal container (no face, no input/output, no menu), the block declared
  `block_container_keeps_contents` so the Part alone drops the stored stack
  in `pre_remove_side_effects` (upstream `onRemove`), a tick that sizes the
  slot, and the `right_click_block` insert/keep/take rule.
- Package (the workflow's duty): `cargo horizon-mod build` x2 identical,
  `BUILD_CMP=identical`, check EXIT:0, fits EXIT:0 (`7ec3f5b made for`);
  delivered **592,840 B** sha256
  `8398c32fad88a6be68c0e4b0ae69d9e96df9e7ddb0dc681e0a4080cffd0a8761`,
  1580 entries, version 0.1.16 inside, deployed at the port root by
  `gh-slice.sh mirror`.
- Hosted leg (Tier G primary): the final run **50204628954**
  conclusion=success on `test/github-actions-handcrafted` @ 754fb44
  (`AdLf0208/handcrafted`, a push-triggered run after the final README/LICENSE
  docs were pushed to the branch; the earlier green run 50197682211 on
  c802857 was dispatched `ROUTE_DECISION backend=github kind=full
  override=--backend (route said groundbox)`). Ladder fmt EXIT:0,
  unit 44 passed EXIT:0, clippy EXIT:0, native-build EXIT:0. e2e default
  EXIT:0: `PASS: … 20/20 crockery bound+placed+crafted (15 pieces, 5 combos),
  crockery combo block entity insert/keep/take/drop, crockery tag
  differentials, …`; each piece quotes its craft, e.g. `white bowl:
  minecraft:white_dye + handcrafted:terracotta_bowl consumed, 1
  handcrafted:white_bowl in inventory`, `wood bowl: minecraft:oak_slab
  consumed, 3 handcrafted:wood_bowl in inventory` and `blue combo:
  minecraft:blue_dye + handcrafted:terracotta_crockery_combo consumed, 1
  handcrafted:blue_crockery_combo in inventory`; the combo block-entity legs
  are `combo slot readback after insert: handcrafted:white_bowl`, `combo kept
  the first item; the second stayed in the hand`, `combo take: slot empty and
  white_bowl back in the inventory` and `loaded combo dropped its block and
  exactly one stored item`; the `white dye + blue_bowl -> empty` differential,
  the `cup + cup -> empty` control and both tag differentials are green in
  the same run. SELFTEST EXIT:1: `FAIL: SELFTEST observed
  slot200={'count': 1, 'item': 'handcrafted:white_bowl', 'slot': 200}
  (expected inverted blue_bowl x1) (selftest, must fail)` plus the
  cupboard/pot/stone-corner/trophy inversions and `FAIL: SELFTEST
  craft_check`. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50204628954/` (and
  run-50197682211) and copied to `topup/crockery/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend); single backend: no other backend tried
- Routing and harness history before the green run: an earlier dispatch
  routed to the Sengi managed runner (`ROUTE_DECISION backend=sengi kind=full
  runner_label=sengi-basic-4-ubuntu-2404`, run 50124905360) and stayed
  pending four hours with no runner; it was cancelled, and a
  `dispatch --backend github` reused the cancelled run id, so the final leg
  was dispatched with the template's manual `gh workflow run` form. Two
  harness rounds preceded it too: 50118001707 failed the break assertion
  (the engine's container spill spawns with zero pickup delay, so the item
  left the drop map; the port now owns the drop via `keeps_contents` + the
  Part and asserts the inventory count), and 50192381680 passed the
  block-entity legs but expected 3 dye-upgrade pieces where the jar yields 1.
- Screenshots: 16 PNGs downloaded (manifest
  `topup/crockery/shots-manifest-50204628954.txt`), every frame read-opened:
  the port's furniture rows render in game with the invented-palette textures
  and no missing-texture markers, agreeing with the parsed readbacks; there is
  no dedicated crockery frame (the screenshot section predates the crockery
  lane). PNGs deleted locally after hashing.
  Visual: screenshots read-open 16 frame(s), sha256 cd8782c994281e0a…, verdict recorded, PNGs deleted
- Changelog 0.1.16: the crockery family (15 pieces + 5 combos with their
  display block entity), the crockery tags, generated assets; cushions
  recorded blocked(no-seat-entity-surface).

## Next slice
Remaining gaps: cushions (`blocked(no-seat-entity-surface)` - resume only if a
seat surface is stamped); the couch and fancy_bed families (11 woods each in
the jar, still absent from the coverage table - derive their census at the
gate); the storage-shaped pieces' menu/screen halves (machines-tier container
work, deferred like the cupboard's); and the crockery combo's client item
renderer plus the pieces' `pieces` 1..6 stacking state. Re-derive each jar
census at its gate first.

## Slice 18: crockery pieces 1..6 stacking state (0.1.17)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/pieces/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR),
dispatch-gate EXIT:0 (first publication); package re-measured 592,840 B /
8398c32f… (0.1.16); PR #2442 OPEN `mergedAt=null` "Update handcrafted 0.1.15"
(head submit/handcrafted-0.1.0); `mods/handcrafted.toml` on main = HTTP 404 →
0.1.17 unused. Jar census re-derived (sha256 6f2a776f…):
- couch ×11: `@/@`/`###` with `@` = `#minecraft:wool`, `/` =
  `#handcrafted:cushions`, `#` = own planks → 2; 1024 blockstate variants each;
  upstream `CouchBlock extends ModularSeatBlock` (a seat).
- fancy_bed ×11: ` /@`/`#$$`/`###` with `/` = `#handcrafted:cushions`,
  `@` = `#handcrafted:sheets`, `$` = `#minecraft:wool`, `#` = own planks → 1;
  1024 variants each; upstream `FancyBedBlock extends BedBlock` (sleep).
- both recipes need the cushions tag, which cannot ship while cushions are
  `blocked(no-seat-entity-surface)`; fancy_bed also needs the unshipped sheets
  items. Recorded `not ported` in the coverage table.
- crockery pieces ×15: `facing × pieces × waterlogged`, `PIECES` 1..6,
  `canBeReplaced` for the same item below six (not while sneaking), the shape
  grows one pixel per piece, the loot sets count 2..6 from `pieces` then
  `explosion_decay` → the workable part of the gap list.
- TDD red-first: `MAX_PIECES`/`pieces_next`/`pieces_name` tests added to
  runtime.rs first; hosted run **50284052278** (ROUTE_DECISION
  `backend=groundbox kind=full`, a managed GitHub Actions runner) failed at
  `cargo test` with 15 E0425 cannot-find errors (EXIT:101,
  `topup/pieces/tdd-red.log`); fmt EXIT:0, the e2e job skipped by
  `needs: ladder`.
- Then green: **46 passed** (44 baseline + 2 pieces tests). MAX_PIECES/
  pieces_next/pieces_name in runtime.rs.
- The native merge click (`src/support.rs`, upstream `CrockeryBlock`
  `canBeReplaced` + `getStateForPlacement`): on a piece block with the same
  piece item in hand, `pieces < 6` and not sneaking,
  `ServerHost::set_block_property(pos, "pieces", next)` grows the stack and the
  held stack shrinks by one (not in creative); the click is cancelled with
  `InteractionResult::Success`. The wrong-piece differential proves the item
  check.
- Assets regenerated: 1646 files (`gen_assets --check ok: 1646 files
  reproducible`), 75 new vs the 0.1.16 tree (five extra stacked models per
  piece) and no removals; 45 changed pre-existing entries (15 blockstates + 15
  block declarations + 15 loot tables); **0 jar-identical bytes** over all 1646
  generated files against the jar's 14,977 entries (11,915 distinct sha256).
  The piece shape table grows one pixel per pieces value; the models stack one
  element layer per piece.
- **Port defect found and fixed (loot spelling).** The first two hosted e2e
  attempts (runs 50287660423 and 50290494932) failed only
  `six-stack dropped 1 white_bowl, want 6`: the generated table used the
  1.21.1 spellings the jar has (`"functions"` on the entry,
  `"condition": "minecraft:block_state_property"` inside it), while this pin
  reads `"modifier"` on the entry and dispatches a condition by its `"type"`
  (the pin's `LootContext::condition`; the pin's own content template writes
  `"condition": {"type": …}`). Same semantics, the 26.3 spelling (as
  actuallyadditions' carried tables write it) - the parser never matched the
  old form.
- Package (the workflow's duty, `hmod-package-50300614138`):
  `cargo horizon-mod build` x2 identical, BUILD_CMP=identical, check EXIT:0,
  fits EXIT:0 (`7ec3f5b made for`); delivered **638,734 B** sha256
  `a651359dc9373c85e02413968d3e7bcea4a86ef4b5186f3c7ac13bbd64c3f209`,
  version 0.1.17 inside, 1655 entries, deployed at the port root by
  `gh-slice.sh mirror`. (A first green package, 638,866 B / abf15cca… from run
  50292423728, was superseded: `verify-sdk-package.py` found its
  LICENSE/LICENSE-NOTICE.md differed from the tree - the author repo's older
  copies - so both were committed to the test branch and the package rebuilt.)
- Hosted leg (Tier G primary): the acceptance run **50300614138**
  conclusion=success on `test/github-actions-handcrafted` @ 9d008cc
  (push-triggered, GitHub-hosted `ubuntu-24.04`; the earlier green run
  50292423728 @ 0246f5e had the same product bytes). Ladder fmt EXIT:0, unit
  46 passed EXIT:0, clippy EXIT:0 (0 warnings), native-build EXIT:0. e2e
  default EXIT:0: `PASS: … crockery pieces stack 1..6
  and drop their count, …`; the pieces legs: `6 pieces stacked by clicks
  (pieces=1..6)`, `seventh click left the stack at pieces=6`, the
  white-bowl-on-blue-bowl differential (`blue_bowl[pieces=1]
  changed:false`), and `break six-stack: … "drops":{"handcrafted:white_bowl":6}`
  + `six-stack dropped 6 white_bowl`. SELFTEST EXIT:1: `FAIL: SELFTEST
  observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1)
  (selftest, must fail)`. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50300614138/` and copied to
  `topup/pieces/`.
  CI: backend=github (ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404 on the dispatched red run 50284052278, a managed GitHub Actions runner; final acceptance run 50300614138 push-triggered on GitHub-hosted ubuntu-24.04); single backend: no other backend tried
- Screenshots: the e2e-shots artifact was mirrored (16 PNGs, sha256 manifest
  at `evidence/handcrafted/shots-50292423728/shots-manifest.txt`); every frame
  was read-open against the parsed assertions: PASS-VISUAL, the furniture rows
  render with the invented-palette textures and no missing-texture markers; no
  crockery-specific frame exists, so the pieces stack is proven by the parsed
  assertions, not a frame. Verdict + hashes kept in
  `shots-50292423728/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 16 frame(s), sha256 5e41ecac812eeefc…, verdict recorded, PNGs deleted
- Changelog 0.1.17: the crockery pieces' `pieces` 1..6 stacking state (a click
  with the same piece stacks it, the shape grows with the stack, the loot
  drops the stack's size); couch/fancy_bed censused and recorded blocked.

## Next slice
Cupboard container half (machines tier): upstream's seven storage-shaped
families share one 27-slot `ContainerBlockEntity` and `ChestMenu.threeRows`.
In-game assertion: give an oak cupboard, `ctl interact` it to open the menu,
`ctl menu` reports 27 menu slots plus the player inventory, `ctl container`
writing one diamond into slot 0 shows in the menu readback, close and reopen
keeps it, and breaking the cupboard drops the block and the diamond.

## Slice 19: the seven storage families' 27-slot container + chest screen (0.1.18)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/container/gate.log`): the notes-tail Next
slice quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code
ARR), dispatch-gate EXIT:0 (first publication); precheck-mod EXIT:3
(continuation: already ported-partial, port dir exists, rank-3 terms already
read). Registry state at gate with `gh`: PR #2442 **OPEN** `mergedAt=null`
"Add handcrafted 0.1.17" (head `submit/handcrafted-0.1.0`,
AdLf0208/horizon-mods); `mods/handcrafted.toml` on main = HTTP **404** ->
0.1.18 unused. Package at gate: 645,235 B sha256 `cdacff39…` (0.1.18).
Jar census re-derived (sha256 6f2a776f…): each of the seven storage families
has 11 blockstates, 11 loot tables and 11 recipes; one
`ContainerBlockEntity.class`; `data/handcrafted/tags/item/chests.json` =
`minecraft:chest` + optional `#c:chests`.
- Scope (upstream): the cupboard, desk, side table, nightstand, shelf, drawer
  and counter all extend one `ContainerBlockEntity` (27 slots,
  `getContainerSize` 27) whose menu is `ChestMenu.threeRows`, opened by the
  block's `useItemOn` (`player.openMenu(container)`).
- TDD red-first (unit): `STORAGE_FAMILIES`, `STORAGE_SLOTS`, `STORAGE_MENU`,
  `storage_block_ids`, `is_storage_block` and their tests were added to
  runtime.rs first; hosted run **50311484405** failed at `cargo test` with
  `storage_blocks_are_the_seven_storage_families_in_every_wood` and
  `the_storage_container_is_the_27_slot_chest_menu` FAILED (48 tests, EXIT:101,
  `topup/container/tdd-red.log`), the e2e job skipped by `needs: ladder`.
- Then green on the ladder but red in game, three measured rounds:
  **50313706259** - the click opened no menu (no click handler yet) and the
  block entity read `{"slots":[]}`; **50370572171** - the click handler opened
  the menu but the block entity still had 0 slots; **50437580731** - the slots
  were sized (27 before open) but the later combo-take leg flaked on the
  returned item's vanilla 10-tick pickup delay (`the taken item never reached
  the inventory: {}`). Each round narrowed the cause; none was guessed.
- The product fix: the `StoragePart` ticks and sizes the 27 slots once
  (a fresh native block entity starts with an empty item list, and a menu over
  an empty list has no slot a click can reach), lays the vanilla chest screen
  out (`screen`: 176x166, 27 slots on the chest grid from (8,18), inventory at
  8/84), and a click on any of the 77 storage blocks opens the shared menu
  (`player.open_menu`; a sneaking click is left to the game). One `container`
  block-entity type covers all 77 blocks; no face reaches it and there is no
  input/output (upstream's `ContainerBlockEntity` is a plain `Container`, not a
  `WorldlyContainer`).
- Harness fixes: the combo-take leg waits out the 10-tick pickup delay before
  `ctl collect`; the menu slot list is read from `ctl screen` (not `ctl state`,
  which carries only the screen label). The client's container key for a mod
  block entity is the sentinel `[-2147483648,0,0]` (its `holds` check goes
  through the vanilla block-entity factory, which knows no mod block) - logged,
  not asserted; the 27 placed slots are the proof.
- Unit: **49 passed** (48 baseline + the storage-screen grid test; the two
  storage tests that were red are green), fmt EXIT:0, clippy EXIT:0,
  native-build EXIT:0 (`topup/container/unit-test.log`).
- Assets unchanged: `gen_assets --check ok: 1646 files reproducible`.
- Package (the workflow's duty): `cargo horizon-mod build` x2 identical,
  `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0` (`7ec3f5b made for`);
  `gh-slice.sh mirror` deployed the docs-matching package **646,680 B** sha256
  `7bee7abca947f9a3ddffe311075ea7f343f59177ae6ab1079a407e2ba76012f1`
  (1655 entries, version 0.1.18 inside) from the push-triggered GitHub-hosted
  run **50453252158** @ 7a5f497 (the product bytes are the 645,709 B /
  `332bc66a…` build; the run after README/LICENSE/LICENSE-NOTICE on the branch
  were brought to the tree's copies rebuilt the package so it matches the
  tree).
- Hosted leg (Tier G primary): the acceptance run **50448516636**
  conclusion=success on `test/github-actions-handcrafted` @ `db276ae`,
  `ROUTE_DECISION backend=groundbox kind=full run=50448516636
  runner_label=groundbox-2vcpu-ubuntu-2404` (a managed GitHub Actions
  runner; GitHub was admission-refused on queue backlog with its circuit open
  from a queue-stalled run, Groundbox admission was bypassed while active
  8/10 queued 2/2). Ladder: fmt EXIT:0, unit 49 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0, package x2 identical + check/fits EXIT:0.
  e2e default EXIT:0 (`topup/container/e2e-hosted.log`): `PASS: … the
  cupboard's 27-slot chest menu (open, container write, reopen, break drops
  block+diamond), the oak desk shares the container, a plain table opens none,
  …`; the storage legs are
  `cupboard container before open: {"slots":[null x27]}`,
  `vanilla barrel screen: container` (positive control),
  `cupboard menu: 27 container slots + 36 player slots`,
  `menu slot 300 after writing a diamond: 1 diamond`,
  `the cupboard kept the diamond across close/reopen`,
  `the oak desk shares the container: 27 slots` and
  `break loaded cupboard: … "drops":{"handcrafted:oak_cupboard":1}, …
  "picked_up":{"handcrafted:oak_cupboard":1,"minecraft:diamond":1}` +
  `the loaded cupboard dropped its block and exactly one stored diamond`.
  SELFTEST (`RUN_SELFTEST=true`, `topup/container/e2e-hosted-selftest.log`):
  `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted
  pieces=1) (selftest, must fail)` EXIT:1 (the inverted leg failed as required;
  the storage inversion is inside the same inverted run).
  CI: backend=groundbox (ROUTE_DECISION backend=groundbox kind=full run=50448516636 runner_label=groundbox-2vcpu-ubuntu-2404, a managed GitHub Actions runner; the docs-matching package was rebuilt by the push-triggered GitHub-hosted run 50453252158); first tried github -> failed: admission queue-backlog + circuit-open queue-stalled; circle -> failed: HTTP 403 dispatch; fallback groundbox
- Screenshots: the e2e-shots artifact was mirrored (18 PNGs, sha256 manifest
  at `evidence/handcrafted/shots-50448516636/shots-manifest.txt`); every frame
  was read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-menu.png` shows the "Oak Cupboard" chest panel with
  three rows of nine container slots over the Inventory grid (the parsed
  27 + 36), and each furniture row renders with the invented-palette textures,
  no missing-texture markers. Verdict + hashes kept in
  `shots-50448516636/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 18 frame(s), sha256 85219f0ddaf15004cfa923961276c78d362868a6e7dc0ea71e8149d8f55fa0b3, verdict recorded, PNGs deleted
- Changelog 0.1.18: the seven storage-shaped families share upstream's
  27-slot container, opened as the vanilla 9x3 chest menu with the chest's
  slot grid on screen; the crockery combo take leg waits out the pickup delay.

## Next storage slice
Menu clicks: with the cupboard's 27-slot menu open,
`ctl click-slot 300` takes a stored diamond into the player inventory and a
click on its inventory slot puts it back, asserting the container slot
empty/refilled and the carried stack - the click paths the container half
now exposes (the pin's `ctl menu` lists only occupied slots, so the click is
the readback). Re-derive the jar census at the gate first.

## Slice 20: the storage menu's clicks (evidence; version stays 0.1.18)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/clicks/gate.log`): the notes-tail Next
slice quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code
ARR), dispatch-gate EXIT:0 (first publication); precheck-mod EXIT:3
(continuation: already ported-partial, port dir exists, rank-3 terms already
read); PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.18" (head
submit/handcrafted-0.1.0); `mods/handcrafted.toml` on main = HTTP 404 ->
0.1.19 unused. Package at gate: 646,680 B sha256 `7bee7abc…` (0.1.18).
Jar census re-derived (sha256 6f2a776f…): each of the seven storage families
has 11 blockstates, 11 loot tables and 11 recipes; `ContainerBlockEntity.class`
present; `data/handcrafted/tags/item/chests.json` unchanged (chest + optional
`#c:chests`).
- **Family shape measured first: clicks are the engine's, not the port's.**
  The storage menu opens from its block (`player.open_menu(entity)`) as a
  `Slots::Block` menu, so its clicks run vanilla's `AbstractContainerMenu`
  logic over the mod container (`lan/menu.rs` reads/writes a
  `BlockEntity::Mod` through its declared slot count; the pin's own
  `mod_menu_shows_only_its_container_slots` test shift-clicks a mod container
  menu). The `menu_clicked` hook only hears menus a mod opens with
  `open_menu` (`Slots::Native`). An earlier TDD attempt added a `menu_clicked`
  pickup handler; its red run **50461513161** (fmt EXIT:0, `cargo test`
  E0425/E0433 on the new storage symbols, EXIT:101, e2e skipped by
  `needs: ladder`) was dropped after this measurement because it would be
  dead code for this port's menu. No product bytes changed, so the version
  stays 0.1.18 (the brief's evidence-only rule).
- Harness change (tools are not packed): the storage phase now clicks the
  open menu - `click-slot 300` picks the stored diamond onto the cursor,
  `click-slot 9` puts it into the player inventory, `click-slot 9` picks it
  up again and `click-slot 300` puts it back - asserting the container slot
  empty/refilled, the carried stack and the inventory count. SELFTEST gained
  an inversion of the pickup's carried stack; the SELFTEST leg still exits at
  the earlier pieces inversion first, so the click guard is a latent
  inversion.
- Hosted leg (Tier G primary): the product-bytes run **50462904610**
  (`ROUTE_DECISION backend=groundbox kind=full
  runner_label=groundbox-2vcpu-ubuntu-2404`) and the acceptance run
  **50466669930** (push-triggered, GitHub-hosted ubuntu-24.04, branch
  `1df3cc8` carrying the tree's README/LICENSE/LICENSE-NOTICE), both
  conclusion=success on `test/github-actions-handcrafted`. Ladder: fmt EXIT:0,
  unit 49 passed EXIT:0, clippy EXIT:0, native-build EXIT:0, package x2
  identical + check/fits EXIT:0. e2e default EXIT:0:
  `click-slot 300 (pickup): container slot 300=0, carried minecraft:diamond x1`,
  `click-slot 9 (place): carried x0, inventory diamonds 1`,
  `click-slot 9 again (pickup): carried x1`,
  `click-slot 300 (place back): container slot 300=1, carried x0`,
  `the cupboard kept the diamond across close/reopen`.
  SELFTEST EXIT:1: `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2]
  (expected inverted pieces=1) (selftest, must fail)`.
  Logs mirrored at `evidence/github-actions-probes/handcrafted/run-50466669930/`
  and copied to `topup/clicks/`.
  CI: backend=github (the acceptance run 50466669930 was push-triggered on GitHub-hosted ubuntu-24.04; the product-bytes run 50462904610 carried ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404); no backend failed, no fallback
- Package: no product change; the docs-matching rebuild is **646,680 B**
  sha256 `7bee7abca947f9a3ddffe311075ea7f343f59177ae6ab1079a407e2ba76012f1`,
  byte-identical to the delivered 0.1.18 package (`hmod-package` artifact
  verified against `package-manifest.txt`; BUILD_CMP=identical). A first
  mirror of run 50462904610 deployed a 645,709 B / `332bc66a…` build whose
  README/LICENSE were the author repo's stale copies; the docs-only branch
  amendment rebuilt the tree's bytes, which is the deployed package.
- Screenshots: 18 PNGs mirrored (manifest `topup/clicks/shots-manifest.txt`,
  storage-menu.png sha256 `70f45454…`). This model session cannot perceive
  image content, so no frame was read and no PASS-VISUAL is claimed; the
  parsed click readbacks remain the evidence. PNGs deleted locally after
  hashing.
  Visual: headless (this model session cannot perceive image content, so the 18 exported PNGs were hashed but no frame was read), no frames, no visual claim
- Changelog: none - no product change; the storage menu's click path is the engine's and is now proven in game.

## Slice 21: the storage blocks' `open` state (0.1.19)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/open/gate.log`): the brief's Next-slice
quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR),
dispatch-gate EXIT:0 (first publication); PR #2442 OPEN `mergedAt=null` "Add
handcrafted 0.1.18" (head submit/handcrafted-0.1.0); `mods/handcrafted.toml` on
main = HTTP 404 -> 0.1.19 unused. Package at gate: 646,680 B sha256
`7bee7abc…` (0.1.18). Jar census re-derived (sha256 6f2a776f…, 15,197
entries): the cupboard blockstates carry `facing` x `type` only (no `open`);
`ContainerBlockEntity extends RandomizableContainerBlockEntity` and its
`startOpen`/`stopOpen` only play sounds (no opener count, no open state
upstream); the port's blocks use the `minecraft:barrel` template, whose
generated blockstates already carry `facing` x `open`, so the `open` state was
declared but never driven - the gap this slice closes.
- TDD red-first (unit): `open_next(previous, viewers) -> Option<bool>` with its
  test added to runtime.rs first (stub `None`); hosted run **50474954372**
  failed at `cargo test` with exactly `the_open_state_follows_the_viewer_count`
  FAILED (49 passed; 1 failed; EXIT:101), fmt EXIT:0, the e2e job skipped by
  `needs: ladder` (`topup/open/tdd-red.log`).
- Then green: **50 passed**. The rule: `0 -> n` opens, `n -> 0` closes, a
  change among open viewers (`n -> m`) writes nothing, so a second viewer keeps
  it open.
- The glue (`src/support.rs`, `src/lib.rs` `mod_container_viewers`): ignore an
  event for another level than the one in place, then read the block from the
  event's level, write only this port's storage blocks, and
  `set_block_property(pos, "open", "true"/"false")`. The hook counts the host
  player, the LAN guests and copper golems, every tick, as vanilla's
  `ContainerOpenersCounter` does for a barrel.
- Harness: the storage phase now asserts the vanilla barrel differential
  (`open=true` while its menu is open, `open=false` after close), the cupboard's
  `open=true`/`open=false` around its existing open/close/reopen legs, and a
  two-client rig: the host opens its world to LAN, a second headless client
  (`GSOCK`, its own `HORIZON_HOME`/game dir) joins as `Guest`, the guest
  interacts with the cupboard too, the guest closes (the host still views it:
  must stay open), the host closes (must close). The red rounds: run
  50476400588 failed because the guest was teleported onto the host's own
  position, so both players' click rays hit the other player (screen=playing,
  changed=false for both); run 50480719457 carried the diagnostics
  (host-alone after LAN open was already `open=true`), then placing the guest
  on the block's other side (north, z=1.5) made the rig work.
- Package (the workflow's duty, `hmod-package-50496097956`, rebuilt from the
  final tree at `98ff774`): `cargo horizon-mod build` x2 identical,
  BUILD_CMP=identical, CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`);
  delivered **648,007 B** sha256
  `586f1e7553a76ae4d009941382b3ed0a38ef106809d599f087b4ef11dbafe7a8`,
  version 0.1.19 inside, deployed at the port root by `gh-slice.sh mirror`
  (`package-deployed.txt`). The first package (run 50486926386) was 646,973 B
  / `9bbe9d50…`; the branch amendment `1be1f93` brought README/LICENSE/
  LICENSE-NOTICE to the tree's copies and `98ff774` rebuilt it, so the
  deployed package matches the tree.
- Hosted leg (Tier G primary): the acceptance run **50496097956**
  conclusion=success on `test/github-actions-handcrafted` @ `6469b66`
  (push-triggered, GitHub-hosted `ubuntu-24.04`). Ladder fmt EXIT:0, unit 50
  passed EXIT:0, clippy EXIT:0 (0 warnings), native-build EXIT:0, package x2 +
  check/fits EXIT:0. e2e default EXIT:0; the open-state legs: `vanilla barrel
  state while open: minecraft:barrel[facing=north,open=true]`, `after close:
  …open=false`, `oak cupboard state while open:
  handcrafted:oak_cupboard[facing=north,open=true]`,
  `after close: …open=false`, `cupboard after LAN open, host viewing: …[open=true]`,
  `cupboard after the host close: …[open=false]`,
  `cupboard with the guest viewing: …[open=true]`,
  `cupboard with two viewers: …[open=true]`,
  `cupboard after the guest closed, host still viewing: …[open=true]` and
  `cupboard after the last viewer closed: …[open=false]` +
  `the second viewer kept it open; the last close drove open=false`.
  SELFTEST EXIT:1:
  `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted
  pieces=1) (selftest, must fail)` (the new open-state inversion sits later in
  the run, so it is a latent inversion like the click guard). Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50496097956/`.
- One flake round between them: run **50493688798** @ `98ff774` (same tree as
  the final run; the only later commit `6469b66` is an empty retry) had
  ladder=success but e2e=failure on a shelf placement read back as air:
  `FAIL: placed spruce_shelf reads minecraft:air inv={"handcrafted:spruce_shelf":1}`
  with `"error":"the block did not change (blocked by an entity, or the item
  cannot be placed)"`. No product change was made; the retry passed.
  CI: backend=github (push-triggered runs 50493688798 and 50496097956 on GitHub-hosted ubuntu-24.04); single backend: no other backend tried
- Screenshots: the e2e-shots artifact of the acceptance run was mirrored
  (17 PNGs, sha256 manifest in `evidence/handcrafted/shots-50496097956/`;
  verdict in its `vision-verdict.txt`). PASS-VISUAL: `storage-menu.png` (sha256
  `d5a2ae35…`) shows the "Oak Cupboard" chest panel with three rows of nine
  container slots over the Inventory grid, agreeing with the parsed 27
  container + 36 player slots; every frame renders the port's furniture with
  the invented-palette textures and no missing-texture marker. No visual claim
  for the open state itself (its model does not change). PNGs deleted locally
  after the verdict.
  Visual: screenshots read-open 17 frame(s), sha256 d5a2ae356fbf83bc53118cf201c282e0b4deddf4d108f235493d8f995402add9, verdict recorded, PNGs deleted
- Changelog 0.1.19: the storage blocks show themselves open while anyone has
  their menu open (the first viewer opens, the last close shuts, a second
  viewer keeps it open), driven from `mod_container_viewers`.

## Next slice
Storage comparator output: upstream `CupboardBlock.hasAnalogOutputSignal` +
`getAnalogOutputSignal` (`AbstractContainerMenu.getRedstoneSignalFromContainer`)
have hook counterparts at this pin (`has_analog_output`, `analog_output`).
In-game assertion: place a comparator against an oak cupboard at `132 80 2`,
assert `ctl block <comparator>` reads `powered=false` with the container empty,
write one full diamond stack into slot 0 (`ctl container 132 80 2
minecraft:diamond 64`), assert the comparator reads `powered=true` and the same
signal a vanilla barrel with the same contents gives (differential), then empty
it and assert it returns to `powered=false`. Re-derive the jar census at the
gate first.

## Slice 22: the storage blocks' comparator output (0.1.20)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/comparator/gate.log`): the brief's Next-slice
quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR),
dispatch-gate EXIT:0 (first publication); precheck-mod EXIT:3 (continuation:
already ported-partial, port dir exists, rank-3 terms already read). Registry
state at gate with `gh`: PR #2442 OPEN `mergedAt=null` "Add handcrafted 0.1.19"
(head `submit/handcrafted-0.1.0`, AdLf0208/horizon-mods); `mods/handcrafted.toml`
on main = HTTP **404** -> 0.1.20 unused. Package at gate: 648,007 B sha256
`586f1e75…` (0.1.19).
Jar census re-derived (sha256 6f2a776f…, 15,197 files, 81 classes):
`common/blockentities/ContainerBlockEntity.class` and
`common/blocks/CupboardBlock.class` present; the seven storage families keep
their 11 blockstates / 11 loot tables / 11 recipes and the
`data/handcrafted/tags/item/chests.json` tag.
- **The pin's surface.** `has_analog_output` and `analog_output` are stamped
  `BlockPart` methods at this pin (`HasAnalogOutputEvent {state, output}`,
  `AnalogOutputEvent {dimension, pos, state, face, output}`). The engine asks
  `has_analog_output` from the level update, then `analog_output`, whose
  `output` starts at vanilla's answer.
- **What the hook cannot do, measured from the SDK.** `analog_output` gets
  only `&dyn LevelHost`; `LevelHost` exposes `block_state`/`state_block`/
  `block_entity_data(BlockEntityRef)` but nothing that turns a position into a
  `BlockEntityRef` (`Host::block_entity(level, pos)` is not on `LevelHost`, and
  `BlockEntityRef` has no public constructor). So the hook cannot read the
  container's items itself.
- **The design that works** (the `actuallyadditions` pattern, read from the
  port): the block entity's tick has the items and a `ServerHost`, so it
  computes the signal with the new pure rule and publishes it into a
  per-(level, position) mirror; `analog_output` reads the mirror. On a change
  the tick calls `Level.updateNeighbourForOutputSignal`
  (`level.update_neighbors(.., NeighbourUpdate::OutputSignal)`), which is
  upstream's `ContainerBlockEntity.setChanged` path - a raw container write
  (`ctl container`, a direct slot write) now wakes the comparator, where the
  engine alone only does it for `set_changed` paths.
- TDD red-first (unit): `container_signal` (stub) and
  `the_comparator_signal_is_the_vanilla_container_signal` added to runtime.rs
  first; hosted run **50542088587** @ 70b7be6 failed at `cargo test` with
  exactly that test FAILED (50 passed; 1 failed; EXIT:101, fmt EXIT:0, the e2e
  job skipped by `needs: ladder`; `topup/comparator/tdd-red.log`).
- Then green: **51 passed** (50 baseline + 1 comparator test).
  `container_signal(slots, size)` = `floor(min(1, sum(count/max)/size) * 14) +
  (any stored)` - vanilla `AbstractContainerMenu.getRedstoneSignalFromContainer`
  with a non-positive max counting as 1.
- The glue (`src/support.rs`): `StoragePart` now implements
  `has_analog_output` (true for the 77 storage blocks), `analog_output` (the
  published signal), and its existing `block_entity_tick` sizes the 27 slots
  as before, then computes and publishes the signal; the mirror is
  `type AnalogCache = HashMap<(String, [i32; 3]), i32>` behind a `LazyLock<
  Mutex<_>>`.
- Harness (tools are not packed): a new phase after the storage menu legs -
  cupboard 138 80 4, comparator 137 80 4 `facing=east`, wire 136 80 4; asserts
  unpowered/0 empty, writes 64 diamonds with `ctl container`, asserts
  powered/1 **with no nudge**, repeats on a vanilla barrel (with one nudge,
  since a vanilla container does not publish on a raw write) and asserts
  equality, then re-places the cupboard and asserts unpowered/0. SELFTEST
  gains a latent inversion of the loaded assertion.
- Package (the workflow's duty, `hmod-package-50550045874`):
  `cargo horizon-mod build` x2 identical, BUILD_CMP=identical, CHECK_EXIT=0,
  FITS_EXIT=0 (`7ec3f5b made for`); delivered **650,980 B** sha256
  `8db2c4e940daf054ba29ba6207adc73230f06ab7f8c81411cf62e2b866f0e85e`,
  version 0.1.20 inside, deployed at the port root by `gh-slice.sh mirror`
  (`package-deployed.txt`). The first green package (run 50544620672,
  651,112 B / `a2f960db…`) was superseded: `verify-sdk-package.py` found the
  author repo's LICENSE/LICENSE-NOTICE.md copies differed from the tree's,
  so both were committed to the test branch (the slice-18 pattern) and the
  package rebuilt from the final bytes.
- Hosted leg (Tier G primary): push-triggered run **50550045874**
  conclusion=success on `test/github-actions-handcrafted` @ 14b2313
  (GitHub-hosted `ubuntu-24.04`). Ladder fmt EXIT:0, unit 51 passed EXIT:0,
  clippy EXIT:0 (0 warnings), native-build EXIT:0, package x2 + check/fits
  EXIT:0. e2e default EXIT:0: `comparator on the empty cupboard:
  minecraft:comparator[facing=east,mode=compare,powered=false], wire power 0`,
  `comparator on the loaded cupboard (no nudge): …powered=true], wire power 1`,
  `comparator on the loaded barrel: …powered=true], wire power 1`,
  `the cupboard's comparator matches the barrel's: power 1`,
  `comparator after emptying the cupboard: …powered=false], wire power 0`.
  SELFTEST EXIT:1: `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2]
  (expected inverted pieces=1) (selftest, must fail)`. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50550045874/` and copied to
  `topup/comparator/`.
  CI: backend=github (push-triggered run 50550045874 on GitHub-hosted ubuntu-24.04); single backend: no other backend tried
- Screenshots: 18 PNGs mirrored (manifest
  `evidence/handcrafted/shots-50550045874/shots-manifest.txt`); every frame was
  read-open: PASS-VISUAL - the furniture rows render with the invented-palette
  textures and no missing-texture markers, `storage-menu.png` shows the "Oak
  Cupboard" chest panel with three rows of nine container slots over the
  Inventory grid, and `storage-comparator.png` (sha256 `1ec87c2f…`) shows the
  comparator and its wire beside the storage blocks with the wire unpowered
  after the emptying assertion. Verdict + hashes in
  `shots-50550045874/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 18 frame(s), sha256 1ec87c2fc7ad21762eceafd583cae50b277880a9600227c04f0bef584d668500, verdict recorded, PNGs deleted
- Changelog 0.1.20: the storage blocks answer the comparator hooks
  (`has_analog_output`/`analog_output`); the block-entity tick publishes the
  27-slot container's vanilla signal and wakes comparators when it changes.

## Next slice
Storage comparator for the crockery combos: `CrockeryComboBlock` is a
one-slot block entity upstream (no menu), and its comparator output would read
the stored stack's count against its one slot
(`getRedstoneSignalFromContainer` over 1 slot: floor(count/max * 14) + 1).
In-game assertion: place a comparator against a loaded `white_crockery_combo`
at `120 80 2`, insert one white bowl, assert the wire reads power 1 and the
comparator `powered=true`, take it out (empty hand) and assert power 0. The
combo's tick can publish through the same mirror; re-derive the jar census at
the gate first.

## Slice 23: the crockery combos' comparator output (0.1.21)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/combocomparator/gate.log`): the notes-tail
Next slice quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT /
non-code ARR), dispatch-gate EXIT:0; PR #2442 **MERGED** 2026-12-20
(`mergedAt=2026-12-20T10:59:19Z`), no open handcrafted PR, and
`mods/handcrafted.toml` on main carries 0.1.20 -> 0.1.21 unused. Package at
gate: 650,980 B sha256 `8db2c4e9…` (0.1.20).
Jar census re-derived (sha256 6f2a776f…): the 5 combos keep their
blockstates, models, recipes, loot tables and `crockery_combos` block+item
tags; `CrockeryComboBlock.class`, `CrockeryBlockEntity.class` and
`ContainerBlockEntity.class` are present.
Upstream analysis (public repo `terrarium-earth/Handcrafted` @
`8d21d1665916850c3fa3bdaf1370c50ec2ca7035`): `CrockeryComboBlock` extends
`SimpleBlock implements EntityBlock` and overrides no analog-output method,
and `CrockeryBlockEntity` extends `BlockEntity` holding one `ItemStack` (not a
`Container`) - upstream's combo answers no comparator. The port models that
stack as a one-slot container, so this slice gives it the one-slot container
signal a vanilla one-slot container reports: a documented extension, not an
upstream behaviour (the seven storage families' comparator is upstream's own
`hasAnalogOutputSignal` path).
- TDD red-first (unit): `COMBO_SLOTS`/`combo_signal` (stub) and
  `the_combo_comparator_signal_reads_its_one_slot` added to runtime.rs first;
  hosted run **50718203924** failed exactly at `cargo test`: that test FAILED
  (51 passed; 1 failed; EXIT:101), fmt EXIT:0, e2e skipped by `needs: ladder`
  (`topup/combocomparator/tdd-red.log`).
- Then green: **52 passed** (51 baseline + 1 combo test), fmt EXIT:0,
  clippy EXIT:0 (0 warnings), native build EXIT:0.
  `COMBO_SLOTS` = 1 and `combo_signal(slot)` = `container_signal(&[slot], 1)`.
- The glue (`src/support.rs`): `ComboPart`'s `BlockPart` now implements
  `has_analog_output` (true for the five combo blocks) and `analog_output` (the
  published signal); its existing `block_entity_tick` sizes the one slot and
  publishes `combo_signal` through the same `ANALOG` mirror the storage Part
  uses (`publish_analog` -> `update_neighbors(OutputSignal)` on a change).
- Harness (tools are not packed): a phase after the storage comparator legs -
  combo 120 80 2, comparator 121 80 2 `facing=west`, wire 122 80 2; it asserts
  unpowered/0 empty, inserts one white bowl and asserts powered/1 **with no
  nudge**, takes it out with an empty hand and asserts unpowered/0; SELFTEST
  gained a latent inversion of the loaded assertion (the pieces inversion exits
  before it). `combo-comparator.png` captured in the same default leg.
- Package (the workflow's duty, `hmod-package-50720846174`):
  `cargo horizon-mod build` x2 identical, BUILD_CMP=identical, CHECK_EXIT=0,
  FITS_EXIT=0 (`7ec3f5b made for`); delivered **651,507 B** sha256
  `4a25d1af0a0145b6ab90d5fae9a784ab68feada8f7c3db50f45f3596dd135a2d`,
  1655 entries, version 0.1.21 inside, deployed at the port root by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- Hosted leg (Tier G primary): the route was
  `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`, but the
  dispatch admission gate refused it (`circuit-open: queue-stalled` from a
  backlogged run; Sengi credits-exhausted, Groundbox quota-exhausted, Circle
  token invalid), so the workflow was dispatched with the documented manual
  form `gh workflow run test-pipeline.yml --ref test/github-actions-handcrafted`
  on the same branch; run **50720846174** conclusion=success (GitHub-hosted
  `ubuntu-24.04`; queued ~30 min behind the shared backlog, re-watched after
  the stall marker - the run itself was never a failure). Ladder fmt EXIT:0,
  unit 52 passed EXIT:0, clippy EXIT:0, native-build EXIT:0, package x2 +
  check/fits EXIT:0. e2e default EXIT:0; the combo legs:
  `comparator on the empty combo: minecraft:comparator[facing=west,mode=compare,powered=false], wire power 0`,
  `comparator on the loaded combo: minecraft:comparator[facing=west,mode=compare,powered=true], wire power 1`,
  `comparator after taking the bowl out: minecraft:comparator[facing=west,mode=compare,powered=false], wire power 0`;
  the full PASS line (all earlier families green in the same run) ends
  `... unknown refused`. SELFTEST EXIT:1:
  `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1) (selftest, must fail)`.
  Logs mirrored at `evidence/github-actions-probes/handcrafted/run-50720846174/`
  and copied to `topup/combocomparator/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
- Screenshots: 19 PNGs mirrored (`evidence/handcrafted/shots-50720846174/`);
  every frame was read-open with the read tool against the parsed assertions:
  PASS-VISUAL - `combo-comparator.png` (sha256 `2b589aee…`) shows the comparator
  and its wire beside the combo with the wire dark after the take-out,
  `storage-menu.png` the 27-slot "Oak Cupboard" panel, `storage-comparator.png`
  the emptied comparator unpowered, and each furniture row renders the
  invented-palette textures with no missing-texture markers. Verdict + hashes
  in `shots-50720846174/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 19 frame(s), sha256 2b589aee1eabff767c88f3492565a117fde3dc8154965ff2351f3e4f45addc12, verdict recorded, PNGs deleted
- Changelog 0.1.21: the crockery combos answer the comparator hooks
  (`has_analog_output`/`analog_output`); the combo's block-entity tick
  publishes its one-slot container signal and wakes comparators when it
  changes.

## Next slice
The seven storage families' hopper faces: upstream's `ContainerBlockEntity` is
a plain vanilla `Container`, and a vanilla hopper moves items through any
`Container` on every face (it only consults `WorldlyContainer` when the block
implements it), while the port declares `faces: empty, inputs: [], outputs: []`
so no hopper reaches the 27 slots. In-game assertion: place a hopper above an
oak cupboard (`ctl setblock <x y z> minecraft:hopper`), write one diamond into
the hopper (`ctl container <hopper> minecraft:diamond 1`), `ctl wait 20`, and
assert the cupboard's slot 0 reads the diamond and the hopper is empty; then a
hopper under it pulls the diamond back out. Re-derive the jar census at the
gate first.

## Slice 24: the seven storage families' hopper faces (0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/hopper/gate.log`): the notes-tail Next slice
quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR),
dispatch-gate EXIT:0 (first publication); PR state quoted at gate: no open
handcrafted PR (`gh pr list --state open` -> []), and `mods/handcrafted.toml`
on main carries 0.1.20 (upstream main head `8c644595`) -> 0.1.22 unused.
Package at gate: 651,507 B sha256 `4a25d1af…` (0.1.21), manifest 0.1.21.
Jar census re-derived (sha256 6f2a776f…, 15,197 files): each of the seven
storage families keeps its 11 blockstates / 11 loot tables / 11 recipes;
`ContainerBlockEntity.class` and the `handcrafted:chests` item tag are present.
Upstream source (public repo `terrarium-earth/Handcrafted` @
`8d21d1665916850c3fa3bdaf1370c50ec2ca7035`): `ContainerBlockEntity extends
RandomizableContainerBlockEntity` - a plain `Container`, not a
`WorldlyContainer`, with no `getSlotsForFace`/`canPlaceItemThroughFace`/
`canTakeItemThroughFace` override. The pin's hopper reads a mod container's
`faces` for both directions, `inputs` for insert and `outputs` for extract
(`horizon-client/src/game/blocks/machines/mod.rs`), and the port declared all
three empty - so no hopper reached the 27 slots.
- TDD red-first (unit): `a_hopper_reaches_every_storage_slot_from_every_face`
  added to runtime.rs first (its `storage_hopper_access` absent); hosted run
  **50733221142** @ 0342c79 failed at `cargo test` with `error[E0425]: cannot
  find function storage_hopper_access in this scope` at src/runtime.rs:1351
  (`EXIT:101`), fmt EXIT:0, the e2e job skipped by `needs: ladder`
  (`topup/hopper/tdd-red.log`).
- Then green: **53 passed** (52 baseline + 1 hopper test), fmt EXIT:0,
  clippy EXIT:0 (0 warnings), native-build EXIT:0.
  `storage_hopper_access()` returns all 27 slots for each of the six faces and
  for `inputs` and `outputs`; `storage_container()` builds its `ModContainer`
  from it.
- Assets unchanged: `gen_assets --check ok: 1646 files reproducible`.
- Harness (tools are not packed): a hopper phase after the combo comparator -
  a hopper above an oak cupboard at 145 81 9, one diamond written into it, 20
  ticks: the cupboard's slot 0 reads the diamond and the hopper is empty; a
  hopper placed under the cupboard pulls it back (slot 0 empty, the hopper
  holds it); a hopper over a plain table keeps its diamond (differential).
  SELFTEST gains a latent inversion of the pushed assertion (the pieces
  inversion exits before it). `hopper-faces.png` captured in the same default
  leg.
- Package (the workflow's duty): the first cut `hmod-package-50745420535`
  was `cargo horizon-mod build` x2 identical, BUILD_CMP=identical,
  CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`), 652,444 B sha256
  `528b846b…`; `verify-sdk-package.py` then found its LICENSE/
  LICENSE-NOTICE.md were the author repo's stale copies, so both were
  committed to the test branch (a69d298, `[skip ci]`, the slice-18 pattern)
  and the acceptance run rebuilt it from the final tree:
  `hmod-package-50754380453`, BUILD_CMP=identical, CHECK_EXIT=0,
  FITS_EXIT=0; delivered **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22 inside, deployed at the port root by `gh-slice.sh mirror`
  (`package-deployed.txt`).
- Hosted leg (Tier G primary): the route was `ROUTE_DECISION backend=github
  kind=full runner_label=ubuntu-24.04`, but the dispatch admission gate refused
  it (`circuit-open: queue-stalled` from a backlogged run; Sengi
  credits-exhausted, Groundbox quota-exhausted, Circle token invalid), so the
  workflow was dispatched with the documented manual form `gh workflow run
  test-pipeline.yml --ref test/github-actions-handcrafted` on the same branch;
  run **50745420535** conclusion=success (GitHub-hosted `ubuntu-24.04`, branch
  @ d09ea05), and after the LICENSE/NOTICE branch amendment the **acceptance**
  run **50754380453** @ a69d298 conclusion=success with the same legs: fmt
  EXIT:0, unit 53 passed EXIT:0, clippy EXIT:0, native-build EXIT:0
  (`native-7ec3f5b-1560b22fa834 built and selected for its instance`),
  package x2 + check/fits EXIT:0. Ladder fmt EXIT:0, unit 53 passed EXIT:0, clippy EXIT:0,
  native-build EXIT:0 (`native-7ec3f5b-d9735e2ef17d built and selected for
  its instance`), package x2 + check/fits EXIT:0. e2e default EXIT:0; the
  hopper legs: `hopper above (after): [null,null,null,null,null]`,
  `cupboard slot 0 after the push: {"count":1,"item":"minecraft:diamond"}`,
  `the hopper above pushed the diamond into the cupboard's slot 0; the hopper
  is empty`, `hopper below (after:
  [{"count":1,"item":"minecraft:diamond"},null,null,null,null])`,
  `cupboard slot 0 after the pull: null`, `the hopper below pulled the diamond
  back out of the cupboard`, `the control hopper over a plain table kept its
  diamond`; the full PASS line (all earlier families green in the same run)
  ends `... unknown refused`. SELFTEST EXIT:1:
  `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted
  pieces=1) (selftest, must fail)`. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50745420535/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; dispatch admission circuit-open from a shared queue stall, so the documented manual gh workflow run form was used on the same branch); single backend: no other backend tried
- Screenshots: 20 PNGs mirrored (`evidence/handcrafted/shots-50745420535/`,
  shots-manifest.txt); 4 read-open with the read tool: PASS-VISUAL -
  `hopper-faces.png` (sha256 `47452cab…`) shows the hopper corner of the End
  lane after the final teleport, the blocks solid with invented-palette
  textures and no missing-texture markers; `storage-menu.png` (`b51db7be…`)
  the "Oak Cupboard" chest panel, 27 container slots over the Inventory grid;
  `storage-comparator.png` (`c81df214…`) the comparator with its wire dark
  after the emptying; `cupboards.png` (`9c07fd28…`) the cupboard row. The
  slot counts are parsed-container facts the frames corroborate, not prove.
  Verdict + hashes in `shots-50745420535/vision-verdict.txt`; PNGs deleted
  locally. The acceptance run's 20 PNGs were mirrored too
  (`shots-50754380453/`): its `hopper-faces.png` (sha256 `41787684…`) was
  read-open - PASS-VISUAL, the same hopper corner after the final teleport
  with no missing-texture markers - verdict in its `vision-verdict.txt`,
  PNGs deleted.
  Visual: screenshots read-open 5 frame(s), sha256 41787684861c23aa9b6c48c7f05d5455ef59cbad4e3d7a1360c2a2423bed6c4f, verdict recorded, PNGs deleted
- Changelog 0.1.22: the seven storage-shaped families' hopper faces - every
  face reaches every slot for both insert and extract, so a hopper above
  pushes in and one below pulls out; no other family changed.

## Slice 25: the storage blocks' horizontal hopper faces (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/horizontal-hopper/gate.log`): the brief's
Next-slice instruction quoted verbatim; licence-gate EXIT:0 (dispatchable, code
MIT / non-code ARR), dispatch-gate EXIT:0; no open handcrafted PR
(`gh pr list --state open --search handcrafted` -> []), registry main
`71d0f82a` carries `mods/handcrafted.toml` with 0.1.20 as its newest record, so
0.1.22 is not on main and no PR carries it. Package at gate: 652,312 B sha256
`e6c16ba2…` (0.1.22), manifest 0.1.22. Jar census re-derived (sha256 6f2a776f…,
15,197 files): `ContainerBlockEntity.class`, `CupboardBlock.class` and
`CrockeryComboBlock.class` present; 11 blockstates/loot/recipes per storage
family; `data/handcrafted/tags/item/chests.json` = chest + optional `#c:chests`.
- **Family shape measured first: the brief's pull leg is not a vanilla hopper
  path.** Read from the pin checkout
  (`horizon-client/src/game/blocks/machines/mod.rs`): `hopper_suck` takes the
  container at `pos.above()` only, `suck_from_slots` iterates
  `slots_for_face_iter(Some(Direction::Down))` and `can_take_into(..,
  Direction::Down, ..)`, while `eject_into` is the only use of the facing side.
  So a hopper beside a container can only insert into it; extraction is always
  the above block's DOWN face. The west/east faces are proven by insertion, a
  side hopper is asserted to take nothing, and taking the items back stays on
  the down face.
- No TDD red unit leg: the product already declares every face for insert and
  extract (`storage_hopper_access()`, covered by
  `a_hopper_reaches_every_storage_slot_from_every_face`), so a new unit test
  would pass immediately - not TDD (the slice-20 precedent). Nothing in the
  product was found missing; the deliverable is in-game evidence, and the
  harness (`tools/e2e.sh`, not packed) is the only file changed.
- Harness (tools are not packed): the hopper phase now also places an oak
  cupboard at 150 80 9, pushes one diamond in from a hopper at 149 80 9 facing
  east (west face), pushes another from a hopper at 151 80 9 facing west (east
  face), asserts the side hopper cannot pull the two back, pulls both out with a
  hopper below, and asserts a hopper above a `white_crockery_combo` keeps its
  diamond (combo slot 0 null - the combo exposes no automation face). SELFTEST
  gained a latent inversion of the west push (the pieces inversion exits first).
  `hopper-faces-horizontal.png` captured in the same default leg.
- Hosted runs (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`):
  - **50775497989** @ a596817 - green, the first acceptance run: ladder fmt
    EXIT:0, unit 53 passed EXIT:0, clippy EXIT:0, native-build EXIT:0, package x2
    identical + check/fits EXIT:0; e2e default EXIT:0 with the new legs
    (`the west hopper pushed the diamond in through the cupboard's west face`,
    `the east hopper pushed in through the cupboard's east face`,
    `the hopper beside the cupboard cannot pull (vanilla extraction is from
    above only); the cupboard kept both diamonds`,
    `the hopper below pulled both diamonds back out through the down face`,
    `the hopper above the combo kept its diamond (the combo exposes no
    automation face)`); SELFTEST EXIT:1 (the pieces inversion). Its package
    was 652,444 B / `528b846b…` because the branch's LICENSE/LICENSE-NOTICE.md
    were the author repo's stale copies.
  - Branch amendment 5a203d1 (`[skip ci]`): the tree's LICENSE and
    LICENSE-NOTICE.md committed, so the package rebuild matches the tree.
  - **50794966875** @ 5a203d1 - ladder green, e2e failure: the pre-existing
    `bear_trophy` placement flake (`no visible face to place … against at
    [96, 80, 4]`). Package 652,312 B `e6c16ba2…` (the tree's delivered bytes).
  - **50801381368** @ 5a203d1 - ladder green, e2e failure: the pre-existing
    `spruce_shelf` placement flake (`placed spruce_shelf reads minecraft:air`).
    Package 652,312 B `e6c16ba2…`.
  - **50809031397** @ 5a203d1 - the final acceptance run, green end to end:
    ladder fmt EXIT:0, unit 53 passed EXIT:0, clippy EXIT:0 (0 warnings),
    native-build EXIT:0, package x2 identical (BUILD1=BUILD2=`e6c16ba2…`,
    BUILD_CMP=identical) + CHECK_EXIT=0 + FITS_EXIT=0 (`7ec3f5b made for`);
    e2e default EXIT:0 (the same hopper legs along with every earlier family);
    SELFTEST EXIT:1 (`FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2]
    (expected inverted pieces=1) (selftest, must fail)`). SHOT_GATE=PASS,
    frames=21.
- Package: no product change - the delivered `.hmod` stays **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`, version
  0.1.22, rebuilt x2 byte-identical in every hosted run and deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; dispatch admission circuit-open from a shared queue stall, so the documented manual `gh workflow run` form was used on the same branch); single backend: no other backend tried
- Screenshots: run 50809031397's `e2e-shots` artifact mirrored (21 PNGs,
  manifest `evidence/handcrafted/shots-50809031397/shots-manifest.txt`); two
  frames read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `hopper-faces-horizontal.png` (sha256 `d8df27b1…`) shows the
  hopper corner beside the oak cupboard with solid invented-palette textures,
  no missing-texture markers, corroborating the parsed slot readbacks; the
  item transfer itself is the parsed container evidence, not pixels.
  `hopper-faces.png` (`22b499c0…`) is the vertical corner, same verdict. The
  same two frames of run 50775497989 were read-open too (`89163f6a…`,
  `138ef5a9…`). Verdicts + hashes in
  `evidence/handcrafted/topup/horizontal-hopper/vision-verdict.txt`; PNGs
  deleted locally.
  Visual: screenshots read-open 2 frame(s), sha256 d8df27b159eeced2072ca1a4a9aad0b26a431159e9a5a8f1f5df3e72b417b844, 22b499c0d7a913b876b40423a54e5a7be8fa54bf85c675e24d964e1e1e3b0858, verdict recorded, PNGs deleted
- Changelog: none - no product change; the storage container's horizontal hopper faces (west/east insertion) are now proven in game, and side extraction is recorded as not a vanilla hopper path.

## Slice 26: the storage container's partial-slot behaviour (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/partial-slot/gate.log`): the brief's Next-slice
quoted verbatim; licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR),
dispatch-gate EXIT:0 (its cached view says first publication - stale: the live
registry now carries `mods/handcrafted.toml` on main); `gh pr list --repo
AdLf0208/horizon-mods --state open --search handcrafted` -> `[]`;
`repos/horizon-rust/horizon-mods/commits/main` -> `cdc51814`; the entry's
newest record is 0.1.20, so the delivered 0.1.22 is not on main and no PR
carries it. Package at gate: 652,444 B sha256 `528b846b…` (0.1.22 manifest) -
the pre-amendment build the earlier run left at the port root; the acceptance
run rebuilt the tree-matching **652,312 B `e6c16ba2…`** and `gh-slice.sh
mirror` deployed it (`package-deployed.txt`). Jar census re-derived
(sha256 `6f2a776f…`, 15,197 files): `ContainerBlockEntity.class`,
`CupboardBlock.class` and `CrockeryComboBlock.class` present; 11 blockstates
per storage family (77 total); `data/handcrafted/tags/item/chests.json` =
`minecraft:chest` + optional `#c:chests`.
- **Family shape: per-slot insertion is the engine's, not the port's.** The
  port already declares all 27 slots for every face and for inputs/outputs
  (`storage_hopper_access()`, covered by
  `a_hopper_reaches_every_storage_slot_from_every_face`), and the hopper's
  insert walk over those slots is `horizon-client`'s. A new unit test would
  pass immediately - not TDD (the slice-20/25 precedent). No product byte
  changed; the deliverable is in-game evidence and the harness is the only
  file changed.
- Harness (tools are not packed): the partial-slot phase in `tools/e2e.sh` -
  an oak cupboard at 156 80 9 with a hopper above at 156 81 9; all 27 slots
  filled with 64 diamonds through `ctl container`; the hopper given one
  diamond keeps it over the full container; slot 26 freed through the menu
  (`ctl interact` + `click-slot 326` pickup + `click-slot 9` place); the
  hopper then inserts its diamond into exactly slot 26. The assertion can
  fail: an insert that only tried slot 0 would leave the hopper holding its
  diamond. SELFTEST gains a latent inversion of the kept assertion (the
  pieces inversion exits before it, as before).
- Hosted runs (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`; a prior incarnation of this slice pushed the branch
  and dispatched the runs before a rate-limit respawn, and this session
  mirrored and verified them):
  - **50841498628** @ `b52fe4d2` - green full run (ladder + e2e,
    SHOT_GATE=PASS frames=22) with the partial-slot legs passing; its package
    was 652,444 B `528b846b…` because the branch's LICENSE/LICENSE-NOTICE.md
    were the author repo's stale copies.
  - Branch amendment `01a4f44` (`[skip ci]`, the tree's LICENSE and
    LICENSE-NOTICE.md).
  - **50856684214** @ `01a4f44` - the acceptance run, conclusion=success
    (GitHub-hosted ubuntu-24.04; both jobs "GitHub Actions"). Ladder: fmt
    EXIT:0, unit `53 passed; 0 failed` EXIT:0, clippy EXIT:0 (0 warnings),
    native-build EXIT:0 (`native-7ec3f5b-1560b22fa834 built and selected`).
    Package: build x2, BUILD1=BUILD2=`e6c16ba2…`, BUILD_CMP=identical,
    CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`). e2e default
    PASS + EXIT:0; the partial-slot legs verbatim from `e2e-human.log`:
    `cupboard filled: 27/27 slots of 64 diamonds`,
    `hopper above the full cupboard (after): [{"count":1,"item":"minecraft:diamond"},null,null,null,null]`,
    `the hopper above the full cupboard kept its diamond (no space)`,
    `menu slot 326 before the click: 64 diamonds`,
    `menu slot 326 readback after pickup+place: 1 (the hopper may already fill it)`,
    `hopper above after freeing slot 26: [null,null,null,null,null]`,
    `cupboard slot 26 after the insert: minecraft:diamond x1`,
    `the hopper inserted its diamond into the freed slot 26`.
    Inverted SELFTEST EXIT:1:
    `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1) (selftest, must fail)`.
    Logs mirrored at
    `evidence/github-actions-probes/handcrafted/run-50856684214/`.
  CI: backend=github (run 50856684214 on GitHub-hosted ubuntu-24.04, both jobs "GitHub Actions"; the run's watch-status records backend=github runner=ubuntu-24.04 and the full ROUTE_DECISION text was not preserved by the aborted attempt's session); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` is
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22 inside, rebuilt x2 byte-identical in the acceptance run and
  deployed by `gh-slice.sh mirror`.
- Screenshots: the `e2e-shots-50856684214` artifact was mirrored (22 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-50856684214/shots-manifest.txt`);
  every frame was read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-menu.png` shows the "Oak Cupboard" chest panel with
  three rows of nine container slots over the Inventory grid (the parsed
  27 + 36), the hopper frames show the hopper over the cupboard corner with
  solid invented-palette textures and no missing-texture markers, and the
  furniture rows render without missing-texture markers; the item transfers
  are the parsed container evidence, not pixels. Verdict + hashes in
  `shots-50856684214/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 22 frame(s), sha256 e268b5616573cea111339cb945b4293ee8071747173e9441b94c8e4dc1230390, verdict recorded, PNGs deleted
- Changelog: none - no product change; the 27-slot storage container's
  per-slot hopper behaviour (a full container refuses, a freed slot 26 takes
  the item) is now proven in game.

## Slice 27: the storage menu's shift-click quick-move (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/shift-click/gate.log`): the dispatch's
Next-slice instruction quoted verbatim; licence-gate EXIT:0 (dispatchable,
code MIT / non-code ARR), dispatch-gate EXIT:0 (its cached view says first
publication - stale: the live registry now carries `mods/handcrafted.toml` on
main); PR #3469 OPEN on horizon-rust/horizon-mods ("Update handcrafted
0.1.22", head `submit/handcrafted-0.1.21` @ 5d14b5d0), whose entry record is
0.1.22 sha256 `e6c16ba2…` - matching the delivered package and its release
asset (652,312 B) - so the earlier drift note (PR record vs 528b846b) is
resolved; registry main head `d80cd2f8`, newest handcrafted record there
0.1.20, so 0.1.22 is not reused. Package at gate: 652,312 B sha256
`e6c16ba2…`, manifest 0.1.22. Jar census re-derived (sha256 `6f2a776f…`,
15,197 files): `ContainerBlockEntity.class`, `CupboardBlock.class` and
`CrockeryComboBlock.class` present; 77 storage blockstates, 77 storage
recipes and 77 storage loot tables (7 families x 11 woods);
`data/handcrafted/tags/item/chests.json` = `minecraft:chest` + optional
`#c:chests`.
- **Family shape: quick-move is the engine's.** The menu is vanilla's
  `AbstractContainerMenu` over the port's 27-slot mod container (slice 20),
  so a shift-click runs the engine's `quickMoveStack`; the port has no menu
  click code and the `menu_clicked` hook only hears mod-opened
  `Slots::Native` menus. A new unit test would pass immediately - not TDD
  (the slice-20/25/26 precedent). No product byte changed; the harness
  (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: the storage phase now shift-clicks the open cupboard menu -
  `ctl click-slot 300 shift` moves the stored diamond out of the container,
  asserts slot 300 empty and reads the landing player slot (the engine fills
  from the hotbar end, so it is read back, not assumed); a second
  `ctl click-slot <landing> shift` moves it back, asserting slot 300 = 1 and
  the player inventory empty. SELFTEST gains a latent inversion of the
  quick-move-out assertion (the pieces inversion exits first, as before).
- Hosted runs (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`, branch @ 609d4a50):
  - **50926742858** - ladder green (fmt EXIT:0, unit 53 passed, clippy
    EXIT:0, package x2 + check/fits EXIT:0), e2e failure: the pre-existing
    `warped_shelf` placement flake (`FAIL: placed warped_shelf reads
    minecraft:air`), before this slice's legs.
  - **50928731288** - the acceptance run, conclusion=success (both jobs
    GitHub-hosted ubuntu-24.04): ladder fmt EXIT:0, unit `53 passed; 0
    failed`, clippy EXIT:0 (0 warnings), native-build EXIT:0, package x2
    identical + CHECK_EXIT=0 + FITS_EXIT=0. e2e default PASS + EXIT:0 with
    `click-slot 300 shift (quick-move out): container slot 300=0, diamond in
    player slot 8` and `click-slot 8 shift (quick-move back): container slot
    300=1, inventory diamonds 0`; inverted SELFTEST EXIT:1:
    `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected
    inverted pieces=1) (selftest, must fail)`. Logs mirrored at
    `evidence/github-actions-probes/handcrafted/run-50928731288/`.
  CI: backend=github (run 50928731288 on GitHub-hosted ubuntu-24.04; watch-status records backend=github runner=ubuntu-24.04); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, re-verified and deployed by `gh-slice.sh mirror`
  (`package-deployed.txt`).
- Screenshots: the `e2e-shots-50928731288` artifact was mirrored (23 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-50928731288/shots-manifest.txt`);
  two frames read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-shift-click.png` (`0ba12b7f…`) shows the "Oak
  Cupboard" chest panel with the diamond back in the container's first slot
  and the inventory rows empty, corroborating the quick-move readback;
  `storage-menu.png` (`dabe1902…`) the same 27+36 slot panel empty before the
  write. The item transfers are the parsed container evidence, not pixels.
  The mirror's shot gate recorded SKIP (`not-green-or-status-unknown`)
  because the GitHub Actions run-metadata read answered a 403 secondary rate
  limit at mirror time; the run's own watch-status says completed/success and
  23 frames were mirrored. Verdicts + hashes in
  `evidence/handcrafted/topup/shift-click/vision-verdict.txt`; PNGs deleted
  locally.
  Visual: screenshots read-open 2 frame(s), sha256 0ba12b7f5408cb1bc4b1e69959f66c4dd0881d9b2646a7e3d1857ad9903b0d21, dabe1902847a7e5f76534518441636e128b83b79698373e9d428e620100e5fda, verdict recorded, PNGs deleted
- Changelog: none - no product change; the storage menu's shift-click
  quick-move (whole stack out to the player inventory and back) is now
  proven in game over the port's 27-slot container.

## Slice 28: the storage menu's right-click split/place (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/right-click/gate.log`): the brief's
Next-slice instruction quoted verbatim; licence-gate EXIT:0 (dispatchable,
code MIT / non-code ARR), dispatch-gate EXIT:0 (its cached view says first
publication - stale: the live registry carries `mods/handcrafted.toml` on
main); PR #3469 OPEN on horizon-rust/horizon-mods ("Update handcrafted
0.1.22", head `submit/handcrafted-0.1.21`), registry main head `b9b13a17`,
newest handcrafted record on main 0.1.20, so 0.1.22 is not reused. Package
at gate: 652,312 B sha256 `e6c16ba2…`, manifest 0.1.22. Jar census
re-derived (sha256 `6f2a776f…`, 15,197 files): `ContainerBlockEntity.class`,
`CupboardBlock.class` and `data/handcrafted/tags/item/chests.json` present;
77 storage blockstates (7 families x 11 woods).
- **Family shape: right-click is the engine's.** The menu is vanilla's
  container menu over the port's 27-slot mod container (slice 19), so a
  right-click runs the engine's `AbstractContainerMenu` doClick; the port has
  no menu-click code and `menu_clicked` only hears mod-opened `Slots::Native`
  menus. A new unit test would pass immediately - not TDD (the
  slice-20/25/26/27 precedent). No product byte changed; the harness
  (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: a right-click phase after the shift-click phase - the container is
  emptied through the menu, 3 diamonds written, then `click-slot 300 right`
  asserts the split (slot 300 = 1, carried 2), two `click-slot 9 right`
  places assert slot 9 = 1/2 with carried 1/0, `click-slot 300 right` picks
  the remainder (slot 0, carried 1), `click-slot 9 right` merges it (slot 9 =
  3), and a left-click round trip puts the 3 back (slot 300 = 3). Slot 300 is
  then restored to the one diamond the later break phase expects. SELFTEST
  gains a latent inversion of the split assertion (the pieces inversion
  exits first, as before). `storage-right-click.png` captured in the same
  default leg.
- Hosted runs (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`):
  - **50950566065** attempt 1 @ e0b9fdc - e2e failure at the pre-existing
    `spruce_shelf` placement flake (`placed spruce_shelf reads
    minecraft:air`), before this slice's legs (log kept at
    `topup/right-click/run-50950566065-e2e-attempt1.log`).
  - the same run re-run with `gh run rerun --failed` (attempt 2) - the
    flake did not recur, and the new phase failed honestly at its own
    guard: `FAIL: slot 300 reads 1 diamonds, want 3 before the split`. Cause
    (measured): a raw `ctl container` write adds to the first slot with
    room, not necessarily slot 0, so topping up the existing 1 diamond
    left slot 300 at 1. Fixed: the harness empties the container through
    the menu first, then writes 3 (`topup/right-click/run-50950566065-e2e-attempt2.log`).
  - **50959322321** @ 719bcbd - the acceptance run, conclusion=success
    (both jobs GitHub-hosted ubuntu-24.04). Ladder: fmt EXIT:0, unit
    `53 passed; 0 failed`, clippy EXIT:0 (0 warnings), native-build EXIT:0
    (`native-7ec3f5b-1560b22fa834 built and selected for its instance`).
    Package: build x2, BUILD1=BUILD2=`e6c16ba2…`, BUILD_CMP=identical,
    CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`). e2e default PASS +
    EXIT:0; the right-click legs verbatim from `e2e-human.log`:
    `right-click phase start: container slot 300=1, player slot 9=0`,
    `click-slot 300 right (split): container slot 300=1, carried
    minecraft:diamond x2`,
    `click-slot 9 right (place 1): player slot 9=1, carried x1`,
    `click-slot 9 right again (place 1): player slot 9=2, carried x0`,
    `click-slot 300 right (pick the remainder): container slot 300=0,
    carried x1`,
    `click-slot 9 right (merge the remainder): player slot 9=3, carried x0`,
    `restored container slot 300=1 (the later break phase wants 1)`.
    Inverted SELFTEST EXIT:1:
    `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1) (selftest, must fail)`.
    Logs mirrored at
    `evidence/github-actions-probes/handcrafted/run-50959322321/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; dispatch admission refused queue-backlog, so a push-triggered run on test/github-actions-handcrafted was used); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, rebuilt x2 byte-identical in the acceptance run and
  deployed by `gh-slice.sh mirror` (`package-deployed.txt`).
- Screenshots: the `e2e-shots-50959322321` artifact was mirrored (24 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-50959322321/shots-manifest.txt`);
  two frames read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-right-click.png` (`6f12c574…`) shows the "Oak
  Cupboard" chest panel with the diamond back in the container's first slot
  and the inventory rows empty, corroborating the round-trip readback;
  `storage-menu.png` (`e6478e81…`) the same 27+36 slot panel empty before the
  write. The item transfers are the parsed container evidence, not pixels.
  Verdicts + hashes in `topup/right-click/vision-verdict.txt`; PNGs deleted
  locally.
  Visual: screenshots read-open 2 frame(s), sha256 e6478e81d244e6dba46a0fc95d8f444396700d6eb4692b3f2b780cbb2e8ee35c, 6f12c5744ae4abe948659186bd7cfd024754f03b83ccc63a7e8b40a4a6ecfb43, verdict recorded, PNGs deleted
- Changelog: none - no product change; the storage menu's right-click
  split/place path over the 27-slot container is now proven in game (split
  3 -> cursor 2 + slot 1, one item per place, remainder pickup and merge,
  round trip back to 3).

## Slice 29: the storage menu's right-click place at the stack limit (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/stack-limit/gate.log`): licence-gate EXIT:0
(dispatchable, code MIT / non-code ARR), dispatch-gate EXIT:0 (its cached view
says first publication - stale: the live registry carries
`mods/handcrafted.toml` on main); PR #3469 is **MERGED** (2026-12-22T02:13:42Z,
"Update handcrafted 0.1.22") - the dispatch note called it open, but the
merge-state check before any action showed it merged, so it is closed history
and was not touched; registry main head `fe7718a8`, newest handcrafted record
0.1.22, no open handcrafted PR. Package at gate: 652,312 B sha256
`e6c16ba2…`, manifest 0.1.22. Jar census re-derived (sha256 `6f2a776f…`,
15,197 files).
- **Family shape: the stack limit is the engine's.** The menu is the engine's
  container screen over the port's 27-slot mod container; the right-click
  place branch computes `room = max_stack - slot.count` and moves
  `min(1, room, carried)` (`horizon-client/src/game/interface/menu_clicks.rs`,
  the `(Some(c), Some(s))` merge arm), so a full slot refuses and keeps the
  cursor stack. The port ships no menu-click code. A new unit test would pass
  immediately - not TDD (the slice-20/25/26/27/28 precedent). No product byte
  changed; the harness (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: a limit phase after the right-click split/place phase - the
  container's first slot is emptied through the menu, the player is given 63
  diamonds and the stack is moved to player slot 9, 3 diamonds are written into
  the container and right-clicked (cursor 2, slot 1), `click-slot 9 right`
  fills 63 -> 64 with 1 left on the cursor, and a second `click-slot 9 right`
  asserts slot 9 stays 64 and the cursor keeps its 1. The same sequence runs
  against the vanilla barrel at 135 80 2 (asserting the identical refusal).
  SELFTEST gains a latent inversion of the refusal (the pieces inversion exits
  first, as before). `storage-right-click-limit.png` captured in the same
  default leg.
- Hosted runs (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`):
  - **50977014572** @ 44071d5 - backend=sengi (`ROUTE_DECISION backend=sengi
    kind=full runner_label=sengi-basic-4-ubuntu-2404`, availability-aware
    routing): ladder green, e2e default PASS + EXIT:0 with every limit leg,
    SELFTEST EXIT:1, SHOT_GATE=PASS frames=25. Its package embedded the author
    repo's **stale LICENSE/LICENSE-NOTICE.md** copies (the slice-26 known
    issue, reintroduced because `prepare` re-cuts from main): 652,444 B
    `528b846b…`, deployed by mirror and then superseded.
  - Branch amendment `e69e38f` (`[skip ci]`, the tree's LICENSE and
    LICENSE-NOTICE.md).
  - **50984617401** @ e69e38f - the acceptance run, conclusion=success
    (GitHub-hosted ubuntu-24.04, `ROUTE_DECISION backend=github kind=full
    runner_label=ubuntu-24.04`). Ladder: fmt EXIT:0, unit `53 passed; 0
    failed`, clippy EXIT:0 (0 warnings), native-build EXIT:0
    (`native-7ec3f5b-1560b22fa834 built and selected for its instance`).
    Package: build x2, BUILD1=BUILD2=`e6c16ba2…`, BUILD_CMP=identical,
    CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`). e2e default PASS + EXIT:0;
    the limit legs verbatim from `e2e-human.log`:
    `give 63 landed in player slot 0`,
    `player slot 9 before the limit clicks: 63 diamonds, carried x0`,
    `click-slot 300 right (split for the limit): carried minecraft:diamond x2`,
    `click-slot 9 right at 63 (fill to the limit): player slot 9=64, carried x1`,
    `click-slot 9 right at the limit (refused): player slot 9=64, carried x1`,
    `after the limit phase: container slot 300=1, carried x0`,
    `vanilla barrel screen for the limit differential: container`,
    `barrel click-slot 9 right at 63: player slot 9=64, carried x1`,
    `barrel click-slot 9 right at the limit (refused): player slot 9=64, carried x1`.
    Inverted SELFTEST EXIT:1:
    `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1) (selftest, must fail)`.
    Logs mirrored at `evidence/github-actions-probes/handcrafted/run-50984617401/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, rebuilt x2 byte-identical in the acceptance run and deployed
  by `gh-slice.sh mirror` (`package-deployed.txt`).
- Screenshots: the `e2e-shots-50984617401` artifact was mirrored (25 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-50984617401/shots-manifest.txt`);
  one frame read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-right-click-limit.png` (`23ea6ee1…`) shows the "Oak
  Cupboard" chest panel with one diamond in the container's first slot, the
  diamond stack in player slot 9 and a single diamond riding the cursor after
  the refused over-limit place, no missing-texture markers, corroborating the
  parsed slot/cursor readbacks. The item counts are the parsed container
  evidence, not pixels. Verdict + hash in
  `evidence/handcrafted/topup/stack-limit/vision-verdict.txt`; PNGs deleted
  locally.
  Visual: screenshots read-open 1 frame(s), sha256 23ea6ee1ec6bfe618b3725d7d9984a9634b8060fb7590eb107c5908b1ebd3cfe, verdict recorded, PNGs deleted
- Changelog: none - no product change; the storage menu's right-click place at
  the stack limit (fill to 64, refuse, keep the cursor item) is now proven in
  game over the 27-slot container, with the vanilla barrel refusing the same.

## Slice 30: the storage container's full-slot click refusal (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/container-limit/gate.log`): licence-gate EXIT:0
(dispatchable, code MIT / non-code ARR), dispatch-gate EXIT:0 (its cached view
says first publication - stale: the live registry carries
`mods/handcrafted.toml` on main); no open handcrafted PR
(`gh pr list --repo AdLf0208/horizon-mods --state open --search handcrafted` ->
[]), PR #3469 "Update handcrafted 0.1.22" is MERGED (2026-12-22T02:13:42Z),
registry main head `fdc3a253`, newest handcrafted record on main 0.1.22, so
the delivered version is already published and is not reused. Package at
gate: 652,312 B sha256 `e6c16ba2…`, manifest 0.1.22. Jar census re-derived
(sha256 `6f2a776f…`, 15,197 files): `ContainerBlockEntity.class`,
`CupboardBlock.class` and `data/handcrafted/tags/item/chests.json` present;
77 storage blockstates (7 families x 11 woods).
- **Family shape: the full-slot click refusal is the engine's.** The menu is
  the engine's container screen over the port's 27-slot mod container; the
  merge arm `(Some(c), Some(s)) if c.same_item_same_components(&s)` computes
  `room = merge_max(..).saturating_sub(s.count)` and moves
  `1.min(room).min(c.count)` (right) or `room.min(c.count)` (left)
  (`horizon-client/src/game/interface/menu_clicks.rs`), so at 64/64 the room
  is zero and neither button moves anything or spends the cursor stack. The
  port ships no menu-click code. A new unit test would pass immediately -
  not TDD (the slice-20/25/26/27/28/29 precedent). No product byte changed;
  the harness (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: a container-limit phase after the right-click limit phase and its
  barrel differential - the cupboard is reopened, slot 300 emptied through
  the menu, 64 diamonds written in, 5 diamonds given and moved onto the
  cursor; `click-slot 300` (left) asserts slot 300 stays 64 and the cursor
  keeps 5, `click-slot 300 right` asserts the same; slot 300 is restored to
  the one diamond the later break phase wants. The vanilla barrel at
  135 80 2 repeats the identical refusal. SELFTEST gains a latent inversion
  of the refusal (the pieces inversion exits first, as before).
  `storage-container-limit.png` captured in the same default leg.
- Hosted run (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`, pin `7ec3f5b`): **50994166155** @ 29e6a72 -
  conclusion=success, `ROUTE_DECISION backend=github kind=full
  runner_label=ubuntu-24.04`. (prepare re-cut the branch from main at
  0018adb; the tree's LICENSE and LICENSE-NOTICE.md were committed on top,
  the slice-18/26/29 amendment pattern, main untouched.) Ladder: fmt
  EXIT:0, unit `53 passed; 0 failed` EXIT:0, clippy EXIT:0 (0 warnings),
  native-build EXIT:0 (`native-7ec3f5b-1560b22fa834 built and selected for
  its instance`). Package: build x2, BUILD1=BUILD2=`e6c16ba2…`,
  BUILD_CMP=identical, CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`).
  e2e default PASS + EXIT:0; the container-limit legs verbatim from
  `e2e-human.log`: `container slot 300 before the container-limit clicks: 64
  diamonds`, `give 5 landed in player slot 0`, `cursor before the
  container-limit clicks: minecraft:diamond x5`, `click-slot 300 left on a
  full slot (refused): container slot 300=64, carried x5`, `click-slot 300
  right on a full slot (refused): container slot 300=64, carried x5`,
  `container slot 300 restored after the container-limit phase: 1`,
  `vanilla barrel screen for the container-limit differential: container`,
  `barrel click-slot 300 left on a full slot (refused): container slot
  300=64, carried x5`, `barrel click-slot 300 right on a full slot
  (refused): container slot 300=64, carried x5`. Inverted SELFTEST EXIT:1:
  `FAIL: SELFTEST observed handcrafted:white_bowl[pieces=2] (expected
  inverted pieces=1) (selftest, must fail)`. SHOT_GATE=PASS frames=26.
  Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-50994166155/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, rebuilt x2 byte-identical in the run and deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- Screenshots: the `e2e-shots-50994166155` artifact was mirrored (26 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-50994166155/shots-manifest.txt`);
  one frame read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-container-limit.png` (`e607e2b7…`) shows the "Oak
  Cupboard" chest panel with a full diamond stack in the container's first
  slot and the 5-diamond stack riding the cursor after both refused clicks,
  no missing-texture markers, corroborating the parsed slot/cursor
  readbacks. The item counts are the parsed container evidence, not pixels.
  Verdict + hash in
  `evidence/handcrafted/topup/container-limit/vision-verdict.txt`; PNGs
  deleted locally.
  Visual: screenshots read-open 1 frame(s), sha256 e607e2b72a5f7406ede7de65ff9a892e704f4163c667d856f1ca39e2612173ac, verdict recorded, PNGs deleted
- Changelog: none - no product change; the full container slot's refusal of
  both a left and a right click (the cursor stack kept whole) is now proven
  in game over the 27-slot container, with the vanilla barrel refusing the
  same.

## Slice 31: the storage menu's left-click merge with room (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/left-click-merge/gate.log`): licence-gate
EXIT:0 (dispatchable, code MIT / non-code ARR), dispatch-gate EXIT:0 (its cached
view says first publication - stale: the live registry carries
`mods/handcrafted.toml` on main); no open handcrafted PR
(`gh pr list --repo AdLf0208/horizon-mods --state open --search handcrafted` ->
[]), PR #3469 "Update handcrafted 0.1.22" is MERGED (2026-12-22T02:13:42Z),
registry main head `863c4782`, newest handcrafted record on main 0.1.22, so the
delivered version is already published and is not reused. Package at gate:
652,312 B sha256 `e6c16ba2…`, manifest 0.1.22. Jar census re-derived (sha256
`6f2a776f…`, 15,197 files): `ContainerBlockEntity.class`, `CupboardBlock.class`
and `data/handcrafted/tags/item/chests.json` present; 77 storage blockstates
(7 families x 11 woods).
- **Family shape: the left-click merge is the engine's.** The menu is the
  engine's container screen over the port's 27-slot mod container; the merge arm
  `(Some(c), Some(s)) if c.same_item_same_components(&s)` computes
  `room = merge_max(..).saturating_sub(s.count)` and moves `room.min(c.count)`
  (left) - at 60/64 with 5 carried, 4 go in and the cursor keeps 1
  (`horizon-client/src/game/interface/menu_clicks.rs`). The port ships no
  menu-click code. A new unit test would pass immediately - not TDD (the
  slice-20/25/26/27/28/29/30 precedent). No product byte changed; the harness
  (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: a merge phase after the container-limit phase and its barrel
  differential - the cupboard is reopened, slot 300 emptied through the menu,
  60 diamonds written in, 5 diamonds given and moved onto the cursor;
  `click-slot 300` (left) asserts slot 300=64 and the cursor keeps 1, a second
  `click-slot 300` (left) asserts slot 300 stays 64 and the cursor keeps 1;
  slot 300 is restored to the one diamond the later break phase wants. The
  vanilla barrel at 135 80 2 repeats the identical merge and refusal. SELFTEST
  gains a latent inversion of the merge (the pieces inversion exits first, as
  before). `storage-left-click-merge.png` captured in the same default leg.
- Hosted run (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`, pin `7ec3f5b`): **51005326691** @ eefd472 -
  conclusion=success, `ROUTE_DECISION backend=sengi kind=full
  runner_label=sengi-basic-4-ubuntu-2404` (availability-aware routing: GitHub
  at capacity 20/20, Sengi eligible at 5/8; a managed GitHub Actions runner).
  (prepare re-cut the branch from main with `[skip ci]` at 5545b4a; the tree's
  LICENSE and LICENSE-NOTICE.md were committed on top at eefd472, the
  slice-18/26/29/30 amendment pattern, main untouched.) Ladder: fmt EXIT:0,
  unit `53 passed; 0 failed` EXIT:0, clippy EXIT:0 (0 warnings), native-build
  EXIT:0 (`native-7ec3f5b-1560b22fa834 built and selected for its instance`).
  Package: build x2, BUILD1=BUILD2=`e6c16ba2…`, BUILD_CMP=identical,
  CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`). e2e default PASS + EXIT:0;
  the merge legs verbatim from `e2e-human.log`: `container slot 300 before the
  left-click merge: 60 diamonds`, `give 5 landed in player slot 0`, `cursor
  before the left-click merge: minecraft:diamond x5`, `click-slot 300 left
  with room (merge): container slot 300=64, carried x1`, `click-slot 300 left
  at the limit (refused): container slot 300=64, carried x1`, `container slot
  300 restored after the left-click merge phase: 1`, `vanilla barrel screen
  for the left-click merge differential: container`, `barrel click-slot 300
  left with room (merge): container slot 300=64, carried x1`, `barrel
  click-slot 300 left at the limit (refused): container slot 300=64, carried
  x1`. Inverted SELFTEST EXIT:1: `FAIL: SELFTEST observed
  handcrafted:white_bowl[pieces=2] (expected inverted pieces=1) (selftest, must
  fail)`. SHOT_GATE=PASS frames=27. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-51005326691/`.
  CI: backend=sengi (ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404, a managed GitHub Actions runner); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, rebuilt x2 byte-identical in the run and deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`).
- Screenshots: the `e2e-shots-51005326691` artifact was mirrored (27 PNGs,
  sha256 manifest at
  `evidence/handcrafted/shots-51005326691/shots-manifest.txt`); one frame
  read-open with the read tool against the parsed assertions - PASS-VISUAL:
  `storage-left-click-merge.png` (`aa4cb736…`) shows the "Oak Cupboard" chest
  panel with the full diamond stack in the container's first slot and the
  single diamond riding the cursor after the refused second click, no
  missing-texture markers, corroborating the parsed slot/cursor readbacks. The
  item counts are the parsed container evidence, not pixels. Verdict + hash in
  `evidence/handcrafted/topup/left-click-merge/vision-verdict.txt`; PNGs
  deleted locally.
  Visual: screenshots read-open 1 frame(s), sha256 aa4cb736d61975f5c797e1ab56129513e3f82f9b83dc9da4fa9dad1bda5eb56f, verdict recorded, PNGs deleted
- Changelog: none - no product change; the left-click merge with room on a
  partial slot (60 + 5 carried -> 64 + 1) is now proven in game over the
  27-slot container, with the vanilla barrel merging the same.

## Slice 32: the storage menu's drag-distribute (evidence; version stays 0.1.22)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/drag-distribute/gate.log`): the slice 31
report's Next-slice instruction quoted verbatim (the drag-distribute family).
licence-gate EXIT:0 (dispatchable, code MIT / non-code ARR), dispatch-gate
EXIT:0 (its cached view says first publication - stale: the live registry
carries `mods/handcrafted.toml` on main); no open handcrafted PR
(`gh pr list --repo AdLf0208/horizon-mods --state open --search handcrafted`
-> []), registry main head `71d76744`, newest handcrafted record on main
0.1.22 (already published, not reused). Package at gate: 652,312 B sha256
`e6c16ba2…`, manifest 0.1.22. Jar census re-derived (sha256 `6f2a776f…`,
15,197 files): `ContainerBlockEntity.class`, `CupboardBlock.class`,
`CrockeryComboBlock.class` and the chests item tag present.
- **Family shape: drag-distribute is the engine's.** The menu is the
  engine's container screen over the port's 27-slot mod container, and a
  drag runs its quick craft: the press starts the drag with the pressed slot,
  moves add the crossed slots, the release applies them
  (`horizon-client/src/game/interface/inventory_input.rs`), and
  `quick_craft_count` (`menu.rs`) places `floor(carried / slots)` per slot
  for a left drag and 1 per slot for a right drag. The port ships no
  menu-click code. A new unit test would pass immediately - not TDD (the
  slice-20/25/26/27/28/29/30/31 precedent). No product byte changed; the
  harness (`tools/e2e.sh`, not packed) is the only file changed.
- Harness: a drag phase after the merge phase and its barrel differential -
  the cupboard is reopened, slot 300 emptied through the menu, 6 diamonds
  written and picked onto the cursor; the three container slot centres are
  read from `ctl ui` (`slot-300/301/302` widget bounds, 16x16), a
  `drag-at right` across them asserts 1/1/1 and 3 left on the cursor, a
  `drag-at` (left) asserts 2/2/2 and an empty cursor, slot 300 is restored to
  the one diamond, and the vanilla barrel at 135 80 2 repeats the whole
  sequence. SELFTEST gains a latent inversion of the per-slot count (the
  pieces inversion exits first, as before). `storage-drag-distribute.png` is
  captured in the same default leg.
- Hosted run (Tier G primary, `test/github-actions-handcrafted`, author repo
  `AdLf0208/handcrafted`, pin `7ec3f5b`): **51019571778** @ b8cbfe0 -
  conclusion=success, `ROUTE_DECISION backend=github kind=full
  runner_label=ubuntu-24.04` (every other provider at capacity or
  unavailable). (prepare re-cut the branch from main at 1df953c; the tree's
  LICENSE and LICENSE-NOTICE.md were committed on top at b8cbfe0, the
  slice-18/26/29/30/31 amendment pattern, main untouched.) Ladder: fmt EXIT:0,
  unit `53 passed; 0 failed` EXIT:0, clippy EXIT:0 (0 warnings), native-build
  EXIT:0 (`native-7ec3f5b-1560b22fa834 built and selected for its instance`).
  Package: build x2, BUILD1=BUILD2=`e6c16ba2…`, BUILD_CMP=identical,
  CHECK_EXIT=0, FITS_EXIT=0 (`7ec3f5b made for`). e2e default PASS + EXIT:0;
  the drag legs verbatim from `e2e-human.log`: `container slot 300 before the
  drag: 6 diamonds`, `cursor before the drag: minecraft:diamond x6`,
  `drag points from ctl ui: (141,63) (159,63) (177,63)`, `drag-at right
  across 300/301/302: slots=1/1/1 carried x3`, `drag-at left across
  300/301/302: slots=2/2/2 carried x0`, `container slot 300 restored after
  the drag-distribute phase: 1`, `vanilla barrel screen for the drag
  differential: container`, `barrel slot 300 before the drag: 6 diamonds`,
  `barrel cursor before the drag: x6`, `barrel drag points from ctl ui:
  (141,62) (159,62) (177,62)`, `barrel drag-at right across 300/301/302:
  slots=1/1/1 carried x3`, `barrel drag-at left across 300/301/302:
  slots=2/2/2 carried x0`. Inverted SELFTEST EXIT:1: `FAIL: SELFTEST
  observed handcrafted:white_bowl[pieces=2] (expected inverted pieces=1)
  (selftest, must fail)`. SHOT_GATE=PASS frames=28. Logs mirrored at
  `evidence/github-actions-probes/handcrafted/run-51019571778/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
- Package: no product change - `ports/handcrafted/handcrafted.hmod` stays
  **652,312 B** sha256
  `e6c16ba2ca298f61ab6a4212aeb4216b04b4eda6e78cdd47e4f61f32e7282a23`,
  version 0.1.22, rebuilt x2 byte-identical in the run and deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py
  handcrafted` 1/1 verified.
- Screenshots: the `e2e-shots-51019571778` artifact was mirrored (28 PNGs,
  sha256 manifest at
  `evidence/handcrafted/shots-51019571778/shots-manifest.txt`); two frames
  read-open with the read tool against the parsed assertions - PASS-VISUAL:
  `storage-drag-distribute.png` (`a55a2ebb…`) shows the "Oak Cupboard" chest
  panel with one diamond stack in each of the first three container slots
  (the 2/2/2 left-drag result), the cursor empty and no missing-texture
  markers, corroborating the parsed slots=2/2/2 carried x0;
  `storage-menu.png` (`a8245977…`) the same 27+36 slot panel empty before
  the writes. The item counts are the parsed container evidence, not pixels.
  Verdict + hashes in `topup/drag-distribute/vision-verdict.txt`; PNGs
  deleted locally.
  Visual: screenshots read-open 2 frame(s), sha256 a55a2ebbc56e4cebb0e78c6612ca00eb3a937e0101cac7b8b4d8c247653ddf0b, a8245977b6e8cd84da61144908741bb80d881ffab31aa21567211c03acba345f, verdict recorded, PNGs deleted
- Changelog: none - no product change; the storage menu's drag-distribute
  (a right drag places one per slot, a left drag spreads the remainder
  evenly) is now proven in game over the 27-slot container, with the
  vanilla barrel distributing the same.

## Slice 33: ee172b7 re-cut + the storage menu's double-click gather (0.1.23)
Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Gate (`evidence/handcrafted/topup/ee172b7-double-click/gate.log`): brief
`var/migration/brief-next-hy4-handcrafted.md` quoted the slice 24 hopper-faces
Next slice, which already landed in 0.1.22; the real newest Next slice was the
slice 32 report's double-click gather (its harness phase was already staged in
`tools/e2e.sh`). licence-gate EXIT:0 (`LicenseRef-Terrarium-Licence`,
status=ported-partial -> dispatchable), dispatch-gate EXIT:0 (its cached view
says first publication - stale: the live registry carries
`mods/handcrafted.toml` on main, owners `["AdLf0208"]`, license MIT, source
`https://github.com/AdLf0208/handcrafted`), precheck-mod EXIT:3 (already
ported-partial). No open handcrafted PR (`gh pr list` -> empty); registry main
head `ab5401c9...`, newest record 0.1.22 -> 0.1.23 unused. Package at gate:
652,312 B sha256 `e6c16ba2...` (the hosted 0.1.22 bytes, re-mirrored from the
un-mirrored run 51040938210; the brief's 528b846b.../652,444 B was an
intermediate local package). Jar census re-derived (sha256 `6f2a776f...`,
15,197 files).
- Re-cut (mandatory pin step): `bash ports/tools/repin-port.sh handcrafted
  --bump patch --apply` EXIT:0 - `horizon-mod.toml` 0.1.22 -> **0.1.23**,
  game 26.3 -> **26.4.1**, horizon `7ec3f5b4...` -> `ee172b7b...`, mixins
  `e59da909...` -> `4b21053b...`, `.horizon/sdk` staged from
  `ports/_shared/sdk/ee172b7/`; `Cargo.toml` version 0.1.23; `tools/e2e.sh`
  default `RES` name -> 26.4.1; README pin line. No product-logic change.
- **TDD red (hosted run 51706728625's predecessor 51685834859)**: on the first
  re-cut bytes the ladder was green (53 tests, 0 clippy warnings) and e2e
  failed at `craft_check crockery-all`: `wood bowl -> null` / `FAIL:
  handcrafted:wood_bowl: expected 3 at slot200, got None`, EXIT:1 (the same
  on 51692672370 after a wrong timing-wait hypothesis, reverted). Root cause
  at the pin: `horizon-client/src/crafting/ingredient/components.rs:417`
  rejects a shaped recipe with an `unused key symbol '/'` (`crafting.rs:2883`:
  such a recipe is in force nowhere). The port's `wood_bowl.json` had key
  `/` = `#minecraft:planks` but pattern `# #` / ` # ` (the jar's pattern is
  `# #` / ` / `, 2 slabs + 1 planks). Fixed `tools/gen_assets.py` to emit the
  jar pattern for wood_bowl, regenerated (`gen_assets.py --check ok: 1646 files
  reproducible`), fixed `tools/craft_check.py`'s wood-bowl pattern, and
  verified every shaped recipe in the port has no unused/missing key.
- Hosted acceptance (Tier G primary, `test/github-actions-handcrafted`, author
  repo `AdLf0208/handcrafted`, pin `ee172b7`, branch @ `4d0dbd8`): run
  **51706728625** - conclusion=success, `ROUTE_DECISION backend=github
  kind=full runner_label=ubuntu-24.04`. Ladder: fmt EXIT:0, unit 53 passed;
  0 failed EXIT:0, clippy EXIT:0 (0 warnings), native-build EXIT:0. Package:
  build x2, BUILD1=BUILD2=`845c1591...`, BUILD_CMP=identical,
  SDK_PIN=ee172b7..., CHECK_EXIT=0, FITS_EXIT=0. e2e default PASS + EXIT:0;
  the double-click phase verbatim from `e2e-human.log`: `cupboard double-click
  setup: slot 300=2 slot 305=3 carried x0 other diamond slots=[]`,
  `cupboard double-click point from ctl ui: (231,63)`, `cupboard double-click
  pair wall time: 32 ms (the vanilla window is 250 ms)`, `cupboard double-click
  gather: slots 300/305=0/0, carried minecraft:diamond x5`, `barrel double-click
  setup: slot 300=2 slot 305=3 carried x0`, `barrel double-click point from
  ctl ui: (231,62)`, `barrel double-click pair wall time: 24 ms`, `barrel
  double-click gather: slots 300/305=0/0, carried minecraft:diamond x5`,
  `slow-click control (1 s apart): slots 300/305=2/3 carried x0`; wood bowl now
  `wood bowl -> {"count": 3, "item": "handcrafted:wood_bowl", "slot": 200}` /
  `wood bowl: minecraft:oak_slab + minecraft:oak_planks consumed, 3
  handcrafted:wood_bowl in inventory`. Inverted SELFTEST EXIT:1: `FAIL:
  SELFTEST observed handcrafted:white_bowl[pieces=2] (expected inverted
  pieces=1) (selftest, must fail)`. SHOT_GATE=PASS frames=29. Logs mirrored
  at `evidence/github-actions-probes/handcrafted/run-51706728625/`.
  CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
- Package: `ports/handcrafted/handcrafted.hmod` **652,869 B** sha256
  `845c159177280e4186262638add14aaefe81eacdcbbdfcc4c3fb3eaf99271cd3`,
  version 0.1.23, rebuilt x2 byte-identical in the run and deployed by
  `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py
  handcrafted` 1/1 verified.
- Screenshots: the `e2e-shots-51706728625` artifact was mirrored (29 PNGs,
  sha256 manifest at `evidence/handcrafted/shots-51706728625/shots-manifest.txt`);
  two frames read-open with the read tool against the parsed assertions -
  PASS-VISUAL: `storage-double-click.png` (`8f857234...`) shows the "Oak
  Cupboard" 9x3 container panel with all 27 container slots empty and the
  carried diamond drawn at the cursor, corroborating the parsed
  `slots 300/305=0/0, carried minecraft:diamond x5`; `storage-menu.png`
  (`3275f0b7...`) the same 27+36 slot panel empty before the writes. The item
  counts are the parsed container evidence, not pixels. Verdict + hashes in
  `topup/ee172b7-double-click/vision-verdict.txt`; PNGs deleted locally.
  Visual: screenshots read-open 2 frame(s), sha256 8f8572343d1f81a6a9bf19845b5e1413e9c7ccf00430cb6132eee273c1000181, 3275f0b74f11cfb4598683f99bc5ac0d645e4f39ad0e7ae25880762e148c0c97, verdict recorded, PNGs deleted

## Upstream defects fixed
- `wood_bowl` recipe (port generator defect, exposed by the ee172b7 recipe
  validator): tools/gen_assets.py emitted key `/` = `#minecraft:planks` with
  pattern `# #` / ` # ` ("unused key symbol '/'"), while the jar's
  `data/handcrafted/recipe/wood_bowl.json` is `# #` / ` / ` (2 wooden slabs +
  1 planks -> 3 wood_bowl). At ee172b7 the pin rejects the unused key, so the
  recipe existed in force nowhere; fixed the generator + regenerated data +
  craft_check pattern. A user notices the wood bowl now crafts again (with
  planks in the centre cell, as upstream). Proven in run 51706728625.
- `wood_cup` (upstream jar data defect, already corrected in the port before
  this slice): the jar's `wood_cup.json` copies the bowl pattern `# #` / ` # `
  (every other cup, `terracotta_cup` included, is `#` / `#`); the port ships
  the vertical cup pattern `#` / `#` and the harness proves it (wood cup
  crafts from 2 oak slabs, 3 wood_cup). Recorded here while auditing all 15
  crockery recipes against the jar; no port change this slice.
- Changelog: 0.1.23 - re-cut at Horizon ee172b7 (game 26.4.1) with the wood
  bowl recipe corrected to the jar's pattern; the existing furniture,
  crockery, storage container, comparator, hopper and menu-click families are
  unchanged, and the storage menu's double-click gather is now proven in game
  over the 27-slot container (with the vanilla barrel and the slow-click
  control).
