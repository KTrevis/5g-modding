-- From the repository root, run lua mods/kanto/tests/pewter.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, bag, state = {}, {}, {}, {}
local zone, saved, actors, pos, collision = 440, "", {}, {}, {}
local battle, outcome, whiteouts, badge, awards, rejectBadge = nil, 0, 0, 0, 0, false
local tick, interact, held
local money, asking, answer, rejectDoors = 49, false, 1, false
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
local teams = {
    ["Brock"] = {{74,12}, {95,14}}, ["Liam"] = {{74,10}, {27,11}},
    ["Edwin"] = {{74,10}, {111,10}},
    ["Scout2"] = {{13,6}, {10,6}}, ["Scout3"] = {{13,7}, {14,7}, {13,7}}, ["Scout1"] = {{13,9}},
}
local starts, pickups, heals = {}, {}, 0
local challenges, music, party = 0, 2143, 1
local function move(dx, dz)
    return function(n) return {dx * n, dz * n} end
end
local function spawn(spec)
    if spec.id == "red-forest" then assert(spec.x == 10 and spec.z == 22 and pos.z == 24) end
    if spec.id == "gym-guide" then assert(spec.sprite == 82) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do actor.object = math.max(actor.object, other.object + 1) end
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do self.x, self.z = self.x + step[1], self.z + step[2] end
        if spec.id == "red-forest" then
            assert(self.z >= 21 and self.z <= 23 and (self.x == 9 or self.x == 10))
        else
            assert(self.x == 38 and self.z == 44 or self.x == 28 and self.z == 34)
        end
        self.state = "done"
        return true
    end
    function actor:Teleport(x, z)
        assert(self.x == 28 and self.z == 34)
        self.x, self.z = x, z
    end
    function actor:Face(dir) self.dir = dir return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
