local Q = require("mods.scenario-kit.quest")
local effects = require("mods.visual-effects.field")

effects.doors{openAt=1, closedAt=2.5, travel=1536, smooth=true}

-- Particles say something about the place: blossom, damp woods, ice, embers. The
-- sea routes, harbors and stone cities stay bare on purpose. So do rooms, where
-- particles would float over the black around the walls.
local blossom, foliage = {0xffb7cf, 0xffd3e0, 0xf99bbd}, {0xe8cf5a, 0xc4e36a, 0xeba552}
local function petals(count, time)
    return {shape="petal", count=count, colors=blossom, dx=.42, dy=.24, sway=9, time=time}
end
local function leaves(count, time)
    return {shape="leaf", count=count, colors=foliage, dx=.2, dy=.3, sway=12, time=time}
end
local function fireflies(count)
    return {shape="firefly", count=count, colors={0xe6ff7a, 0xc8f56a}, sway=16, alpha=235, time="night"}
end
local function motes(count, ...)
    return {shape="mote", count=count, colors={...}, dx=.05, dy=-.06, sway=10}
end
local function snow(count)
    return {shape="snow", count=count, colors={0xffffff, 0xe2f4ff}, dx=-.14, dy=.3, sway=10, alpha=225}
end
local function embers(count)
    return {shape="ember", count=count, colors={0xff6a1e, 0xff9a2a, 0xe63c1a}, dx=.08, dy=-.34, sway=10, alpha=235}
end
local function ash(count)
    return {shape="snow", count=count, colors={0x7a726e, 0x9a918b}, dx=.16, dy=.14, sway=12, alpha=170}
end
local function sand(count)
    return {shape="sand", count=count, colors={0xfff6dc, 0xb98a48, 0xe8c07a}, dx=2.1, dy=.16, sway=5, alpha=230}
end
local function mist(count, color)
    return {shape="mist", count=count, colors={color}, dx=.12, dy=-.03, sway=14, alpha=255}
end
-- Restrict layers to a part of a large map.
local function only(where, ...)
    local layers = {...}
    for _, layer in ipairs(layers) do layer.where = where end
    return table.unpack(layers)
end
-- Each zone gets its own layers, since `only` writes into them.
local function place(zones, layers)
    for _, zone in ipairs(zones) do Q.map(zone):onIdle(effects.ambient(layers(zone))) end
