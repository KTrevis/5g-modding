local Q = require("mods.scenario-kit.quest")
local effects = require("mods.visual-effects.field")

effects.doors{openAt=1, closedAt=2.5, travel=1536, smooth=true}

-- Pollen, suspended mineral dust and ice flecks. Suspend during scripted scenes.
Q.map(442):onIdle(effects.particles{count=24, color=0xfff594, dx=.19, dy=.09})
Q.map(457):onIdle(effects.particles{count=14, color=0xe6dbff, dx=.04, dy=-.12})
for zone = 742, 746 do
    Q.map(zone):onIdle(effects.particles{count=16+(zone-742)*3, color=0xd4faff, dx=-.13, dy=.23})
end
return true