Mod = {
    OnFishingSlot = function(fn) assert(type(fn) == "function") end,
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        SetMoveReminder = function() end, RepelSteps = function() end,
        SetCustomFly = yes, TakeFlyRequest = function() end,
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = {x = pos.x, z = pos.z}} end,
        HoldDirections = function(dir)
            held = dir == nil
            if dir == 0 then pos.z = pos.z - 1 elseif dir == 1 then pos.z = pos.z + 1
            elseif dir == 2 then pos.x = pos.x - 1 elseif dir == 3 then pos.x = pos.x + 1 end
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Money = function() return money end,
        MoneySet = function(n) money = n return 0 end,
        Ask = function(text)
            assert(zone ~= 442, "Red must not offer a choice")
            asking = true
            return 42
        end,
        SetTileBlocked = function(x, z, value)
            assert(zone == 443 and x == 63 or zone == 444 and x == 13)
            if rejectDoors and z == 6 and not value then return false end
            collision[z] = value
            return true
        end,
        PartyCount = function() return party end,
        Flag = function(id) assert(id == 0x961 or id == 0x963) return 1 end,
        ShowMessage = function(text)
            assert(#text > 0)
            if text:find("Red holds up", 1, true) then
                assert(music == 2157)
                local red = actors["red-forest"]
                challenges = challenges + 1
                if pos.z == 24 then
                    -- Eidos can refresh placements while Red is still speaking.
                    assert(entries[442]() ~= false and actors["red-forest"] == red)
                    assert(red.x == pos.x and red.z == 23 and red.dir == 1)
                else
                    assert(red.dir == 2 and pos.x == 9 and pos.z == 22)
                end
            end
            return true
        end,
        ShowReward = function(id, title, subtitle)
            if type(id) == "table" then assert(zone ~= 442 and id.badge == 0) return true end

            if id == 628 then assert(state.gotTM34) return true end
            assert(bag[id] == 1 and not pickups[id] and subtitle == "Added to the Bag")
            pickups[id] = title
            return true
        end,
        BadgeHas = function(id) assert(id == 0) return badge end,
        BadgeSet = function(id)
            assert(id == 0 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        FieldMusic = function() return music end,
        ChangeMusic = function(id)
            if zone == 442 and id == 2157 then assert(music == 2143) end
            music = id
            return true
        end,
        PlaySound = function() return false end,
        HealParty = function() heals = heals + 1 return true end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class, theme)
            local key = name
            local scout = ({Sammy=1, Rick=2, Doug=3})[name]
            if scout then
                assert(class == 127) -- HeartGold's Bug Catcher
                key = "Scout" .. scout
            end
            if name == "Red" then
                assert(music == 2157 and theme == 2158)
                assert(row == 89 and class == 122 and heals == 0)
            elseif name == "Brock" then
                assert(row == 11 and class == 105)
            elseif name == "Liam" or name == "Edwin" then
                assert(row == (name == "Liam" and 616 or 617) and class == 74) -- Hiker, field sprite 64.
            else
                assert(row == ({26,33,34})[#teams[key]])
            end
            starts[key] = (starts[key] or 0) + 1
            for index, mon in ipairs(teams[key]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                if name == "Red" then
                    assert(e.ability == mon[3])
                    for slot = 1, 4 do assert(e["move"..slot] == (mon[3+slot] or 0)) end
                end
                if name == "Brock" and index == 2 then assert(e.move3 == 317) end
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
    position = function() return nil end,
    control = function() return {ApproachPlayer = yes, Stop = yes} end,
    sight = function(id, range, dir)
        assert(zone == 446)
        if id == 2 then
            assert(range == 1 and dir == 2)
            return pos.x == 7 and pos.z == 14 and 1 or nil
        end
        assert(id == 1 and range == 5 and dir == 3)
        if pos.x > 5 and pos.x <= 10 then return pos.x - 5 end
    end,
})
require("mods.kanto.tests.support.maps")(true)
dofile("mods/kanto/tests/support/tables.lua")
dofile("mods/kanto/main.lua")
local function finish()
    for _ = 1, 150 do
        tick()
        if asking then
            asking = false
            emit("confirm.done", {ticket = 42, answer = answer})
        end
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not require("mods.scenario-kit.quest").active() then return end
    end
    error("Scene stalled")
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
local function talk(id)
    assert(interact({zone = zone, object_id = id}))
    finish()
end
local function step(x, z, expectHold)
    held = false
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    -- The next movement is sampled before finish() runs the first scene tick.
    if expectHold ~= nil then assert(held == expectHold) end
    finish()
end

enter(440)
assert(interact({zone = zone, x = 41, z = 153}))
finish()
for _, id in ipairs({"forest-maze", "forest-rattata", "forest-habitats", "forest-bushes"}) do
    talk(actors[id].object)
end
enter(441)
talk(actors["route2-flash"].object)
talk(actors["route2-scientist"].object)
-- Native record 89 has no item and basic AI, unlike 491. Class 38 selects the VS introduction.
do
    local env = setmetatable({Mod = {Game = {CopyTrainer = function(name, source, slots, _, intro, seed)
        assert(name == "Red" and source == 89 and table.concat(slots, ",") == "1,2,3" and intro == 38 and seed == 89)
        return 616
    end}}}, {__index = _G})
    assert(assert(loadfile("mods/kanto/data/trainer_rows.lua", "t", env))()(89, "Red") == 616)
end
for choice, starter in ipairs({{7,8,67,33,39,145}, {1,8,65,33,45,73}, {4,8,66,10,45,52}}) do
    state.starterChoice1g, state.foughtRedForest = choice, false
    teams.Red = {{16,7,51,33,28}, starter, {25,9,9,84,45,39}}
    enter(442)
    local previous = challenges
    party = 0 -- Without a Pokémon, Red steps back.
    local lane = choice == 1 and 9 or 10
    step(lane, 25)
    assert(not actors["red-forest"] and challenges == previous)
    local attempts = starts.Red or 0
    step(lane, 24)
    local red = actors["red-forest"]
    assert(challenges == previous and (starts.Red or 0) == attempts and badge == 0 and awards == 0)
    assert(music == 2143 and red.x == 10 and red.z == 22 and red.dir == 1)
    assert(not state.foughtRedForest and heals == 0)
    outcome, party = ({Mod.Game.OUTCOME_LOSS, Mod.Game.OUTCOME_DRAW, Mod.Game.OUTCOME_WIN})[choice], 1
    step(lane, 25)
    step(lane, 24)
    assert(not state.foughtRedForest)
    if choice == 2 then
        pos = {x=9, z=22}
        talk(red.object)
    else
        enter(442)
        step(lane, 25)
        step(lane, 24)
    end
    assert(music == 2143)
    assert(challenges == previous + 1)
    assert(badge == 0 and awards == 0)
    assert(starts.Red == attempts + 1)
    if outcome ~= Mod.Game.OUTCOME_WIN then
        reload()
        assert(not state.foughtRedForest)
        outcome = Mod.Game.OUTCOME_WIN
        step(lane, 25)
        step(lane, 24)
        assert(starts.Red == attempts + 2)
    end
    assert(state.foughtRedForest and not actors["red-forest"])
    assert(heals == 0 and whiteouts == math.min(choice, 2))
    reload()
    assert(state.foughtRedForest and not actors["red-forest"])
end
whiteouts = 0
enter(442)
bag.full = true
talk(actors.forestBall.object)
assert(not state.forestBall and actors.forestBall and not next(pickups))
bag.full = false
for _, flag in ipairs({"forestBall", "forestPotion", "forestAntidote"}) do
    talk(actors[flag].object)
    assert(state[flag] and not actors[flag])
end
assert(pickups[4] == "Poké Ball" and pickups[17] == "Potion" and pickups[18] == "Antidote")
assert(bag[4] == 1 and bag[17] == 1 and bag[18] == 1)
step(43,57,false)
assert(not starts["Scout2"])
outcome = 1
step(44,57,true)
assert(whiteouts == 1 and not state.kenon_bug_catcher_1)
outcome = 0
step(45,57,true)
step(46,57,false)
assert(starts["Scout2"] == 2 and state.kenon_bug_catcher_1)
step(44,41,true)
step(8,34,false)
assert(state.kenon_bug_catcher_2 and not state.kenon_bug_catcher_3)
step(9,34,true)
reload()
assert(state.kenon_bug_catcher_3 and not actors.forestBall and not actors.forestPotion and not actors.forestAntidote)
talk(actors.kenon_bug_catcher_3.object)
assert(starts["Scout1"] == 1)

enter(443)
local moves = require("systems.field.field_moves")
local cut = moves.cut
moves.cut = function() return false end
talk(actors.museumTree.object)
assert(actors.museumTree and not state.museumTreeCut)
moves.cut = function() return true end
talk(actors.museumTree.object)
moves.cut = cut
assert(not actors.museumTree and state.museumTreeCut)
reload()
assert(not actors.museumTree and state.museumTreeCut)
assert(collision[46] and collision[47] and actors["pewter-guide"])
pos = {x=60,z=46}
answer = 0
talk(actors["pewter-guide"].object)
assert(pos.x == 60 and pos.z == 46)
answer = 1
talk(actors["pewter-guide"].object)
assert(pos.x == 37 and pos.z == 44)
for z = 46, 47 do
    step(61,z)
    step(62,z)
    assert(pos.x == 37 and pos.z == 44)
end
enter(446)
Mod.Game.DefineTrainer = function(name, class, party, line, ai, rate)
    assert((name == "Liam" or name == "Edwin") and class == 74)
    assert(ai == 7 and rate == 15)
    return name == "Liam" and 616 or 617
end
outcome = 1
step(7,23,false)
step(7,22,true)
assert(starts["Liam"] == 1 and not state.beatPewterTrainer)
-- The second Hiker leaves the entrance of the east loop open.
outcome = 0
step(7,15,false)
assert(not starts["Edwin"] and not state.beatPewterHiker)
step(7,14)
assert(starts["Edwin"] == 1 and state.beatPewterHiker)
state.beatPewterHiker, outcome = nil, 1
talk(0)
assert(not state.beatBrock and badge == 0 and whiteouts == 3)
outcome, bag.full, rejectBadge = 0, true, true
talk(0)
assert(state.beatBrock and state.beatPewterTrainer and state.beatPewterHiker and not state.gotTM34)
reload()
enter(443)
assert(badge == 0 and collision[46] and collision[47] and actors["pewter-guide"])
enter(446)
rejectBadge = false
talk(0)
assert(awards == 1 and badge == 1 and not state.gotTM34)
reload()
enter(443)
assert(not collision[46] and not collision[47] and not actors["pewter-guide"])
enter(446)
talk(1)
assert(starts["Liam"] == 1)
bag.full = false
talk(0)
reload()
talk(0)
assert(starts["Brock"] == 2 and awards == 1 and state.gotTM34 and bag[628] == 1)
assert(not state.vsSeeker and not bag[674])
local other = {trainer_id = 11, index = 0}
emit("battle.trainer_mon", other)
assert(not other.species)
enter(443)
for _, id in ipairs({"pewter-moon", "pewter-fan", "pewter-gardener", "pewter-museum-guide"}) do
    talk(actors[id].object)
end
enter(448)
talk(0)
local calls = 0
Mod.Game.PlayCry = function(species) assert(species == 32) calls = calls + 1 end
talk(1)
talk(actors["pewter-nidoran"].object)
assert(calls == 2)
enter(449)
talk(0)
enter(450)
talk(actors["pewter-teacher"].object)
talk(actors["pewter-catcher"].object)
pos = {x = 16, z = 10}
enter(444)
assert(collision[5] and collision[6])
local function tickets() talk(actors["museum-tickets"].object) end
tickets()
assert(money == 49 and not state.museumTicket)
money, answer = 50, 0
step(15, 5)
step(14, 5)
assert(money == 50 and pos.x == 15 and not state.museumTicket)
answer, rejectDoors = 1, true
tickets()
assert(money == 50 and collision[5] and collision[6] and not state.museumTicket)
rejectDoors = false
step(15, 6)
step(14, 6)
assert(money == 0 and state.museumTicket and not collision[5] and not collision[6])
enter(445)
for _, id in ipairs({"museum-moon", "museum-landing", "museum-space", "museum-daughter", "museum-father"}) do
    talk(actors[id].object)
end
enter(444)
talk(actors["museum-admirer"].object)
talk(actors["museum-researcher"].object)
reload()
tickets()
assert(money == 0 and state.museumTicket and not collision[5])
enter(443)
enter(444)
assert(not state.museumTicket and collision[5] and collision[6])
bag.full = true
talk(actors["museum-amber"].object)
assert(not state.gotOldAmber and not bag[103])
bag.full = false
talk(actors["museum-amber"].object)
assert(state.gotOldAmber and bag[103] == 1 and pickups[103] == "Old Amber")
reload()
talk(actors["museum-amber"].object)
assert(bag[103] == 1 and not interact({zone = 444, x = 24, z = 7}))
local student = {species = 129, form = 0, isEgg = 0, move1 = 1, move2 = 0, move3 = 0, move4 = 0,
    Name = function() return "Partner" end, IsValid = yes}
Mod.Game.GetParty = function() return {student} end
Mod.Game.Choose = function() return 7 end
Mod.Game.TakeChoice = function() return 1 end
Mod.Game.GetMove = function(move) assert(move == 69) return {pp = 20} end
Mod.Game.SpeciesLearns = function(species, form, move, level)
    assert(form == 0 and move == 69 and level == 0)
    return species == 151 and 2 or 0
end
local function tutor() talk(actors["museum-tutor"].object) end
tutor()
assert(not state.taughtSeismicToss and student.move2 == 0)
student.species, answer = 151, 0
tutor()
assert(not state.taughtSeismicToss and student.move2 == 0)
answer = 1
tutor()
assert(state.taughtSeismicToss and student.move2 == 69 and student.pp2 == 20)
reload()
student.move2 = 0
tutor()
assert(student.move2 == 0 and state.taughtSeismicToss)
pos = {x = 11, z = 8}
enter(444)
assert(money == 0 and state.museumTicket and not collision[5] and not collision[6])
state.foughtRedForest = false
enter(442)
assert(state.beatBrock and not actors["red-forest"])
print("Viridian Forest, Pewter Gym and museum OK")
