-- Run with lua mods/kanto/tests/victory.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local caught = 0
local backs = {1413,813,1610,2421}
local blocked, gates = {}, {1414,814,1510,2420}
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 751, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, messages = 0, 0
local focus, pulses, cries, sounds, light = false, 0, 0, 0, ""
local full
local badge, move, destination, won = 0, 0, nil, false
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = math.max(other, a.object - 0x8000 + 1)
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Play() self.z, self.state = self.z + 1, "done" return true end
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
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
        MoveProp = yes,
        SetTileBlocked = function(x,z,value) blocked[x*100+z] = value return true end,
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
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        DexCaught = function(id) assert(id == 146) return caught end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        FocusCamera = function(x, z, ticks)
            assert(ticks == 18)
            if focus then assert(x == pos.x and z == pos.z)
            elseif zone == 874 then assert(x == 15 and z == 11)
            else assert(blocked[x*100+z]) end
            focus = true
            return true
        end,
        FollowPlayer = function() focus = false end,
        PlaySound = function(id)
            if zone ~= 874 then assert(id==1370 or (id==1365 and focus)) return end
            assert(id == 1815 and focus)
            sounds = sounds + 1
        end,
        SetRadialLight = function(inner, outer, edge, data, dx, dz)
            if zone ~= 874 and outer > 0 then
                assert(not focus and dx==0 and dz==34 and data:byte(1)>data:byte(257))
                return
            end
            if outer == 0 then
                assert(inner == 0 and data == "")
            else
                pulses = pulses + 1
                assert(inner >= 0 and outer == inner + 86 and #data == 257)
                assert(edge ~= 0 and data:byte(1) == 0)
            end
            light = data
        end,
        PlayCry = function(id)
            assert(id == 146 and focus and pulses == starts*63 + 35)
            cries = cries + 1
        end,
        StartWildBattle = function(species, level, music)
            assert(species == 146 and level == 50 and music == 1143)
            assert(not focus and light == "" and pulses == (starts+1)*63)
            assert(cries == starts+1 and sounds == cries)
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
Q.state {fields = require("victory_fields")}
require("trainer").fight = function(_, _, _, party)
    assert(#party >= 1 and #party <= 5)
    return won
end
require("victory")
Q.register()
local function finish()
    for _ = 1, 200 do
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
enter(751)
local function push(i,x,z)
    local key = "victoryPlate"..i
    assert(blocked[gates[i]] and blocked[backs[i]])
    step(x,z)
    talk(key)
    assert(s[key] and not blocked[gates[i]] and not blocked[backs[i]])
    reload()
    assert(actors[key.."Rest"].z == z+2 and not actors[key] and not blocked[gates[i]] and not blocked[backs[i]])
end
local function refused()
    talk("victoryPlate1")
    assert(not s.victoryPlate1 and blocked[gates[1]])
end
step(8,18)
refused()
bag[423] = 1
refused()
badge = 1
refused()
move,answer = 70,0
refused()
answer = 1
step(7,19)
refused()
push(1,8,18)
full = true
talk("victoryItem1")
assert(not s.victoryItem1 and actors.victoryItem1)
full = false
talk("victoryItem1")
assert(s.victoryItem1 and bag[662] == 1)
step(14,16)
assert(not s.victoryTrainer1)
won = true
step(14,17)
step(14,16)
assert(s.victoryTrainer1)
enter(752)
assert(not actors.victoryPlate4 and blocked[gates[4]])
push(2,8,19)
enter(753)
push(3,10,8)
step(22,12)
talk("victoryDrop")
assert(s.victoryDrop and not actors.victoryDrop)
reload()
assert(not actors.victoryDrop and s.victoryDrop)
step(22,14)
assert(table.concat(destination,",") == "752,22,14")
enter(752)
reload()
assert(actors.victoryPlate4.z == 15 and s.victoryPlate1 and s.victoryPlate2 and s.victoryPlate3)
push(4,22,14)
enter(874)
answer = 0
talk("emberMoltres")
assert(starts == 0 and pulses == 0 and not focus)
answer = 1
s.beatMoltres = true
reload()
assert(not s.beatMoltres and actors.emberMoltres)
for _, outcome in ipairs({1,2,4,0}) do
    result = outcome
    talk("emberMoltres")
    assert(not s.beatMoltres)
    if outcome == 2 or outcome == 0 then
        assert(not actors.emberMoltres)
        reload()
        if outcome == 0 then
            assert(s.moltresDefeated and not actors.emberMoltres)
            s.moltresDefeated = nil
            reload()
        end
    end
    assert(actors.emberMoltres)
end
result, caught = 3, 1
talk("emberMoltres")
assert(starts == 5 and s.beatMoltres and not actors.emberMoltres)
enter(750)
for i = 1,4 do assert(not s["victoryPlate"..i]) end
assert(not s.victoryDrop)
enter(874)
assert(not actors.emberMoltres)
enter(752)
assert(blocked[gates[4]] and not actors.victoryPlate4)
step(24,22)
assert(interact {zone=zone, x=24, z=21})
finish()
assert(destination[1] == 752 and destination[3] == 19 and not s.victoryPlate4)
enter(751)
assert(not actors.victoryItem1 and s.victoryTrainer1 and blocked[gates[1]])
enter(753)
assert(actors.victoryDrop)
print("Victory Road OK")
