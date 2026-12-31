-- From the repository root, run lua mods/kanto/tests/moon.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, bag, actors = {}, {}, {}, {}, {}
local zone, saved, player = 451, "", {name = "Ash", money = 500}
local tick, interact, asking, answer, gift, battle, outcome
local music, changes = 1161, 0
local presented = {}
local naming, renamed
local expectedGruntClass, lastMessage
local faces = {}
local wins, losses, gifts, attempts = 0, 0, 0, 0
local function emit(event, data)
    for _, callback in ipairs(hooks[event] or {}) do callback(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    local grunt = tonumber(spec.id:match("^moonRocket(%d+)$"))
    if grunt then assert(spec.sprite == (grunt % 2 == 0 and 12551 or 12550)) end
    assert(zone == spec.zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, current in pairs(actors) do
        assert(actor.x ~= current.x or actor.z ~= current.z)
        actor.object = math.max(actor.object, current.object + 1)
    end
    assert(actor.object < 0x8010)
    actors[spec.id] = actor
    if spec.id == "moonRoute3_1" then
        actor.dir = spec.dir
        function actor:Face(dir)
            self.dir = dir
            table.insert(faces, dir)
            return true
        end
    end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Play(steps)
        assert(self == actors.moonScientist and state.moonFossil)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
            assert(self.x ~= player.position.x or self.z ~= player.position.z)
        end
        return true
    end
    return actor
end
local sizes = {[26] = 1, [33] = 2, [34] = 3, [42] = 4}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        FieldMusic = function() return music end,
        ChangeMusic = function(id)
            music, changes = id, changes + 1
            return true
        end,
        Move = {right = function(n) return {n,0} end, up = function(n) return {0,-n} end,
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = function() end,
        Money = function() return player.money end,
        MoneySet = function(n) player.money=n return 0 end,
        GetPlayer = function() return player end, GetInventory = function() return bag end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end, SpawnNPC = spawn,
        PartyCount = function() return 1 end,
        GetPartyMember = function(slot)
            assert(slot == 1 and gift == "party")
            return {species=129, Rename=function(_, name) renamed = name return true end}
        end,
        TextInput = function(_, limit) assert(limit == 10) naming = true return 77 end,
        ShowReward = function(id, title, caption, jingle)
            if type(id) == "table" then
                assert(id.species == 129 and title == "Magikarp" and caption == "Lv. 5" and jingle == 1304)
                assert(state.boughtMagikarp and player.money == 0)
                table.insert(presented, title)
            elseif title:find("Fossil") then
                assert(bag[id] == 1 and title == state.moonFossil .. " Fossil" and jingle == 1303)
                table.insert(presented, title)
            end
            return true
        end,
        ShowMessage = function(line) lastMessage = line return true end,
        Ask = function() asking = true return 43 end,
        GivePokemon = function(id, level)
            assert(id == 129 and level == 5 and player.money == 0)
            attempts = attempts + 1
            if gift then gifts = gifts + 1 end
            return gift
        end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() losses = losses + 1 return 0 end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle)
            for i = 1, sizes[row] + 1 do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                if i > sizes[row] then
                    assert(not e.species)
                else
                    assert(e.species and e.level and e.ability and e.move1)
                    if name == "Miguel" then
                        assert(class == 52 and sizes[row] == 3 and e.level == 12)
                        assert(e.species == ({88, 100, 109})[i])
                    elseif name == "Grunt" then assert(class == expectedGruntClass) end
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
Q.state {fields = require("campaign.fields.moon_fields")}
require("zones.moon.moon")
Q.register()
local items = require("data.items")
local function finish()
    for _ = 1, 150 do
        tick()
        if asking then
            assert(answer ~= nil)
            emit("confirm.done", {ticket = 43, answer = answer})
            asking, answer = false, gift == "party" and 1 or nil
        end
        if naming then
            naming = false
            emit("text_input.done", {ticket=77, cancelled=0, count=3, units={70,105,110}})
        end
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
    if entries[id] then assert(entries[id]() ~= false) end
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(key, choice)
    answer = choice
    assert(interact {zone = zone, object_id = actors[key].object})
    finish()
end
local function step(x, z)
    player.position = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter(451)
outcome = 1
local first = actors.moonRoute3_1
local visible, clear, approaches = false, false, 0
function first:SightDistance(range, dir)
    assert(range == 3 and dir == 3)
    return visible and 2 or nil
end
function first:ApproachPlayer(range, dir)
    assert(range == 3 and dir == 3)
    assert(music == 2154)
    approaches = approaches + 1
    return clear
end
step(90,42)
step(88,42)
assert(approaches == 0 and losses == 0 and changes == 0)
visible = true
step(90,42)
step(88,42)
assert(approaches == 1 and losses == 0 and music == 1161 and changes == 2)
clear = true
step(90,42)
step(88,42)
assert(approaches == 2 and changes == 4 and music == 1161)
assert(losses == 1 and not state.moonRoute3_1 and #faces == 0)
outcome = 0
-- Talking from the side turns the trainer, then restores the original pose.
player.position = {x = 86, z = 43}
talk("moonRoute3_1")
assert(#faces == 2 and faces[1] == 1 and faces[2] == 3)
assert(lastMessage == "You tore through it!")
step(90,42)
step(88,42)
assert(approaches == 2 and wins == 1)
reload()
talk("moonRoute3_1")
assert(lastMessage == "I caught these three back in the forest." and wins == 1)
assert(changes == 4)
function actors.moonRoute3_3:ApproachPlayer(range, dir)
    assert(range == 3 and dir == 2 and music == 2153)
    return true
end
step(87,45)
step(88,45)
assert(state.moonRoute3_3 and music == 1161 and changes == 6)
for i = 2, 8 do talk("moonRoute3_" .. i) end
assert(changes == 6)
assert(wins == 8)
enter(452)
talk("moonWalker")
enter(453)
talk("moonSalesman", 0)
player.money = 499
talk("moonSalesman", 1)
assert(attempts == 0 and player.money == 499)
player.money = 500
talk("moonSalesman", 1)
assert(attempts == 1 and player.money == 500 and not state.boughtMagikarp)
gift = "box"
talk("moonSalesman", 1)
reload()
talk("moonSalesman")
assert(player.money == 0 and gifts == 1 and state.boughtMagikarp)
enter(455)
for i = 1, 7 do talk("moonGround" .. i) end
bag.full = true
talk("moonPotion1")
assert(not state.moonPotion1 and actors.moonPotion1)
bag.full = false
for _, key in ipairs({"moonPotion1", "moonPotion2", "moonStone", "moonCandy", "moonRope", "moonWaterGun"}) do
    talk(key)
    assert(state[key] and not actors[key])
end
reload()
assert(bag[items.potion] == 2 and not actors.moonPotion1 and not actors.moonPotion2)
enter(456)
enter(457)
for i = 1, 4 do
    expectedGruntClass = i % 2 == 0 and 121 or 120
    talk("moonRocket" .. i)
end
talk("moonHpUp")
talk("moonMegaPunch")
assert(wins == 19)
outcome = 1
step(23,21)
step(22,21)
assert(losses == 2 and not state.beatMoonScientist)
outcome = 0
talk("moonDome")
assert(state.beatMoonScientist and wins == 20 and not state.moonFossil)
reload()
local before = saved
for _, name in ipairs({"Dome", "Helix"}) do
    saved = before
    emit("game.new")
    emit("save.load")
    enter(457)
    local key = "moon" .. name
    local item = name == "Dome" and items.domeFossil or items.helixFossil
    step(name == "Dome" and 21 or 22, 20)
    talk(key, 0)
    assert(not state.moonFossil and actors.moonDome and actors.moonHelix)
    bag.full = true
    talk(key, 1)
    assert(not state.moonFossil and actors.moonDome and actors.moonHelix)
    bag.full = false
    talk(key, 1)
    assert(state.moonFossil == name and bag[item] == 1 and not actors.moonDome and not actors.moonHelix)
    assert(actors.moonScientist.x == (name == "Dome" and 22 or 21) and actors.moonScientist.z == 20)
    reload()
    talk("moonScientist")
    assert(state.moonFossil == name and wins == 20 and not actors.moonDome and not actors.moonHelix)
    bag[item] = nil
end
assert(table.concat(presented, ",") == "Magikarp,Dome Fossil,Helix Fossil")
enter(454)
talk("moonRoute4")
talk("moonWhirlwind")
reload()
talk("moonRoute4")
assert(not actors.moonWhirlwind and bag[items.tm04] == 1 and wins == 21)
state.boughtMagikarp, gift, player.money = nil, "party", 500
enter(453)
talk("moonSalesman", 1)
assert(renamed == "Fin" and state.boughtMagikarp and player.money == 0)
print("Routes 3 and 4, Magikarp party nickname and PC, Mt. Moon and both fossils OK")
