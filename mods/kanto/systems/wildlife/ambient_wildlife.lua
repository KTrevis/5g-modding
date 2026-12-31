if not Mod.Game.PoseDecoration then return end

local flock = require("systems.wildlife.ambient_pidgey")
local jump = require("systems.wildlife.ambient_magikarp")
local hide = require("systems.wildlife.ambient_rattata")

-- Zone, flock center, number of birds.
flock(429, 48, 248, 3)  -- Route 1
flock(440, 38, 144, 2)  -- Route 2, south of the forest
flock(471, 169, 114, 3) -- Route 5
flock(495, 202, 183, 2) -- Route 8
flock(533, 154, 373, 3) -- Route 15

-- Zone, takeoff X, water row, landing X, then the bank's trigger rectangle.
jump(428, 44, 273, 47, 42, 269, 49, 274)    -- Pallet Town
jump(434, 41, 183, 37, 37, 179, 42, 180)    -- Viridian City
jump(458, 141, 80, 146, 142, 77, 147, 78)   -- Cerulean City
jump(515, 140, 239, 135, 137, 241, 142, 242) -- Route 6
jump(575, 95, 202, 99, 96, 199, 99, 200)    -- Celadon City
jump(620, 86, 364, 81, 81, 360, 87, 361)    -- Fuchsia City

-- Zone, lookout tile, hiding place in the grass.
hide(440, 43, 86, 39, 86)   -- Route 2, north of the forest
hide(451, 107, 46, 106, 49) -- Route 3
hide(518, 138, 175, 136, 170) -- Route 7
hide(521, 190, 275, 189, 279) -- Route 11
hide(748, 28, 183, 24, 182) -- Route 22
