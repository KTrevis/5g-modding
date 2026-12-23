-- Lua CPU cost only. Run from the repository root with Lua 5.4.
local function bench(name, loops, fn)
    local times = {}
    fn()
    for i = 1, 21 do
        local start = os.clock()
        for _ = 1, loops do fn() end
        times[i] = (os.clock() - start) * 1e6 / loops
    end
    table.sort(times)
    print(("%-25s median %8.2f us   p95 %8.2f us"):format(name, times[11], times[20]))
end

local hooks, update, build, snapshot = {}, nil, nil, nil
Mod = {
    On = function(event, fn) hooks[event] = fn end,
    HasLibrary = function() return false end,
    OnPauseBuild = function(fn) build = fn end,
    Published = function() return {{data=snapshot}} end,
    Field = {Register=function() end, OnActorUpdate=function(fn) update = fn end},
    Game = {
        Zone=function() return 391 end,
        Actor=function(op, token, dir, _, x, z)
            if op == "spawn" then token = x end
            return 0, token, token, dir or 0, x or token, 0, z or 1
        end,
    },
}
local scene = require("mods.scenario-kit.scene")
local map = require("mods.scenario-kit.interactions").map(391)
local hits, step = 0, {zone=391, x=1, z=1}
for _ = 1, 64 do
    map:onStep(function() hits = hits + 1 end)
    map:onEnter(function() hits = hits + 1 end)
end
hooks["route.change"]({zone=391})
hooks["player.step"](step)
local function move()
    step.x = 3 - step.x
    hooks["player.step"](step)
end
move()
assert(hits == 128 and scene.entered == 391)
bench("step / 64 listeners", 2000, move)
bench("zone / 64 listeners", 2000, function() hooks["route.change"]({zone=391}) end)

local patrol = require("mods.actors.patrol")
local previous = 0
for _, count in ipairs({8, 32, 64}) do
    for i = previous + 1, count do
        local npc = assert(patrol.SpawnNPC{id="npc"..i, zone=391, sprite=11, x=i, z=1})
        assert(npc:Play(patrol.Move.loop({patrol.Move.wait(30)})))
    end
    previous = count
    bench("update / "..count.." actors", 300, update)
end

local codec = require("mods.scenario-kit.entries")
require("mods.quest-journal.main")
for _, count in ipairs({4, 100, 322}) do
    local quests = {}
    for i = 1, count do
        quests[i] = {id="quest"..i, title="Research "..i, description="Explore the coast.",
            status="ACTIVE", startZone=391, objectives={
                {id="fish", kind="catch", text="Catch a fish", current=1, total=3}}}
    end
    snapshot = codec.encode(quests)
    assert(build():find("Research "..count, 1, true))
    bench("journal / "..count.." quests", math.ceil(350 / count), build)
end
