local battle = require("mods.battle-kit.battle")
Mod = {GetString = function(key) return key == "stock" and "Tickets" or key end}
local menu = battle.menu {
    mask=battle.reveal, intro={"Hidden", "Shown"}, frames=50,
    trainer=true, releaseFrame=12, flightFrames=8, throwFrames=21,
    stock=battle.text("stock", "Balls"), status={"Waiting"},
    commands={{ball=5,cost=1},{icon=155},{},{escape=battle.player}},
}
assert(battle.text("missing", "fallback") == "fallback")
local function resolve(_, remaining)
    return {shakes=1, escape=remaining == 1 and battle.player or nil}
end
local first, second = menu(2, resolve), menu(2, resolve)
assert(first.stock == "Tickets" and first.commands[2].icon == 155)
assert(first.mask == battle.reveal and first.frames == 50)
local function result(encounter, choice, stock, item, side)
    local answer = encounter.turn(choice)
    assert(answer.stock == stock and answer.ball == item and answer.escape == side)
end
result(first, 1, 1, 5, battle.stay)
result(first, 2, 1, 0, battle.player)
result(first, 1, 0, 5, battle.player)
result(second, 4, 2, 0, battle.player)
local custom = menu(8, function() return {state=1, stock=6, ball=2, escape=2} end)
result(custom, 1, 6, 2, battle.opponent)
local fixed = battle.profile {mask=battle.hidden, intro={"Hidden"}, status={"Stop"},
    commands={{escape=battle.opponent},{},{},{}}}
assert(fixed.commands[1].escape == battle.opponent)
local demo = battle.profile {demo=true,intro={"Watch","Throw"},trainer=true,releaseFrame=36,frames=37,ball=16}
assert(demo.ball == 16)
assert(not pcall(battle.profile, {commands={{},{},{},{}}, status={"No exit"}}))
assert(not pcall(battle.profile, {demo=true,mask=battle.hidden}))
assert(not pcall(battle.profile, {mask=battle.hidden,intro={"No commands"}}))
assert(not pcall(battle.profile, {demo=true,trainer=true,releaseFrame=36,frames=36,ball=2}))
assert(not pcall(battle.text, "missing", string.rep("x", 128)))
assert(not pcall(battle.text, "missing", "nul\0text"))
print("Battle Kit: composable profiles, independent stock, exits, fallback and override OK")
