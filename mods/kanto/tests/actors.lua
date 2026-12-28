package.preload["mods.actors.patrol"] = function() return Mod.Game end
-- Run with lua mods/kanto/tests/actors.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local player, npc, actor = {}, {}, {}
local enter, turns = nil, 0
local function turn(self, dir)
    turns = turns + 1
    self.dir = dir
    return true
end
function npc:onTalk(talk, when) self.talk, self.when = talk, when end
function npc:position() return self end
npc.face = turn
function actor:Inspect() if self.valid then return self end end
function actor:IsValid() return self.valid end
actor.Face = turn
local Q = {
    player = {position = function() return player end},
    map = function() return {npc = function() return npc end} end,
}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game = {
    OnZoneEnter = function(_, callback) enter = callback end,
    GetNPC = function() return actor end,
}}
local actors = require("actors")
for _, person in ipairs({npc, actor}) do
    person.x, person.z, person.valid = 18, 9, true
    local function bind(action)
        actors.onTalk(npc, action, nil, person == actor and actor or nil)
    end
    for dir, delta in pairs({[0]={0,-1}, {0,1}, {-1,0}, {1,0}}) do
        player.x, player.z = 18 + delta[1], 9 + delta[2]
        local original = dir ~ 1
        person.dir, turns = original, 0
        bind(function() assert(person.dir == dir) end)
        npc.talk()
        assert(person.dir == original and turns == 2)
        person.dir, turns = dir, 0
        npc.talk()
        assert(turns == 0)
    end
    player.x, player.z = 18, 10
    person.dir = 0
    bind(function() person.dir = 3 end)
    npc.talk()
    assert(person.dir == 3)
    bind(function() person.x = 19 end)
    npc.talk()
    assert(person.dir == 1)
end
actor.x, actor.dir, turns = 18, 0, 0
actors.onTalk(npc, function(a) a.valid = false end, nil, actor)
npc.talk()
assert(turns == 1)
actor.valid = true
for _, sprite in ipairs({108, 110, 12566, 181, 12547, 206, 4240}) do
    actor.dir, turns = 0, 0
    actors.place {zone = sprite, sprite = sprite, id = "fixed", talk = function(a) assert(a == actor) end}
    enter()
    assert(npc.when())
    npc.talk()
    assert(turns == 0)
end
print("Direct talks: four directions, native and spawned NPCs, scripted turns, movement, despawn and scenery OK")

-- A blocked route or a visible transfer must hide the actor before releasing it.
local overlay, releases
Mod.Game.FieldOverlay = function(data) overlay = data end
local function checkExit(walked, transition, color)
    overlay, releases = "", 0
    Q.walk = function(a, _, timeout)
        assert(a == actor and timeout > 240)
        return walked
    end
    function actor:Despawn()
        if color then
            local rgb, alpha = string.unpack(">I3B", overlay, 9)
            assert(rgb == color and alpha == 255)
        else
            assert(overlay == "")
        end
        releases = releases + 1
        return true
    end
    local scene = coroutine.create(function() assert(actors.leave(actor, {}, transition)) end)
    repeat
        local ok, err = coroutine.resume(scene)
        assert(ok, err)
    until coroutine.status(scene) == "dead"
    assert(overlay == "" and releases == 1)
end
checkExit(true)
checkExit(false, nil, 0)
checkExit(true, "stairs", 0)
checkExit(true, "warp", 0xffffff)
print("Off-screen exits, blocked paths, stairs and teleporters OK")
