local vendored = ... == "scenario_kit.combat"
local S = vendored and require("scenario_kit.scene") or require("mods.scenario-kit.scene")
---@cast S ScenarioScheduler

local function unavailable()
    error("register battle-kit orchestration before loading scenarios")
end

local combat
if vendored then
    combat = require("scenario_kit.orchestrate")(S)
elseif S.services.combat then
    combat = S.services.combat(S)
else
    combat = {trainer = unavailable, wildBattle = unavailable, attachBattle = unavailable}
end
return combat --[[@as ScenarioCombat]]
