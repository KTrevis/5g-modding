local healSounds = 0
-- From the repository root, run lua mods/kanto/tests/tower_floors.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, state, bag, actors = {}, {}, {}, {}, {}
local zone, saved, player = 504, "", {name = "Ash"}
local tick, interact, battle, expected
local heals, losses, wins, outcome = 0, 0, 0, 0
local candles = 0
local function emit(event, data)
    for _, callback in ipairs(hooks[event] or {}) do callback(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    assert(spec.sprite == ((spec.id:match("^beatChanneler") or spec.id == "towerHealer") and 12570 or 110))
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, current in pairs(actors) do
        assert(actor.x ~= current.x or actor.z ~= current.z)
        actor.object = math.max(actor.object, current.object + 1)
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local levels = {23,24,22,24,23,22,23,22,24,22,22,24,24}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = function() end,
        GetPlayer = function() return player end, GetInventory = function() return bag end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end, SpawnNPC = spawn,
        ShowReward = function(id, title, subtitle, jingle)
            if type(id) == "table" then
                assert(zone == 506 and heals > candles and title == "Purified Ground")
                assert(jingle == 1300 and #id.rgba == id.width * id.height * 4)
                candles = candles + 1
            end
            if subtitle == "Hidden item" then assert(id == 40 and title == "Elixir" and state.towerHiddenElixir) end
            return true
        end,
        PartyCount = function() return 1 end, ShowMessage = yes,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() losses = losses + 1 return 0 end,
        PlaySound = function(seq)
            assert(seq == 2110 and heals > healSounds)
            healSounds = healSounds + 1
            return true
        end,
        HealParty = function() heals = heals + 1 return true end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and class == 36 and name ~= "")
            local count = expected == 5 and 2 or expected == 11 and 3 or 1
            assert(row == ({26,33,34})[count])
            for i = 0, count do
                local e = {trainer_id = row, index = i}
                emit("battle.trainer_mon", e)
                if i == count then assert(not e.species)
                else
                    assert(e.species == (expected == 7 and 93 or 92))
                    assert(e.level == levels[expected] and e.ability == 26 and e.move1 == 180 and e.move3 == 101)
                end
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.tower_floors_fields")}
local tower = require("zones.lavender.tower_floors")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            if outcome == 0 then wins = wins + 1 end
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    assert(entries[id]() ~= false)
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(key)
    assert(interact {zone = zone, object_id = actors[key].object})
    finish()
end
local function step(x, z)
    player.position = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter(504)
outcome, expected = 1, 1
step(11,7)
step(12,7)
assert(losses == 0)
step(13,7)
assert(losses == 1 and not state.beatChanneler1)
outcome = 0
local drops = {
    {towerRope = 78}, {towerElixir = 40, towerAwakening = 21, towerHpUp = 45},
    {towerNugget = 92}, {towerCandy = 50, towerAccuracy = 60},
}
for i, group in ipairs({{1,3}, {4,6}, {7,10}, {11,13}}) do
    enter(503+i)
    for n = group[1], group[2] do
        expected = n
        local id = "beatChanneler" .. n
        talk(id)
        reload()
        talk(id)
        assert(state[id] and wins == n)
    end
    for id, item in pairs(drops[i]) do
        bag.full = true
        talk(id)
        assert(actors[id] and not state[id])
        bag.full = false
        talk(id)
        assert(not actors[id] and bag:Count(item) == 1)
        reload()
        assert(not actors[id] and state[id])
    end
end
enter(506)
local stone = {zone = 506, x = 8, z = 15}
bag.full = true
assert(interact(stone))
finish()
assert(not state.towerHiddenElixir and bag:Count(40) == 1)
bag.full = false
assert(interact(stone))
finish()
reload()
assert(not interact(stone) and bag:Count(40) == 2 and state.towerHiddenElixir)
talk("towerHealer")
step(12,13)
step(13,13)
step(13,12)
step(14,12)
step(14,13)
assert(heals == 1 and healSounds == 0 and candles == 1)
step(12,13)
step(13,13)
assert(heals == 2 and candles == 1)
reload()
step(14,13)
step(13,13)
assert(heals == 2 and candles == 1)
step(12,13)
step(13,13)
assert(heals == 3 and candles == 1)
step(12,13)
enter(505)
enter(506)
step(12,13)
step(13,13)
assert(heals == 4 and healSounds == 2 and candles == 2)
for x = 12, 16 do
    for z = 11, 14 do
        assert(tower.purified(x,z) == (x >= 13 and x <= 14 and z >= 12 and z <= 13))
    end
end
print("Tower floors 3–6: 13 channelers, retries, eight pickups, healing and reload OK")
