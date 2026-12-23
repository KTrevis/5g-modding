-- From the repository root, run lua mods/kanto/tests/harbor.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("items")
local people, stock, party, rewards, state = {}, {}, {}, {}, {}
local answer, badge, reject, counter, clerk = 1, 0
local player = {}
function player:hasItem(id) return stock[id] == 1 end
function player:receiveItem(id)
    assert(not stock[id])
    if reject == id then return false end
    stock[id] = 1
    return true
end
function player:handOverItem(id)
    assert(stock[id] == 1)
    stock[id] = nil
    return true
end
local bag = {Add=player.receiveItem, Remove=player.handOverItem}
function bag:Count(id) return stock[id] or 0 end
local shop = {}
function shop:npc(id) assert(id == 0) return self end
function shop:onTalk(fn) clerk = fn end
function shop:onInteract(x, z, fn) assert(x == 11 and z == 5) counter = fn end
local Q = {
    player = player, data = state,
    say = function(text) assert(#text > 0) end,
    ask = function() return answer end,
    map = function(id) assert(id == 465) return shop end,
    reward = function(id)
        assert(stock[id] and not rewards[id])
        rewards[id] = true
    end,
}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {On = function() end, Game = {
    GetInventory = function() return bag end,
    Zone = function() return 545 end,
    GetPlayer = function() return {name = "Test"} end,
    StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
    FieldReady = function() return true end,
    GetParty = function() return party end,
    BadgeHas = function(id) assert(id == 1) return badge end,
}}
package.loaded.actors = {onTalk = shop.onTalk, place = function(spec) people[spec.id] = spec end}
require("harbor")
local chair, angler = people["fan-chair"].talk, people["harbor-angler"].talk
assert(clerk == counter)
answer = 0
chair()
angler()
clerk()
assert(not next(state) and not next(stock))
answer, reject = 1, items.bikeVoucher
chair()
assert(state.heardFanClubStory and not state.gotBikeVoucher)
reject = nil
chair()
chair()
assert(state.gotBikeVoucher and stock[items.bikeVoucher])
answer = 0
counter()
assert(stock[items.bikeVoucher] and not state.gotBicycle)
answer, reject = 1, items.bicycle
counter()
assert(stock[items.bikeVoucher] and not state.gotBicycle)
reject = nil
counter()
clerk()
chair()
assert(state.gotBicycle and stock[items.bicycle] and not stock[items.bikeVoucher])
reject = items.oldRod
angler()
assert(not state.gotOldRod)
reject = nil
angler()
angler()
assert(state.gotOldRod and stock[items.oldRod])
local door = people["gym-tree"]
assert(door.sprite == 108 and door.zone == 545 and door.x == 129 and door.z == 286)
local actor = {attempts = 0}
function actor:Despawn()
    self.attempts = self.attempts + 1
    return not self.blocked
end
local function talk() door.talk(actor) end
talk()
assert(door.when())
stock[items.hm01] = 1
party[1] = {isEgg = 0, move4 = 15, Name = function() return "Test" end}
talk()
assert(door.when())
badge, party[1].isEgg = 1, 1
talk()
assert(door.when())
party[1].isEgg, answer = 0, 0
talk()
assert(door.when())
assert(actor.attempts == 0)
answer, actor.blocked = 1, true
talk()
assert(door.when())
actor.blocked = false
talk()
assert(not door.when() and state.clearedGymDoor and actor.attempts == 2 and stock[items.hm01])
for key in pairs(state) do assert(require("harbor_fields")[key] == "boolean") end
print("Vermilion Cut tree, Fan Club, Bicycle and Old Rod OK")
