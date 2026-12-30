-- Kenon packs the first four weights into seven-bit fields. The fifth
-- receives everything left. Use the existing roll, even on a reroll.
local function pickFishingSlot(cast)
    local weights, roll = cast.weights, cast.roll
    for slot = 0, 3 do
        local weight = weights & 127
        if roll < weight then
            cast.slot = slot
            return
        end
        roll, weights = roll - weight, weights >> 7
    end
    cast.slot = 4
end

return pickFishingSlot --[[@as PickFishingSlot]]
