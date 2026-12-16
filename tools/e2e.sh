#!/usr/bin/env bash
# Handcrafted slice 1 (tables x11 woods): craft every recipe in a real table
# (exact output+consumed), place+readback every table, wrong-wood
# differential, unknown-id refusal. SELFTEST=1 inverts the oak assertion
# (expects spruce_table from oak planks) and must FAIL with EXIT:1.
# Screens: one --offscreen shot after placement, read-opened by the agent.
set -uo pipefail
CLONE=/home/adlf/Desktop/all_the_mods_10_rust_rewrite
PORT=$CLONE/ports/handcrafted
eval "$(python3 $CLONE/ports/tools/shared-bin.sh env 2>/dev/null)" || true
CTL=${CTL:-$PORT/target/horizon-cargo/fast/horizon-ctl}
GAME=${GAME:-$PORT/target/horizon-cargo/fast/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
SOCK=${SOCK:-/tmp/opencode/handcrafted-e2e.sock}
SELFTEST=${SELFTEST:-0}
SHOT_DIR=${SHOT_DIR:-/tmp/opencode/handcrafted-shots}
WOODS="acacia bamboo birch cherry crimson dark_oak jungle mangrove oak spruce warped"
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
echo "== launch shared pin game + port content (--dev-mod), offscreen =="
# No-repo fallback form: the unmodded shared game binds only content mods, so
# stage a content-only copy (same assets/data, manifest without [native]).
# The native half (empty Hooks) is proven by cargo horizon-mod check/build;
# the hosted native-build leg is blocked(no author repo).
CONTENT_STAGE=$SCRATCH/content-stage
mkdir -p "$CONTENT_STAGE"
cp -r "$PORT/assets" "$PORT/data" "$CONTENT_STAGE/"
cat > "$CONTENT_STAGE/horizon-mod.toml" <<'TOML'
id = "handcrafted"
name = "Handcrafted"
version = "0.1.0"
description = "Handcrafted tables (content-only staging of the native package for the no-repo fallback leg)"
authors = ["terrarium-earth (upstream)"]
api = "0.2"
side = "both"
capabilities = ["registries"]
TOML
"$CTL" --socket "$SOCK" launch --game "$GAME" --world HandcraftedE2E --seed 20261105 \
  --creative --offscreen --wait --game-dir "$SCRATCH/game" --resources "$RES" \
  --dev-mod "$CONTENT_STAGE" || fail "launch failed"
ctl wait-ready 180 || fail "not ready"
end() { ctl command "execute in minecraft:the_end run $1" >/dev/null; }
end "tp @s 0.5 80 2.5"; ctl wait 20
end "fill -12 79 -12 20 79 12 minecraft:stone"; end "fill -12 80 -12 20 88 12 minecraft:air"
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

echo "== screenshot (same run, after assertions) =="
ctl command "tp @s 5.5 82 9.5" >/dev/null; ctl wait 5
ctl screenshot "$SHOT_DIR/tables.png" >/dev/null 2>&1 || echo "screenshot unavailable"
[ -f "$SHOT_DIR/tables.png" ] && sha256sum "$SHOT_DIR/tables.png" || true

echo "== craft every wood table in a real crafting table =="
end "setblock 6 80 2 minecraft:crafting_table"
ctl command "gamemode creative @s" >/dev/null; ctl command "clear @s" >/dev/null
ctl command "tp @s 5.5 80 2.5" >/dev/null; ctl wait 5
if [ "$SELFTEST" = 1 ]; then
  python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 selftest || fail "SELFTEST craft_check"
  fail "SELFTEST unexpectedly passed"
fi
python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 all || fail "craft_check all"

echo "== wrong-wood differential: spruce planks craft spruce, not oak =="
python3 "$PORT/tools/craft_check.py" "$SOCK" "$CTL" 6 80 2 wrong || fail "wrong-wood differential"

echo "== unknown ids refused =="
if ctl give handcrafted:unobtanium_table 1 >/dev/null 2>&1; then fail "give unknown succeeded"; fi
ctl setblock 0 80 9 handcrafted:unobtanium_table >/dev/null 2>&1 || true
[ "$(block_of 0 80 9)" = "minecraft:air" ] || fail "unknown id became a block"
echo "unknown wood refused in game"
echo "PASS: 11/11 bound, 11/11 placed+readback, 11/11 crafted (2 tables, ingredients consumed), wrong-wood differential, unknown refused"
