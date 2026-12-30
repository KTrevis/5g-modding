local bag = Mod.Game.GetInventory()
local id = assert(math.tointeger(args[2]), "bag count ID | add ID [count]")
assert(id > 0 and id <= 65535 and Mod.Game.GetItem(id), "invalid item")
if args[1] == "add" then
    local n = assert(math.tointeger(args[3] or 1), "expected an integer")
    assert(n > 0 and n <= 999 and bag:Add(id, n), "cannot add item")
else
    assert(args[1] == "count", "bag count ID | add ID [count]")
end
return assert(bag:Count(id), "item unavailable")
