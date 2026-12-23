-- Read the active regional badge bank and permanent Pokédex bits.
-- A missing bit is an unavailable Pokédex, not an uncaught species.
local G = Mod.Game
local progress = {}

function progress.hasBadges(count)
    for badge = 0, count - 1 do
        if G.BadgeHas(badge) ~= 1 then return false end
    end
    return true
end

function progress.caught(first, last)
    local total = 0
    for species = first, last do
        local bit = G.DexCaught(species)
        if bit ~= 0 and bit ~= 1 then return nil end
        total = total + bit
    end
    return total
end

return progress --[[@as RegionProgress]]
