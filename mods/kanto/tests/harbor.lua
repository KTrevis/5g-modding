-- From the repository root, run lua mods/kanto/tests/harbor.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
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
local native, letter, last = {}, nil, nil
local function house(zone)
    native[zone] = native[zone] or {}
    return {
        npc = function(_, id)
            return {onTalk = function(_, fn)
                assert(not native[zone][id])
                native[zone][id] = fn
            end}
        end,
        onInteract = function(_, x, z, fn)
            assert(zone == 550 and (x == 5 or x == 6) and z == 5)
            letter = fn
        end,
    }
end
local Q = {
    player = player, data = state,
    say = function(text) assert(#text > 0) last = text end,
    ask = function() return answer end,
    map = function(id) return id == 465 and shop or house(id) end,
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
package.loaded["characters.actors"] = {onTalk = function(npc, fn) npc:onTalk(fn) end, place = function(spec) people[spec.id] = spec end}
require("zones.vermilion.harbor")
local chair, angler = people["fan-chair"].talk, people["harbor-angler"].talk
assert(clerk == counter)
answer = 0
chair()
angler()
clerk()
assert(last:find("Come back") and not next(state) and not next(stock))
answer = 1
clerk()
assert(last:find("afford") and not next(state) and not next(stock))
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
assert(door.sprite == 108 and door.zone == 545 and door.x == 134 and door.z == 284)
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
-- The two exchanges support refusal, a wrong species, a failed transaction
-- and a retry. The callback must never offer the same partner twice.
local selected
Q.choosePokemon = function() return selected, selected == nil and "empty" or nil end
for _, row in ipairs({
    {native[466][1], "tradedLola", 61, 124, "LOLA"},
    {people["verm-dux"].talk, "tradedDux", 21, 83, "DUX"},
}) do
    local exchange, flag, wanted, species, nickname = table.unpack(row)
    answer, selected = 0, nil
    exchange()
    assert(not state[flag])
    answer = 1
    exchange()
    assert(not state[flag])
    local tries, allow = 0, false
    selected = {species=25, Trade=function(_, offer)
        assert(offer.wanted == wanted and offer.species == species and offer.nickname == nickname)
        tries = tries + 1
        return allow
    end}
    exchange()
    assert(not state[flag] and tries == 0)
    selected.species, selected.isEgg = wanted, 1
    exchange()
    assert(tries == 0)
    selected.isEgg = 0
    exchange()
    assert(not state[flag] and tries == 1)
    allow = true
    exchange()
    exchange()
    assert(state[flag] and tries == 2 and last:find(nickname))
end
answer = 0
for i = 1, 8 do
    Q.choose = function(_, labels)
        assert(#labels == 8)
        return i
    end
    native[459][0]()
    assert(last:find(require("campaign.region").badgeNames[i]))
end
local pika, seel = people["fan-pikachu-owner"].talk, people["fan-seel-owner"].talk
pika()
assert(state.seelBoast)
seel()
assert(not state.seelBoast and last:find("attractive"))
seel()
assert(state.pikachuBoast)
pika()
assert(not state.pikachuBoast and last:find("twice"))
letter()
assert(last:find("Pippi"))
local cries = {}
Mod.Game.PlayCry = function(species) cries[species] = true end
for _, id in ipairs({"cerulean-coach", "cerulean-slowbro", "verm-machop", "verm-pidgey", "fan-pikachu", "fan-seel"}) do
    last = nil
    people[id].talk()
    assert(last, id)
end
assert(cries[80] and cries[66] and cries[16] and cries[25] and cries[86])
for key in pairs(state) do assert(require("campaign.fields.harbor_fields")[key] == "boolean") end
print("Vermilion Cut tree, Fan Club, Bicycle and Old Rod OK")

-- Newsletter, sample and milling are distinct steps. A full Bag never costs
-- a reader their sample or the contents of their jar.
require("characters.early_visitors")
local club, editor, mill = people["pewter-club"].talk, people["berry-editor"].talk, native[467][0]
answer = 0
club()
assert(not state.berryBulletin)
editor()
assert(last:find("Pewter") and not state.berryIssueClaimed)
answer = 1
club()
assert(state.berryBulletin)
answer = 0
editor()
assert(not stock[155])
answer, reject = 1, 155
editor()
assert(not state.berryIssueClaimed and not stock[155])
reject = nil
editor()
assert(state.berryIssueClaimed and stock[155] == 1)
editor()
answer = 0
mill()
assert(stock[155] == 1 and state.berryPowder == 0)
answer, reject = 1, items.potion
mill()
assert(not stock[155] and state.berryPowder == 1 and not stock[items.potion])
reject = nil
mill()
assert(stock[items.potion] == 1 and state.berryPowder == 0)
mill()
assert(last:find("samples"))
assert(people["cerulean-coach"].when() and not people["cerulean-coach-shade"].when())
state.gotSSTicket = true
for _, id in ipairs({"cerulean-coach","cerulean-slowbro"}) do
    assert(not people[id].when() and people[id .. "-shade"].when())
    assert(people[id].z ~= people[id .. "-shade"].z)
end
local aide = people["verm-aide"]
assert(aide.when())
aide.talk({Despawn=function() return true end})
assert(not aide.when())
state.leagueChampion = true
people["fan-reception"].talk()
assert(last:find("Daisy"))
print("Berry Club, mill, harbor residents and postgame OK")
local guide, ferry, sailed = people["verm-ferry"].talk, people["verm-pier"], 0
local position
function player:position() return position end
-- The gangway is blocked first, then the walk ends aboard.
function player:walkTo(x, z)
    assert(z == position.z or x == position.x, "walked through the sailor")
    assert(x ~= 165 or z ~= 323)
    position = {x=x, z=z}
end
Mod.Game.Warp = function(zone, x, z, dir)
    assert(zone == 828 and x == 23 and z == 4 and dir == 1)
    assert(position.x == 164 and position.z == 326)
    sailed = sailed + 1
    if sailed == 1 then return false, "destination" end
    return true
end
state.shipLeft = false
guide()
assert(last:find("S.S. Anne") and not ferry.when())
state.shipLeft, state.seviiTrip, answer = true, nil, 0
guide()
assert(last:find("Tri%-Pass") and ferry.when())
ferry.talk()
assert(sailed == 0 and last:find("Tri%-Pass"))
state.seviiTrip = 3
guide()
assert(last:find("bridge south") and sailed == 0)
ferry.talk()
assert(sailed == 0 and last:find("when you're ready"))
answer = 1
for i, point in ipairs({{164,323}, {165,322}, {165,324}}) do
    position = {x=point[1], z=point[2]}
    ferry.talk()
    assert(sailed == i and last:find(i == 1 and "blocked" or "Welcome aboard"))
end
print("Vermilion ferry directions, passes, retry and boarding OK")