end
local function range(first, last)
    local out = {}
    for zone = first, last do out[#out+1] = zone end
    return out
end

-- Open country. Fewer petals fly at night, when the fireflies come out.
place({428}, function() return {petals(28, "day"), petals(12, "night"), fireflies(18)} end)
place({429, 468, 469, 471, 515, 518, 521}, function()
    return {petals(20, "day"), leaves(10, "day"), petals(10, "night"), fireflies(20)}
end)
-- Viridian, Route 2, Routes 8, 13 to 15 and 22.
place({434, 440, 495, 527, 530, 533, 748}, function()
    return {leaves(18, "day"), leaves(8, "night"), fireflies(20)}
end)
-- The pier of Route 12 and Cycling Road: a few leaves on a stronger wind.
place({524, 536, 539, 542}, function()
    return {{shape="leaf", count=14, colors=foliage, dx=.75, dy=.2, sway=9}}
end)
-- Cerulean, Celadon and Fuchsia.
place({458, 575, 620}, function() return {petals(16, "day"), petals(8, "night")} end)
place({442}, function()
    return {leaves(20, "day"), leaves(10, "night"), fireflies(24),
        {shape="mote", count=14, colors={0xfff594}, dx=.12, dy=.06, time="day"}}
end)
-- The Safari Zone, Berry Forest and Pattern Bush.
place({680, 681, 682, 683, 887, 888}, function()
    return {leaves(18, "day"), leaves(8, "night"), fireflies(26),
        {shape="mote", count=12, colors={0xfff594}, dx=.12, dy=.06, time="day"}}
end)
-- Bare mountain roads: dust on the wind. Snow only reaches Indigo Plateau.
place({451, 452, 454, 509, 514, 750}, function()
    return {{shape="sand", count=14, colors={0xfff2cf, 0xc9a26a}, dx=1.1, dy=.1, sway=6, alpha=150}}
end)
place({754}, function() return {snow(26)} end)
-- Mt. Silver: dust at its foot, leaves on the lower side, then snow up to the summit.
place({968, 969}, function() return {{shape="sand", count=10, colors={0xfff2cf, 0xc9a26a}, dx=.9, dy=.1, sway=6, alpha=130}} end)
place({971}, function() return {snow(30)} end)
place({972}, function() return {leaves(12, "day"), leaves(6, "night")} end)
place({977}, function() return {snow(46)} end)
place({496}, function() return {mist(9, 0xd9ccf2), motes(10, 0xe4d8ff)} end)

-- Caves. Fallen rock hangs in the air, and each cave has its own light.
place({455, 456, 751, 752, 753, 890, 970, 973, 974, 975, 976}, function() return {motes(16, 0xd8dde6, 0xb9c0cc)} end)
place({457}, function() return {motes(22, 0xe6dbff, 0xc9b4ff)} end)
place({640, 641, 642}, function() return {motes(16, 0xe0c39a, 0xc9a271)} end)
-- Rock Tunnel is pitch black until Flash lights it.
place({512, 513}, function()
    return {only(function() return Q.data.tunnelLit end, motes(16, 0xd8dde6, 0xb9c0cc))}
end)
place({763, 764, 765}, function(zone)
    return {motes(20 + (zone-763)*4, 0xa8e4ff, 0xc4b0ff, 0xe8f6ff), mist(5, 0x9fc4ff)}
end)
-- The Seafoam Islands grow colder on the way down to Articuno.
place(range(742, 746), function(zone) return {snow(14 + (zone-742)*5), motes(8, 0xd4faff)} end)
place(range(883, 886), function() return {snow(26), motes(8, 0xd4faff)} end)

-- Fire. Cinnabar lies under its volcano, and Mt. Ember still burns.
place({726}, function() return {ash(14)} end)
place({870}, function() return {ash(14), only(function(_, z) return z < 34 end, embers(26))} end)
place({874}, function() return {embers(48), ash(14)} end)
place(range(871, 873), function() return {embers(30)} end)
place(range(875, 882), function(zone) return {embers(28 + (zone-875)*2)} end)
place({889}, function() return {mist(16, 0xffffff)} end)

-- The Sevii Islands. One map holds a whole island.
place({810}, function()
    return {only(function(_, z) return z >= 124 end, petals(14)),
        only(function(_, z) return z < 34 end, ash(12)), only(function(_, z) return z < 34 end, embers(22))}
end)
place({811}, function() return {petals(16, "day"), petals(8, "night"), fireflies(16)} end)
place({812}, function() return {leaves(18, "day"), leaves(8, "night"), fireflies(20)} end)
-- The cold of Icefall Cave slips out of its mouth.
place({813}, function()
    local function cold(x, z) return x >= 38 and z < 38 end
    return {only(cold, snow(18)), only(function(x, z) return not cold(x, z) end, leaves(10))}
end)
place({814}, function()
    local function land(x) return x >= 60 end
    return {only(land, petals(18, "day")), only(land, petals(8, "night")), only(land, fireflies(16))}
end)
-- Six Island: woods on the way, golden dust in Ruin Valley.
place({815}, function()
    local function ruins(_, z) return z >= 170 end
    local function woods(x, z) return x >= 50 and z < 170 end
    return {only(woods, leaves(16, "day")), only(woods, leaves(8, "night")), only(woods, fireflies(18)),
        only(ruins, motes(20, 0xffe6a0, 0xfff4d0))}
end)
-- Seven Island: sand blows through Sevault Canyon and over the Tanoby Ruins.
place({816}, function()
    local function desert(x, z) return z >= 166 or x >= 60 and z >= 94 end
    return {only(desert, sand(64)),
        only(function(x, z) return not desert(x, z) end, leaves(14))}
end)
place({818}, function() return {motes(20, 0xffb0d8, 0xb0d8ff, 0xffffff)} end)

-- Lost Cave, Altering Cave and the Tanoby Key.
place(range(905, 919), function() return {mist(9, 0xb9a4ff), motes(12, 0xcdbcff)} end)
place({920}, function() return {motes(18, 0xc4b0ff, 0xa8e4ff)} end)
place({948}, function() return {motes(12, 0xffe6a0, 0xfff4d0)} end)
-- Navel Rock: gold rises around Ho-Oh, silver sinks around Lugia. The small
-- landings between them stay bare.
place({927}, function()
    return {{shape="ember", count=30, colors={0xffd24a, 0xffe998}, dx=.03, dy=-.22, sway=12}}
end)
place({943}, function()
    return {{shape="mote", count=30, colors={0xd6e6ff, 0xffffff}, dx=.03, dy=.16, sway=12}}
end)
return true
