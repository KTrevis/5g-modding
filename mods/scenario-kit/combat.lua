local vendored = ... == "scenario_kit.combat"
local S = vendored and require("scenario_kit.scene") or require("mods.scenario-kit.scene")
---@cast S ScenarioScheduler

local function unavailable()
    error("declare the battle-kit dependency to orchestrate battles")
end

local combat
if vendored then
    combat = require("scenario_kit.orchestrate")(S)
elseif S.hasLibrary("battle-kit") then
    combat = require("mods.battle-kit.orchestrate")(S)
else
    combat = {trainer = unavailable, wildBattle = unavailable, attachBattle = unavailable}
end
return combat --[[@as ScenarioCombat]]
