-- Run from the repository root. Check the two added key items and the
-- first-ready callback used for both initial loads and in-game save changes.
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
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
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.scenario-kit.scene"] = {onDisplay = function() end}
Mod = {Game = {GetInventory = function() return bag end, SetMoveReminder = function() end}}
local pick
Mod.OnFishingSlot = function(fn) pick = fn end
local snapshot = dofile("mods/kanto/tests/support/tables.lua")
require("systems.field.field_services")
for zone, code in pairs(Mod.ReadTable("field_margins")) do
    assert(snapshot.field_margins[zone] == code)
end
assert(snapshot.checkpoint_ids[0] == 0x8000 and not snapshot.checkpoint_ids[430])
assert(snapshot.checkpoint_site[0x8000] == (430 << 16 | 428))
assert(snapshot.checkpoint_mode[0x8000] == 2 and snapshot.checkpoint_tile[0x8000] == (10 << 16 | 6))
local centers = Mod.ReadTable("kanto_centers")
assert(snapshot.field_sprite_depth[749] == 1)
for zone, depth in pairs(snapshot.field_sprite_depth) do
    assert(zone >= 427 and (zone == 749 or centers[zone]) and depth == 1)
end
for zone, town in pairs(centers) do
    if zone > 0 then
        assert(snapshot.field_sprite_depth[zone] == 1)
        local id = 0x8000 | zone
        assert(snapshot.checkpoint_ids[zone] == id and snapshot.checkpoint_mode[id] == 1)
        assert(snapshot.checkpoint_site[id] == (zone << 16 | town) and snapshot.checkpoint_tile[id] == (7 << 16 | 12))
    end
end
for item, code in pairs(shortcuts) do
    assert(snapshot.rod_items[item] and snapshot.rod_codes[item] == code and snapshot.rod_shortcuts[code] == item)
end
for key, value in pairs(Mod.ReadTable("kanto_rods")) do
    if key & 65535 ~= 65535 then assert(snapshot.rod_members[key] == value) end
end
for key, value in pairs(Mod.ReadTable("kanto_weights")) do assert(snapshot.rod_weights[key] == value) end
require("campaign.rod_migration")
-- Check every published distribution, including empty and guaranteed slots.
for packed in read("fishing_weights.txt"):gmatch(" = (%d+)") do
    local weights, total = tonumber(packed), 0
    local counts = {0, 0, 0, 0, 0}
    for roll = 0, 99 do
        local cast = {weights=weights, roll=roll}
        pick(cast)
        counts[cast.slot+1] = counts[cast.slot+1] + 1
    end
    for i = 1, 4 do
        local expected = (weights >> ((i-1)*7)) & 127
        assert(counts[i] == expected)
        total = total + expected
    end
    assert(counts[5] == 100 - total)
end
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
assert(bag[445] and bag[446] and bag[665] and bag[666] and bag[447])
ready() -- idempotent
bag[665] = nil
ready() -- a legacy rod could be discarded
assert(bag[665] and bag[666] and bag[447])
print("Rod IDs, records, text, icons and save migration OK")
