-- Count eligible steps on one map. Each entry and each successful roll
-- restarts the grace period. A campaign may override the encounter itself.
local Q = require("mods.scenario-kit.quest")
local roll = require("mods.adventure.encounters")
local function install(spec)
    local steps = 0
    local map = Q.map(spec.zone)
    map:onEnter(function() steps = 0 end)
    map:onStep(function(e)
        if Q.active() or (Q.exploring and Q.exploring()) or not spec.eligible(e) then return end
        steps = steps + 1
        if steps < (spec.minimum or 1) or math.random(spec.scale) > spec.rate then return end
        steps = 0
        Q.run(spec.id, function()
            if spec.override and spec.override() then return end
            spec.battle(roll(spec.slots, spec.limits))
        end)
    end)
end

return install --[[@as InstallStepEncounters]]
