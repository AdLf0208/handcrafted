#!/usr/bin/env bash
# Handcrafted slices 1-20 (tables, chairs, benches, dining benches, corner
# trims, pillar trims, desks, side tables, nightstands, shelves, drawers,
# counters, cupboards x11 woods; pots x4 materials x4 sizes; stone trims x12
# materials x corner+pillar; trophies x19 mob heads; crockery 15 pieces + 5
# combos with their display block entity, the pieces' 1..6 stacking
# state, and the seven storage-shaped families' shared 27-slot chest menu and
# its clicks - the diamond round trip container -> cursor -> inventory ->
# cursor -> container - its shift-click quick-move (a shift-click moves
# the stack to the player inventory and a shift-click on that slot moves it
# back), its right-click split/place (a right-click pickup splits the
# stack half-and-half and a right-click place puts one item per click) and
# its right-click place at the stack limit (a full slot refuses the click
# and the cursor keeps its item), its container-side stack-limit refusal (a
# full container slot refuses both a left and a right click and keeps the
# cursor stack), its left-click merge with room (60 in the slot + 5 carried
# tops it to 64 and keeps 1), its drag-distribute (a right drag across three
# slots places one in each from a 6 stack and keeps 3, a left drag spreads
# the remainder evenly), its double-click gather (a second click on the same
# slot inside the vanilla 250 ms window gathers every matching stack into the
# cursor), and
# its open state, kept open by a second viewer, its
# comparator output, the crockery combos' one-slot comparator output, and the
# storage container's hopper faces - a hopper pushes in from above and pulls
# out from below, pushes in through the west and east faces from the side, and
# a plain table's or the combo's hopper moves nothing - and its partial-slot
# behaviour (a full container refuses the hopper, a freed slot 26 takes it):
# craft every recipe in a
# real crafting table (exact output+consumed), place+readback every block,
# loot self-drop, tags, wrong-wood/wrong-material differentials,
# wrong-material controls, unknown-id refusal.
# SELFTEST=1 inverts the cupboard, pot, stone-trim, trophy, crockery,
# pieces and storage-container assertions (expects spruce_cupboard from oak
# planks+chest, blue_glazed_medium_pot from terracotta, granite_corner_trim
# from andesite, skeleton_trophy from the creeper ring, blue_bowl from white
# dye, pieces=1 after a stacking click, an empty cursor after the diamond
# pickup, a non-empty slot 300 after the shift-click quick-move, a split
# slot 300 after the right-click pickup, the stack limit refusing the
# right-click place, the full container slot refusing the clicks, the
# left-click merge stopping at the room, the drag-distribute per-slot count,
# the double-click gathered count)
# and must FAIL with EXIT:1 naming the observed slot200 (or the observed
# container/cursor).
# Screens: --offscreen shots after placement, read-opened by the agent.
set -uo pipefail
CLONE=/home/adlf/Desktop/all_the_mods_10_rust_rewrite
# Port root from this script's location (hosted checkouts are the port root;
# the campaign tree keeps it at ports/handcrafted/tools/e2e.sh).
PORT=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$PORT/horizon-mod.toml" ] || PORT=$CLONE/ports/handcrafted
eval "$(python3 $CLONE/ports/tools/shared-bin.sh env 2>/dev/null)" || true
CTL=${CTL:-$PORT/target/horizon-cargo/fast/horizon-ctl}
GAME=${GAME:-$PORT/target/horizon-cargo/fast/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1}}
SOCK=${SOCK:-/tmp/opencode/handcrafted-e2e.sock}
SELFTEST=${SELFTEST:-0}
SHOT_DIR=${SHOT_DIR:-/tmp/opencode/handcrafted-shots}
WOODS="acacia bamboo birch cherry crimson dark_oak jungle mangrove oak spruce warped"
POT_MATERIALS="terracotta white_glazed blue_glazed golden"
POT_SIZES="thin medium wide thick"
STONE_TRIMS="andesite blackstone bricks calcite deepslate diorite dripstone granite quartz red_sandstone sandstone stone"
TROPHIES="bear blaze creeper evoker fox goat phantom pillager pufferfish salmon silverfish skeleton_horse skeleton spider tropical_fish vindicator witch wither_skeleton wolf"
CROCKERY="terracotta_bowl terracotta_cup terracotta_plate white_bowl white_cup white_plate blue_bowl blue_cup blue_plate yellow_bowl yellow_cup yellow_plate wood_bowl wood_cup wood_plate"
COMBOS="terracotta_crockery_combo white_crockery_combo blue_crockery_combo yellow_crockery_combo wood_crockery_combo"
NATIVE=0
[ -x "$CTL" ] || { echo "missing ctl $CTL"; exit 1; }
[ -x "$GAME" ] || { echo "missing game $GAME"; exit 1; }
SCRATCH=$(mktemp -d /tmp/opencode/handcrafted-home.XXXXXX)
export HORIZON_HOME=$SCRATCH/game HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$(dirname "$SOCK")" "$SHOT_DIR"; rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
block_of() { ctl block "$1" "$2" "$3" | jq -r '.block // "?"'; }
cleanup() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "EXIT:$s"; }
trap cleanup EXIT
cd "$SCRATCH"
echo "== launch game, offscreen =="
# Dual mode: a launcher-built native GAME already carries this package
# (horizon-native-mods + native-mods.json listing handcrafted) — launch it
# directly, no --dev-mod. The unmodded shared pin game binds only content
# mods, so stage a content-only copy (same assets/data, manifest without
# [native]; the native half is empty Hooks, proven by horizon-mod check/build).
GAME_DIR=$(dirname "$GAME")
if [ -f "$GAME_DIR/native-mods.json" ] && grep -q '"handcrafted"' "$GAME_DIR/native-mods.json"; then
  NATIVE=1
  echo "native GAME carries handcrafted; launching without --dev-mod"
  "$CTL" --socket "$SOCK" launch --game "$GAME" --world HandcraftedE2E --seed 20261105 \
    --creative --offscreen --wait --game-dir "$SCRATCH/game" --resources "$RES" \
    || fail "launch failed"
else
  echo "unmodded GAME; staging content-only copy for --dev-mod"
  CONTENT_STAGE=$SCRATCH/content-stage
  mkdir -p "$CONTENT_STAGE"
  cp -r "$PORT/assets" "$PORT/data" "$CONTENT_STAGE/"
  cat > "$CONTENT_STAGE/horizon-mod.toml" <<'TOML'
id = "handcrafted"
name = "Handcrafted"
version = "0.1.16"
description = "Handcrafted furniture families (content-only staging of the native package for the fallback/shared-game leg)"
authors = ["terrarium-earth (upstream)"]
api = "0.2"
side = "both"
capabilities = ["registries"]
TOML
  "$CTL" --socket "$SOCK" launch --game "$GAME" --world HandcraftedE2E --seed 20261105 \
    --creative --offscreen --wait --game-dir "$SCRATCH/game" --resources "$RES" \
    --dev-mod "$CONTENT_STAGE" || fail "launch failed"
fi
ctl wait-ready 180 || fail "not ready"
end() { ctl command "execute in minecraft:the_end run $1" >/dev/null; }
end "tp @s 0.5 80 2.5"; ctl wait 20
end "fill -12 79 -12 20 79 12 minecraft:stone"; end "fill -12 80 -12 20 88 12 minecraft:air"
# Extra floor/air lane for the nightstand and shelf placement rows (x 12..22;
# the shelf TP cell is z=7.5, so the floor runs to z=8 - run 51038514829 lost the
# last shelf because the player fell off the z<=6 floor while placing).
end "fill 12 79 2 22 79 8 minecraft:stone"; end "fill 12 80 2 22 81 8 minecraft:air"
# Extra floor/air lane for the drawer placement row (x 24..34, z 2..6).
end "fill 24 79 2 34 79 6 minecraft:stone"; end "fill 24 80 2 34 88 6 minecraft:air"
# Extra floor/air lane for the counter placement row (x 24..34, z 8..12).
end "fill 24 79 8 34 79 12 minecraft:stone"; end "fill 24 80 8 34 88 12 minecraft:air"
# Extra floor/air lane for the cupboard bound+placement rows (x 36..46, z 0..6).
end "fill 36 79 0 46 79 6 minecraft:stone"; end "fill 36 80 0 46 88 6 minecraft:air"
# Extra floor/air lane for the pot bound+placement rows (x 48..63, z 0..12;
# z 7..12 is the walk-through lane that proves the pot collision is partial).
end "fill 48 79 0 63 79 12 minecraft:stone"; end "fill 48 80 0 63 88 12 minecraft:air"
# Extra floor/air lane for the stone-trim rows (x 64..88, z -2..6).
end "fill 64 79 -2 88 79 6 minecraft:stone"; end "fill 64 80 -2 88 88 6 minecraft:air"
# Extra floor/air lane for the trophy bound+placement rows (x 96..118, z -2..6).
end "fill 96 79 -2 118 79 6 minecraft:stone"; end "fill 96 80 -2 118 88 6 minecraft:air"
# Extra floor/air lane for the crockery rows (x 120..140, z -2..6).
end "fill 120 79 -2 140 79 6 minecraft:stone"; end "fill 120 80 -2 140 88 6 minecraft:air"
end "kill @e[type=minecraft:ender_dragon]"; end "kill @e[type=minecraft:end_crystal]"; end "difficulty peaceful"; ctl wait 5
ctl close >/dev/null 2>&1 || true; ctl wait 3

echo "== bound state: every table id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 0 "handcrafted:${w}_table" >/dev/null || fail "setblock ${w}_table"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 0)
  [ "$got" = "handcrafted:${w}_table" ] || fail "x=$i reads $got want handcrafted:${w}_table"
  i=$((i+1))
done
echo "11/11 table ids bound"

echo "== place each table item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_table" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_table" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 6.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 5 --item "handcrafted:${w}_table" 2>&1) || true; ctl wait 3
  echo "place ${w}: $reply" | cut -c1-300
  got=$(block_of "$i" 80 5)
  [ "$got" = "handcrafted:${w}_table" ] || fail "placed ${w}_table reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 tables placed via item and read back"

echo "== bound state: every chair id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 -2 "handcrafted:${w}_chair" >/dev/null || fail "setblock ${w}_chair"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 -2)
  [ "$got" = "handcrafted:${w}_chair" ] || fail "x=$i reads $got want handcrafted:${w}_chair"
  i=$((i+1))
done
echo "11/11 chair ids bound"

echo "== place each chair item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_chair" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_chair" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 8.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 7 --item "handcrafted:${w}_chair" 2>&1) || true; ctl wait 3
  echo "place ${w}_chair: $reply" | cut -c1-300
  got=$(block_of "$i" 80 7)
  [ "$got" = "handcrafted:${w}_chair" ] || fail "placed ${w}_chair reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 chairs placed via item and read back"

echo "== bound state: every bench id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 9 "handcrafted:${w}_bench" >/dev/null || fail "setblock ${w}_bench"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 9)
  [ "$got" = "handcrafted:${w}_bench" ] || fail "x=$i reads $got want handcrafted:${w}_bench"
  i=$((i+1))
done
echo "11/11 bench ids bound"

echo "== place each bench item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_bench" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_bench" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 -3.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 -5 --item "handcrafted:${w}_bench" 2>&1) || true; ctl wait 3
  echo "place ${w}_bench: $reply" | cut -c1-300
  got=$(block_of "$i" 80 -5)
  [ "$got" = "handcrafted:${w}_bench" ] || fail "placed ${w}_bench reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 benches placed via item and read back"

echo "== bound state: every dining bench id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 -9 "handcrafted:${w}_dining_bench" >/dev/null || fail "setblock ${w}_dining_bench"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 -9)
  [ "$got" = "handcrafted:${w}_dining_bench" ] || fail "x=$i reads $got want handcrafted:${w}_dining_bench"
  i=$((i+1))
done
echo "11/11 dining bench ids bound"

echo "== place each dining bench item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_dining_bench" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_dining_bench" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 11.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 10 --item "handcrafted:${w}_dining_bench" 2>&1) || true; ctl wait 3
  echo "place ${w}_dining_bench: $reply" | cut -c1-300
  got=$(block_of "$i" 80 10)
  [ "$got" = "handcrafted:${w}_dining_bench" ] || fail "placed ${w}_dining_bench reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 dining benches placed via item and read back"

echo "== bound state: every corner trim id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 -11 "handcrafted:${w}_corner_trim" >/dev/null || fail "setblock ${w}_corner_trim"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 -11)
  [ "$got" = "handcrafted:${w}_corner_trim" ] || fail "x=$i reads $got want handcrafted:${w}_corner_trim"
  i=$((i+1))
done
echo "11/11 corner trim ids bound"

echo "== place each corner trim item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_corner_trim" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_corner_trim" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 -6.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 -8 --item "handcrafted:${w}_corner_trim" 2>&1) || true; ctl wait 3
  echo "place ${w}_corner_trim: $reply" | cut -c1-300
  got=$(block_of "$i" 80 -8)
  [ "$got" = "handcrafted:${w}_corner_trim" ] || fail "placed ${w}_corner_trim reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 corner trims placed via item and read back"

echo "== bound state: every pillar trim id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 11 "handcrafted:${w}_pillar_trim" >/dev/null || fail "setblock ${w}_pillar_trim"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 11)
  [ "$got" = "handcrafted:${w}_pillar_trim" ] || fail "x=$i reads $got want handcrafted:${w}_pillar_trim"
  i=$((i+1))
done
echo "11/11 pillar trim ids bound"

echo "== place each pillar trim item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_pillar_trim" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_pillar_trim" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 -2.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 -4 --item "handcrafted:${w}_pillar_trim" 2>&1) || true; ctl wait 3
  echo "place ${w}_pillar_trim: $reply" | cut -c1-300
  got=$(block_of "$i" 80 -4)
  [ "$got" = "handcrafted:${w}_pillar_trim" ] || fail "placed ${w}_pillar_trim reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 pillar trims placed via item and read back"

echo "== bound state: every desk id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 6 "handcrafted:${w}_desk" >/dev/null || fail "setblock ${w}_desk"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 6)
  [ "$got" = "handcrafted:${w}_desk" ] || fail "x=$i reads $got want handcrafted:${w}_desk"
  i=$((i+1))
done
echo "11/11 desk ids bound"

echo "== place each desk item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_desk" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_desk" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 -5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 -7 --item "handcrafted:${w}_desk" 2>&1) || true; ctl wait 3
  echo "place ${w}_desk: $reply" | cut -c1-300
  got=$(block_of "$i" 80 -7)
  [ "$got" = "handcrafted:${w}_desk" ] || fail "placed ${w}_desk reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 desks placed via item and read back"

echo "== bound state: every side table id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 1 "handcrafted:${w}_side_table" >/dev/null || fail "setblock ${w}_side_table"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 1)
  [ "$got" = "handcrafted:${w}_side_table" ] || fail "x=$i reads $got want handcrafted:${w}_side_table"
  i=$((i+1))
done
echo "11/11 side table ids bound"

echo "== place each side table item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_side_table" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_side_table" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s ${i}.5 80 4.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$i" 80 3 --item "handcrafted:${w}_side_table" 2>&1) || true; ctl wait 3
  echo "place ${w}_side_table: $reply" | cut -c1-300
  got=$(block_of "$i" 80 3)
  [ "$got" = "handcrafted:${w}_side_table" ] || fail "placed ${w}_side_table reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 side tables placed via item and read back"

