-- Run from the repository root with lua mods/kanto/tests/viridian.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, walls, messages = {}, {}, {}, {}, {}
local zone, payload, talk, tick, waiting, position
local choices, missingBadge, lessons = {}, 0, 0
local bag = {count = 0}
local rewards, wirelessClub = 0, 0
function bag:Add(id)
    assert(id == 17 or id == 412)
    if self.full then return false end
    self.count = self.count + 1
    return true
end
function bag:Count() return 0 end
local function emit(name, event)
    for _, fn in ipairs(hooks[name]) do fn(event) end
end

Mod = {
    Session = {},
    DeferReload = function() end,
    Storage = {
        Store = function(s) payload = s return true end,
        Load = function() return payload or "" end,
    },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = position} end,
        BadgeHas = function(index) return index ~= missingBadge and 1 or 0 end,
        Flag = function(id) assert(id == 0x73) return wirelessClub end,
        FlagSet = function(id, value)
            assert(id == 0x73 and value == 1 and wirelessClub == 0)
            wirelessClub = value
        end,
        FieldReady = function() return true end,
        Zone = function() return zone end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end,
        SpawnNPC = function(spec)
            assert(spec.zone == zone and not actors[spec.id])
            local actor = {object = 0x8000 + #actors, x = spec.x, z = spec.z}
            function actor:Despawn() actors[spec.id] = nil return true end
            function actor:Inspect() return self end
            function actor:IsValid() return actors[spec.id] == self end
            actors[spec.id], actors[#actors + 1] = actor, actor
            return actor
        end,
        SetTileBlocked = function(x, z, value)
            assert(zone == 434 and ((x >= 42 and x <= 45 and z == 161) or (x == 56 and z == 168)))
            walls[x] = value
            return true
        end,
        HoldDirections = function(dir)
            if dir then
                assert(dir == 1 and position.z == 166)
                position.z = position.z + 1
            end
        end,
        ShowReward = function(id, title, caption, jingle)
            if id == 412 then
                assert(title == "TM85" and caption == "Dream Eater" and bag.count == 3)
                return true
            end
            assert(id == 17 and title == "Potion" and caption == "Medicine")
            assert(jingle == (zone == 429 and 1302 or nil))
            assert(bag.count == rewards + 1)
            rewards = rewards + 1
            return true
        end,
        ShowMessage = function(text) table.insert(messages, text) return true end,
        Choose = function(_, labels) if #labels == 3 then return 8 end assert(#labels == 6) return 7 end,
        TakeChoice = function(ticket) if ticket == 8 then return 1 end assert(ticket == 7) return table.remove(choices, 1) end,
        Ask = function() waiting = true return 42 end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, interact, update)
    talk, tick = interact, update
end, {
    startBattle = function(id, level, profile)
        assert(profile.demo and profile.trainer and profile.frames == 100 and profile.ball == 4)
        assert(id == 13 and level == 5 and profile.instructor == 6)
        lessons = lessons + 1
        if lessons == 3 then return 0 end
        return 1
    end,
    position = function() return nil end,
    playerIdle = function() return true end,
})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {gotDreamEater = "boolean", viridianTreeCut = "boolean", viridianPotion = "boolean",
    route1Potion = "boolean", chenParcel = "string", blue = "string", starter = "string"}}
for _, id in ipairs({"starter", "blue"}) do
    Q.define {id = id, title = id, start = {zone = 433, scene = function() end},
        objectives = {{id = id, kind = "scene", text = id}}}
    Q.data[id] = "REWARDED"
end
package.loaded["zones.pallet.intro"] = {}
require("quests.parcel")
require("zones.viridian.viridian")
Q.register()

local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    tick()
    if entries[id] then assert(entries[id]() ~= false) end
