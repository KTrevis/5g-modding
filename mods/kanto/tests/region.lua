-- Simulate removing Pallet Town and reusing its former bit in another city.
package.path = "mods/kanto/?.lua;" .. package.path
local geo = {startZone=428, zones={428,434}, towns={{zone=434, bit=1}}}
package.loaded.geography = geo
local loadRegion = assert(loadfile("mods/kanto/region.lua"))
local ok, err = pcall(loadRegion)
assert(not ok and err:find("Starting zone", 1, true))
geo.towns[2] = {zone=428, bit=32}
local region = loadRegion()
assert(region.initialVisits == 32 and region.contains(428))
print("Starting Fly destination follows Pallet Town")
