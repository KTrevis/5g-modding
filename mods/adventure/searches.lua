-- Encounters rolled in Lua are absent from the zone's native table. Listing
-- them here lets a search device show them (mods/navdex/README.md)
-- and hand over the Pokemon it found.
local G = Mod.Game
local searches = {}
local lists, taken = {}, nil

-- slots = {{species, level}, ...}, limits = the cumulative thresholds of
-- mods/adventure/encounters.lua. method: "grass", or "floor" for any tile.
-- known hides the list until the player can identify what lives there.
function searches.list(zone, method, slots, limits, known)
    local previous, total, rows = 0, limits[#limits], {}
    for i, slot in ipairs(slots) do
        local share = (limits[i] - previous)*100/total
        previous = limits[i]
        rows[i] = ("%d %s %d 0 %d %d %d"):format(zone, method, slot[1], slot[2], slot[2],
            math.max(1, math.floor(share + 0.5)))
    end
    lists[#lists+1] = {known=known, text=table.concat(rows, "\n")}
end

function searches.publish()
    if not Mod.Publish then return end
    local shown = {}
    for _, list in ipairs(lists) do
        if not list.known or list.known() then shown[#shown+1] = list.text end
    end
    Mod.Publish("wild", table.concat(shown, "\n"))
end

function searches.active()
    if not Mod.Published then return false end
    for _, packet in ipairs(Mod.Published("navdex.search")) do
        if tonumber(packet.data) == G.Zone() then return true end
    end
    return false
end

local function onSpot(e)
    if not e or not Mod.Published then return false end
    local here = ("%d %d %d"):format(G.Zone(), e.x, e.z)
    for _, packet in ipairs(Mod.Published("navdex.spot")) do
        if packet.data == here then return true end
    end
    return false
end

-- Double the denominator so odd rates also drop by exactly half.
-- e is the step event. The searched Pokemon wins on its own tile.
function searches.rollStep(rate, scale, e)
    if onSpot(e) then return false end
    return math.random(searches.active() and scale * 2 or scale) <= rate
end

-- The Pokemon reached in this zone, once: species, level and battle traits.
function searches.take(zone)
    if not Mod.Published then return end
    for _, packet in ipairs(Mod.Published("navdex.battle")) do
        local n = {}
        for value in packet.data:gmatch("%d+") do n[#n+1] = tonumber(value) end
        if #n == 13 and n[2] == zone and n[1] ~= taken then
            taken = n[1]
            return n[3], n[4], {form=n[5], ability=n[6], shiny=n[7] == 1, ivs={table.unpack(n, 8, 13)}}
        end
    end
end

return searches --[[@as AdventureSearches]]
