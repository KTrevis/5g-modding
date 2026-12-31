-- Run from the repository root with lua mods/kanto/tests/item_pc.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local state, inventory, choices, answer, last = {}, {}, {}
local Q = {data=state}
function Q.choose(_, labels)
    local i = assert(table.remove(choices, 1))
    if i == 0 then return end
    assert(labels[i])
    return i
end
function Q.ask() return answer end
function Q.say(message) last = message end
function inventory:Count(id)
    if id <= 666 then return self[id] or 0 end
end
function inventory:Add(id, n)
    if self.full then return false end
    self[id] = self:Count(id)+n
    return true
end
function inventory:Remove(id, n)
    if self.locked or self:Count(id) < n then return false end
    self[id] = self[id]-n
    return true
end
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game={
    GetInventory=function() return inventory end,
    GetItem=function(id) return {pocket=id == 442 and 4 or id == 328 and 2 or 0} end,
    ItemName=function(id) return "Item" .. id end,
}}
local pc = require("systems.services.item_pc")
local function run(...)
    last, choices = nil, {...}
    pc()
    assert(#choices == 0)
end

state.bedroomPotion = true
run(1)
assert(last == "There is nothing stored.")
state.pcPotions = 7
inventory.full = true
run(1,1,2)
assert(not state.pcItems and state.pcPotions == 7)
inventory.full = false
run(1,1,3,1) -- two of seven
assert(inventory[17] == 2 and state.pcItems == string.pack("<I2I2",17,5) and not state.pcPotions)
inventory[4], inventory[442], inventory[328] = 15, 1, 1
local before = state.pcItems
inventory.locked = true
run(2,1,2)
assert(state.pcItems == before and inventory[4] == 15)
inventory.locked = false
run(2,1,2)
assert(inventory[4] == 0)
before = state.pcItems
answer = 0
run(4,1,2)
assert(state.pcItems == before)
answer = 1
run(4,1,2)
assert(inventory[4] == 0 and state.pcItems == string.pack("<I2I2",17,5))
run(2,1,2)
run(2)
assert(last == "There is nothing you can deposit.")
for id=1,10 do inventory[id] = 1 end
run(2,9,2)
assert(inventory[10] == 0 and inventory[9] == 1)
print("Item PC migration, quantities, restricted pockets, cancellation, failures and paging OK")