echo "== bound state: every nightstand id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$i" 80 -1 "handcrafted:${w}_nightstand" >/dev/null || fail "setblock ${w}_nightstand"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$i" 80 -1)
  [ "$got" = "handcrafted:${w}_nightstand" ] || fail "x=$i reads $got want handcrafted:${w}_nightstand"
  i=$((i+1))
done
echo "11/11 nightstand ids bound"

echo "== place each nightstand item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_nightstand" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_nightstand" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+12)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+12))" 80 4 --item "handcrafted:${w}_nightstand" 2>&1) || true; ctl wait 3
  echo "place ${w}_nightstand: $reply" | cut -c1-300
  got=$(block_of "$((i+12))" 80 4)
  [ "$got" = "handcrafted:${w}_nightstand" ] || fail "placed ${w}_nightstand reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 nightstands placed via item and read back"

echo "== bound state: every shelf id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$((i+12))" 80 2 "handcrafted:${w}_shelf" >/dev/null || fail "setblock ${w}_shelf"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$((i+12))" 80 2)
  [ "$got" = "handcrafted:${w}_shelf" ] || fail "x=$((i+12)) reads $got want handcrafted:${w}_shelf"
  i=$((i+1))
done
echo "11/11 shelf ids bound"

echo "== place each shelf item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_shelf" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_shelf" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+12)).5 80 7.5" >/dev/null; ctl wait 5
  on_floor=$(ctl state | jq -r '(.player.position[1] // 0) >= 79.9')
  [ "$on_floor" = true ] || fail "the player is off the floor lane before placing ${w}_shelf: $(ctl state | jq -c '.player.position')"
  reply=$(ctl place "$((i+12))" 80 6 --item "handcrafted:${w}_shelf" 2>&1) || true; ctl wait 3
  echo "place ${w}_shelf: $reply" | cut -c1-300
  got=$(block_of "$((i+12))" 80 6)
  [ "$got" = "handcrafted:${w}_shelf" ] || fail "placed ${w}_shelf reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 shelves placed via item and read back"

echo "== bound state: every drawer id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$((i+24))" 80 0 "handcrafted:${w}_drawer" >/dev/null || fail "setblock ${w}_drawer"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$((i+24))" 80 0)
  [ "$got" = "handcrafted:${w}_drawer" ] || fail "x=$((i+24)) reads $got want handcrafted:${w}_drawer"
  i=$((i+1))
done
echo "11/11 drawer ids bound"

echo "== place each drawer item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_drawer" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_drawer" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+24)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+24))" 80 4 --item "handcrafted:${w}_drawer" 2>&1) || true; ctl wait 3
  echo "place ${w}_drawer: $reply" | cut -c1-300
  got=$(block_of "$((i+24))" 80 4)
  [ "$got" = "handcrafted:${w}_drawer" ] || fail "placed ${w}_drawer reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 drawers placed via item and read back"

echo "== bound state: every counter id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$((i+24))" 80 8 "handcrafted:${w}_counter" >/dev/null || fail "setblock ${w}_counter"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$((i+24))" 80 8)
  [ "$got" = "handcrafted:${w}_counter" ] || fail "x=$((i+24)) reads $got want handcrafted:${w}_counter"
  i=$((i+1))
done
echo "11/11 counter ids bound"

echo "== place each counter item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_counter" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_counter" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+24)).5 80 11.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+24))" 80 10 --item "handcrafted:${w}_counter" 2>&1) || true; ctl wait 3
  echo "place ${w}_counter: $reply" | cut -c1-300
  got=$(block_of "$((i+24))" 80 10)
  [ "$got" = "handcrafted:${w}_counter" ] || fail "placed ${w}_counter reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 counters placed via item and read back"

echo "== bound state: every cupboard id setblocks and reads back =="
i=0
for w in $WOODS; do
  ctl setblock "$((i+36))" 80 0 "handcrafted:${w}_cupboard" >/dev/null || fail "setblock ${w}_cupboard"
  i=$((i+1))
done
ctl wait 10; i=0
for w in $WOODS; do
  got=$(block_of "$((i+36))" 80 0)
  [ "$got" = "handcrafted:${w}_cupboard" ] || fail "x=$((i+36)) reads $got want handcrafted:${w}_cupboard"
  i=$((i+1))
done
echo "11/11 cupboard ids bound"

echo "== place each cupboard item and read back =="
i=0
for w in $WOODS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${w}_cupboard" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${w}_cupboard" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+36)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+36))" 80 4 --item "handcrafted:${w}_cupboard" 2>&1) || true; ctl wait 3
  echo "place ${w}_cupboard: $reply" | cut -c1-300
  got=$(block_of "$((i+36))" 80 4)
  [ "$got" = "handcrafted:${w}_cupboard" ] || fail "placed ${w}_cupboard reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "11/11 cupboards placed via item and read back"

echo "== bound state: every pot id setblocks and reads back =="
i=0
for m in $POT_MATERIALS; do for s in $POT_SIZES; do
  ctl setblock "$((i+48))" 80 0 "handcrafted:${m}_${s}_pot" >/dev/null || fail "setblock ${m}_${s}_pot"
  i=$((i+1))
done; done
ctl wait 10; i=0
for m in $POT_MATERIALS; do for s in $POT_SIZES; do
  got=$(block_of "$((i+48))" 80 0)
  [ "$got" = "handcrafted:${m}_${s}_pot" ] || fail "x=$((i+48)) reads $got want handcrafted:${m}_${s}_pot"
  i=$((i+1))
done; done
echo "16/16 pot ids bound"

echo "== place each pot item and read back =="
i=0
for m in $POT_MATERIALS; do for s in $POT_SIZES; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${m}_${s}_pot" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${m}_${s}_pot" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+48)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+48))" 80 4 --item "handcrafted:${m}_${s}_pot" 2>&1) || true; ctl wait 3
  echo "place ${m}_${s}_pot: $reply" | cut -c1-300
  got=$(block_of "$((i+48))" 80 4)
  [ "$got" = "handcrafted:${m}_${s}_pot" ] || fail "placed ${m}_${s}_pot reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done; done
echo "16/16 pots placed via item and read back"

echo "== pot collision is the partial shape (walk-through, not a multi-block box) =="
ctl command "tp @s 50.5 80 8.5 270 0" >/dev/null; ctl wait 5
ctl key w down; ctl wait 20; ctl key w up; ctl wait 3
px=$(ctl state | jq -r '.player.position[0]')
awk -v x="$px" 'BEGIN{exit !(x > 52.0)}' \
  || fail "pot collision blocks walking at x=$px (want > 52.0): the pot's box is not partial"
echo "pot collision ok: walked to x=$px past the pot's cell (partial shape)"

echo "== bound state: every stone trim id setblocks and reads back =="
i=0
for m in $STONE_TRIMS; do for k in corner pillar; do
  ctl setblock "$((i+64))" 80 0 "handcrafted:${m}_${k}_trim" >/dev/null || fail "setblock ${m}_${k}_trim"
  i=$((i+1))
done; done
ctl wait 10; i=0
for m in $STONE_TRIMS; do for k in corner pillar; do
  got=$(block_of "$((i+64))" 80 0)
  [ "$got" = "handcrafted:${m}_${k}_trim" ] || fail "x=$((i+64)) reads $got want handcrafted:${m}_${k}_trim"
  i=$((i+1))
done; done
echo "24/24 stone trim ids bound"

echo "== place each stone trim item and read back =="
i=0
for m in $STONE_TRIMS; do for k in corner pillar; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${m}_${k}_trim" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${m}_${k}_trim" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+64)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+64))" 80 4 --item "handcrafted:${m}_${k}_trim" 2>&1) || true; ctl wait 3
  echo "place ${m}_${k}_trim: $reply" | cut -c1-300
  got=$(block_of "$((i+64))" 80 4)
  [ "$got" = "handcrafted:${m}_${k}_trim" ] || fail "placed ${m}_${k}_trim reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done; done
echo "24/24 stone trims placed via item and read back"

echo "== bound state: every trophy id setblocks and reads back =="
i=0
for t in $TROPHIES; do
  ctl setblock "$((i+96))" 80 0 "handcrafted:${t}_trophy" >/dev/null || fail "setblock ${t}_trophy"
  i=$((i+1))
done
ctl wait 10; i=0
for t in $TROPHIES; do
  got=$(block_of "$((i+96))" 80 0)
  [ "$got" = "handcrafted:${t}_trophy" ] || fail "x=$((i+96)) reads $got want handcrafted:${t}_trophy"
  i=$((i+1))
done
echo "19/19 trophy ids bound"

echo "== place each trophy item and read back =="
i=0
for t in $TROPHIES; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${t}_trophy" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${t}_trophy" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+96)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+96))" 80 4 --item "handcrafted:${t}_trophy" 2>&1) || true; ctl wait 3
  echo "place ${t}_trophy: $reply" | cut -c1-300
  got=$(block_of "$((i+96))" 80 4)
  [ "$got" = "handcrafted:${t}_trophy" ] || fail "placed ${t}_trophy reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "19/19 trophies placed via item and read back"

echo "== vanilla differential: a creeper head is not the creeper trophy =="
ctl setblock 96 80 2 "minecraft:creeper_head" >/dev/null
ctl wait 5
got=$(block_of 96 80 2)
[ "$got" = "minecraft:creeper_head" ] || fail "vanilla creeper head reads $got"
echo "vanilla creeper head reads minecraft:creeper_head while the trophy reads handcrafted:creeper_trophy"

echo "== bound state: every crockery id setblocks and reads back =="
i=0
for c in $CROCKERY $COMBOS; do
  ctl setblock "$((i+120))" 80 0 "handcrafted:${c}" >/dev/null || fail "setblock ${c}"
  i=$((i+1))
done
ctl wait 10; i=0
for c in $CROCKERY $COMBOS; do
  got=$(block_of "$((i+120))" 80 0)
  [ "$got" = "handcrafted:${c}" ] || fail "x=$((i+120)) reads $got want handcrafted:${c}"
  i=$((i+1))
done
echo "20/20 crockery ids bound"

echo "== place each crockery item and read back =="
i=0
for c in $CROCKERY $COMBOS; do
  ctl command "clear @s" >/dev/null; ctl give "handcrafted:${c}" 1 >/dev/null; ctl wait 5
  ctl select "handcrafted:${c}" >/dev/null 2>&1 || true; ctl wait 3
  ctl command "tp @s $((i+120)).5 80 5.5" >/dev/null; ctl wait 5
  reply=$(ctl place "$((i+120))" 80 4 --item "handcrafted:${c}" 2>&1) || true; ctl wait 3
  echo "place ${c}: $reply" | cut -c1-300
  got=$(block_of "$((i+120))" 80 4)
  [ "$got" = "handcrafted:${c}" ] || fail "placed ${c} reads $got inv=$(ctl inventory | jq -c '.counts,.selected // empty')"
  i=$((i+1))
done
echo "20/20 crockery placed via item and read back"

