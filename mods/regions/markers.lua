-- Build the two priority orders once, before the native overlay runs.
-- Keep the source order for hover ties and translation-independent lookups.
local function markers(region, towns, index, styles)
    local destinations, occupied, points = {}, {}, {}
    for i, town in ipairs(towns) do destinations[town.zone] = i end
    local focus = #towns + 1
    local radius = region.hoverRadius or 8
    for i, marker in ipairs(index) do
        local slot = destinations[marker.zone]
        local rank = slot or focus + i
        local point = {
            zone = marker.zone, destination = slot, rank = rank,
            focusedRank = slot or focus, radius = radius,
            style = slot and 0 or styles[marker.zone] == 1 and 1 or 2,
            size = slot and 8 or 4,
        }
        -- Only one symbol per pixel. A current floor can replace another
        -- floor of the same building, but never a Fly destination.
        local cell = marker.y * 256 + marker.x
        local previous = occupied[cell]
        if not previous or rank < previous.rank then
            if previous then previous.rank = 0 end
            occupied[cell] = point
        else
            point.rank = 0
        end
        points[i] = point
    end
    return points
end

return markers --[[@as BuildMapMarkers]]
