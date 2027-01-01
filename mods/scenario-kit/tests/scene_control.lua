-- Minimal field only. Loading a scene must not open storage, create quests,
-- construct a bag or require any NPC or battle library.
local hooks, frame, interact, deferred, held, zone, ready = {}, nil, nil, false, 0, 7, true
local function emit(name, event)
    local consumed = false
    for _, fn in ipairs(hooks[name] or {}) do consumed = fn(event) or consumed end
    return consumed
end
Mod = {
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    DeferReload = function(value)
        assert(deferred ~= value)
        deferred = value
    end,
    Game = {
        Zone = function() return zone end,
        FieldReady = function() return ready end,
        HoldDirections = function() held = held + 1 end,
    },
    Field = {Register = function(_, talk, update)
        assert(not frame)
        interact, frame = talk, update
    end},
    Manifest = {dependencies = {"battle-kit", "actors"}},
    HasLibrary = function() error("unexpected library discovery") end,
}
local S = require("mods.scenario-kit.scene")
assert(not hooks["player.step"] and not hooks["confirm.done"] and not hooks["battle.end"])
local function released()
    assert(not deferred and not S.active() and not emit("menu.open"))
    local before = held
    frame()
    assert(before == held)
end
local function wait()
    coroutine.yield()
    coroutine.yield()
end
local displays = 0
S.onDisplay(function(current)
    if S.active()=="control" then
        assert(current==zone)
        displays=displays+1
    end
end)
assert(S.run("control", wait) and held > 0 and deferred and emit("menu.open"))
assert(not S.run("busy", wait))
for _ = 1, 2 do
    local before = held
    frame()
    assert(held > before and S.active() == "control")
    ready=false
end
ready=true
assert(displays==2)
frame()
released()
assert(S.run("stop", function() S.cancel() error("cancel returned") end))
frame()
released()
local stops = 0
local lease = {Stop = function() stops = stops + 1 end}
assert(S.run("failure", function()
    S.running().actor = lease
    error("expected failure")
end))
local ok, err = pcall(frame)
assert(not ok and err:find("failure:") and err:find("expected failure"))
assert(stops == 1)
released()
for _, event in ipairs({"map.warp", "route.change", "save.load", "game.new"}) do
    local prior = stops
    assert(S.run(event, function()
        S.running().actor = lease
        wait()
    end))
    frame()
    emit(event, {zone=zone, prev_zone=zone})
    assert(not S.active())
    S.cancel()
    assert(stops == prior + 1)
    released()
end
assert(S.run("missing route event", wait))
frame()
zone = 8
frame()
released()
local D = require("mods.scenario-kit.dialogue")
assert(D.openShop and not D.shop and not package.loaded["mods.shop-kit.shop"])
assert(not hooks["player.step"] and not hooks["battle.end"])
Mod.Game.Choose = function() return 7 end
local answer, selected
Mod.Game.TakeChoice = function(ticket) assert(ticket == 7) return answer end
assert(S.run("selector", function() selected = D.choose("Pick", {"A", "B"}) end))
frame()
local before = held
local originalPrint = print
print = function(message) error("unexpected log: " .. message) end
for _ = 1, 3600 do frame() end
print = originalPrint
assert(before == held and not selected)
answer = 2
frame()
assert(selected == 2)
released()

assert(S.run("blocked", function()
    while true do S.pause("movement") end
end))
for _ = 1, 1799 do frame() end
local success, message = pcall(frame)
assert(not success and message:find("blocked @8: movement (1800 ticks)", 1, true))
released()

local I = require("mods.scenario-kit.interactions")
assert(not hooks["battle.end"] and not package.loaded["mods.actors.patrol"])
local map = I.map(zone)
local steps = 0
map:onStep(function() steps = steps + 1 assert(S.run("step", wait)) end)
map:onInteract(4, 6, wait)
map:npc(1):onTalk(wait)
-- The module was installed while loading. Simulate the first zone event.
emit("route.change", {zone=zone})
local function step(x) emit("player.step", {zone=zone, x=x, z=5}) end
step(0)
before = held
step(1)
assert(steps == 1 and held > before)
step(2)
S.cancel()
step(2)
assert(steps == 1)
released()
for _, target in ipairs({{zone=zone, x=4, z=6}, {zone=zone, object_id=1}}) do
    before = held
    assert(interact(target) and held > before and deferred)
    S.cancel()
    released()
end
assert(not package.loaded["mods.scenario-kit.quest"] and not package.loaded["mods.scenario-kit.codec"])
local combat = require("mods.scenario-kit.combat")
ok, err = pcall(combat.wildBattle, 25, 2)
assert(not ok and err:find("battle%-kit"))

-- The same scheduler also supports Battle Kit directly, without quests.
combat = require("mods.battle-kit.orchestrate")(S)
-- A wild encounter can take the field between confirmation and return
-- from the Repel prompt. Only native event boundaries are simulated.
Mod.Game.Ask = function() ready = false return 17 end
local confirmed
assert(S.run("repel", function() confirmed = D.ask("Use another Repel?") end))
frame()
emit("confirm.done", {ticket=17, answer=1})
frame()
emit("battle.start", {wild=1})
before = held
for _ = 1, 1801 do frame() end
assert(held == before and not confirmed and S.active() == "repel")
emit("battle.end", {wild=1, outcome=2})
frame()
assert(not confirmed)
ready = true
frame()
assert(confirmed == 1)
released()

Mod.Game.StartTrainerDuel = function() ready = false return true end
local outcome
assert(S.run("duel", function() outcome = combat.trainer(1, "Trainer") end))
frame()
before = held
emit("battle.end", {trainer_id={2}, outcome=2})
frame()
assert(before == held and not outcome)
emit("battle.end", {trainer_id={1}, outcome=1})
ready = true
frame()
assert(outcome == 1)
released()
Mod.Field.attachBattle = function() ready = false return 1 end
before = held
assert(combat.attachBattle({}, function() error("cancelled battle returned") end))
frame()
assert(before == held and deferred)
emit("map.warp")
emit("battle.end", {wild=1, outcome=1})
ready = true
released()
local locked, cleaned = true, ""
Mod.SceneLock = function(acquire)
    if acquire and locked then return false end
    locked = acquire
    return true
end
assert(not S.run("blocked", wait))
Mod.Field.attachBattle = function() error("attempted attachment without ownership") end
assert(not combat.attachBattle({}))
locked = false
Mod.Field.attachBattle = function() return 0 end
assert(not combat.attachBattle({}) and not locked)
for _, how in ipairs({"error", "warp", "finish"}) do
    cleaned = ""
    assert(S.run(how, function()
        S.onEnd(function() cleaned = cleaned .. "1" end)
        S.onEnd(function() cleaned = cleaned .. "2" end)
        if how == "error" then error("broken") end
        if how == "warp" then coroutine.yield() end
    end))
    assert(locked)
    local success = pcall(frame)
    assert(success == (how ~= "error"))
    if how == "warp" then emit("map.warp") end
    assert(not locked and cleaned == "21")
    released()
end
print("Standalone scene control OK")