if [ "$NATIVE" = 1 ]; then
  echo "== crockery combo block entity: insert, read-back, keep, take ==="
  ctl command "gamemode creative @s" >/dev/null
  ctl command "setblock 120 80 2 minecraft:air" >/dev/null
  ctl setblock 120 80 2 handcrafted:white_crockery_combo >/dev/null; ctl wait 5
  ctl command "tp @s 120.5 80 1.5" >/dev/null; ctl wait 5
  combo_item() { ctl container 120 80 2 | jq -r '.slots[0].item // "empty"'; }
  ctl command "clear @s" >/dev/null; ctl give handcrafted:white_bowl 1 >/dev/null
  ctl select handcrafted:white_bowl >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact white_bowl on empty combo: $(echo "$reply" | cut -c1-240)"
  stored=$(combo_item)
  [ "$stored" = "handcrafted:white_bowl" ] || fail "combo slot reads '$stored' after inserting white_bowl"
  echo "combo slot readback after insert: $stored"
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl give handcrafted:blue_cup 1 >/dev/null
  ctl select handcrafted:blue_cup >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact blue_cup on loaded combo: $(echo "$reply" | cut -c1-240)"
  stored=$(combo_item)
  [ "$stored" = "handcrafted:white_bowl" ] || fail "combo slot reads '$stored' after a second insert (want the first item kept)"
  inv=$(ctl inventory)
  [ "$(echo "$inv" | jq -r '.counts["handcrafted:blue_cup"] // 0')" = 1 ] \
    || fail "the second item was consumed: $(echo "$inv" | jq -c '.counts')"
  echo "combo kept the first item; the second stayed in the hand"
  ctl command "clear @s" >/dev/null; ctl wait 3
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact empty hand on loaded combo: $(echo "$reply" | cut -c1-240)"
  stored=$(combo_item)
  [ "$stored" = "empty" ] || fail "combo slot reads '$stored' after the empty-hand take"
  # The returned item spawns with the vanilla 10-tick pickup delay: let it
  # expire before walking over it, then give the pickup walk time to finish.
  ctl wait 15
  ctl collect >/dev/null 2>&1 || true; ctl wait 15
  inv=$(ctl inventory)
  [ "$(echo "$inv" | jq -r '.counts["handcrafted:white_bowl"] // 0')" = 1 ] \
    || fail "the taken item never reached the inventory: $(echo "$inv" | jq -c '.counts')"
  echo "combo take: slot empty and white_bowl back in the inventory"

  echo "== breaking a loaded combo drops the block and its stored item =="
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl give handcrafted:terracotta_plate 1 >/dev/null
  ctl select handcrafted:terracotta_plate >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact terracotta_plate on empty combo: $(echo "$reply" | cut -c1-240)"
  stored=$(combo_item)
  [ "$stored" = "handcrafted:terracotta_plate" ] || fail "combo slot reads '$stored' before the break"
  ctl command "gamemode survival @s" >/dev/null
  ctl command "clear @s" >/dev/null
  ctl give minecraft:diamond_pickaxe 1 >/dev/null
  ctl select minecraft:diamond_pickaxe >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl break 120 80 2 --timeout 60 2>&1) || fail "break loaded combo: $reply"
  echo "break loaded combo: $(echo "$reply" | cut -c1-800)"
  got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
  case "$got" in
    *handcrafted:white_crockery_combo*) ;;
    *) fail "loaded combo did not drop its block: drops '$got'" ;;
  esac
  ctl collect >/dev/null 2>&1 || true; ctl wait 10
  inv=$(ctl inventory)
  plate=$(echo "$inv" | jq -r '.counts["handcrafted:terracotta_plate"] // 0')
  [ "$plate" = 1 ] || fail "loaded combo handed back $plate terracotta_plate, want exactly 1 (inventory $(echo "$inv" | jq -c '.counts'))"
  echo "loaded combo dropped its block and exactly one stored item"
  ctl command "gamemode creative @s" >/dev/null

  echo "== crockery pieces stack 1..6 by a click and drop their count =="
  ctl command "gamemode survival @s" >/dev/null
  ctl command "clear @s" >/dev/null
  ctl give handcrafted:white_bowl 7 >/dev/null
  ctl select handcrafted:white_bowl >/dev/null 2>&1 || true
  ctl command "setblock 124 80 2 minecraft:air" >/dev/null
  ctl command "tp @s 124.5 80 3.5" >/dev/null; ctl wait 5
  reply=$(ctl place 124 80 2 --item handcrafted:white_bowl 2>&1) || fail "place first white_bowl: $reply"
  echo "place first white_bowl: $(echo "$reply" | cut -c1-240)"
  piece_state() { ctl block 124 80 2 | jq -r '.state // "?"'; }
  got=$(piece_state)
  case "$got" in *"pieces=1"*) ;; *) fail "first white_bowl state '$got' want pieces=1" ;; esac
  merges=0
  for n in 2 3 4 5 6; do
    reply=$(ctl interact 124 80 2 2>&1) || true
    ctl wait 2
    got=$(piece_state)
    echo "interact $n: $(echo "$reply" | cut -c1-200) -> $got"
    if [ "$SELFTEST" = 1 ] && [ "$n" = 2 ]; then
      case "$got" in
        *"pieces=2"*) fail "SELFTEST observed $got (expected inverted pieces=1) (selftest, must fail)" ;;
        *) fail "SELFTEST no stack observed ($got) (selftest, must fail)" ;;
      esac
    fi
    case "$got" in *"pieces=$n"*) ;; *) fail "merge $n: state '$got' want pieces=$n" ;; esac
    merges=$((merges+1))
  done
  echo "$((merges+1)) pieces stacked by clicks (pieces=1..6)"
  # A seventh click cannot merge: upstream canBeReplaced is false at six.
  reply=$(ctl interact 124 80 2 2>&1) || true
  ctl wait 2
  got=$(piece_state)
  echo "interact 7: $(echo "$reply" | cut -c1-200) -> $got"
  case "$got" in *"pieces=6"*) ;; *) fail "seventh click changed the stack: '$got'" ;; esac
  echo "seventh click left the stack at pieces=6"
  # The refused seventh click places beside (upstream canBeReplaced is false
  # at six): clear the cell above so the break aims at the stack itself.
  ctl command "setblock 124 81 2 minecraft:air" >/dev/null; ctl wait 2
  # Differential: a white bowl does not stack onto a blue one.
  ctl command "setblock 125 80 2 minecraft:air" >/dev/null
  ctl command "setblock 125 80 2 handcrafted:blue_bowl" >/dev/null; ctl wait 3
  ctl give handcrafted:white_bowl 1 >/dev/null
  ctl select handcrafted:white_bowl >/dev/null 2>&1 || true; ctl wait 3
  reply=$(ctl interact 125 80 2 2>&1) || true
  ctl wait 2
  got=$(ctl block 125 80 2 | jq -r '.state // "?"')
  echo "white bowl on blue bowl: $(echo "$reply" | cut -c1-200) -> $got"
  case "$got" in *"pieces=1"*) ;; *) fail "white bowl stacked onto a blue one: '$got'" ;; esac
  # Breaking the six-stack drops six pieces (jar loot: set_count by pieces).
  ctl command "clear @s" >/dev/null
  ctl give minecraft:iron_axe 1 >/dev/null
  ctl select minecraft:iron_axe >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl break 124 80 2 --timeout 60 2>&1) || fail "break six-stack: $reply"
  echo "break six-stack: $(echo "$reply" | cut -c1-500)"
  dropped=$(echo "$reply" | jq -r '.drops["handcrafted:white_bowl"] // 0' 2>/dev/null)
  [ "$dropped" = 6 ] || fail "six-stack dropped $dropped white_bowl, want 6"
  echo "six-stack dropped 6 white_bowl"
  ctl command "gamemode creative @s" >/dev/null

  echo "== storage container: an oak cupboard opens a 27-slot chest menu =="
  ctl command "gamemode creative @s" >/dev/null
  ctl command "setblock 132 80 2 minecraft:air" >/dev/null
  ctl setblock 132 80 2 handcrafted:oak_cupboard >/dev/null; ctl wait 5
  ctl command "tp @s 132.5 80 3.5" >/dev/null; ctl wait 5
  ctl command "clear @s" >/dev/null; ctl wait 2
  echo "cupboard container before open: $(ctl container 132 80 2 2>&1 | cut -c1-300)"
  slots_before=$(ctl container 132 80 2 2>&1)
  [ "$(echo "$slots_before" | jq '.slots | length' 2>/dev/null)" = 27 ] || fail "the cupboard has no 27 slots before opening: $slots_before"
  # Differential: a vanilla barrel opens the same 27-slot menu in this harness,
  # and its own `open` property follows its viewers - the state readback below
  # is therefore a working assertion, not an untested one.
  ctl setblock 135 80 2 minecraft:barrel >/dev/null; ctl wait 5
  reply=$(ctl interact 135 80 2 2>&1) || true
  echo "interact vanilla barrel: $(echo "$reply" | cut -c1-240)"
  barrel_screen=$(ctl state | jq -r '.screen // ""')
  echo "vanilla barrel screen: $barrel_screen"
  [ "$barrel_screen" = "container" ] || fail "a vanilla barrel opened no menu (screen=$barrel_screen): the harness menu path is broken"
  barrel_state=$(ctl block 135 80 2 | jq -r '.state // "?"')
  echo "vanilla barrel state while open: $barrel_state"
  case "$barrel_state" in *open=true*) ;; *) fail "the vanilla barrel does not report open=true while its menu is open: '$barrel_state'" ;; esac
  ctl close >/dev/null 2>&1 || true; ctl wait 5
  barrel_state=$(ctl block 135 80 2 | jq -r '.state // "?"')
  echo "vanilla barrel state after close: $barrel_state"
  case "$barrel_state" in *open=false*) ;; *) fail "the vanilla barrel still reports open after close: '$barrel_state'" ;; esac
  reply=$(ctl interact 132 80 2 2>&1) || true
  echo "interact oak_cupboard: $(echo "$reply" | cut -c1-240)"
  ctl wait 3
  cupboard_state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "oak cupboard state while open: $cupboard_state"
  case "$cupboard_state" in *open=true*) ;; *) fail "the cupboard does not report open=true while its menu is open: '$cupboard_state'" ;; esac
  # `ctl screen` (not `ctl state`) carries the open menu's slot list and
  # container key; `ctl state` only carries the screen label.
  screen_json=$(ctl screen)
  screen=$(echo "$screen_json" | jq -r '.screen // ""')
  container_pos=$(echo "$screen_json" | jq -c '.container // null')
  echo "cupboard screen: $screen, container: $container_pos"
  echo "game log (handcrafted/container/menu lines):"
  ctl logs --lines 400 2>/dev/null | grep -iE "handcrafted|container|refus|menu" | tail -15 || true
  [ "$screen" = "container" ] || fail "the cupboard opened no menu (screen=$screen)"
  # `container` is the client's key for the open menu: for a mod block entity it
  # is the sentinel slot key, not the block position (the client's `holds`
  # check goes through the vanilla block-entity factory, which knows no mod
  # block), so it is logged, not asserted; the 27 placed slots below prove the
  # menu is the cupboard's.
  main_slots=$(echo "$screen_json" | jq '[.slots[]? | select(.slot >= 300 and .slot < 327)] | length')
  player_slots=$(echo "$screen_json" | jq '[.slots[]? | select(.slot < 36)] | length')
  echo "cupboard menu: $main_slots container slots + $player_slots player slots"
  [ "$main_slots" = 27 ] || fail "the cupboard menu shows $main_slots container slots, want 27 (screen: $(echo "$screen_json" | cut -c1-400))"
  [ "$player_slots" = 36 ] || fail "the cupboard menu shows $player_slots player slots, want 36"
  ctl screenshot "$SHOT_DIR/storage-menu.png" >/dev/null 2>&1 || echo "storage menu screenshot unavailable"
  [ -f "$SHOT_DIR/storage-menu.png" ] && sha256sum "$SHOT_DIR/storage-menu.png" || true
  ctl container 132 80 2 minecraft:diamond 1 >/dev/null || fail "cannot write a diamond into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  stored=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack | select(.item == "minecraft:diamond") | .count] | add // 0')
  echo "menu slot 300 after writing a diamond: $stored diamond"
  [ "$stored" = 1 ] || fail "menu slot 300 reads $stored diamonds, want 1 (menu: $(echo "$menu" | cut -c1-400))"
  # Menu clicks: the vanilla chest menu over the shared container takes the
  # diamond onto the cursor, into the player's inventory and back (the
  # engine's menu click path, over the port's 27-slot mod container).
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  left=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 (pickup): container slot 300=$left, carried $carried x$carried_n"
  [ "$left" = 0 ] || fail "the pickup left $left diamonds in the container slot (menu: $(echo "$menu" | cut -c1-400))"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 1 ] || fail "the pickup carried $carried x$carried_n, want minecraft:diamond x1"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed carried=$carried x$carried_n after the pickup (expected inverted empty cursor) (selftest, must fail)"
  fi
  ctl click-slot 9; ctl wait 5
  menu=$(ctl menu)
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  in_inventory=$(ctl inventory | jq -r '.counts["minecraft:diamond"] // 0')
  echo "click-slot 9 (place): carried x$carried_n, inventory diamonds $in_inventory"
  [ "$carried_n" = 0 ] || fail "the place left $carried_n diamonds on the cursor"
  [ "$in_inventory" = 1 ] || fail "the inventory has $in_inventory diamonds after the place, want 1"
  ctl click-slot 9; ctl wait 5
  menu=$(ctl menu)
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 again (pickup): carried x$carried_n"
  [ "$carried_n" = 1 ] || fail "the second pickup carried $carried_n diamonds, want 1"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  back=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 (place back): container slot 300=$back, carried x$carried_n"
  [ "$back" = 1 ] || fail "the container slot reads $back after putting it back, want 1 (menu: $(echo "$menu" | cut -c1-400))"
  [ "$carried_n" = 0 ] || fail "the cursor still carries $carried_n after putting it back"
  if [ "$SELFTEST" = 1 ]; then
    case "$stored" in
      1) fail "SELFTEST observed slot300=diamond x$stored (expected inverted empty slot) (selftest, must fail)" ;;
      *) fail "SELFTEST no diamond observed in slot 300 (got $stored) (selftest, must fail)" ;;
    esac
  fi
  # Shift-click quick-move: a shift-click moves the whole stack between the
  # container and the player inventory (vanilla quickMoveStack over the mod
  # container; the pin's own mod_menu test shift-clicks a mod menu). The
  # engine fills the player range from the hotbar's end, so the landing slot
  # is read back and clicked, not assumed.
  ctl click-slot 300 shift; ctl wait 5
  menu=$(ctl menu)
  left=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  moved_to=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  echo "click-slot 300 shift (quick-move out): container slot 300=$left, diamond in player slot $moved_to"
  [ "$left" = 0 ] || fail "the shift-click left $left diamonds in the container slot (menu: $(echo "$menu" | cut -c1-400))"
  [ "$moved_to" -ge 0 ] || fail "the shift-click moved the diamond to no player slot (menu: $(echo "$menu" | cut -c1-400))"
  ctl click-slot "$moved_to" shift; ctl wait 5
  menu=$(ctl menu)
  back=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  in_inventory=$(ctl inventory | jq -r '.counts["minecraft:diamond"] // 0')
  echo "click-slot $moved_to shift (quick-move back): container slot 300=$back, inventory diamonds $in_inventory"
  [ "$back" = 1 ] || fail "the second shift-click left $back diamonds in the container slot, want 1 (menu: $(echo "$menu" | cut -c1-400))"
  [ "$in_inventory" = 0 ] || fail "the inventory still has $in_inventory diamonds after the second shift-click"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed quick-move out left slot300=$left (expected inverted non-empty) (selftest, must fail)"
  fi
  ctl screenshot "$SHOT_DIR/storage-shift-click.png" >/dev/null 2>&1 || echo "storage shift-click screenshot unavailable"
  [ -f "$SHOT_DIR/storage-shift-click.png" ] && sha256sum "$SHOT_DIR/storage-shift-click.png" || true
  ctl close >/dev/null 2>&1 || true; ctl wait 5
  cupboard_state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "oak cupboard state after close: $cupboard_state"
  case "$cupboard_state" in *open=false*) ;; *) fail "the cupboard stayed open after its menu closed: '$cupboard_state'" ;; esac
  reply=$(ctl interact 132 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the cupboard did not reopen its menu (screen=$screen)"
  menu=$(ctl menu)
  kept=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack | select(.item == "minecraft:diamond") | .count] | add // 0')
  [ "$kept" = 1 ] || fail "the reopened cupboard slot 300 reads $kept diamonds, want 1"
  echo "the cupboard kept the diamond across close/reopen"
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Right-click over the same 27-slot container: a right-click pickup splits
  # the stack (half, rounded up, onto the cursor) instead of taking it whole,
  # and a right-click place puts one item per click. This is the engine's
  # AbstractContainerMenu doClick over the port's mod container - the port
  # ships no menu-click code - so the assertions below are what proves it
  # runs for right-click too. The phase restores slot 300 to the one diamond
  # the later break phase expects.
  reply=$(ctl interact 132 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the cupboard did not reopen for the right-click phase (screen=$screen)"
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  echo "right-click phase start: container slot 300=$slot0, player slot 9=$slot9"
  [ "$slot0" = 1 ] || fail "the right-click phase starts on $slot0 diamonds in slot 300, want the 1 left by the shift-click phase"
  [ "$slot9" = 0 ] || fail "player slot 9 is not empty at the right-click phase start ($slot9)"
  # The cupboard keeps its one diamond from the earlier phase; empty it
  # through the menu first so the 3-diamond split starts from a known state
  # (a raw container write adds to the first slot with room, not necessarily
  # slot 0 - measured on the hosted run 50950566065 attempt 2).
  ctl click-slot 300; ctl wait 3
  ctl click-slot 9; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl container 132 80 2 minecraft:diamond 3 >/dev/null || fail "cannot write 3 diamonds into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 after writing 3: $slot0 diamonds"
  [ "$slot0" = 3 ] || fail "slot 300 reads $slot0 diamonds, want 3 before the split"
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 right (split): container slot 300=$slot0, carried $carried x$carried_n"
  [ "$slot0" = 1 ] || fail "the right-click pickup left $slot0 diamonds in slot 300, want 1 (a right-click must not take the whole stack)"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 2 ] || fail "the right-click pickup carried $carried x$carried_n, want minecraft:diamond x2"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed right-click split slot300=$slot0 carried=$carried x$carried_n (expected inverted whole-stack pickup) (selftest, must fail)"
  fi
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 right (place 1): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 1 ] || fail "the first right-click place put $slot9 in the player slot, want 1"
  [ "$carried_n" = 1 ] || fail "the first right-click place left $carried_n on the cursor, want 1"
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 right again (place 1): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 2 ] || fail "the second right-click place put $slot9 in the player slot, want 2"
  [ "$carried_n" = 0 ] || fail "the second right-click place left $carried_n on the cursor, want 0"
  # The remainder: a right-click pickup of the single diamond, merged back.
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 right (pick the remainder): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 0 ] || fail "the remainder pickup left $slot0 in slot 300, want 0"
  [ "$carried_n" = 1 ] || fail "the remainder pickup carried $carried_n, want 1"
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 right (merge the remainder): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 3 ] || fail "the player slot reads $slot9 after merging the remainder, want 3"
  [ "$carried_n" = 0 ] || fail "the remainder merge left $carried_n on the cursor"
  # Round trip: the three go back into the container (left-click, the path
  # already proven in slice 20, used only to restore the state).
  ctl click-slot 9; ctl wait 3
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "click-slot 9 + 300 (put the 3 back): container slot 300=$slot0"
  [ "$slot0" = 3 ] || fail "the container reads $slot0 after the round trip, want 3"
  ctl screenshot "$SHOT_DIR/storage-right-click.png" >/dev/null 2>&1 || echo "storage right-click screenshot unavailable"
  [ -f "$SHOT_DIR/storage-right-click.png" ] && sha256sum "$SHOT_DIR/storage-right-click.png" || true
  # Restore the one diamond: pick the 3, split 1 back in, park 2 in the
  # player inventory and clear it (the later break phase wants exactly 1).
  ctl click-slot 300; ctl wait 3
  ctl click-slot 300 right; ctl wait 3
  ctl click-slot 9 right; ctl wait 3
  ctl click-slot 9 right; ctl wait 3
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "restored container slot 300=$slot0 (the later break phase wants 1)"
  [ "$slot0" = 1 ] || fail "the restore left $slot0 diamonds in slot 300, want 1"
  # Right-click place at the stack limit: a right-click place adds one item
  # until the slot reaches the item's max stack, then the click refuses and
  # the cursor keeps its item. The engine's menu click handles it over the
  # port's container (the split/place phase above); this pins the boundary.
  ctl command "clear @s" >/dev/null; ctl wait 3
  # Empty the container's first slot through the menu (a raw write tops up
  # the first slot with room, measured in the split/place slice), park it.
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl give minecraft:diamond 63 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  echo "give 63 landed in player slot $given"
  [ "$given" -ge 0 ] || fail "the 63 diamonds landed in no player slot (menu: $(echo "$menu" | cut -c1-300))"
  ctl click-slot "$given"; ctl wait 3
  ctl click-slot 9; ctl wait 3
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "player slot 9 before the limit clicks: $slot9 diamonds, carried x$carried_n"
  [ "$slot9" = 63 ] || fail "player slot 9 reads $slot9 diamonds, want 63"
  [ "$carried_n" = 0 ] || fail "the cursor is not empty after moving the 63 ($carried_n)"
  # The cursor gets 2: write 3 into the emptied container slot and right-click
  # it (a right-click pickup takes half, rounded up, and leaves 1).
  ctl container 132 80 2 minecraft:diamond 3 >/dev/null || fail "cannot write 3 diamonds into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  [ "$slot0" = 3 ] || fail "the cupboard slot reads $slot0 diamonds, want 3 before the limit split"
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 right (split for the limit): carried $carried x$carried_n"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 2 ] || fail "the limit split carried $carried x$carried_n, want minecraft:diamond x2"
  # First place at 63: one item fills the slot to 64 and the cursor keeps 1.
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 right at 63 (fill to the limit): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 64 ] || fail "the right-click place at 63 made slot 9 read $slot9, want 64"
  [ "$carried_n" = 1 ] || fail "the right-click place at 63 left $carried_n on the cursor, want 1"
  # Second place at 64: the slot is at max, so it refuses and keeps the cursor.
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 9 right at the limit (refused): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 64 ] || fail "the over-limit right-click changed the full slot to $slot9, want 64"
  [ "$carried_n" = 1 ] || fail "the over-limit right-click spent the cursor item (carried x$carried_n), want it kept"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed slot9=$slot9 carried x$carried_n after the over-limit place (expected inverted placement) (selftest, must fail)"
  fi
  ctl screenshot "$SHOT_DIR/storage-right-click-limit.png" >/dev/null 2>&1 || echo "storage right-click limit screenshot unavailable"
  [ -f "$SHOT_DIR/storage-right-click-limit.png" ] && sha256sum "$SHOT_DIR/storage-right-click-limit.png" || true
  # Park the cursor item and clear the inventory; the container keeps the one
  # diamond the later break phase expects.
  ctl click-slot 10 right; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "after the limit phase: container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 1 ] || fail "the limit phase left $slot0 diamonds in the container, want 1"
  [ "$carried_n" = 0 ] || fail "the limit phase left $carried_n on the cursor, want 0"
  # Differential: a vanilla barrel refuses the over-limit right-click the same.
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  reply=$(ctl interact 135 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  echo "vanilla barrel screen for the limit differential: $screen"
  [ "$screen" = "container" ] || fail "the vanilla barrel did not open for the limit differential (screen=$screen)"
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl give minecraft:diamond 63 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  [ "$given" -ge 0 ] || fail "the 63 diamonds landed in no player slot over the barrel"
  ctl click-slot "$given"; ctl wait 3
  ctl click-slot 9; ctl wait 3
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  [ "$slot9" = 63 ] || fail "the barrel phase's player slot 9 reads $slot9, want 63"
  ctl container 135 80 2 minecraft:diamond 3 >/dev/null || fail "cannot write 3 diamonds into the barrel"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  [ "$slot0" = 3 ] || fail "the barrel slot reads $slot0 diamonds, want 3"
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  [ "$carried_n" = 2 ] || fail "the barrel split carried $carried_n, want 2"
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 9 right at 63: player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 64 ] || fail "the barrel place at 63 made slot 9 read $slot9, want 64"
  [ "$carried_n" = 1 ] || fail "the barrel place at 63 left $carried_n on the cursor, want 1"
  ctl click-slot 9 right; ctl wait 5
  menu=$(ctl menu)
  slot9=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 9) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 9 right at the limit (refused): player slot 9=$slot9, carried x$carried_n"
  [ "$slot9" = 64 ] || fail "the barrel over-limit right-click changed the full slot to $slot9, want 64"
  [ "$carried_n" = 1 ] || fail "the barrel over-limit right-click spent the cursor item (carried x$carried_n), want it kept"
  # Clean the barrel and the inventory: park the cursor, put the barrel's one
  # diamond back into the inventory, clear both.
  ctl click-slot 10 right; ctl wait 3
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  ctl command "clear @s" >/dev/null
  ctl wait 3
  # Container-side stack limit: a full container slot refuses both a left and
  # a right click and keeps the cursor stack whole. The engine's merge arm
  # computes room = max_stack - slot.count (horizon-client menu_clicks.rs,
  # the (Some(c), Some(s)) same-item arm), so at 64/64 nothing moves for
  # either button; the port ships no menu-click code, this pins the boundary
  # over its own 27-slot container.
  reply=$(ctl interact 132 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the cupboard did not reopen for the container-limit phase (screen=$screen)"
  # Empty slot 300 through the menu first (a raw write tops up the first slot
  # with room, measured in the split/place slice) and park the diamond.
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl container 132 80 2 minecraft:diamond 64 >/dev/null || fail "cannot write 64 diamonds into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 before the container-limit clicks: $slot0 diamonds"
  [ "$slot0" = 64 ] || fail "slot 300 reads $slot0 diamonds, want 64 before the container-limit clicks"
  ctl give minecraft:diamond 5 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  echo "give 5 landed in player slot $given"
  [ "$given" -ge 0 ] || fail "the 5 diamonds landed in no player slot (menu: $(echo "$menu" | cut -c1-300))"
  ctl click-slot "$given"; ctl wait 5
  menu=$(ctl menu)
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "cursor before the container-limit clicks: $carried x$carried_n"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 5 ] || fail "the cursor carries $carried x$carried_n, want minecraft:diamond x5"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 left on a full slot (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the left-click on the full slot changed it to $slot0, want 64"
  [ "$carried_n" = 5 ] || fail "the left-click on the full slot spent the cursor stack (carried x$carried_n), want it kept at 5"
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 right on a full slot (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the right-click on the full slot changed it to $slot0, want 64"
  [ "$carried_n" = 5 ] || fail "the right-click on the full slot spent the cursor stack (carried x$carried_n), want it kept at 5"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed the full container slot refusing the clicks (slot 300=64, carried x5) (expected inverted acceptance) (selftest, must fail)"
  fi
  ctl screenshot "$SHOT_DIR/storage-container-limit.png" >/dev/null 2>&1 || echo "storage container-limit screenshot unavailable"
  [ -f "$SHOT_DIR/storage-container-limit.png" ] && sha256sum "$SHOT_DIR/storage-container-limit.png" || true
  # Restore: park the 5, put 1 back into slot 300 and clear the rest - the
  # later break phase wants exactly one stored diamond.
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl click-slot 300; ctl wait 3
  ctl click-slot 300 right; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 restored after the container-limit phase: $slot0"
  [ "$slot0" = 1 ] || fail "the container-limit phase left $slot0 diamonds in slot 300, want 1"
  # Differential: the vanilla barrel refuses the same full-slot clicks.
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  reply=$(ctl interact 135 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  echo "vanilla barrel screen for the container-limit differential: $screen"
  [ "$screen" = "container" ] || fail "the vanilla barrel did not open for the container-limit differential (screen=$screen)"
  ctl container 135 80 2 minecraft:diamond 64 >/dev/null || fail "cannot write 64 diamonds into the barrel"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  [ "$slot0" = 64 ] || fail "the barrel slot reads $slot0 diamonds, want 64"
  ctl give minecraft:diamond 5 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  [ "$given" -ge 0 ] || fail "the 5 diamonds landed in no player slot over the barrel"
  ctl click-slot "$given"; ctl wait 5
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 300 left on a full slot (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the barrel left-click on the full slot changed it to $slot0, want 64"
  [ "$carried_n" = 5 ] || fail "the barrel left-click on the full slot spent the cursor stack (carried x$carried_n), want it kept at 5"
  ctl click-slot 300 right; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 300 right on a full slot (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the barrel right-click on the full slot changed it to $slot0, want 64"
  [ "$carried_n" = 5 ] || fail "the barrel right-click on the full slot spent the cursor stack (carried x$carried_n), want it kept at 5"
  # Clean the barrel and the inventory.
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Left-click merge with room: a left click on a partial slot moves
  # min(room, carried) items - the engine's merge arm computes room =
  # max_stack - slot.count (horizon-client menu_clicks.rs, the (Some(c),
  # Some(s)) same-item arm). With 60 in the slot and 5 carried, 4 go in (64)
  # and the cursor keeps 1; a second click at the limit moves nothing. The
  # port ships no menu-click code, this pins the merge over its own
  # container. The phase restores slot 300 to the one diamond the later
  # break phase expects.
  reply=$(ctl interact 132 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the cupboard did not reopen for the left-click merge phase (screen=$screen)"
  # Empty slot 300 through the menu first (a raw write tops up the first slot
  # with room, measured in the split/place slice) and park it.
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  if [ "$slot0" != 0 ]; then
    ctl click-slot 300; ctl wait 3
    ctl click-slot 10; ctl wait 3
    ctl command "clear @s" >/dev/null; ctl wait 3
  fi
  ctl container 132 80 2 minecraft:diamond 60 >/dev/null || fail "cannot write 60 diamonds into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 before the left-click merge: $slot0 diamonds"
  [ "$slot0" = 60 ] || fail "slot 300 reads $slot0 diamonds, want 60 before the merge"
  ctl give minecraft:diamond 5 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  echo "give 5 landed in player slot $given"
  [ "$given" -ge 0 ] || fail "the 5 diamonds landed in no player slot (menu: $(echo "$menu" | cut -c1-300))"
  ctl click-slot "$given"; ctl wait 5
  menu=$(ctl menu)
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "cursor before the left-click merge: $carried x$carried_n"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 5 ] || fail "the cursor carries $carried x$carried_n, want minecraft:diamond x5"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 left with room (merge): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the left-click merge made slot 300 read $slot0, want 64"
  [ "$carried_n" = 1 ] || fail "the left-click merge left $carried_n on the cursor, want 1 (the room was 4)"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed left-click merge slot300=$slot0 carried x$carried_n (expected inverted no-merge) (selftest, must fail)"
  fi
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "click-slot 300 left at the limit (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the second left click changed the full slot to $slot0, want 64"
  [ "$carried_n" = 1 ] || fail "the second left click spent the cursor item (carried x$carried_n), want it kept"
  ctl screenshot "$SHOT_DIR/storage-left-click-merge.png" >/dev/null 2>&1 || echo "left-click merge screenshot unavailable"
  [ -f "$SHOT_DIR/storage-left-click-merge.png" ] && sha256sum "$SHOT_DIR/storage-left-click-merge.png" || true
  # Park the cursor, clear, and restore slot 300 to the one diamond.
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl container 132 80 2 minecraft:diamond 1 >/dev/null || fail "cannot restore the one diamond into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 restored after the left-click merge phase: $slot0"
  [ "$slot0" = 1 ] || fail "the merge phase left $slot0 diamonds in slot 300, want 1"
  # Differential: the vanilla barrel merges the same way.
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  reply=$(ctl interact 135 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  echo "vanilla barrel screen for the left-click merge differential: $screen"
  [ "$screen" = "container" ] || fail "the vanilla barrel did not open for the merge differential (screen=$screen)"
  ctl container 135 80 2 minecraft:diamond 60 >/dev/null || fail "cannot write 60 diamonds into the barrel"
  ctl wait 5
  ctl give minecraft:diamond 5 >/dev/null; ctl wait 5
  menu=$(ctl menu)
  given=$(echo "$menu" | jq -r '[.slots[]? | select(.slot < 36) | select(.stack.item == "minecraft:diamond") | .slot] | (.[0] // -1)')
  [ "$given" -ge 0 ] || fail "the 5 diamonds landed in no player slot over the barrel"
  ctl click-slot "$given"; ctl wait 5
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 300 left with room (merge): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the barrel merge made slot 300 read $slot0, want 64"
  [ "$carried_n" = 1 ] || fail "the barrel merge left $carried_n on the cursor, want 1"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel click-slot 300 left at the limit (refused): container slot 300=$slot0, carried x$carried_n"
  [ "$slot0" = 64 ] || fail "the barrel's second left click changed the full slot to $slot0, want 64"
  [ "$carried_n" = 1 ] || fail "the barrel's second left click spent the cursor item (carried x$carried_n), want it kept"
  # Clean the barrel and the inventory.
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Drag-distribute: a drag across slots spreads the carried stack over every
  # slot it crosses (the engine's quick craft; the port ships no menu-click
  # code). A right drag places one item per slot, a left drag spreads the
  # remainder as evenly as it can. The drag points are the three container
  # slot centres read from `ctl ui` (each menu slot is a `slot-<id>` widget
  # with 16x16 GUI bounds), so they are measured, not assumed. The phase
  # restores slot 300 to the one diamond the later break phase expects.
  reply=$(ctl interact 132 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the cupboard did not reopen for the drag-distribute phase (screen=$screen)"
  # Empty slot 300 through the menu first (a raw write tops up the first slot
  # with room, measured in the split/place slice) and park it.
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  if [ "$slot0" != 0 ]; then
    ctl click-slot 300; ctl wait 3
    ctl click-slot 10; ctl wait 3
    ctl command "clear @s" >/dev/null; ctl wait 3
  fi
  ctl container 132 80 2 minecraft:diamond 6 >/dev/null || fail "cannot write 6 diamonds into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 before the drag: $slot0 diamonds"
  [ "$slot0" = 6 ] || fail "slot 300 reads $slot0 diamonds, want 6 before the drag"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  carried=$(echo "$menu" | jq -r '.carried.item // "none"')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "cursor before the drag: $carried x$carried_n"
  [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 6 ] || fail "the cursor carries $carried x$carried_n, want minecraft:diamond x6"
  ui=$(ctl ui)
  p300=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-300") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  p301=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-301") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  p302=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-302") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  [ -n "$p300" ] || fail "ctl ui lists no slot-300 widget (ui: $(echo "$ui" | cut -c1-400))"
  [ -n "$p301" ] || fail "ctl ui lists no slot-301 widget"
  [ -n "$p302" ] || fail "ctl ui lists no slot-302 widget"
  read -r x1 y1 <<<"$p300"
  read -r x2 y2 <<<"$p301"
  read -r x3 y3 <<<"$p302"
  echo "drag points from ctl ui: ($x1,$y1) ($x2,$y2) ($x3,$y3)"
  reply=$(ctl drag-at right "$x1" "$y1" "$x2" "$y2" "$x3" "$y3" 2>&1) || fail "drag-at right failed: $reply"
  ctl wait 5
  menu=$(ctl menu)
  s300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  s301=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 301) | .stack.count] | add // 0')
  s302=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 302) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "drag-at right across 300/301/302: slots=$s300/$s301/$s302 carried x$carried_n"
  [ "$s300" = 1 ] && [ "$s301" = 1 ] && [ "$s302" = 1 ] || fail "the right drag put $s300/$s301/$s302 into the three slots, want 1/1/1 (menu: $(echo "$menu" | cut -c1-400))"
  [ "$carried_n" = 3 ] || fail "the right drag left $carried_n on the cursor, want 3"
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed right drag slots=$s300/$s301/$s302 carried x$carried_n (expected inverted per-slot count) (selftest, must fail)"
  fi
  reply=$(ctl drag-at "$x1" "$y1" "$x2" "$y2" "$x3" "$y3" 2>&1) || fail "drag-at left failed: $reply"
  ctl wait 5
  menu=$(ctl menu)
  s300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  s301=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 301) | .stack.count] | add // 0')
  s302=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 302) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "drag-at left across 300/301/302: slots=$s300/$s301/$s302 carried x$carried_n"
  [ "$s300" = 2 ] && [ "$s301" = 2 ] && [ "$s302" = 2 ] || fail "the left drag put $s300/$s301/$s302 into the three slots, want 2/2/2 (menu: $(echo "$menu" | cut -c1-400))"
  [ "$carried_n" = 0 ] || fail "the left drag left $carried_n on the cursor, want 0"
  ctl screenshot "$SHOT_DIR/storage-drag-distribute.png" >/dev/null 2>&1 || echo "drag-distribute screenshot unavailable"
  [ -f "$SHOT_DIR/storage-drag-distribute.png" ] && sha256sum "$SHOT_DIR/storage-drag-distribute.png" || true
  # Park the six and clear; restore slot 300 to the one diamond.
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl click-slot 301; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl click-slot 302; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl container 132 80 2 minecraft:diamond 1 >/dev/null || fail "cannot restore the one diamond into the cupboard"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "container slot 300 restored after the drag-distribute phase: $slot0"
  [ "$slot0" = 1 ] || fail "the drag phase left $slot0 diamonds in slot 300, want 1"
  # Differential: the vanilla barrel distributes the same way.
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  reply=$(ctl interact 135 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  echo "vanilla barrel screen for the drag differential: $screen"
  [ "$screen" = "container" ] || fail "the vanilla barrel did not open for the drag differential (screen=$screen)"
  ctl container 135 80 2 minecraft:diamond 6 >/dev/null || fail "cannot write 6 diamonds into the barrel"
  ctl wait 5
  menu=$(ctl menu)
  slot0=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  echo "barrel slot 300 before the drag: $slot0 diamonds"
  [ "$slot0" = 6 ] || fail "the barrel slot reads $slot0 diamonds, want 6"
  ctl click-slot 300; ctl wait 5
  menu=$(ctl menu)
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel cursor before the drag: x$carried_n"
  [ "$carried_n" = 6 ] || fail "the barrel pickup carried $carried_n, want 6"
  ui=$(ctl ui)
  b300=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-300") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  b301=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-301") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  b302=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-302") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  [ -n "$b300" ] || fail "ctl ui lists no barrel slot-300 widget"
  [ -n "$b301" ] || fail "ctl ui lists no barrel slot-301 widget"
  [ -n "$b302" ] || fail "ctl ui lists no barrel slot-302 widget"
  read -r bx1 by1 <<<"$b300"
  read -r bx2 by2 <<<"$b301"
  read -r bx3 by3 <<<"$b302"
  echo "barrel drag points from ctl ui: ($bx1,$by1) ($bx2,$by2) ($bx3,$by3)"
  reply=$(ctl drag-at right "$bx1" "$by1" "$bx2" "$by2" "$bx3" "$by3" 2>&1) || fail "barrel drag-at right failed: $reply"
  ctl wait 5
  menu=$(ctl menu)
  t300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  t301=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 301) | .stack.count] | add // 0')
  t302=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 302) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel drag-at right across 300/301/302: slots=$t300/$t301/$t302 carried x$carried_n"
  [ "$t300" = 1 ] && [ "$t301" = 1 ] && [ "$t302" = 1 ] || fail "the barrel right drag put $t300/$t301/$t302 into the three slots, want 1/1/1"
  [ "$carried_n" = 3 ] || fail "the barrel right drag left $carried_n on the cursor, want 3"
  reply=$(ctl drag-at "$bx1" "$by1" "$bx2" "$by2" "$bx3" "$by3" 2>&1) || fail "barrel drag-at left failed: $reply"
  ctl wait 5
  menu=$(ctl menu)
  t300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  t301=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 301) | .stack.count] | add // 0')
  t302=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 302) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "barrel drag-at left across 300/301/302: slots=$t300/$t301/$t302 carried x$carried_n"
  [ "$t300" = 2 ] && [ "$t301" = 2 ] && [ "$t302" = 2 ] || fail "the barrel left drag put $t300/$t301/$t302 into the three slots, want 2/2/2"
  [ "$carried_n" = 0 ] || fail "the barrel left drag left $carried_n on the cursor, want 0"
  # Clean the barrel and the inventory.
  ctl click-slot 300; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl click-slot 301; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl click-slot 302; ctl wait 3
  ctl click-slot 10; ctl wait 3
  ctl command "clear @s" >/dev/null; ctl wait 3
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Double-click gather: two clicks on one slot inside the vanilla 250 ms
  # window gather every matching stack into the cursor (the engine's
  # Input::PickupAll over the port's 27-slot container; the port ships no
  # menu-click code). The double-click chain lives in the window-event press
  # path (`inventory_press` sets `last_inv_click`/`inv_double_click`), which
  # `click-slot` does not go through - it clicks the menu directly
  # (`station_control` -> `click_inventory`) - so the pair is driven by
  # `click-at` at the slot centre from `ctl ui`, which synthesises the press
  # and release events. Timing gate: the two back-to-back ctl calls must land
  # inside the 250 ms window; the wall time is printed beside the result.
  double_click_gather() {
    local pos="$1" tag="$2"
    local menu d300 d305 elsewhere carried carried_n ui p305 x305 y305 t0 t1
    local reply screen
    reply=$(ctl interact $pos 2>&1) || true
    ctl wait 3
    screen=$(ctl state | jq -r '.screen // ""')
    [ "$screen" = "container" ] || fail "$tag did not open its menu for the double-click phase (screen=$screen, interact: $(echo "$reply" | cut -c1-200))"
    ctl command "clear @s" >/dev/null; ctl wait 2
    # Park any stack already in the first container slot, then build 2 in
    # slot 300 and 3 in slot 305 through the menu.
    menu=$(ctl menu)
    d300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
    if [ "$d300" != 0 ]; then
      ctl click-slot 300; ctl wait 2
      ctl click-slot 10; ctl wait 2
      ctl command "clear @s" >/dev/null; ctl wait 2
    fi
    ctl container $pos minecraft:diamond 3 >/dev/null || fail "$tag: cannot write 3 diamonds"
    ctl wait 3
    ctl click-slot 300; ctl wait 2
    ctl click-slot 305; ctl wait 2
    ctl container $pos minecraft:diamond 2 >/dev/null || fail "$tag: cannot write 2 diamonds"
    ctl wait 3
    menu=$(ctl menu)
    d300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
    d305=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 305) | .stack.count] | add // 0')
    elsewhere=$(echo "$menu" | jq -c '[.slots[]? | select(.slot != 300 and .slot != 305) | select(.stack.item == "minecraft:diamond") | .slot]')
    carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
    echo "$tag double-click setup: slot 300=$d300 slot 305=$d305 carried x$carried_n other diamond slots=$elsewhere"
    [ "$d300" = 2 ] && [ "$d305" = 3 ] || fail "$tag setup reads $d300/$d305 in slots 300/305, want 2/3"
    [ "$elsewhere" = "[]" ] || fail "$tag has diamonds outside slots 300/305 ($elsewhere): the gather would not be 5"
    [ "$carried_n" = 0 ] || fail "$tag setup left $carried_n on the cursor"
    ui=$(ctl ui)
    p305=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-305") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
    [ -n "$p305" ] || fail "$tag: ctl ui lists no slot-305 widget (ui: $(echo "$ui" | cut -c1-400))"
    read -r x305 y305 <<<"$p305"
    echo "$tag double-click point from ctl ui: ($x305,$y305)"
    t0=$(date +%s%N)
    reply=$(ctl click-at "$x305" "$y305" 2>&1) || fail "$tag first click-at failed: $reply"
    reply=$(ctl click-at "$x305" "$y305" 2>&1) || fail "$tag second click-at failed: $reply"
    t1=$(date +%s%N)
    echo "$tag double-click pair wall time: $(( (t1-t0)/1000000 )) ms (the vanilla window is 250 ms)"
    ctl wait 5
    menu=$(ctl menu)
    d300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
    d305=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 305) | .stack.count] | add // 0')
    carried=$(echo "$menu" | jq -r '.carried.item // "none"')
    carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
    echo "$tag double-click gather: slots 300/305=$d300/$d305, carried $carried x$carried_n"
    gathered_carried=$carried_n
    [ "$carried" = minecraft:diamond ] && [ "$carried_n" = 5 ] \
      || fail "$tag double-click gathered $carried x$carried_n, want minecraft:diamond x5 (a timing miss leaves slot 305=3, slot 300=2 and an empty cursor)"
    [ "$d300" = 0 ] && [ "$d305" = 0 ] || fail "$tag double-click left $d300/$d305 in slots 300/305, want 0/0"
  }
  double_click_gather "132 80 2" cupboard
  if [ "$SELFTEST" = 1 ]; then
    fail "SELFTEST observed gathered x$gathered_carried (expected inverted gathered count) (selftest, must fail)"
  fi
  ctl screenshot "$SHOT_DIR/storage-double-click.png" >/dev/null 2>&1 || echo "double-click screenshot unavailable"
  [ -f "$SHOT_DIR/storage-double-click.png" ] && sha256sum "$SHOT_DIR/storage-double-click.png" || true
  # Park the gathered stack and clear it.
  ctl click-slot 10; ctl wait 2
  ctl command "clear @s" >/dev/null; ctl wait 2
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Differential: the vanilla barrel gathers the same way.
  double_click_gather "135 80 2" barrel
  ctl click-slot 10; ctl wait 2
  ctl command "clear @s" >/dev/null; ctl wait 2
  # Negative control: the same two clicks one second apart do not gather -
  # the 250 ms window is what turns the second click into a PickupAll, so
  # the gather assertion above can fail. A miss is the plain quick-craft
  # release: the carried 3 go back into slot 305 and the cursor empties.
  ctl container 135 80 2 minecraft:diamond 3 >/dev/null || fail "cannot write 3 diamonds into the barrel for the slow-click control"
  ctl wait 3
  ctl click-slot 300; ctl wait 2
  ctl click-slot 305; ctl wait 2
  ctl container 135 80 2 minecraft:diamond 2 >/dev/null || fail "cannot write 2 diamonds into the barrel for the slow-click control"
  ctl wait 3
  ui=$(ctl ui)
  q305=$(echo "$ui" | jq -r '[.widgets[] | select(.id == "slot-305") | .bounds] | .[0] | if . == null then "" else "\(.[0]+.[2]/2) \(.[1]+.[3]/2)" end')
  [ -n "$q305" ] || fail "ctl ui lists no barrel slot-305 widget for the slow-click control"
  read -r bx305 by305 <<<"$q305"
  reply=$(ctl click-at "$bx305" "$by305" 2>&1) || fail "slow-control first click-at failed: $reply"
  ctl wait 20
  reply=$(ctl click-at "$bx305" "$by305" 2>&1) || fail "slow-control second click-at failed: $reply"
  ctl wait 5
  menu=$(ctl menu)
  b300=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 300) | .stack.count] | add // 0')
  b305=$(echo "$menu" | jq -r '[.slots[]? | select(.slot == 305) | .stack.count] | add // 0')
  carried_n=$(echo "$menu" | jq -r '.carried.count // 0')
  echo "slow-click control (1 s apart): slots 300/305=$b300/$b305 carried x$carried_n"
  [ "$carried_n" = 0 ] && [ "$b305" = 3 ] && [ "$b300" = 2 ] \
    || fail "the slow pair gathered (carried x$carried_n, slots 300/305=$b300/$b305): the gather phase above is not measuring the double-click window"
  # Park the control's stacks and clear them.
  ctl click-slot 305; ctl wait 2
  ctl click-slot 10; ctl wait 2
  ctl click-slot 300; ctl wait 2
  ctl click-slot 10; ctl wait 2
  ctl command "clear @s" >/dev/null; ctl wait 2
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # Restore the one diamond in slot 300 the later break phase expects.
  ctl container 132 80 2 minecraft:diamond 1 >/dev/null || fail "cannot restore the one diamond after the double-click phase"
  ctl wait 3
  # Differential: a table is not storage - its click opens no menu.
  ctl setblock 133 80 2 handcrafted:oak_table >/dev/null; ctl wait 5
  reply=$(ctl interact 133 80 2 2>&1) || true
  echo "interact oak_table: $(echo "$reply" | cut -c1-200)"
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" != "container" ] || fail "a plain table opened a container menu"
  # The second storage family shares the same block entity and menu.
  ctl setblock 134 80 2 handcrafted:oak_desk >/dev/null; ctl wait 5
  reply=$(ctl interact 134 80 2 2>&1) || true
  ctl wait 3
  screen=$(ctl state | jq -r '.screen // ""')
  [ "$screen" = "container" ] || fail "the oak desk opened no menu (screen=$screen)"
  desk_slots=$(ctl screen | jq '[.slots[]? | select(.slot >= 300 and .slot < 327)] | length')
  [ "$desk_slots" = 27 ] || fail "the oak desk menu shows $desk_slots container slots, want 27"
  echo "the oak desk shares the container: 27 slots"
  ctl close >/dev/null 2>&1 || true; ctl wait 3
  # A second viewer keeps it open: the host and a LAN guest both view the
  # cupboard; the host's close (n -> n-1) must not drive open=false, and the
  # last close (1 -> 0) must. The state echoes are the diagnostics of the
  # two-client rig: each line is recorded evidence.
  echo "== open state with a second viewer: a LAN guest keeps the cupboard open =="
  LAN_PORT=$(ctl lan open 0 | jq -r '.port')
  [ -n "$LAN_PORT" ] && [ "$LAN_PORT" != "null" ] || fail "the host did not open its world to LAN"
  echo "LAN port $LAN_PORT"
  # Host alone after the LAN open: the same 0 -> n edge the barrel showed.
  reply=$(ctl interact 132 80 2 2>&1) || true
  echo "host interact after LAN open: $(echo "$reply" | cut -c1-400)"
  ctl wait 5
  echo "host screen after LAN open: $(ctl state | jq -r '.screen // ""')"
  state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "cupboard after LAN open, host viewing: $state"
  ctl close >/dev/null 2>&1 || true; ctl wait 5
  echo "cupboard after the host close: $(ctl block 132 80 2 | jq -r '.state // "?"')"
  GSOCK=${GSOCK:-/tmp/opencode/handcrafted-e2e-guest.sock}
  gctl() { "$CTL" --socket "$GSOCK" "$@"; }
  rm -f "$GSOCK"
  HORIZON_HOME=$SCRATCH/guest "$CTL" --socket "$GSOCK" launch \
      --game "$GAME" --headless --resources "$RES" --no-pause \
      --game-dir "$SCRATCH/guest-game" >"$SCRATCH/guest-launch.log" 2>&1 \
      || fail "the guest client did not launch: $(tail -3 "$SCRATCH/guest-launch.log")"
  sleep 3
  CONNECT=$(gctl connect "127.0.0.1:$LAN_PORT" Guest 2>&1 || true)
  echo "guest connect: $CONNECT"
  JOINED=false
  for _ in $(seq 1 60); do
      if [ "$(gctl status 2>/dev/null | jq -r '.server.joined // false')" = true ] \
          && [ "$(gctl status 2>/dev/null | jq -r '.server.loaded // false')" = true ]; then
          JOINED=true
          break
      fi
      sleep 2
  done
  [ "$JOINED" = true ] || fail "the LAN guest never joined"
  echo "guest status: $(gctl status | jq -c '{dimension, server}' | cut -c1-400)"
  echo "lan guests: $(ctl lan status | jq -c '.guests // []' | cut -c1-600)"
  # The guest stands on the block's other side: at the host's own position
  # its body would catch both players' click rays (measured: screen=playing,
  # changed=false for both).
  ctl command "execute in minecraft:the_end run tp Guest 132.5 80 1.5" >/dev/null \
      || fail "the guest could not be moved to the cupboard"
  ctl wait 10
  echo "lan guests after tp: $(ctl lan status | jq -c '.guests // []' | cut -c1-600)"
  # The guest alone opens it.
  reply=$(gctl interact 132 80 2 2>&1) || true
  echo "guest interact: $(echo "$reply" | cut -c1-400)"
  ctl wait 5
  echo "guest screen after interact: $(gctl state | jq -r '.screen // ""')"
  state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "cupboard with the guest viewing: $state"
  # The host joins: two viewers.
  reply=$(ctl interact 132 80 2 2>&1) || true
  echo "host interact with the guest viewing: $(echo "$reply" | cut -c1-400)"
  ctl wait 5
  echo "host screen with the guest viewing: $(ctl state | jq -r '.screen // ""')"
  state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "cupboard with two viewers: $state"
  # The guest closes: the host still views it, so it must stay open. This is
  # the second-viewer assertion - a rule that closed on any change would write
  # open=false here.
  gctl close >/dev/null 2>&1 || true; ctl wait 5
  state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "cupboard after the guest closed, host still viewing: $state"
  if [ "$SELFTEST" = 1 ]; then
      case "$state" in
          *open=true*) fail "SELFTEST observed open=true after a close with a second viewer (expected inverted closed) (selftest, must fail)" ;;
      esac
  fi
  case "$state" in *open=true*) ;; *) fail "the cupboard closed while a second viewer still had it open: '$state'" ;; esac
  ctl close >/dev/null 2>&1 || true; ctl wait 5
  state=$(ctl block 132 80 2 | jq -r '.state // "?"')
  echo "cupboard after the last viewer closed: $state"
  case "$state" in *open=false*) ;; *) fail "the cupboard stayed open with no viewers: '$state'" ;; esac
  echo "the second viewer kept it open; the last close drove open=false"
  gctl quit >/dev/null 2>&1 || true
  sleep 1
  ctl lan close >/dev/null 2>&1 || true
  ctl wait 10
  # Breaking the loaded cupboard drops its block and the stored diamond.
  ctl command "gamemode survival @s" >/dev/null
  ctl command "clear @s" >/dev/null
  ctl give minecraft:diamond_axe 1 >/dev/null
  ctl select minecraft:diamond_axe >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl break 132 80 2 --timeout 60 2>&1) || fail "break loaded cupboard: $reply"
  echo "break loaded cupboard: $(echo "$reply" | cut -c1-800)"
  got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
  case "$got" in
    *handcrafted:oak_cupboard*) ;;
    *) fail "the loaded cupboard did not drop its block: drops '$got'" ;;
  esac
  ctl collect >/dev/null 2>&1 || true; ctl wait 10
  inv=$(ctl inventory)
  diamonds=$(echo "$inv" | jq -r '.counts["minecraft:diamond"] // 0')
  [ "$diamonds" = 1 ] || fail "the loaded cupboard handed back $diamonds diamonds, want exactly 1 (inventory $(echo "$inv" | jq -c '.counts'))"
  echo "the loaded cupboard dropped its block and exactly one stored diamond"
  ctl command "gamemode creative @s" >/dev/null

  echo "== storage comparator output: a comparator reads the cupboard's 27-slot container =="
  # A fresh corner of the crockery lane (the floor at y=79 is already laid):
  # the cupboard at 138 80 4, a comparator facing it at 137 80 4 (a comparator
  # reads the block in its facing direction and outputs the other way), and a
  # redstone wire on the output side at 136 80 4 - the wire's `power` is the
  # readable signal (a comparator's state carries only `powered` at this pin).
  ctl command "gamemode creative @s" >/dev/null
  ctl command "fill 136 80 4 138 80 6 minecraft:air" >/dev/null
  ctl command "tp @s 137.5 80 5.5" >/dev/null; ctl wait 5
  ctl setblock 138 80 4 handcrafted:oak_cupboard >/dev/null
  ctl setblock 137 80 4 "minecraft:comparator[facing=east]" >/dev/null
  ctl setblock 136 80 4 minecraft:redstone_wire >/dev/null
  ctl wait 5
  block_state() { ctl block "$1" "$2" "$3" | jq -r '.state // "?"'; }
  wire_power() { block_state "$1" "$2" "$3" | sed -nE 's/.*power=([0-9]+).*/\1/p'; }
  state=$(block_state 137 80 4)
  echo "comparator on the empty cupboard: $state, wire power $(wire_power 136 80 4)"
  case "$state" in *powered=false*) ;; *) fail "the comparator on an empty cupboard reads '$state', want powered=false" ;; esac
  [ "$(wire_power 136 80 4)" = 0 ] || fail "the wire on the empty cupboard's comparator reads power $(wire_power 136 80 4), want 0"
  # One full stack straight into slot 0 (a raw container write, no menu): the
  # port's block-entity tick publishes the new signal and wakes the comparator
  # itself, as upstream's `setChanged` does.
  ctl container 138 80 4 minecraft:diamond 64 >/dev/null || fail "cannot write 64 diamonds into the cupboard"
  ctl wait 10
  state=$(block_state 137 80 4)
  cup_power=$(wire_power 136 80 4)
  echo "comparator on the loaded cupboard (no nudge): $state, wire power $cup_power"
  if [ "$SELFTEST" = 1 ]; then
    case "$state" in
      *powered=true*) fail "SELFTEST observed $state after a container write (expected inverted unpowered) (selftest, must fail)" ;;
    esac
  fi
  case "$state" in *powered=true*) ;; *) fail "the comparator did not power on a loaded cupboard: '$state' (the container write never woke it)" ;; esac
  [ "$cup_power" = 1 ] || fail "the loaded cupboard's comparator drives power $cup_power, want 1 (one full stack over 27 slots)"
  # Differential: the same contents in a vanilla barrel give the same signal.
  ctl setblock 138 80 6 minecraft:barrel >/dev/null
  ctl setblock 137 80 6 "minecraft:comparator[facing=east]" >/dev/null
  ctl setblock 136 80 6 minecraft:redstone_wire >/dev/null
  ctl wait 5
  ctl container 138 80 6 minecraft:diamond 64 >/dev/null || fail "cannot write 64 diamonds into the barrel"
  # A vanilla container does not publish on a raw write: nudge its comparator.
  ctl setblock 137 81 6 minecraft:stone >/dev/null; ctl wait 2
  ctl setblock 137 81 6 minecraft:air >/dev/null; ctl wait 5
  barrel_state=$(block_state 137 80 6)
  barrel_power=$(wire_power 136 80 6)
  echo "comparator on the loaded barrel: $barrel_state, wire power $barrel_power"
  case "$barrel_state" in *powered=true*) ;; *) fail "the comparator did not power on a loaded barrel: '$barrel_state'" ;; esac
  [ "$barrel_power" = "$cup_power" ] || fail "the barrel's comparator drives power $barrel_power but the cupboard's $cup_power for the same contents"
  echo "the cupboard's comparator matches the barrel's: power $cup_power"
  # Empty it: a fresh cupboard is empty again and the comparator must fall back.
  ctl setblock 138 80 4 minecraft:air >/dev/null; ctl wait 2
  ctl setblock 138 80 4 handcrafted:oak_cupboard >/dev/null
  ctl wait 10
  state=$(block_state 137 80 4)
  echo "comparator after emptying the cupboard: $state, wire power $(wire_power 136 80 4)"
  case "$state" in *powered=false*) ;; *) fail "the comparator stayed powered after the cupboard emptied: '$state'" ;; esac
  [ "$(wire_power 136 80 4)" = 0 ] || fail "the wire stayed at power $(wire_power 136 80 4) after the cupboard emptied"
  ctl command "tp @s 137.5 80 5.5" >/dev/null
  ctl look-at-block 137 80 4 >/dev/null 2>&1 || true
  ctl wait 3
  ctl screenshot "$SHOT_DIR/storage-comparator.png" >/dev/null 2>&1 || echo "storage comparator screenshot unavailable"
  [ -f "$SHOT_DIR/storage-comparator.png" ] && sha256sum "$SHOT_DIR/storage-comparator.png" || true

  echo "== crockery combo comparator output: a comparator reads the combo's one slot =="
  # The combo at 120 80 2 (on the crockery lane's floor), a comparator facing
  # it at 121 80 2 (a comparator reads the block in its facing direction and
  # outputs the other way), and a redstone wire on the output side at 122 80 2.
  ctl command "gamemode creative @s" >/dev/null
  ctl command "fill 120 80 2 122 80 2 minecraft:air" >/dev/null
  ctl command "tp @s 120.5 80 3.5" >/dev/null; ctl wait 5
  ctl setblock 120 80 2 handcrafted:white_crockery_combo >/dev/null
  ctl setblock 121 80 2 "minecraft:comparator[facing=west]" >/dev/null
  ctl setblock 122 80 2 minecraft:redstone_wire >/dev/null
  ctl wait 5
  state=$(block_state 121 80 2)
  echo "comparator on the empty combo: $state, wire power $(wire_power 122 80 2)"
  case "$state" in *powered=false*) ;; *) fail "the comparator on an empty combo reads '$state', want powered=false" ;; esac
  [ "$(wire_power 122 80 2)" = 0 ] || fail "the wire on the empty combo's comparator reads power $(wire_power 122 80 2), want 0"
  ctl command "clear @s" >/dev/null
  ctl give handcrafted:white_bowl 1 >/dev/null
  ctl select handcrafted:white_bowl >/dev/null 2>&1 || true; ctl wait 5
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact white_bowl on the combo: $(echo "$reply" | cut -c1-240)"
  ctl wait 10
  state=$(block_state 121 80 2)
  combo_power=$(wire_power 122 80 2)
  echo "comparator on the loaded combo: $state, wire power $combo_power"
  if [ "$SELFTEST" = 1 ]; then
    case "$state" in
      *powered=true*) fail "SELFTEST observed $state after a combo insert (expected inverted unpowered) (selftest, must fail)" ;;
    esac
  fi
  case "$state" in *powered=true*) ;; *) fail "the comparator did not power on a loaded combo: '$state' (the combo insert never woke it)" ;; esac
  [ "$combo_power" = 1 ] || fail "the loaded combo's comparator drives power $combo_power, want 1 (one bowl over its one slot)"
  ctl command "clear @s" >/dev/null; ctl wait 3
  reply=$(ctl interact 120 80 2 2>&1) || true
  echo "interact empty hand on the loaded combo: $(echo "$reply" | cut -c1-240)"
  ctl wait 15
  state=$(block_state 121 80 2)
  echo "comparator after taking the bowl out: $state, wire power $(wire_power 122 80 2)"
  case "$state" in *powered=false*) ;; *) fail "the comparator stayed powered after the combo emptied: '$state'" ;; esac
  [ "$(wire_power 122 80 2)" = 0 ] || fail "the wire stayed at power $(wire_power 122 80 2) after the combo emptied"
  ctl command "tp @s 120.5 80 3.5" >/dev/null
  ctl look-at-block 121 80 2 >/dev/null 2>&1 || true
  ctl wait 3
  ctl screenshot "$SHOT_DIR/combo-comparator.png" >/dev/null 2>&1 || echo "combo comparator screenshot unavailable"
  [ -f "$SHOT_DIR/combo-comparator.png" ] && sha256sum "$SHOT_DIR/combo-comparator.png" || true

  echo "== hopper faces: a hopper moves items through the storage container on every face =="
  # Upstream's ContainerBlockEntity is a plain Container (not a
  # WorldlyContainer), so a hopper reaches all 27 slots from every side: the
  # one above pushes in through the up face, the one below pulls out through
  # the down face. Fresh corner of the crockery lane (floor y=79, air above).
  ctl command "gamemode creative @s" >/dev/null
  ctl command "fill 143 79 8 147 79 10 minecraft:stone" >/dev/null
  ctl command "fill 143 80 8 147 88 10 minecraft:air" >/dev/null
  ctl command "tp @s 145.5 80 10.5" >/dev/null; ctl wait 5
  ctl setblock 145 80 9 handcrafted:oak_cupboard >/dev/null
  ctl setblock 145 81 9 minecraft:hopper >/dev/null
  ctl wait 5
  ctl container 145 81 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the hopper above"
  echo "hopper above (before): $(ctl container 145 81 9 | jq -c '.slots')"
  echo "cupboard slot 0 (before): $(ctl container 145 80 9 | jq -c '.slots[0]')"
  ctl wait 20
  hop=$(ctl container 145 81 9)
  cup=$(ctl container 145 80 9)
  echo "hopper above (after): $(echo "$hop" | jq -c '.slots')"
  echo "cupboard slot 0 after the push: $(echo "$cup" | jq -c '.slots[0]')"
  pushed=$(echo "$cup" | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  left=$(echo "$hop" | jq -r '[.slots[]? | select(. != null)] | length')
  [ "$pushed" = "minecraft:diamond x1" ] || fail "the hopper above pushed nothing into the cupboard: slot 0 reads $pushed"
  [ "$left" = 0 ] || fail "the hopper above still holds $left stacks after pushing"
  if [ "$SELFTEST" = 1 ]; then
      fail "SELFTEST observed cupboard slot 0=$pushed after the hopper push (expected inverted empty) (selftest, must fail)"
  fi
  echo "the hopper above pushed the diamond into the cupboard's slot 0; the hopper is empty"
  # The hopper under the cupboard pulls the diamond back out through the
  # cupboard's down face (it replaces the floor block).
  ctl setblock 145 79 9 minecraft:hopper >/dev/null
  ctl wait 20
  hop2=$(ctl container 145 79 9)
  cup2=$(ctl container 145 80 9)
  echo "hopper below (after): $(echo "$hop2" | jq -c '.slots')"
  echo "cupboard slot 0 after the pull: $(echo "$cup2" | jq -c '.slots[0]')"
  pulled=$(echo "$hop2" | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  emptied=$(echo "$cup2" | jq -r '.slots[0] // "empty"')
  [ "$pulled" = "minecraft:diamond x1" ] || fail "the hopper below pulled nothing from the cupboard: slot 0 reads $pulled"
  [ "$emptied" = "empty" ] || fail "the cupboard slot 0 still reads $emptied after the pull"
  echo "the hopper below pulled the diamond back out of the cupboard"
  # Differential: a hopper over a plain (non-container) table keeps its item.
  ctl setblock 143 80 9 handcrafted:oak_table >/dev/null
  ctl setblock 143 81 9 minecraft:hopper >/dev/null
  ctl wait 5
  ctl container 143 81 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the control hopper"
  ctl wait 20
  kept=$(ctl container 143 81 9 | jq -r '[.slots[]? | select(. != null)] | length')
  [ "$kept" = 1 ] || fail "the control hopper over a plain table moved its item ($kept stacks left, want 1)"
  echo "the control hopper over a plain table kept its diamond"
  # Horizontal faces: the same container answers a hopper from the side for
  # insertion. Extraction is not a horizontal path in vanilla: a hopper sucks
  # only from the block above it through that container's DOWN face
  # (`HopperBlockEntity.suckInItems` -> pos.above()), while the side it faces
  # is only ever the eject target. So the west and east faces are proven by
  # pushes, and taking the items back stays on the down face.
  ctl command "fill 148 79 8 152 79 10 minecraft:stone" >/dev/null
  ctl command "fill 148 80 8 152 88 10 minecraft:air" >/dev/null
  ctl command "tp @s 150.5 80 10.5" >/dev/null; ctl wait 5
  ctl setblock 150 80 9 handcrafted:oak_cupboard >/dev/null
  # West face: the hopper on the cupboard's west side faces east into it.
  ctl setblock 149 80 9 "minecraft:hopper[facing=east]" >/dev/null
  ctl wait 5
  ctl container 149 80 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the west hopper"
  ctl wait 20
  hop=$(ctl container 149 80 9)
  cup=$(ctl container 150 80 9)
  echo "hopper west (after): $(echo "$hop" | jq -c '.slots')"
  echo "cupboard slot 0 after the west push: $(echo "$cup" | jq -c '.slots[0]')"
  pushed=$(echo "$cup" | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  left=$(echo "$hop" | jq -r '[.slots[]? | select(. != null)] | length')
  [ "$pushed" = "minecraft:diamond x1" ] || fail "the west hopper pushed nothing into the cupboard: slot 0 reads $pushed"
  [ "$left" = 0 ] || fail "the west hopper still holds $left stacks after pushing"
  if [ "$SELFTEST" = 1 ]; then
      fail "SELFTEST observed cupboard slot 0=$pushed after the west hopper push (expected inverted empty) (selftest, must fail)"
  fi
  echo "the west hopper pushed the diamond in through the cupboard's west face"
  # East face: the hopper on the east side faces west into the cupboard.
  ctl setblock 151 80 9 "minecraft:hopper[facing=west]" >/dev/null
  ctl wait 5
  ctl container 151 80 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the east hopper"
  ctl wait 20
  hop=$(ctl container 151 80 9)
  cup=$(ctl container 150 80 9)
  echo "hopper east (after): $(echo "$hop" | jq -c '.slots')"
  echo "cupboard slot 0 after the east push: $(echo "$cup" | jq -c '.slots[0]')"
  pushed=$(echo "$cup" | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  left=$(echo "$hop" | jq -r '[.slots[]? | select(. != null)] | length')
  [ "$pushed" = "minecraft:diamond x2" ] || fail "the east hopper pushed nothing into the cupboard: slot 0 reads $pushed"
  [ "$left" = 0 ] || fail "the east hopper still holds $left stacks after pushing"
  echo "the east hopper pushed in through the cupboard's east face"
  # The side hopper cannot take anything back out: vanilla extracts only from
  # the block above, so the cupboard keeps both diamonds.
  ctl wait 20
  kept=$(ctl container 150 80 9 | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  [ "$kept" = "minecraft:diamond x2" ] || fail "a hopper beside the cupboard changed it ($kept): vanilla hoppers extract only from above"
  echo "the hopper beside the cupboard cannot pull (vanilla extraction is from above only); the cupboard kept both diamonds"
  # Extraction from the same container stays on the down face.
  ctl setblock 150 79 9 minecraft:hopper >/dev/null
  ctl wait 20
  hop=$(ctl container 150 79 9)
  cup=$(ctl container 150 80 9)
  echo "hopper below the horizontal cupboard (after): $(echo "$hop" | jq -c '.slots')"
  echo "cupboard slot 0 after the pull: $(echo "$cup" | jq -c '.slots[0]')"
  pulled=$(echo "$hop" | jq -r '.slots[0] | if . == null then "none" else "\(.item) x\(.count)" end')
  emptied=$(echo "$cup" | jq -r '.slots[0] // "empty"')
  [ "$pulled" = "minecraft:diamond x2" ] || fail "the hopper below pulled nothing from the horizontal cupboard: it reads $pulled"
  [ "$emptied" = "empty" ] || fail "the cupboard slot 0 still reads $emptied after the pull"
  echo "the hopper below pulled both diamonds back out through the down face"
  # Negative: the crockery combo is a container for its menu but exposes no
  # automation face (upstream's CrockeryBlockEntity is not a Container), so a
  # hopper above it keeps its item.
  ctl setblock 152 80 9 handcrafted:white_crockery_combo >/dev/null
  ctl setblock 152 81 9 minecraft:hopper >/dev/null
  ctl wait 5
  ctl container 152 81 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the combo hopper"
  ctl wait 20
  kept=$(ctl container 152 81 9 | jq -r '[.slots[]? | select(. != null)] | length')
  combo=$(ctl container 152 80 9 | jq -c '.slots[0]')
  echo "hopper above the combo (after): $kept stack(s); combo slot 0: $combo"
  [ "$kept" = 1 ] || fail "the hopper above the combo moved its item ($kept stacks left, want 1)"
  [ "$combo" = null ] || fail "the combo took the hopper's diamond: slot 0 reads $combo"
  echo "the hopper above the combo kept its diamond (the combo exposes no automation face)"
  # Partial slots: the 27-slot container answers per slot, not only per face.
  # With every slot at a full 64 diamonds, the hopper above has no space and
  # keeps its item; freeing slot 26 through the menu gives it exactly that
  # slot to insert into on its next move.
  echo "== hopper partial slots: a full container refuses, a freed slot takes =="
  ctl command "fill 154 79 8 158 79 10 minecraft:stone" >/dev/null
  ctl command "fill 154 80 8 158 88 10 minecraft:air" >/dev/null
  ctl command "tp @s 156.5 80 10.5" >/dev/null; ctl wait 5
  ctl setblock 156 80 9 handcrafted:oak_cupboard >/dev/null
  ctl setblock 156 81 9 minecraft:hopper >/dev/null
  ctl wait 5
  for i in $(seq 0 26); do
    ctl container 156 80 9 minecraft:diamond 64 >/dev/null || fail "cannot fill container slot $i"
  done
  ctl wait 5
  filled=$(ctl container 156 80 9 | jq '[.slots[]? | select(.item == "minecraft:diamond" and .count == 64)] | length')
  echo "cupboard filled: $filled/27 slots of 64 diamonds"
  [ "$filled" = 27 ] || fail "the cupboard holds $filled full diamond stacks, want 27"
  ctl container 156 81 9 minecraft:diamond 1 >/dev/null || fail "cannot write the diamond into the hopper above the full cupboard"
  ctl wait 20
  hop=$(ctl container 156 81 9)
  kept=$(echo "$hop" | jq -r '[.slots[]? | select(. != null)] | length')
  echo "hopper above the full cupboard (after): $(echo "$hop" | jq -c '.slots')"
  [ "$kept" = 1 ] || fail "the hopper above the full cupboard moved its item ($kept stacks left, want 1)"
  if [ "$SELFTEST" = 1 ]; then
      fail "SELFTEST observed the hopper still holding its diamond over a full cupboard (expected inverted insertion) (selftest, must fail)"
  fi
  echo "the hopper above the full cupboard kept its diamond (no space)"
  # Free slot 26 through the menu: pick the stack up and put it in the
  # player inventory (menu slot 326 is container slot 26).
  ctl command "clear @s" >/dev/null; ctl wait 2
  reply=$(ctl interact 156 80 9 2>&1) || true
  ctl wait 3
  slot26=$(ctl menu | jq -r '[.slots[]? | select(.slot == 326) | .stack.count] | add // 0')
  echo "menu slot 326 before the click: $slot26 diamonds"
  [ "$slot26" = 64 ] || fail "menu slot 326 reads $slot26 diamonds, want 64"
  ctl click-slot 326; ctl wait 3
  ctl click-slot 9; ctl wait 3
  echo "menu slot 326 readback after pickup+place: $(ctl menu | jq -r '[.slots[]? | select(.slot == 326) | .stack.count] | add // 0') (the hopper may already fill it)"
  ctl close >/dev/null 2>&1 || true
  ctl wait 20
  hop=$(ctl container 156 81 9)
  cup=$(ctl container 156 80 9)
  left=$(echo "$hop" | jq -r '[.slots[]? | select(. != null)] | length')
  took=$(echo "$cup" | jq -r '.slots[26] | if . == null then "none" else "\(.item) x\(.count)" end')
  echo "hopper above after freeing slot 26: $(echo "$hop" | jq -c '.slots')"
  echo "cupboard slot 26 after the insert: $took"
  [ "$left" = 0 ] || fail "the hopper kept $left stacks after slot 26 was freed"
  [ "$took" = "minecraft:diamond x1" ] || fail "the cupboard slot 26 reads $took after the hopper insert, want minecraft:diamond x1"
  echo "the hopper inserted its diamond into the freed slot 26"
  ctl command "tp @s 156.5 82 11.5 180 20" >/dev/null; ctl wait 5
  ctl screenshot "$SHOT_DIR/hopper-partial-slot.png" >/dev/null 2>&1 || echo "partial slot screenshot unavailable"
  [ -f "$SHOT_DIR/hopper-partial-slot.png" ] && sha256sum "$SHOT_DIR/hopper-partial-slot.png" || true
  ctl command "tp @s 150.5 82 11.5 180 20" >/dev/null; ctl wait 5
  ctl screenshot "$SHOT_DIR/hopper-faces-horizontal.png" >/dev/null 2>&1 || echo "horizontal hopper screenshot unavailable"
  [ -f "$SHOT_DIR/hopper-faces-horizontal.png" ] && sha256sum "$SHOT_DIR/hopper-faces-horizontal.png" || true
  ctl command "tp @s 145.5 82 11.5 180 20" >/dev/null; ctl wait 5
  ctl screenshot "$SHOT_DIR/hopper-faces.png" >/dev/null 2>&1 || echo "hopper screenshot unavailable"
  [ -f "$SHOT_DIR/hopper-faces.png" ] && sha256sum "$SHOT_DIR/hopper-faces.png" || true
fi

echo "== screenshot (same run, after assertions) =="
ctl command "tp @s 5.5 82 9.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/tables.png" >/dev/null 2>&1 || echo "screenshot unavailable"
[ -f "$SHOT_DIR/tables.png" ] && sha256sum "$SHOT_DIR/tables.png" || true
ctl command "tp @s 5.5 82 11.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/chairs.png" >/dev/null 2>&1 || echo "chair screenshot unavailable"
[ -f "$SHOT_DIR/chairs.png" ] && sha256sum "$SHOT_DIR/chairs.png" || true
ctl command "tp @s 5.5 82 -1.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/benches.png" >/dev/null 2>&1 || echo "bench screenshot unavailable"
[ -f "$SHOT_DIR/benches.png" ] && sha256sum "$SHOT_DIR/benches.png" || true
ctl command "tp @s 5.5 82 11.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/diningbenches.png" >/dev/null 2>&1 || echo "dining bench screenshot unavailable"
[ -f "$SHOT_DIR/diningbenches.png" ] && sha256sum "$SHOT_DIR/diningbenches.png" || true
ctl command "tp @s 5.5 82 -5.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/cornertrims.png" >/dev/null 2>&1 || echo "corner trim screenshot unavailable"
[ -f "$SHOT_DIR/cornertrims.png" ] && sha256sum "$SHOT_DIR/cornertrims.png" || true
ctl command "tp @s 5.5 82 -0.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/pillartrims.png" >/dev/null 2>&1 || echo "pillar trim screenshot unavailable"
[ -f "$SHOT_DIR/pillartrims.png" ] && sha256sum "$SHOT_DIR/pillartrims.png" || true
ctl command "tp @s 5.5 82 -3.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/desks.png" >/dev/null 2>&1 || echo "desk screenshot unavailable"
[ -f "$SHOT_DIR/desks.png" ] && sha256sum "$SHOT_DIR/desks.png" || true
ctl command "tp @s 5.5 82 6.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/sidetables.png" >/dev/null 2>&1 || echo "side table screenshot unavailable"
[ -f "$SHOT_DIR/sidetables.png" ] && sha256sum "$SHOT_DIR/sidetables.png" || true
ctl command "tp @s 17.5 82 5.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/nightstands.png" >/dev/null 2>&1 || echo "nightstand screenshot unavailable"
[ -f "$SHOT_DIR/nightstands.png" ] && sha256sum "$SHOT_DIR/nightstands.png" || true
ctl command "tp @s 17.5 82 10.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/shelves.png" >/dev/null 2>&1 || echo "shelf screenshot unavailable"
[ -f "$SHOT_DIR/shelves.png" ] && sha256sum "$SHOT_DIR/shelves.png" || true
ctl command "tp @s 29.5 82 8.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/drawers.png" >/dev/null 2>&1 || echo "drawer screenshot unavailable"
[ -f "$SHOT_DIR/drawers.png" ] && sha256sum "$SHOT_DIR/drawers.png" || true
ctl command "tp @s 29.5 82 13.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/counters.png" >/dev/null 2>&1 || echo "counter screenshot unavailable"
[ -f "$SHOT_DIR/counters.png" ] && sha256sum "$SHOT_DIR/counters.png" || true
ctl command "tp @s 41.5 82 6.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/cupboards.png" >/dev/null 2>&1 || echo "cupboard screenshot unavailable"
[ -f "$SHOT_DIR/cupboards.png" ] && sha256sum "$SHOT_DIR/cupboards.png" || true
ctl command "tp @s 55.5 82 5.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/pots.png" >/dev/null 2>&1 || echo "pot screenshot unavailable"
[ -f "$SHOT_DIR/pots.png" ] && sha256sum "$SHOT_DIR/pots.png" || true
ctl command "tp @s 75.5 82 6.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/stonetrims.png" >/dev/null 2>&1 || echo "stone trim screenshot unavailable"
[ -f "$SHOT_DIR/stonetrims.png" ] && sha256sum "$SHOT_DIR/stonetrims.png" || true
ctl command "tp @s 105.5 82 6.5 180 20" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/trophies.png" >/dev/null 2>&1 || echo "trophy screenshot unavailable"
[ -f "$SHOT_DIR/trophies.png" ] && sha256sum "$SHOT_DIR/trophies.png" || true

echo "== craft every wood table in a real crafting table =="
end "setblock 6 80 2 minecraft:crafting_table"
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 all || fail "craft_check all"

  echo "== wrong-wood differential: spruce planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 wrong || fail "wrong-wood differential"
fi

echo "== craft every wood chair in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 chair-all || fail "craft_check chair-all"

  echo "== chair differential: spruce slab+planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 chair-wrong || fail "chair differential"

  echo "== chair wrong-material control: acacia slab + oak planks crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 chair-control || fail "chair wrong-material control"
fi

echo "== craft every wood bench in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 bench-all || fail "craft_check bench-all"

  echo "== bench differential: spruce planks+slabs craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 bench-wrong || fail "bench differential"

  echo "== bench wrong-material control: oak planks + acacia slabs crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 bench-control || fail "bench wrong-material control"
fi

echo "== craft every wood dining bench in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 dining-all || fail "craft_check dining-all"

  echo "== dining bench differential: spruce slabs+planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 dining-wrong || fail "dining bench differential"

  echo "== dining bench wrong-material control: acacia slabs + oak planks crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 dining-control || fail "dining bench wrong-material control"
fi

echo "== craft every wood corner trim in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trim-all || fail "craft_check trim-all"

  echo "== trim differential: spruce planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trim-wrong || fail "trim differential"

  echo "== trim wrong-material control: mixed acacia+oak planks crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trim-control || fail "trim wrong-material control"
fi

echo "== craft every wood pillar trim in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pillar-all || fail "craft_check pillar-all"

  echo "== pillar differential: spruce planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pillar-wrong || fail "pillar differential"

  echo "== pillar wrong-material control: mixed acacia+oak planks crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pillar-control || fail "pillar wrong-material control"
fi

echo "== craft every wood desk in a real crafting table (chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 desk-all || fail "craft_check desk-all"

  echo "== desk differential: spruce slabs+planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 desk-wrong || fail "desk differential"

  echo "== desk wrong-material control: stick centre crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 desk-control || fail "desk wrong-material control"
fi

echo "== craft every wood nightstand in a real crafting table (chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 nightstand-all || fail "craft_check nightstand-all"

  echo "== nightstand differential: spruce planks+chest craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 nightstand-wrong || fail "nightstand differential"

  echo "== nightstand wrong-material control: stick centre crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 nightstand-control || fail "nightstand wrong-material control"
fi

echo "== craft every wood shelf in a real crafting table (chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 shelf-all || fail "craft_check shelf-all"

  echo "== shelf differential: spruce slabs+planks+chest craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 shelf-wrong || fail "shelf differential"

  echo "== shelf wrong-material control: stick centre crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 shelf-control || fail "shelf wrong-material control"
fi

echo "== craft every wood drawer in a real crafting table (chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 drawer-all || fail "craft_check drawer-all"

  echo "== drawer differential: spruce planks+slabs+chest craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 drawer-wrong || fail "drawer differential"

  echo "== drawer wrong-material control: stick centre crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 drawer-control || fail "drawer wrong-material control"
fi

echo "== craft every wood counter in a real crafting table (calcite worktop, chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 counter-all || fail "craft_check counter-all"

  echo "== counter differential: spruce planks craft spruce, not oak =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 counter-wrong || fail "counter differential"

  echo "== counter wrong-material control: slab instead of calcite crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 counter-control || fail "counter wrong-material control"
fi

echo "== craft every wood cupboard in a real crafting table (chest-tag centre) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" = 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 selftest-all || fail "SELFTEST craft_check"
  fail "SELFTEST unexpectedly passed"
fi
python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 cupboard-all || fail "craft_check cupboard-all"

echo "== cupboard differential: spruce planks craft spruce, not oak =="
python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 cupboard-wrong || fail "cupboard differential"

echo "== cupboard wrong-material control: stick centre crafts nothing =="
python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 cupboard-control || fail "cupboard wrong-material control"

echo "== craft every pot in a real crafting table (4 shaped bases + 12 upgrades) =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pot-all || fail "craft_check pot-all"

  echo "== pot differential: white glaze crafts white, not blue =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pot-wrong || fail "pot differential"

  echo "== pot wrong-material control: dirt instead of terracotta crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 pot-control || fail "pot wrong-material control"
fi

echo "== craft every stone corner trim in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 stone-corner-all || fail "craft_check stone-corner-all"

  echo "== stone trim differential: granite material crafts granite, not andesite =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 stone-wrong || fail "stone trim differential"

  echo "== stone trim wrong-material control: mixed andesite+diorite crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 stone-control || fail "stone trim wrong-material control"
fi

echo "== craft every stone pillar trim in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 stone-pillar-all || fail "craft_check stone-pillar-all"
fi

echo "== craft every trophy in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trophy-all || fail "craft_check trophy-all"

  echo "== trophy differential: the centre head decides =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trophy-diff || fail "trophy differential"

  echo "== trophy wrong-material control: stick centre crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 trophy-control || fail "trophy wrong-material control"
fi

echo "== craft every crockery piece in a real crafting table =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 crockery-all || fail "craft_check crockery-all"

  echo "== crockery differential: white dye + blue bowl crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 crockery-diff || fail "crockery differential"
fi

echo "== craft every crockery combo =="
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" != 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 crockery-combos || fail "craft_check crockery-combos"

  echo "== combo wrong-material control: cup + cup crafts nothing =="
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 crockery-combo-control || fail "combo wrong-material control"
fi

echo "== trim tags resolve in game: corner tag clears corner trims only =="
ctl command "clear @s" >/dev/null; ctl wait 3
ctl give "handcrafted:andesite_corner_trim" 2 >/dev/null
ctl give "handcrafted:andesite_pillar_trim" 1 >/dev/null
ctl wait 5
ctl command "clear @s #handcrafted:corner_trims" >/dev/null 2>&1 || true
ctl wait 3
inv=$(ctl inventory)
[ "$(echo "$inv" | jq -r '.counts["handcrafted:andesite_corner_trim"] // 0')" = 0 ] \
  || fail "corner tag left andesite_corner_trim: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["handcrafted:andesite_pillar_trim"] // 0')" = 1 ] \
  || fail "corner tag removed the pillar trim: $(echo "$inv" | jq -c '.counts')"
echo "corner tag removed the corner trims, kept the pillar trim"
ctl give "handcrafted:andesite_corner_trim" 1 >/dev/null; ctl wait 5
ctl command "clear @s #handcrafted:pillar_trims" >/dev/null 2>&1 || true
ctl wait 3
inv=$(ctl inventory)
[ "$(echo "$inv" | jq -r '.counts["handcrafted:andesite_corner_trim"] // 0')" = 1 ] \
  || fail "pillar tag removed a corner trim: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["handcrafted:andesite_pillar_trim"] // 0')" = 0 ] \
  || fail "pillar tag left andesite_pillar_trim: $(echo "$inv" | jq -c '.counts')"
echo "pillar tag removed the pillar trim, kept the corner trim (tag differential)"

echo "== trophy tag resolves in game =="
ctl command "clear @s" >/dev/null; ctl wait 3
ctl give "handcrafted:creeper_trophy" 1 >/dev/null
ctl give "handcrafted:bear_trophy" 1 >/dev/null
ctl give "minecraft:stick" 1 >/dev/null
ctl wait 5
ctl command "clear @s #handcrafted:trophies" >/dev/null 2>&1 || true
ctl wait 3
inv=$(ctl inventory)
[ "$(echo "$inv" | jq -r '.counts["handcrafted:creeper_trophy"] // 0')" = 0 ] \
  || fail "trophy tag left creeper_trophy: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["handcrafted:bear_trophy"] // 0')" = 0 ] \
  || fail "trophy tag left bear_trophy: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["minecraft:stick"] // 0')" = 1 ] \
  || fail "trophy tag removed the stick: $(echo "$inv" | jq -c '.counts')"
echo "trophy tag removed both trophies, kept the stick (tag differential)"

echo "== crockery tags resolve in game =="
ctl command "clear @s" >/dev/null; ctl wait 3
ctl give "handcrafted:white_bowl" 1 >/dev/null
ctl give "handcrafted:wood_crockery_combo" 1 >/dev/null
ctl give "minecraft:stick" 1 >/dev/null
ctl wait 5
ctl command "clear @s #handcrafted:crockery" >/dev/null 2>&1 || true
ctl wait 3
inv=$(ctl inventory)
[ "$(echo "$inv" | jq -r '.counts["handcrafted:white_bowl"] // 0')" = 0 ] \
  || fail "crockery tag left white_bowl: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["handcrafted:wood_crockery_combo"] // 0')" = 0 ] \
  || fail "crockery tag left the combo: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["minecraft:stick"] // 0')" = 1 ] \
  || fail "crockery tag removed the stick: $(echo "$inv" | jq -c '.counts')"
