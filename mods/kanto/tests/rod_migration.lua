-- Run from the repository root. Check the two added key items and the
-- first-ready callback used for both initial loads and in-game save changes.
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("items")
assert(items.oldRod == 665 and items.goodRod == 666 and items.superRod == 447)
local function read(path)
    local f = assert(io.open("mods/kanto/" .. path, "rb"))
    local result = f:read("a")
    f:close()
    return result
end
assert(read("eidos_mod.json"):match('"limit.items"%s*:%s*(%d+)') + 0 >= items.goodRod)
for id = 445, 447 do assert(not io.open("mods/kanto/a/0/2/4/" .. id, "rb")) end
for _, path in ipairs({"a/0/0/2/53.msg", "a/0/0/2/54.msg", "a/0/0/2/279.msg",
                       "a/0/0/2/280.msg", "eidos/tables/item_icons.txt"}) do
    local text = "\n" .. read(path)
    assert(not text:match("\n%s*44[567]%s*="))
    for id = 665,666 do assert(text:match("\n" .. id .. "%s*=%s*[^\n]+")) end
end
local shortcuts = {[items.oldRod]=26, [items.goodRod]=27}
for id = 665,666 do
    local data = read("a/0/2/4/" .. id)
    -- Same pocket, Y registration, discard protection, field use and sort
    -- priority as Black's Super Rod.
    assert(read("fishing_shortcuts.txt"):match("\n" .. shortcuts[id] .. " = " .. id .. "\n"))
    assert(#data == 36 and data:sub(9,11) == string.char(0x7f, 2, 18))
    assert(data:byte(16) == 1 and data:byte(17) == 2)
end

local bag = {[445] = 1, [446] = 1, [447] = 1}
local Q = {data = {}, player = {}}
local ready
function Q.onReady(callback) ready = callback end
function Q.player:hasItem(id) return (bag[id] or 0) > 0 end
function bag:Add(id, n)
    assert(not self[id] and n == 1)
    if self.full then return false end
    self[id] = 1
    return true
end
function bag:Remove(id, n)
    assert(self[id] == 1 and self[id + 220] == 1 and n == 1)
    if self.locked then return false end
    self[id] = nil
    return true
end
Mod = {Game = {GetInventory = function() return bag end}, Quest = function() return Q end}
require("rod_migration")
ready()
assert(bag[445] and bag[446] and not bag[665] and not bag[666]) -- unrelated items
Q.data.gotOldRod, bag.full = true, true
ready()
assert(bag[445] and not bag[665])
bag.full, bag.locked = false, true
ready()
assert(bag[445] and bag[665] and bag[446] and not bag[666])
Q.data.gotGoodRod, bag.locked = true, false
ready()
assert(not bag[445] and not bag[446] and bag[665] and bag[666] and bag[447])
ready() -- idempotent
bag[665] = nil
ready() -- a legacy rod could be discarded
assert(bag[665] and bag[666] and bag[447])
print("Rod IDs, records, text, icons and save migration OK")
