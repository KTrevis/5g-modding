-- From the repository root, run lua mods/kanto/tests/bridges.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 524, "", {x = 0, z = 0}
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
local caught, turns = 0, 0
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id:match("^cutRoute") then assert(spec.sprite == 108) end
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {dir = spec.dir, object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(dir)
        assert(spec.sprite ~= 108 and spec.sprite ~= 110)
        self.dir, turns = dir, turns + 1
        return true
    end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local teams = {
    Ned={22,118,60,118}, Hank={27,118}, Glen={29,32,33}, Lars={29,100,101},
    Neil={24,129,129}, Finn={21,60,90,118,116}, Chip={24,72,118},
    Perry={29,16,17}, Maya={24,16,52,19,25,52}, Gail={30,60,60}, Jo={27,16,52,16,17},
    Lena={28,118,60,116}, Reed={25,21,16,16,21,21}, Vera={27,19,25,19},
    Faye={29,35,52}, Bert={28,109,109,109}, Ari={26,16,17,21,22},
    Sol={28,16,84,17}, Ed={26,16,21,16,22}, Cal={29,17,22}, Ray={28,21,84,22},
    Lee={33,83}, Ben={29,21,22}, Mac={26,109,109,88,109}, Dale={28,88,88,109},
    Rick={29,109,89}, Hugh={29,109,88},
    Nora={28,44,43,43}, Amy={29,25,26}, Will={26,17,83,84,16}, Jay={28,85,84,84},
    Ivy={29,17,40}, Rose={29,1,2}, Dan={25,109,109,110,109,88}, Phil={28,109,88,110},
    Beth={33,35}, Tess={29,69,43,114},
}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        DexCaught = function(i)
            assert(i >= 1 and i <= 151)
            if not caught then return nil end
            return i <= caught and 1 or 0
        end,
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        BadgeHas = function(i) assert(i == 1) return badge end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Choose = function() return 7 end,
        TakeChoice = function(ticket) assert(ticket == 7) return 1 end,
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
Q.state {fields = require("campaign.fields.bridges_fields")}
require("zones.routes.bridges")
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
local function side(id)
    local actor, before = actors[id], turns
    local dir = actor.dir
    pos = {x = actor.x + (dir == 3 and -1 or 1), z = actor.z}
    talk(id)
    assert(turns == before + 2 and actor.dir == dir, id)
end
enter(714)
side("bridge-watch")
enter(716)
assert(interact({zone = zone, object_id = 0}))
finish()
assert(interact({zone = zone, x = 7, z = 5}))
finish()
enter(717)
for _, n in ipairs({false, 0, 49}) do
    caught = n
    side("bridge-aide")
    assert(not state.gotExpShare and not bag[items.expShare])
end
caught = 50
for _, row in ipairs({
    {717, "bridge-aide", "gotExpShare", items.expShare},
    {525, "bridge-angler", "gotSuperRod", items.superRod},
    {715, "bridge-swift", "gotTM39", items.tm39},
}) do
    local id, flag, item = row[2], row[3], row[4]
    enter(row[1])
    if flag ~= "gotTM39" then
        answer = 0
        side(id)
        assert(not state[flag] and not bag[item])
        answer = 1
    end
    failure = "full"
    side(id)
    assert(not state[flag] and not bag[item])
    failure = nil
    side(id)
    reload()
    side(id)
    assert(state[flag] and bag[item] == 1)
end
enter(525)
party[1] = {species=129, isEgg=1, personality=69, level=8, IsValid=yes, Name=function() return "Magikarp" end}
side("bridge-angler")
assert(not state.magikarpRecord and not bag[6])
party[1].isEgg, failure = 0, "full"
side("bridge-angler")
assert(not state.magikarpRecord and not bag[6])
failure = nil
side("bridge-angler")
assert(state.magikarpRecord == 669 and bag[6] == 1)
reload()
party[1].level = 15
side("bridge-angler")
party[1].personality = 30
side("bridge-angler")
assert(state.magikarpRecord == 669 and bag[6] == 1)
party[1].personality = 100
side("bridge-angler")
assert(state.magikarpRecord == 700 and bag[6] == 2)
party[1] = nil
for _, row in ipairs({
    {524, "gotTM16", items.tm16}, {524, "route12Iron", 47}, {533, "gotTM20", items.tm20},
}) do
    local flag, item = row[2], row[3]
    enter(row[1])
    failure = "full"
    talk(flag)
    assert(actors[flag] and not state[flag] and not bag[item])
    failure = nil
    talk(flag)
    reload()
    assert(not actors[flag] and state[flag] and bag[item] == 1)
end
for _, tile in ipairs({{524,258,255,25}, {527,210,335,49}, {527,201,337,51}}) do
    enter(tile[1])
    local event = {zone = zone, x = tile[2], z = tile[3]}
    failure = "full"
    assert(interact(event))
    finish()
    assert(not bag[tile[4]])
    failure = nil
    assert(interact(event))
    finish()
    reload()
    assert(bag[tile[4]] == 1 and not interact(event))
end
enter(524)
talk("cutRoute12Iron")
assert(actors.cutRoute12Iron)
badge, bag[items.hm01] = 1, 1
party[1] = {isEgg = 0, move4 = 15, Name = function() return "Bud" end}
for _, flag in ipairs({"cutRoute12Iron","cutRoute12Grass","cutRoute15","cutRoute15North"}) do
    enter(flag:match("^cutRoute12") and 524 or 533)
    answer = 0
    talk(flag)
    assert(actors[flag] and not state[flag])
    answer = 1
    talk(flag)
    reload()
    assert(not actors[flag] and state[flag])
end

enter(524)
step(266,217)
step(267,218)
assert(starts == 0)
for _, outcome in ipairs({1,4}) do
    result = outcome
    step(267,217)
    step(267,218)
    assert(not state.beatRoute12Trainer1)
end
assert(whiteouts == 2)
result = 0
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
for route = 12, 15 do
    enter(524 + 3 * (route - 12))
    for index = 1, route == 12 and 7 or 10 do
        local flag = "beatRoute" .. route .. "Trainer" .. index
        local actor, before = actors[flag], starts
        local v = vectors[actor.dir]
        step(actor.x + v[1], actor.z + v[2])
        assert(state[flag] and starts == before + 1, flag)
        reload()
        side(flag)
        assert(starts == before + 1, flag)
    end
end
assert(starts == 39)
print("Routes 12-15: 37 parties, loss/draw, four trees, nine rewards, 49/50, turns and reload OK")
