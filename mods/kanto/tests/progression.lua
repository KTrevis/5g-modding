-- Verify the same predicates drive access and debugging after save changes.
package.path = "mods/kanto/?.lua;" .. package.path
local state, count, missing = {}, 0, 7
Mod = {Game={
    PartyCount=function() return count end,
    BadgeHas=function(i) return i == missing and 0 or 1 end,
}}
package.loaded["mods.scenario-kit.quest"] = {data=state}
local league = require("zones.league.league")
local registry = require("mods.progression-kit.progression")
local function inspect(id)
    for _, row in ipairs(registry.inspect()) do
        if row.id == "league." .. id then return row end
    end
    error("unregistered League stage " .. id)
end
local allowed, why = league.register()
assert(not allowed and why == "badge")
local requirements = inspect("registration")
assert(not requirements.ready and #requirements.conditions == 9)
assert(not requirements.conditions[8].met and not requirements.conditions[9].met)
missing = nil
allowed, why = league.register()
assert(not allowed and why == "party")
count = 1
assert(league.register() and inspect("registration").ready)
assert(state.leagueStage == nil)
league.start()
for i, id in ipairs({"lorelei", "bruno", "agatha", "lance"}) do
    local eligible, cleared, advance = league.round(i)
    assert(inspect(id).ready and eligible() and not cleared() and state.leagueStage == i)
    assert(advance() and cleared() and not eligible() and not advance())
    assert(not inspect(id).ready and state.leagueStage == i+1)
end
assert(league.finalRoom() and inspect("champion").ready and not league.finished())
count = 0
assert(not league.finalRoom() and not inspect("champion").ready)
count = 1
assert(league.winFinal() and league.finalRoom())
assert(league.finished() and inspect("hall").ready and not inspect("champion").ready)
count = nil
assert(not league.finalRoom() and not inspect("registration").ready)
league.reset()
assert(state.leagueStage == 0 and not league.finished() and not inspect("hall").ready)
print("League prerequisites OK")
