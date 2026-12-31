-- From the repository root, run lua mods/kanto/tests/sabrina.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, state, starts, bag, pos = {}, {}, {}, {}, {}
local saved, outcome, whiteouts, badge, awards, rewards = "", 0, 0, 0, 0, 0
local tick, interact, battle, rejectBadge, facing
local items = require("data.items")
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == items.tm46)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local teams = {
    Amanda = {{92,34},{93,34}}, Johan = {{64,31},{79,31},{122,31},{64,31}},
    Stacy = {{93,38}}, Tyron = {{122,34},{64,34}}, Tasha = {{92,33},{92,33},{93,33}},
    Cameron = {{79,33},{79,33},{80,33}}, Preston = {{80,38}},
    Sabrina = {{64,38},{122,37},{49,38},{65,43}},
}
local trainers = {
    [0] = {5,5,"Preston"}, {15,5,"Amanda"}, {25,5,"Johan"}, {5,14,"Stacy"},
    {15,14,"Sabrina"}, {25,14,"Tyron"}, {5,23,"Tasha"}, {25,23,"Cameron"}, {16,25},
}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Zone = function() return 477 end, FieldReady = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line)
            if pos.x == 14 and pos.z == 14 then assert(facing == 2) end
            return #line > 0
        end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 5) return true end

            assert(id == items.tm46 and state.gotTM46 and badge == 1)
            rewards = rewards + 1
            return true
        end,
        BadgeHas = function(id) assert(id == 5) return badge end,
        BadgeSet = function(id)
            assert(id == 5 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Sabrina" and 25 or ({26,33,34,42})[#teams[name]]))
            assert(class == (name == "Sabrina" and 110 or teams[name][1][1] >= 92 and teams[name][1][1] <= 93 and 36 or 35))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                assert(e.move1 and e.ability)
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes,
    position = function(i)
        local t = trainers[i]
        return {x=t[1], z=t[2], dir=facing or 1}
    end,
    control = function()
        return {Face = function(_, dir) facing = dir return true end, ApproachPlayer = yes, Stop = yes}
    end,
    sight = function(i, range, dir)
        assert(dir == 1 and range == 3)
        local t = trainers[i]
        local d = pos.z - t[2]
        if pos.x == t[1] and d > 0 and d <= range then return d end
    end,
})
local Q = require("mods.scenario-kit.quest")
require("mods.kanto.tests.support.maps")(false)
Q.state {fields = require("campaign.fields.sabrina_fields")}
require("zones.saffron.sabrina")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then return end
    end
    error("Scene stalled")
end
local function enter()
    emit("route.change", {zone = 477})
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter()
end
local function talk(i)
    pos = {x = trainers[i][1]-1, z = trainers[i][2]}
    assert(interact({zone = 477, object_id = i}))
    finish()
    assert(facing == 1)
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = 477, x = x, z = z})
    finish()
end
enter()
talk(8)
step(15,22)
step(15,9)
assert(not next(starts))
outcome = 1
step(15,8)
assert(not state.beatSaffronTrainer1 and whiteouts == 1)
outcome = 0
for i, id in ipairs({1,2,3,5,6,7,0}) do
    local t = trainers[id]
    step(t[1]+1, t[2] + 2)
    step(t[1], t[2] + 2)
    assert(state["beatSaffronTrainer" .. i])
    reload()
    talk(id)
    assert(starts[t[3]] == (id == 1 and 2 or 1))
end
outcome = 4
talk(4)
assert(not state.beatSabrina and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk(4)
assert(state.beatSabrina and badge == 0 and not state.gotTM46)
reload()
rejectBadge, bag.full = false, true
talk(4)
assert(badge == 1 and not state.gotTM46 and not bag[items.tm46])
reload()
bag.full = false
talk(4)
reload()
talk(4)
talk(8)
assert(awards == 1 and state.gotTM46 and bag[items.tm46] == 1 and starts.Sabrina == 2 and rewards == 1)
state.beatSaffronTrainer1 = nil
step(15,9)
step(15,8)
talk(1)
assert(starts.Amanda == 2)
for _, x in ipairs({13,17}) do
    assert(interact({zone = 477, x = x, z = 24}))
    finish()
end
print("Saffron Gym: seven trainers, sight, rotation, Sabrina, badge, TM109, retries and reloads OK")
