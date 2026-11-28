#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
repo=$PWD
out=$(mktemp -d "$repo/.native-jam-growth-XXXXXX")
trap 'rm -rf "$out"' EXIT
game="$out/games/luanttdjamqa"
mod="$game/mods/luanttd_core"
mkdir -p "$mod" "$out/home" "$out/world"
for p in mods/luanttd_core/*; do
  [[ ${p##*/} == init.lua ]] || cp -al "$p" "$mod/"
done
cp tests/jam_town_growth_generated.lua "$mod/phase.lua"
printf 'title = LuanTTD growth QA\n' >"$game/game.conf"
cat > "$mod/init.lua" <<'LUA'
for _,name in ipairs({"mapgen_stone","mapgen_water_source","mapgen_river_water_source"}) do core.register_alias(name,"air") end
core.after(0,function()
  assert(core.handle_async(function()
    dofile(core.get_modpath("luanttd_core").."/phase.lua")
    return true
  end,function(ok)
    assert(ok)
    core.log("action","JAM_TOWN_GROWTH_NATIVE_PASS")
    core.request_shutdown("Exact town growth QA",false,0)
  end))
end)
LUA
printf 'gameid = luanttdjamqa\nbackend = sqlite3\n' >"$out/world/world.mt"
printf 'port = %s\nbind_address = 127.0.0.1\nserver_announce = false\n' "${BAYLINE_NATIVE_PORT:-44367}" >"$out/conf"
export HOME="$out/home" LUANTI_GAME_PATH="$out/games" MINETEST_GAME_PATH="$out/games"
timeout 95 "${LUANTI_SERVER:-luantiserver}" --world "$out/world" --gameid luanttdjamqa --config "$out/conf" --logfile "" >"$out/log" 2>&1 ||
  { cat "$out/log"; exit 1; }
grep -E 'PASS paired|JAM_TOWN_GROWTH_NATIVE_PASS' "$out/log"
