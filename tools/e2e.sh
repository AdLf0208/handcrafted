#!/usr/bin/env bash
# Handcrafted slices 1-20 (tables, chairs, benches, dining benches, corner
# trims, pillar trims, desks, side tables, nightstands, shelves, drawers,
# counters, cupboards x11 woods; pots x4 materials x4 sizes; stone trims x12
# materials x corner+pillar; trophies x19 mob heads; crockery 15 pieces + 5
# combos with their display block entity, the pieces' 1..6 stacking
# state, and the seven storage-shaped families' shared 27-slot chest menu and
# its clicks - the diamond round trip container -> cursor -> inventory ->
# cursor -> container - and its open state, kept open by a second viewer):
# craft every recipe in a
# real crafting table (exact output+consumed), place+readback every block,
# loot self-drop, tags, wrong-wood/wrong-material differentials,
# wrong-material controls, unknown-id refusal.
# SELFTEST=1 inverts the cupboard, pot, stone-trim, trophy, crockery,
# pieces and storage-container assertions (expects spruce_cupboard from oak
# planks+chest, blue_glazed_medium_pot from terracotta, granite_corner_trim
# from andesite, skeleton_trophy from the creeper ring, blue_bowl from white
# dye, pieces=1 after a stacking click, an empty cursor after the diamond
# pickup) and must
# FAIL with EXIT:1 naming the observed slot200 (or the observed container/cursor).
# Screens: --offscreen shots after placement, read-opened by the agent.
set -uo pipefail
CLONE=${CLONE:-$PWD}
# Port root from this script's location (hosted checkouts are the port root;
# the campaign tree keeps it at ports/handcrafted/tools/e2e.sh).
PORT=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$PORT/horizon-mod.toml" ] || PORT=${PORT:-$CLONE}
eval "$(python3 $CLONE/ports/tools/shared-bin.sh env 2>/dev/null)" || true
CTL=${CTL:-$PORT/target/horizon-cargo/fast/horizon-ctl}
GAME=${GAME:-$PORT/target/horizon-cargo/fast/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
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
# Extra floor/air lane for the nightstand placement row (x 12..22, z 2..6).
end "fill 12 79 2 22 79 6 minecraft:stone"; end "fill 12 80 2 22 81 6 minecraft:air"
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