echo "crockery tag removed the pieces and combos, kept the stick (tag differential)"
ctl give "handcrafted:white_bowl" 1 >/dev/null
ctl give "handcrafted:wood_crockery_combo" 1 >/dev/null
ctl wait 5
ctl command "clear @s #handcrafted:crockery_combos" >/dev/null 2>&1 || true
ctl wait 3
inv=$(ctl inventory)
[ "$(echo "$inv" | jq -r '.counts["handcrafted:white_bowl"] // 0')" = 1 ] \
  || fail "combo tag removed a piece: $(echo "$inv" | jq -c '.counts')"
[ "$(echo "$inv" | jq -r '.counts["handcrafted:wood_crockery_combo"] // 0')" = 0 ] \
  || fail "combo tag left the combo: $(echo "$inv" | jq -c '.counts')"
echo "combo tag removed the combo, kept the piece (tag differential)"

echo "== loot: every placed stone trim drops itself (survival + pickaxe) =="
ctl command "gamemode survival @s" >/dev/null
ctl command "clear @s" >/dev/null
ctl give "minecraft:diamond_pickaxe" 1 >/dev/null
ctl select "minecraft:diamond_pickaxe" >/dev/null 2>&1 || true
ctl wait 5
i=0
for m in $STONE_TRIMS; do for k in corner pillar; do
  t="handcrafted:${m}_${k}_trim"
  ctl command "tp @s $((i+64)).5 80 5.5" >/dev/null; ctl wait 3
  reply=$(ctl break "$((i+64))" 80 4 --timeout 20 2>&1) || fail "break $t: $reply"
  echo "break $t: $(echo "$reply" | cut -c1-240)"
  got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
  [ "$got" = "$t" ] || fail "loot $t: break drops '$got' want '$t' (reply $(echo "$reply" | cut -c1-400))"
  i=$((i+1))
