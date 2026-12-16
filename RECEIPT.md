# Receipt - handcrafted 0.1.13

The delivered package at the port root, built from this tree's bytes:

| field | value |
|---|---|
| file | `handcrafted.hmod` |
| version (inside `horizon-mod.toml`) | `0.1.13` |
| size | 411,966 bytes |
| sha256 | `6a0413c1843980ea386cbf857fbb893ddf1069539718766dca933751535eb0ce` |
| entries | 1121 |
| pins | Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`, mixins `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, api 0.2 |
| build | `cargo horizon-mod build` twice, `cmp`-identical; no packed `Cargo.lock` |
| check | `cargo horizon-mod check handcrafted.hmod` EXIT:0 (411966 bytes, SHA-256 6a0413c1…, unsigned) |
| fits | `cargo horizon-mod fits handcrafted.hmod --build 7ec3f5b46c2cd06bff377e8080bffef3e7edff19` -> `7ec3f5b made for` EXIT:0 |

## Verification on these bytes

Hosted run **49925149907** conclusion=success on
`test/github-actions-handcrafted` @ `135fc7b` (`AdLf0208/handcrafted`),
GitHub-routed leg (`ROUTE_DECISION backend=github kind=full`; CircleCI was
not tried):

- ladder: `cargo fmt --check` EXIT:0, unit tests `30 passed; 0 failed` EXIT:0,
  `cargo clippy -- -D warnings` EXIT:0, native build EXIT:0.
- e2e default: `PASS: 11/11 tables bound+placed+crafted, ... 11/11 cupboards
  bound+placed+crafted (3 cupboards, planks+chest consumed), 16/16 pots
  bound+placed+crafted (4 shaped bases, 12 upgrades), spruce differentials,
  wrong-material controls empty, unknown refused` + `EXIT:0`.
- inverted SELFTEST: `FAIL: SELFTEST observed slot200={'count': 3, 'item':
  'handcrafted:oak_cupboard', 'slot': 200} (expected inverted spruce_cupboard
  x3)` + `FAIL: SELFTEST observed slot200={'count': 3, 'item':
  'handcrafted:terracotta_medium_pot', 'slot': 200} (expected inverted
  blue_glazed_medium_pot x3)` + `EXIT:1`.
- CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried
- Visual: headless (this model session cannot perceive image content - the exported PNGs were returned by the read tool but no frame was read), no frames, no visual claim

The registry submission carrying this version is the orchestrator's publish
step; PR #2442 currently carries 0.1.12.
