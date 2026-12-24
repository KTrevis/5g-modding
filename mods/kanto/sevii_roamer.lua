-- Only routes with native grass encounter tables take part. Repels, fishing,
-- doubles and scripted encounters keep their usual rules.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local s = Q.data
local routes = {429,440,451,454,471,515,518,495,514,509,521,524,527,530,533,536,539,542,725,748,750,468,469}
local beasts = {244,245,243}
local rolled
local function relocate()
    local i = math.random(#routes)
    if routes[i] == s.roamerRoute then i = i % #routes + 1 end
    s.roamerRoute = routes[i]
end
for _,zone in ipairs(routes) do
    Q.map(zone):onEnter(function(previous)
        rolled = nil
        if s.seviiNetwork ~= 7 or s.roamerDone or previous == zone then return end
        if not s.roamerRoute or math.random(3) == 1 then relocate() end
    end)
end
Mod.On("encounter.wild",function(e)
    rolled = nil
    if s.seviiNetwork ~= 7 or s.roamerDone or e.zone ~= s.roamerRoute
        or e.method ~= G.ENCOUNTER_GRASS or e.double_ ~= 0 or e.species == 0 then return end
    local species = beasts[s.starterChoice1g]
    if not species or math.random(4) ~= 1 then return end
    e.species, e.level = species, 50
    rolled = e.zone
end)
Mod.On("battle.end",function(e)
    local route = rolled
    rolled = nil
    if not route or e.wild ~= 1 or G.Zone() ~= route then return end
    if e.outcome == G.OUTCOME_WIN or e.outcome == G.OUTCOME_CAUGHT then
        s.roamerDone, s.roamerRoute = true, nil
    else
        relocate()
    end
end)
