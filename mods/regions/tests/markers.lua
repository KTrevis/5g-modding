-- Verify priority, style, destination and proximity without a cartridge.
local build = require("mods.regions.markers")
local rows = {
    {zone=8, x=10, y=12}, {zone=4, x=10, y=12},
    {zone=5, x=11, y=15}, {zone=6, x=11, y=15},
    {zone=3, x=15, y=16}, {zone=2, x=3, y=9},
}
local points = build({hoverRadius=6}, {{zone=3}, {zone=4}}, rows, {[2]=1,[4]=1})
assert(points[1].rank == 0 and points[1].focusedRank > points[2].rank)
assert(points[2].style == 0 and points[2].destination == 2 and points[2].size == 8)
assert(points[5].rank == 1 and points[5].destination == 1)
assert(points[4].rank == 0 and points[4].focusedRank < points[3].rank)
assert(points[6].style == 1 and points[6].size == 4 and points[3].style == 2)
for i, p in ipairs(points) do assert(p.zone == rows[i].zone and p.radius == 6) end

-- Compare the original DS row ordering against the published priorities
-- for every possible current marker, including overlapping cave floors.
local towns = require("mods.kanto.geography").towns
local markers, styles, byZone = {}, {}, {}
for line in io.lines("mods/kanto/kanto.txt") do
    local zone, x, y = line:match("^(%d+) (%d+) (%d+) ")
    local row = {zone=tonumber(zone), x=tonumber(x), y=tonumber(y)}
    markers[#markers+1], byZone[row.zone] = row, row
end
for line in io.lines("mods/kanto/map_markers.txt") do
    local id = line:match("^(%d+) = 1")
    if id then styles[tonumber(id)] = 1 end
end
local map = build({}, towns, markers, styles)
local function visible(order)
    local result, seen = {}, {}
    for _, row in ipairs(order) do
        local pos = byZone[row.zone]
        local key = pos.y * 256 + pos.x
        if not seen[key] then result[#result+1], seen[key] = row.zone, true end
    end
    return table.concat(result, ",")
end
for current = 0, #markers do
    local old, new = {}, {}
    for _, town in ipairs(towns) do old[#old+1] = town end
    if current > 0 then old[#old+1] = markers[current] end
    for i, p in ipairs(map) do
        old[#old+1] = markers[i]
        local rank = i == current and p.focusedRank or p.rank
        if rank > 0 then new[#new+1] = {zone=p.zone, rank=rank} end
        assert(p.radius == 8 and p.style == (p.destination and 0 or styles[p.zone] or 2))
    end
    table.sort(new, function(a,b) return a.rank < b.rank end)
    assert(visible(old) == visible(new), current)
end
