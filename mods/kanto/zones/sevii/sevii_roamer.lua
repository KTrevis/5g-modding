-- FireRed's sRoamerLocations, keyed by route number. Route 20 has two
-- matrices in Kanto. Keep one location when crossing the seam.
local zones = {429,440,451,454,471,515,518,495,514,509,521,524,527,
    530,533,536,539,542,740,741,725,748,750,468,469}
local links = {
    {2,21,22},{1,3,22},{2,4},{3,5,9,24},{4,6,7,8,9,24},
    {5,7,8,11},{5,6,8,16},{5,6,7,10,12},{4,5,10,24},{8,9,12},
    {6,12},{10,11,13},{12,14},{13,15},{14,18,19},
    {7,17},{16,18},{15,17,19},{15,18,20},{19,21},
    {1,20},{1,2,23},{22,2},{4,5,9},{24,9},
}
-- Preserve the original starter-dependent slot in older saves.
local beasts, pokemon = {244,245,243}, {}
for i=1,#beasts do
    pokemon[i] = {level=65, species=function(s)
        return beasts[((s.starterChoice1g or 1) + i - 2) % #beasts + 1]
    end}
end
-- Share the route graph and the single encounter roll, but unlock Latias separately.
local latias = 380
pokemon[4] = {prefix="latias", level=60, species=latias}
return require("mods.adventure.roamers").register {
    prefix="roamer", pokemon=pokemon, zones=zones, links=links,
    outdoor=require("geography").outdoor, aliases={[747]=20},
    enabled=function(s, species)
        if species==latias then return s.eonIntro end
        return species~=245 and s.seviiNetwork==7
    end,
}
