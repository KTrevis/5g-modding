-- From the repository root, run lua mods/kanto/tests/west.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 495, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, whiteouts, badge = 0, 0, 0
local party, failure = {}, nil
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if failure then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id:match("^cutRoute8") then assert(spec.sprite == 108) end
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local teams = {
    Vic = {20,100,109,100,81}, Cyril = {22,60,60,61}, Emil = {22,88,89,88},
    Iris = {23,29,30}, Otis = {26,109}, Nell = {24,52,52,52}, Faye = {19,16,19,32,52,25},
    Roy = {24,58,37}, Lily = {22,35,35},
}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        BadgeHas = function(i) assert(i == 1) return badge end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        PartyCount = function() return #party end,
        StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
        GetParty = function() return party end, GetPartyMember = function(i) return party[i] end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name)
            local team = teams[name]
            assert(row == ({26,33,34,42,575})[#team - 1])
            for i = 2, #team do
                local e = {trainer_id = row, index = i - 2}
                emit("battle.trainer_mon", e)
                assert(e.species == team[i] and e.level == team[1] and e.move1 and e.ability)
            end
            starts, battle = starts + 1, row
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
Q.state {fields = require("campaign.fields.west_fields")}
require("zones.routes.west")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = result})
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

local items = require("data.items")
enter(495)
local function blocked()
    talk("cutRoute8East")
    assert(actors.cutRoute8East and not state.cutRoute8East)
end
blocked()
bag[items.hm01] = 1
blocked()
badge = 1
blocked()
party[1] = {isEgg = 1, move4 = 15, Name = function() return "Bud" end}
blocked()
party[1].isEgg, answer = 0, 0
blocked()
answer = 1
talk("cutRoute8East")
reload()
assert(state.cutRoute8East and not actors.cutRoute8East and actors.cutRoute8West)
talk("cutRoute8West")
reload()
assert(state.cutRoute8West and not actors.cutRoute8West and not actors.cutRoute8East)
for _, target in ipairs({{706,20,3,items.nugget},{706,44,3,40}}) do
    local id,x,z,item = table.unpack(target)
    enter(id)
    local tile = {zone = id, x = x, z = z}
    failure = "full"
    assert(interact(tile))
    finish()
    assert(not bag[item])
    failure = nil
    assert(interact(tile))
    finish()
    reload()
    assert(bag[item] == 1 and not interact(tile))
end
for _, sign in ipairs({{495,198,171},{518,129,180}}) do
    enter(sign[1])
    assert(interact({zone = zone, x = sign[2], z = sign[3]}))
    finish()
end
enter(705)
talk("west-shopper")
enter(704)
talk("west-hiker")
enter(495)
step(196,172) -- beyond Vic's sight line
step(195,171) -- one tile off the sight line
assert(starts == 0)
for _, outcome in ipairs({1,4}) do
    result = outcome
    step(195,172)
    step(196,172)
    assert(not state.beatRoute8Trainer1)
end
assert(whiteouts == 2)
result = 0
local tiles = {{193,172},{197,179},{233,174},{220,170},{222,171},{220,172},{222,173},{241,181},{245,176}}
for i, tile in ipairs(tiles) do
    local flag = "beatRoute8Trainer" .. i
    local before = starts
    step(table.unpack(tile))
    assert(state[flag] and starts == before + 1, flag)
    reload()
    step(table.unpack(tile))
    talk(flag)
    assert(starts == before + 1)
end
assert(starts == 11)
print("Routes 8 and 7: two trees, two signs, two travelers, two hidden items and nine battles OK")
