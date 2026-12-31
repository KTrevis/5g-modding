-- Simulate removing Pallet Town and reusing its former bit in another city.
package.path = "mods/kanto/?.lua;" .. package.path
local geo = {startZone=428, zones={428,434}, towns={{zone=434, bit=1}}}
package.loaded["geography"] = geo
local loadRegion = assert(loadfile("mods/kanto/campaign/region.lua"))
local ok, err = pcall(loadRegion)
assert(not ok and err:find("Starting zone", 1, true))
geo.towns[2] = {zone=428, bit=32}
local region = loadRegion()
assert(region.initialVisits == 32 and region.contains(428))
print("Starting Fly destination follows Pallet Town")

-- The campaign owns numbering and labels. Test the shipped catalog against
-- its save-time index range and the map symbols against the current map.
local catalog = assert(io.open("mods/kanto/kanto.dex"))
assert(catalog:read("l") == "KANTO" and catalog:read("l") == "KANTO POKÉDEX")
for i = 1, 151 do assert(catalog:read("n") == i) end
assert(not catalog:read("n"))
catalog:close()
local routes, markers = {}, {}
for line in io.lines("mods/kanto/map_markers.txt") do
    local zone = line:match("^(%d+) = 1$")
    if zone then routes[zone] = true end
end
for line in io.lines("mods/kanto/kanto.txt") do
    markers[assert(line:match("^(%d+) "))] = true
end
for zone in pairs(routes) do assert(markers[zone], "missing map marker " .. zone) end
assert(routes["429"] and not routes["442"])
print("Regional Pokédex and route marker table OK")
