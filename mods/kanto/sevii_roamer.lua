-- FireRed's sRoamerLocations, keyed by route number. Route 20 has two
-- matrices in Kanto. Keep one location when crossing the seam.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local s = Q.data
local zones = {429,440,451,454,471,515,518,495,514,509,521,524,527,
    530,533,536,539,542,740,741,725,748,750,468,469}
local links = {
    {2,21,22},{1,3,22},{2,4},{3,5,9,24},{4,6,7,8,9,24},
    {5,7,8,11},{5,6,8,16},{5,6,7,10,12},{4,5,10,24},{8,9,12},
    {6,12},{10,11,13},{12,14},{13,15},{14,18,19},
    {7,17},{16,18},{15,17,19},{15,18,20},{19,21},
    {1,20},{1,2,23},{22,2},{4,5,9},{24,9},
}
local routes = {[747]=20}
for i, zone in ipairs(zones) do routes[zone] = i end
local beasts = {244,245,243}
local rolled
local function active() return s.seviiNetwork==7 and not s.roamerDone end
local function relocate()
    local current = routes[s.roamerRoute]
    local pick = math.random(current and #zones-1 or #zones)
    if current and pick >= current then pick = pick+1 end
    s.roamerRoute = zones[pick]
end
local function move()
    local route = routes[s.roamerRoute]
    if not route or math.random(16)==1 then return relocate() end
    local options = {}
    for _, neighbour in ipairs(links[route]) do
        if neighbour ~= s.roamerOlder then options[#options+1] = neighbour end
    end
    s.roamerRoute = zones[options[math.random(#options)]]
end
for _,zone in ipairs(require("geography").outdoor) do
    Q.map(zone):onEnter(function(previous, reason)
        rolled = nil
        if not active() or (reason=="load" and s.roamerRoute) or previous==zone or (routes[zone]==20 and routes[previous]==20) then return end
        s.roamerOlder,s.roamerPrevious=s.roamerPrevious,routes[previous]
        move()
    end)
end
Mod.On("encounter.wild",function(e)
    rolled=nil
    if not active() or not routes[e.zone] or routes[e.zone]~=routes[s.roamerRoute]
        or (e.method~=G.ENCOUNTER_GRASS and e.method~=G.ENCOUNTER_SURF)
        or e.double_~=0 or e.species==0 then return end
    local species = beasts[s.starterChoice1g]
    if not species or math.random(4)~=1 then return end
    e.species, e.level = species, 50
    rolled=species
end)
-- Store only the fields used by Black's FIELD_ENCOUNT_InitRoamerPokemon.
-- The saved person and IVs stay stable even after a save/load or a flee.
Mod.OnRoamer(function(e)
    if not active() then return end
    -- The field can be unloaded while the battle runs. At settlement the
    -- engine has already checked the roaming flag on this battle.
    if e.finished==1 and e.species==beasts[s.starterChoice1g] and s.roamerIdentity then
        rolled=e.species
    end
    if not rolled or rolled~=e.species then return end
    if e.finished==0 then
        e.roaming=1
        if s.roamerIdentity then
            e.personality,e.ivs,e.nature,e.hp,e.status=string.unpack("<I4I4BI2I4",s.roamerIdentity)
            return
        end
    end
    s.roamerIdentity=string.pack("<I4I4BI2I4",e.personality,e.ivs,e.nature,e.hp,e.status)
end)
Mod.On("battle.end",function(e)
    local species=rolled
    rolled=nil
    if not species or e.wild~=1 then return end
    if e.outcome==G.OUTCOME_WIN or e.outcome==G.OUTCOME_CAUGHT
        or (s.roamerIdentity and string.unpack("<I2",s.roamerIdentity,10)==0) then
        s.roamerDone,s.roamerRoute,s.roamerIdentity=true,nil,nil
    else
        relocate()
    end
end)