done; done
echo "24/24 stone trims dropped themselves"
# Differential: a vanilla andesite block drops andesite, never a trim.
ctl command "setblock 80 80 -1 minecraft:andesite" >/dev/null
ctl command "tp @s 80.5 80 0.5" >/dev/null; ctl wait 3
reply=$(ctl break 80 80 -1 --timeout 20 2>&1) || fail "break vanilla andesite: $reply"
echo "break vanilla andesite: $(echo "$reply" | cut -c1-240)"
got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
[ "$got" = "minecraft:andesite" ] || fail "loot differential: vanilla andesite drops '$got' want 'minecraft:andesite'"
echo "loot differential ok: vanilla andesite dropped andesite, no trim"

echo "== loot: every placed trophy drops itself (survival + pickaxe) =="
ctl command "clear @s" >/dev/null
ctl give "minecraft:diamond_pickaxe" 1 >/dev/null
ctl select "minecraft:diamond_pickaxe" >/dev/null 2>&1 || true
i=0
for t in $TROPHIES; do
  tr="handcrafted:${t}_trophy"
  ctl command "tp @s $((i+96)).5 80 5.5" >/dev/null; ctl wait 3
  before=$(ctl inventory | jq -r --arg k "$tr" '.counts[$k] // 0')
  reply=$(ctl break "$((i+96))" 80 4 --timeout 60 2>&1) || fail "break $tr: $reply"
  ctl wait 3
  echo "break $tr: $(echo "$reply" | cut -c1-800)"
  got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
  [ "$got" = "$tr" ] || fail "loot $tr: break drops '$got' want '$tr' (reply $(echo "$reply" | cut -c1-800))"
  # The drop lands in the broken block's cell; step onto it so the pickup
  # area contains it, then read the inventory.
  ctl command "tp @s $((i+96)).5 80 4.5" >/dev/null; ctl wait 10
  after=$(ctl inventory | jq -r --arg k "$tr" '.counts[$k] // 0')
  [ "$after" -eq "$((before+1))" ] || fail "loot $tr: inventory $before -> $after, want +1 (reply $(echo "$reply" | cut -c1-800))"
  i=$((i+1))
