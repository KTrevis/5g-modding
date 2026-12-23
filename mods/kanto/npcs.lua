local Q = require("mods.scenario-kit.quest")
local lab = Q.map(433)
return {mom = Q.map(430):npc(0), oak = lab:npc(0), blue = lab:npc(1)}
