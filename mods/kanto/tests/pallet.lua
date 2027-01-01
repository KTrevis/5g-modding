local healSounds = 0
-- Run from the repository root with lua mods/kanto/tests/pallet.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, bag, state, saved = {}, {}, {}, ""
local interact, tick
local position, facing, momDir = {x = 7, z = 4}, 1, 1
local zone, messages, grants, heals = 431, {}, 0, 0
local pending, selected, response, received
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) if id > 666 then return nil end return self[id] or 0 end
function bag:Add(id)
    assert((id == 442 or id == 17) and not self[id])
    if self.full then return false end
    self[id] = 1
    return true
end
function bag:Remove(id)
    assert(id == 17)
    if not self[id] then return false end
    self[id] = nil
    return true
end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        SetTileBlocked = yes,
        OnZoneEnter = function(zone) assert(zone == 428 or zone == 433) end,
        MoveProp = function() assert(received) return true end,
        SpawnNPC = function() return nil, "full" end,
        Zone = function() return zone end, FieldReady = yes,
        GetItem = function() return {pocket=1} end, ItemName = function() return "Potion" end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = position} end,
        GetPlayerFacing = function() return facing end,
        HoldDirections = function(dir)
            if dir then facing = dir end
            if zone == 433 and dir == 3 then position.x = position.x + 1 end
        end,
        ShowMessage = function(line) messages[#messages + 1] = line return true end,
        PlaySound = function(seq)
            assert(seq == 2110 and heals > healSounds)
            healSounds = healSounds + 1
            return true
        end,
        HealParty = function() heals = heals + 1 return true end,
        ShowReward = function(id, title, caption, jingle)
            if type(id) == "table" then
                assert(id.species == received and caption == "Lv. 5" and jingle == 1304)
            else
                assert(id == 442 and state.townMapReceived)
                grants = grants + 1
            end
            return true
        end,
        FieldMusic = function() return nil end,
        PartyCount = function() return 0 end,
        FlagSet = function(id, value) assert(received and id == 0x961 and value == 1) end,
        OpenStarterCase = yes,
        TakeStarterChoice = function() return table.remove(selected, 1) end,
        Choose = function(_, labels) assert(#labels == 5 or #labels == 1) return 7 end,
        TakeChoice = function() return table.remove(response, 1) end,
        Ask = function(text)
            assert(text:find("groom") or text:find("So! You want") or text:find("Withdraw a Potion"))
            pending = true
            return 92
        end,
        AddPartyMember = function(id, level) assert(not received and level == 5) received = id return true end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes,
    position = function()
        if zone == 430 then return {x = 9, z = 6, dir = momDir} end
    end,
    control = function()
        if zone == 433 then return nil, "absent" end
        assert(zone == 430)
        return {Face = function(_, dir) momDir = dir return true end, Stop = yes}
    end,
})
local Q = require("mods.scenario-kit.quest")
Q.state { fields = {
    leagueChampion = "boolean", groomingSteps = "number", readPalletSign = "boolean", metChen = "boolean", starterChoice1g = "number", blueBattleCompleted = "boolean",
    chenParcel = "string", rivalName = "string", townMapReceived = "boolean", daisyAdvice = "boolean", bedroomPotion = "boolean", pcPotions = "number", pcItems = "string",
} }
local names = require("zones.pallet.intro")
local rival = require("zones.pallet.starter")
require("zones.pallet.blue")
Q.register()

local function finish()
    for _ = 1, 100 do
        tick()
        if pending then
            pending = false
            emit("confirm.done", {ticket = 92, answer = table.remove(response, 1)})
        end
        if not Q.active() then return end
    end
    error("Scene stalled: " .. tostring(Q.active()))
end
local function talk(id)
    zone = id
    emit("route.change", {zone = id})
    assert(interact({zone = id, object_id = 0}))
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    finish()
end

-- Start in the bedroom without a cutscene. Keep names from older saves.
finish()
assert(#messages == 0 and names.rival() == "Blue")
state.rivalName = "Kai"
reload()
assert(#messages == 0 and names.rival() == "Kai")
local function withdraw()
    assert(interact({zone = 431, x = 3, z = 3}))
    finish()
end
response = {0, 1,1, 1,1, 1, 2,1, 1,1}
withdraw()
assert(not state.bedroomPotion and not bag[17])
bag.full = true
withdraw()
assert(not state.bedroomPotion and not bag[17])
bag.full = false
withdraw()
assert(state.bedroomPotion and bag[17] == 1)
reload()
withdraw()
assert(messages[#messages] == "There is nothing stored.")
withdraw()
assert(state.pcItems == string.pack("<I2I2",17,1) and not bag[17])
reload()
withdraw()
assert(state.pcItems == "" and bag[17] == 1)
talk(430)
assert(heals == 0)
talk(432)
assert(messages[#messages]:find("Kai") and grants == 0)
assert(interact({zone = 432, x = 7, z = 6}))
finish()
assert(messages[#messages]:find("big map"))
state.chenParcel, bag.full = "delivered", true
talk(432)
assert(not state.townMapReceived and grants == 0)
bag.full = false
talk(432)
assert(state.townMapReceived and grants == 1)
reload()
talk(432)
assert(grants == 1 and state.townMapReceived)
assert(messages[#messages]:find("Use the Town Map") and not interact({zone = 432, x = 7, z = 6}))
zone = 428
emit("route.change", {zone = 428, prev_zone = 432})
finish()
assert(interact({zone=428, x=46, z=264}))
finish()
assert(state.readPalletSign and messages[#messages]:find("Route 1"))
talk(432)
assert(messages[#messages]:find("give them a rest") and grants == 1)

state.leagueChampion = true
local mon = {Name=function() return "Pikachu" end, isEgg=1, friendship=250}
local oldChoose = Q.choosePokemon
Q.choosePokemon = function() return mon end
response = {0, 1, 1, 1}
talk(432)
assert(not state.groomingSteps)
talk(432)
assert(not state.groomingSteps and mon.friendship == 250)
mon.isEgg = 0
talk(432)
assert(state.groomingSteps == 256 and mon.friendship == 255)
reload()
talk(432)
assert(messages[#messages]:find("256 steps"))
for i=1,256 do emit("player.step",{zone=432,x=10,z=7+i%2}) end
assert(not state.groomingSteps)
talk(432)
assert(not state.groomingSteps and mon.friendship == 255)
Q.choosePokemon = oldChoose
for i = 1, 3 do
    emit("game.new")
    zone = 431
    finish()
    assert(names.rival() == "Blue")
    state.metChen = true
    received, selected, response = nil, {i % 3 + 1, i}, {0, 1}
    position = {x = 7, z = 5}
    zone = 433
    emit("route.change", {zone = zone})
    finish()
    assert(received == ({1, 4, 7})[i] and state.starterChoice1g == i)
    assert(rival().id == ({4, 7, 1})[i])
    assert(rival("red").id == ({7, 1, 4})[i])
    talk(430)
    assert(heals == i)
end
-- Ordinary visits, loading beside Mom and blacking out are distinct.
position = {x = 5, z = 8}
emit("route.change", {zone = 430, prev_zone = 428})
finish()
assert(heals == 3)
position = {x = 10, z = 6}
reload()
assert(heals == 3)
emit("route.change", {zone = 430, prev_zone = 429})
finish()
assert(heals == 4 and healSounds == 4 and facing == 2 and momDir == 1)
assert(messages[#messages]:find("looking great"))
print("Pallet Town scenes OK")
