-- Kenon reserves zone 65535 for the rod's Bag registration. The Super
-- Rod uses the live encounter data, so it only needs a weight row.
local function registerRods(spec)
    local items, members, codes = {}, {}, {}
    for key, value in pairs(spec.members) do
        local item, zone = (key >> 16) & 0xffff, key & 0xffff
        assert(item > 0 and item ~= spec.native, "invalid alternate rod")
        if zone == 0xffff then
            assert(value == 1, "invalid rod registration")
            items[item] = 1
        else
            assert(value >= 0 and value <= 65535, "invalid encounter member")
            members[key] = value
        end
    end
    for key in pairs(members) do
        assert(items[(key >> 16) & 0xffff], "missing rod registration")
    end
    for code, item in pairs(spec.shortcuts) do
        assert(code > 25 and code < 255, "reserved shortcut")
        assert(items[item] and not codes[item], "invalid or duplicate rod shortcut")
        codes[item] = code
    end
    Mod.ExportTable("rod_items", items)
    Mod.ExportTable("rod_members", members)
    Mod.ExportTable("rod_shortcuts", spec.shortcuts)
    Mod.ExportTable("rod_codes", codes)
    Mod.ExportTable("rod_weights", spec.weights)
    Mod.OnFishingSlot(spec.pick)
    if Mod.Publish then
        local ids = {}
        for item in pairs(items) do ids[#ids+1] = item end
        table.sort(ids)
        Mod.Publish("rods", table.concat(ids, " "))
    end
end

return registerRods --[[@as RegisterRods]]