done
echo "19/19 trophies dropped themselves"
# Differential: a vanilla plank drops planks, never a trophy.
ctl command "setblock 96 80 4 minecraft:oak_planks" >/dev/null
ctl command "tp @s 96.5 80 5.5" >/dev/null; ctl wait 3
reply=$(ctl break 96 80 4 --timeout 60 2>&1) || fail "break vanilla oak planks: $reply"
echo "break vanilla oak planks: $(echo "$reply" | cut -c1-240)"
got=$(echo "$reply" | jq -r '.drops | keys | join(",")' 2>/dev/null)
[ "$got" = "minecraft:oak_planks" ] || fail "loot differential: vanilla planks drops '$got' want 'minecraft:oak_planks'"
echo "loot differential ok: vanilla planks dropped planks, no trophy"
ctl command "gamemode creative @s" >/dev/null

echo "== unknown ids refused =="
for u in table chair bench dining_bench corner_trim pillar_trim desk side_table nightstand shelf drawer counter cupboard trophy bowl crockery_combo; do
  if ctl give "handcrafted:unobtanium_${u}" 1 >/dev/null 2>&1; then fail "give unknown ${u} succeeded"; fi
  ctl setblock 0 80 -6 "handcrafted:unobtanium_${u}" >/dev/null 2>&1 || true
  [ "$(block_of 0 80 -6)" = "minecraft:air" ] || fail "unknown ${u} id became a block"
