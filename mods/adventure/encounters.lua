-- Select a species and level with a single roll against cumulative limits.
-- Each campaign supplies the tables and the unit of probability.
local function rollEncounter(slots, limits)
    assert(#slots == #limits and #limits > 0, "missing encounter slot")
    local roll = math.random(limits[#limits])
    for i, limit in ipairs(limits) do
        if roll <= limit then return table.unpack(slots[i]) end
    end
end

return rollEncounter --[[@as RollEncounter]]
