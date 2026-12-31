local L = require("campaign.kanto_text")
-- Keep the existing order and numeric save values (registration starts at 1).
local P = require("mods.progression-kit.progression")
local state = require("mods.scenario-kit.quest").data
local stages = {"lorelei", "bruno", "agatha", "lance", "champion", "hall"}
local sequence = P.sequence(state, "leagueStage", stages)
local league = {start=sequence.start, reset=sequence.reset, idle=sequence.idle}
local party = {label=L("league.bring_a_pok_mon"), test=function() return (Mod.Game.PartyCount() or 0) > 0 end}

local checks = P.badges(require("campaign.region").badgeNames)
local partyIndex = #checks + 1
checks[partyIndex] = party
local register = P.define("league.registration", checks)
function league.register()
    local ready, missing = register()
    if ready then return true end
    return false, missing == partyIndex and "party" or "badge"
end

local current = {
    L("league.registered_for_the_first_round"), L("league.bruno_is_the_next_opponent"),
    L("league.agatha_is_the_next_opponent"), L("league.lance_is_the_next_opponent"),
    L("league.the_champion_is_the_next_opponent"), L("league.hall_of_fame_registration_pending"),
}
local rounds = {}
for i, id in ipairs(stages) do
    local conditions = {{label=current[i], test=function() return sequence.at(id) end}}
    if id == "champion" then conditions[2] = party end
    rounds[id] = P.define("league." .. id, conditions)
end

function league.round(i)
    local id, nextId = stages[i], stages[i+1]
    return rounds[id], function() return sequence.at(nextId) end, function() return sequence.advance(id) end
end
function league.winFinal() return sequence.advance("champion") end
league.registered = rounds.lorelei
league.finished = rounds.hall
function league.finalRoom()
    -- A reload after victory must resume the escort without replaying the duel.
    return rounds.champion() or (rounds.hall() and party.test())
end
return league