done
echo "unknown wood refused in game"
for u in unobtanium_thin_pot terracotta_huge_pot; do
  if ctl give "handcrafted:${u}" 1 >/dev/null 2>&1; then fail "give unknown ${u} succeeded"; fi
  ctl setblock 0 80 -6 "handcrafted:${u}" >/dev/null 2>&1 || true
  [ "$(block_of 0 80 -6)" = "minecraft:air" ] || fail "unknown ${u} id became a block"
done
echo "unknown pot id refused in game"
echo "PASS: 11/11 tables bound+placed+crafted, 11/11 chairs bound+placed+crafted, 11/11 benches bound+placed+crafted, 11/11 dining benches bound+placed+crafted, 11/11 corner trims bound+placed+crafted, 11/11 pillar trims bound+placed+crafted, 11/11 desks bound+placed+crafted (2 desks, chest consumed), 11/11 side tables bound+placed+crafted (2 side tables, chest consumed), 11/11 nightstands bound+placed+crafted (2 nightstands, chest consumed), 11/11 shelves bound+placed+crafted (2 shelves, chest consumed), 11/11 drawers bound+placed+crafted (2 drawers, chest consumed), 11/11 counters bound+placed+crafted (3 counters, calcite+planks+chest consumed), 11/11 cupboards bound+placed+crafted (3 cupboards, planks+chest consumed), 16/16 pots bound+placed+crafted (4 shaped bases, 12 upgrades), 24/24 stone trims bound+placed+crafted (12 corner + 12 pillar), stone-trim tag differentials, 24/24 stone trims self-drop, 19/19 trophies bound+placed+crafted, trophy tag differential, 19/19 trophies self-drop, 20/20 crockery bound+placed+crafted (15 pieces, 5 combos), crockery combo block entity insert/keep/take/drop, crockery pieces stack 1..6 and drop their count, crockery tag differentials, the cupboard's 27-slot chest menu (open, container write, menu clicks pickup/place/put back, reopen, break drops block+diamond), the oak desk shares the container, a plain table opens none, the storage open state follows its viewers (a second viewer keeps it open), spruce differentials, wrong-material controls empty, unknown refused"
