-- From the repository root, run lua mods/kanto/tests/vermilion.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 551, "", 0, 0, 0, 0
local sounds = {}
local tick, interact, battle, rejectBadge, camera, blocked
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == 351)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    if spec.id == "verm-guide" then assert(spec.sprite == 135) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(dir) self.dir = dir end
    function actor:Play(plan)
        if blocked then return false end
        for _, step in ipairs(plan) do self.x, self.z = self.x + step[1], self.z + step[2] end
        assert(self.x == 9 and self.z == 7)
        return true
    end
    return actor
end
local teams = {
    Hugh = {{25,23}}, Kit = {{100,20}, {81,20}, {100,20}}, Finn = {{25,21}, {25,21}},
    ["Lt. Surge"] = {{100,21}, {25,18}, {26,24}},
}
Mod = {
    OnFishingSlot = function(fn) assert(type(fn) == "function") end,
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        SetCustomFly = yes, TakeFlyRequest = function() end,
        Move = {up = function(n) return {0,-n} end, right = function(n) return {n,0} end,
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash"} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        FocusCamera = function(x, z) assert(x == 6 and z == 8) camera = not blocked return camera end,
        GetCameraTarget = function() return {remaining = 0} end,
        FollowPlayer = function() assert(camera) camera = false end,
        PartyCount = function() return 1 end,
        Flag = function(id) assert(id == 0x961 or id == 0x963) return 1 end,
        ShowMessage = function(line) assert(#line > 0) return true end,
        PlaySound = function(id) table.insert(sounds, id) return true end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 2) return true end
            assert(id == 351 and state.gotTM24) return true end,
        BadgeHas = function(id) assert(id == 2) return badge end,
        BadgeSet = function(id)
            assert(id == 2 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Lt. Surge" and 22 or ({26,33,34})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                if mon[1] == 26 then assert(e.move1 == 85 and class == 20) end
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {position = function() return nil end, playerIdle = yes})
require("mods.kanto.tests.support.maps")(true)
dofile("mods/kanto/tests/support/tables.lua")
dofile("mods/kanto/main.lua")
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not require("mods.scenario-kit.quest").active() then return end
    end
    error("Scene stalled")
end
local function enter()
    actors = {}
    emit("route.change", {zone = zone})
    assert(entries[zone]() ~= false)
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter()
end
local function talk(id)
    assert(interact({zone = zone, object_id = id == 0 and 0 or actors[id].object}))
    finish()
end
local function bin(x, z)
    assert(interact({zone = zone, x = x, z = z}))
    finish()
end
local function step(x, z)
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter()
talk("verm-guide")
talk(0)
assert(not starts["Lt. Surge"] and actors["verm-marshal"].z == 8)
step(5, 17)
step(2, 15)
step(7, 11)
assert(not next(starts))
outcome = 1
step(4,17)
assert(not state.beatVermilionWorker and whiteouts == 1)
outcome = 0
talk("beatVermilionWorker")
step(3,15)
step(8,11)
reload()
talk("beatVermilionGentleman")
assert(starts.Finn == 2 and starts.Kit == 1 and starts.Hugh == 1)
for z = 12, 16, 2 do
    for x = 2, 10, 2 do
        if x ~= 6 or z ~= 14 then bin(x, z) end
    end
end
assert(not state.vermilionLocks)
bin(6,14)
reload()
assert(state.vermilionLocks == 1 and actors["verm-marshal"].z == 8)
bin(6,12)
assert(state.vermilionLocks == 0)
bin(8,14)
assert(state.vermilionLocks == 0)
bin(6,14)
bin(8,14)
assert(state.vermilionLocks == 2 and not camera and actors["verm-marshal"].x == 9)
reload()
bin(2,12)
assert(table.concat(sounds, ",") == "1365,1370,1365,1369")
assert(state.vermilionLocks == 2 and actors["verm-marshal"].x == 9)
outcome = 1
talk(0)
assert(not state.beatSurge and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk(0)
assert(state.beatSurge and badge == 0 and not state.gotTM24)
reload()
rejectBadge, bag.full = false, true
talk(0)
assert(badge == 1 and not state.gotTM24 and not bag[351])
reload()
bag.full = false
talk(0)
reload()
talk(0)
assert(starts["Lt. Surge"] == 2 and awards == 1 and state.gotTM24 and bag[351] == 1)

-- A failed camera request or interrupted marshal movement must not trap the player.
emit("game.new")
enter()
blocked = true
bin(6,14)
bin(8,14)
assert(state.vermilionLocks == 2 and not camera and not actors["verm-marshal"])
print("Vermilion Gym locks, trainers and rewards OK")
