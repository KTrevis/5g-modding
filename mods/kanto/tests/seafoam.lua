-- Run with lua mods/kanto/tests/seafoam.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local caught = 0
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 742, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, messages = 0, 0
local focused, light, cries, sounds = false, "", 0, 0
local flow
local badge, move, destination, won = 0, 0, nil, false
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)

    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Play() self.z, self.state = self.z + 1, "done" return true end
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Move = {sequence = yes, down = yes},
        SpeciesLearns = function() return 0 end,
        BadgeHas = function(i) assert(i == 3) return badge end,
        StartFieldMoveCutIn = function(slot) assert(slot == 2) return true end,
        GetParty = function() return {{isEgg=1, move1=70}, {isEgg=0, move4=move, Name=function() return "Rocky" end}} end,
        Warp = function(id,x,z) destination = {id,x,z} return true end,
        Zone = function() return zone end, FieldReady = yes,
        ShowMessage = function()
            messages = messages + 1
            return true
        end,
        ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        SetWaterCurrent = function(x,z,w,h,dir,period,sw,sh)
            assert(period == (dir == 1 and 3 or 2) and sw == 32 and sh == 16)
            flow = table.concat({x,z,w,h,dir}, ",")
            return true
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        DexCaught = function(id) assert(id == 144) return caught end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        FocusCamera = function(x, z, frames)
            assert(frames == 20)
            assert((x == 16 and z == 9) or (x == pos.x and z == pos.z))
            focused = true
            return true
        end,
        FollowPlayer = function() assert(focused) focused = false end,
        SetRadialLight = function(inner, outer, edge, data)
            if outer == 0 then
                assert(inner == 0 and data == "")
            else
                assert(inner >= 0 and outer == inner + 86 and #data == 257)
                assert(edge ~= 0 and data:byte(1) == 0)
            end
            light = data
        end,
        PlaySound = function(id)
            if id == 1370 then return end -- rock landing below
            assert(id == 1717) sounds = sounds + 1
        end,
        PlayCry = function(id) assert(id == 144 and #light > 0) cries = cries + 1 end,
        StartWildBattle = function(species, level, music)
            assert(species == 144 and level == 50 and music == 1143)
            assert(not focused and light == "" and cries == starts+1 and sounds == cries)
            starts, battle = starts + 1, species
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.seafoam_fields")}
require("systems.trainers.trainer").fight = function(_, _, _, party)
    assert(#party >= 1 and #party <= 5)
    return won
end
require("zones.seafoam.seafoam")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {wild = 1, outcome = result})
            battle = nil
        end
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = nil end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    step(0, 0)
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end

local s = Q.data
local swept
function Q.player:walkTo(x, z)
    swept = {x, z}
    return true
end
local function checkStep(x, z, targetX, targetZ)
    swept = nil
    step(x, z)
    if targetX then
        assert(swept and swept[1] == targetX and swept[2] == targetZ)
    else
        assert(not swept)
    end
end
for count = 0, 2 do
    s.foamWest, s.foamEast = count >= 1 and 3 or nil, count == 2 and 3 or nil
    s.foamDeepWest, s.foamDeepEast = count >= 1 or nil, count == 2 or nil
    enter(745)
    assert(flow == (count == 2 and "15,4,0,24,1" or "15,4,2,24,1"))
    for z = 4, 27 do
        local bank = math.max(13, math.min(27, z + 3))
        checkStep(16, z, count < 2 and 19, bank)
        checkStep(15, z, count < 2 and 12, bank)
        checkStep(17, z)
    end
    enter(746)
    assert(flow == (count == 2 and "3,16,0,1,2" or "3,16,26,1,2"))
    for x = 3, 28 do
        checkStep(x, 16, count < 2 and math.max(3, x - 3), 19)
        checkStep(x, 17)
    end
    assert(messages == 0, "Surf must not open a dialogue")
end
s.foamWest, s.foamEast, s.foamDeepWest, s.foamDeepEast = nil, nil, nil, nil
assert(interact({zone = 746, x = 24, z = 21}))
finish()
assert(messages == 1, "The sign must remain readable")
enter(742)
step(20,9)
talk("foamWest0")
bag[423] = 1
talk("foamWest0")
badge = 1
talk("foamWest0")
move = 70
answer = 0
talk("foamWest0")
answer = 1
step(19,10)
talk("foamWest0")
assert(not s.foamWest)
step(20,9)
talk("foamWest0")
assert(s.foamWest == 1 and not actors.foamWest0)
reload()
assert(not actors.foamWest0 and actors.foamEast0)
step(20,11)
assert(destination[1] == 743 and destination[2] == 20)
enter(741)
assert(not s.foamWest)
for floor=0,2 do
    enter(742+floor)
    step(20,9+floor)
    talk("foamWest"..floor)
    step(26,9+floor)
    talk("foamEast"..floor)
    reload()
    assert(s.foamEast == floor+1 and s.foamWest == floor+1)
end
enter(745)
step(20,14)
talk("foamDeepWest3")
assert(s.foamDeepWest)
assert(flow == "15,4,0,24,1")
enter(746)
assert(flow == "3,16,26,1,2")
enter(747)
assert(not s.foamDeepWest and s.foamWest == 3 and s.foamEast == 3)
enter(745)
step(20,14)
talk("foamDeepWest3")
step(26,14)
talk("foamDeepEast3")
enter(741)
reload()
assert(s.foamDeepWest and s.foamDeepEast)
s.foamEast = 2
enter(747)
assert(not s.foamWest and not s.foamEast and s.foamDeepWest and s.foamDeepEast)
enter(746)
assert(flow == "3,16,0,1,2")
answer = 0
talk("seafoamBird")
assert(starts == 0 and cries == 0 and sounds == 0 and not focused)
answer = 1
s.beatArticuno = true
reload()
assert(actors.seafoamBird and not s.beatArticuno)
for _, outcome in ipairs({1,2,4,0,3}) do
    result = outcome
    if outcome == 3 then caught = 1 end
    talk("seafoamBird")
    reload()
    assert((not actors.seafoamBird) == (outcome == 3))
end
for i=1,20 do
    enter(i <= 10 and 740 or (i==11 or i==12 or i==14 or i==16) and 741 or 747)
    local key = "foamTrainer"..i
    won = false
    talk(key)
    assert(not s[key])
    won = true
    talk(key)
    reload()
    assert(s[key])
end
print("Seafoam OK")
