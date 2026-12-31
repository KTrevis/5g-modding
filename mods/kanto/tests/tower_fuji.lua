-- From the repository root, run lua mods/kanto/tests/tower_fuji.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, actors, bag = {}, {}, {}, {}, {}
local zone, saved, pos, facing, messages = 496, "", {}, 0, {}
local tick, interact, battle, ask, answer, warp, warpBlocked
local outcome, whiteouts, starts, rewards = 0, 0, {}, {}
local items = require("data.items")
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) return {dx, dz, n} end
end
local function spawn(spec)
    local n = tonumber(spec.id:match("^towerRocket(%d+)$"))
    if n then assert(spec.sprite == (n == 2 and 12551 or 12550)) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z, sprite = spec.sprite}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step[3] do
                self.x, self.z = self.x + step[1], self.z + step[2]
                assert(self.x ~= pos.x or self.z ~= pos.z)
                assert(self.x >= 12 and self.x <= 16)
                if self.z >= 15 then assert(self.x >= 13 and self.x <= 15) end
            end
        end
        assert(self.x == 13 and self.z == 18)
        self.state = "done"
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local currentParty
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = {x = pos.x, z = pos.z}} end,
        GetPlayerFacing = function() return facing end,
        HoldDirections = function(dir)
            if dir then assert(dir == 1) pos.z = pos.z + 1 end
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line) messages[#messages + 1] = line return true end,
        ShowReward = function(id) rewards[id] = (rewards[id] or 0) + 1 return true end,
        Ask = function() ask = true return 33 end,
        Warp = function(id, x, z, dir)
            assert(id == 498 and x == 7 and z == 8 and dir == 0)
            if warpBlocked then return false end
            warp = id
            return true
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(name == "Grunt" and class == (currentParty[1] == 26 and 121 or 120))
            local size = assert(({[26]=1,[33]=2,[34]=3,[42]=4})[row])
            assert(#currentParty == size + 1)
            for i = 1, size do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == currentParty[i+1] and e.level == currentParty[1])
                assert(e.ability and e.move1 and e.item == 0 and e.form == 0)
            end
            starts[#starts + 1], battle = name, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.tower_fuji_fields")}
require("zones.lavender.tower_fuji")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if ask then emit("confirm.done", {ticket = 33, answer = answer}) ask = nil end
        if not Q.active() then return end
    end
    error("Scene stalled: " .. tostring(Q.active()))
end
local function enter(id)
    local prev = zone
    zone, actors = id, {}
    emit("route.change", {zone = id, prev_zone = prev})
    assert(entries[id]() ~= false)
    finish()
    emit("player.step", {zone = zone, x = 0, z = 0})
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
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter(496)
answer = 0
talk("lavender-girl")
local no = messages[#messages]
answer = 1
talk("lavender-girl")
assert(no ~= messages[#messages])
talk("lavender-mourner")
talk("lavender-boy")
for _, tile in ipairs({{266,170}, {275,173}, {261,177}, {269,177}}) do
    assert(interact {zone = 496, x = tile[1], z = tile[2]})
    finish()
end
enter(498)
assert(not actors["home-fuji"])
talk("fuji-helper")
local before = messages[#messages]
talk("fuji-girl")
local girl = messages[#messages]
talk("fuji-psyduck")
talk("fuji-nidorino")
assert(interact {zone = 498, x = 7, z = 7})
finish()

enter(508)
talk("tower-fuji")
assert(not warp and not state.rescuedFuji)
step(14, 14)
assert(#starts == 0)
outcome, currentParty = 1, {25,41,41,42}
step(16, 13)
assert(whiteouts == 1 and not state.towerRocket1 and actors.towerRocket1)
reload()
outcome = 0
step(14, 13)
assert(state.towerRocket1 and not actors.towerRocket1)
reload()
assert(not actors.towerRocket1 and actors.towerRocket2)
currentParty = {26,109,96}
step(16, 12)
talk("towerRocket2")
assert(state.towerRocket2 and not actors.towerRocket2)
reload()
assert(not actors.towerRocket2 and actors.towerRocket3)
currentParty = {23,41,19,20,41}
step(13, 9)
assert(state.towerRocket3 and not actors.towerRocket3 and #starts == 4)
reload()
step(14, 9)
assert(not actors.towerRocket3 and not state.rescuedFuji and #starts == 4)
warpBlocked = true
talk("tower-fuji")
assert(not state.rescuedFuji and not warp)
warpBlocked = false
talk("tower-fuji")
assert(state.rescuedFuji and warp == 498 and not state.gotPokeFlute)
enter(warp)
reload()
talk("fuji-helper")
assert(messages[#messages] ~= before)
talk("fuji-girl")
assert(messages[#messages] ~= girl)
bag.full = true
talk("home-fuji")
assert(state.rescuedFuji and not state.gotPokeFlute and not rewards[items.pokeFlute])
reload()
bag.full = false
talk("home-fuji")
assert(state.gotPokeFlute and bag:Count(items.pokeFlute) == 1)
reload()
talk("home-fuji")
assert(bag:Count(items.pokeFlute) == 1 and rewards[items.pokeFlute] == 1)
enter(508)
assert(not next(actors))
print("Lavender, three guards, exits, rescue, flute, retries and reload OK")

-- Exercise both sides of the rescue flag, including the native rename rejection.
enter(500)
talk("lavender-caretaker")
assert(messages[#messages]:find("rest"))
state.rescuedFuji = nil
talk("lavender-caretaker")
assert(messages[#messages]:find("Team Rocket"))
local cried
Mod.Game.PlayCry = function(species) cried = species end
talk("lavender-cubone")
assert(cried == 104)
enter(499)
local mon = {isEgg=0, name="Pika", owned=false}
function mon:Name() return self.name end
function mon:Rename(text)
    if not self.owned then return false end
    self.name = text
    return true
end
local selected, input = mon, "Sparky"
Q.choosePokemon = function(_, label)
    if selected and label(selected) then return selected end
    return nil, "empty"
end
Q.textInput = function(_, limit) assert(limit == 10) return input end
answer=0
talk("lavender-name-rater")
assert(mon.name == "Pika")
answer=1
talk("lavender-name-rater")
assert(mon.name == "Pika" and messages[#messages]:find("original Trainer"))
mon.owned, mon.isEgg = true, 1
talk("lavender-name-rater")
assert(mon.name == "Pika")
mon.isEgg, input = 0, nil
talk("lavender-name-rater")
assert(mon.name == "Pika")
input = "Sparky"
talk("lavender-name-rater")
assert(mon.name == input and messages[#messages]:find(input))
print("Cubone and Name Rater: refusal, cancellation, egg, foreign and owned partner OK")