end
local function finish(answer)
    for _ = 1, 20 do
        if not Q.active() then return messages[#messages] end
        tick()
        if waiting then
            waiting = false
            emit("confirm.done", {ticket = 42, answer = assert(answer)})
        end
    end
    error("Unfinished scene " .. Q.active())
end
local function speak(id, answer)
    assert(talk({zone = zone, object_id = actors[id].object}))
    return finish(answer)
end
local function reload()
    emit("save.begin")
    emit("game.new")
    assert(not Q.data.route1Potion)
    emit("save.load")
    enter(zone)
end

enter(429)
bag.full = true
assert(speak("sample"):find("too much") and not Q.data.route1Potion and bag.count == 0 and rewards == 0)
bag.full = false
assert(speak("sample"):find("Potion") and Q.data.route1Potion and bag.count == 1 and rewards == 1)
reload()
assert(speak("sample"):find("Balls") and bag.count == 1 and rewards == 1)
assert(speak("ledges"):find("Pallet Town"))
assert(talk({zone = zone, x = 45, z = 236}) and finish():find("Route 1"))

local function approach(x)
    position = {x = x, z = 166}
    emit("player.step", {zone = zone, x = x, z = 167, dir = 1})
    emit("player.step", {zone = zone, x = x, z = 166, dir = 0})
    finish()
    return position.z
end

enter(434)
for x = 42, 45 do assert(walls[x]) end
assert(actors.sleepy and not actors.coffee)
for n = 0, 7 do
    missingBadge = n
    enter(434)
    assert(walls[56] == (n < 7))
    assert(speak("viridian-elder"):find(n < 7 and "always closed" or "has returned"))
    local count = #messages
    position = {x = 56, z = 169}
    emit("player.step", {zone = zone, x = 56, z = 170})
    emit("player.step", {zone = zone, x = 56, z = 169})
    finish()
    assert(position.z == 169 and #messages == count)
    assert(not not talk({zone = zone, x = 56, z = 168}) == (n < 7))
    if n < 7 then assert(finish():find("doors are locked")) end
end
assert(speak("granddaughter"):find("Grandpa"))
assert(approach(43) == 167 and approach(44) == 167)
Q.data.chenParcel = "carrying"
enter(439)
for id = 5, 6 do
    assert(talk({zone = zone, object_id = id}) and finish():find("Prof. Oak"))
end
enter(434)
assert(walls[43] and approach(43) == 167)
assert(wirelessClub == 0)
Q.data.chenParcel = "delivered"
reload()
assert(wirelessClub == 1)
for x = 42, 45 do assert(walls[x] == false) end
assert(not actors.sleepy and actors.coffee)
assert(approach(43) == 166 and approach(44) == 166)
assert(speak("granddaughter"):find("Pewter City"))
Q.data.beatBrock = true
assert(speak("coffee", 1):find("Time is money"))
assert(messages[#messages - 1]:find("Boulder Badge"))
Q.data.beatBrock = nil
assert(speak("coffee", 0):find("weaken"))
assert(lessons == 1 and messages[#messages-1]:find("my own Poké Balls"))
assert(speak("coffee", 0):find("weaken") and lessons == 2)
assert(speak("coffee", 0):find("try again") and lessons == 3)
assert(not actors["lesson-weedle"] and not actors["lesson-ball"])
enter(439)
for id = 5, 6 do assert(not talk({zone = zone, object_id = id})) end
enter(434)
assert(actors.viridianTree.x == 41 and actors.viridianTree.z == 164)
assert(actors.viridianPotion.x == 40 and actors.viridianPotion.z == 164)
for _, actor in ipairs(actors) do
    assert(actor.x ~= 42 or actor.z ~= 164, "Keep the east approach to the tree open")
end
missingBadge = 1
assert(speak("viridianTree"):find("Cascade Badge") and actors.viridianTree)
missingBadge = 7
Mod.Game.GetParty = function()
    return {{isEgg = 0, move1 = 15, Name = function() return "Bulbasaur" end}}
end
Mod.Game.StartFieldMoveCutIn = function(slot) return slot == 1 end
speak("viridianTree", 0)
assert(actors.viridianTree and not Q.data.viridianTreeCut)
speak("viridianTree", 1)
reload()
assert(not actors.viridianTree and actors.viridianPotion)
bag.full = true
assert(speak("viridianPotion"):find("full") and actors.viridianPotion)
bag.full = false
assert(speak("viridianPotion"):find("Potion") and not actors.viridianPotion)
reload()
assert(not actors.viridianTree and not actors.viridianPotion and bag.count == 2 and rewards == 2)
assert(speak("viridian-boy"):find("Poké Balls"))
assert(speak("viridian-bugs", 1):find("Poison Sting"))
assert(speak("viridian-bugs", 0):find("OK then"))
bag.full = true
assert(speak("viridian-dreamer"):find("too much") and not Q.data.gotDreamEater)
bag.full = false
assert(speak("viridian-dreamer"):find("Dream Eater") and Q.data.gotDreamEater)
reload()
assert(speak("viridian-dreamer"):find("Snore") and bag.count == 3)
Mod.Game.PlayCry = function(species) assert(species == 21) end
enter(435)
assert(speak("viridian-speary"):find("Tetweet"))
assert(talk({zone = zone, x = 7, z = 3}) and finish():find("Speary"))
enter(436)
assert(talk({zone = zone, x = 5, z = 7}) and finish(0):find("trainers"))
assert(talk({zone = zone, x = 5, z = 7}) and finish(1):find("my notes"))
choices = {2, 5, 0}
assert(talk({zone = zone, x = 6, z = 2}) and finish():find("Ice Heal"))
assert(#choices == 0)
print("Viridian scenes OK")
