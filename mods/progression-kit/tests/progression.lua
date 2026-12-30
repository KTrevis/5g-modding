-- Standalone campaign, no Scenario Kit and no storage or engine setup.
local P = require("mods.progression-kit.progression")
local state = {message="sent"}
local lateReads = 0
local checks = {
    P.flag(state, "power", "Turn the power on"),
    P.value(state, "message", "sent", "Send the message"),
    P.flag(state, "spent", "Keep the token", false),
    {label="Open the port", test=function() lateReads = lateReads + 1 return true end},
}
local launch = P.define("coast.launch", checks)
local ready, missing = launch()
assert(not ready and missing == 1 and lateReads == 0)
local first = P.inspect()
assert(#first == 1 and not first[1].ready and lateReads == 1)
assert(#first[1].conditions == 4 and first[1].conditions[2].met and first[1].conditions[3].met)
-- Neither input definitions nor returned diagnostics own the live checks.
first[1].conditions[1].label = "other"
checks[1].test = function() return false end
state.power = true
assert(launch())
local second = P.inspect()
assert(second[1].conditions[1].label == "Turn the power on" and second[1].ready)
state.spent = true
ready, missing = launch()
assert(not ready and missing == 3)
local badges = {[0]=1, [1]=0}
Mod = {Game={BadgeHas=function(id) return badges[id] end}}
local permit = P.define("permit", P.badges({"Sun", "Moon"}))
assert(not permit() and P.inspect()[2].conditions[2].label == "Moon Badge")
badges[1] = 1
assert(permit())
local sequence = P.sequence(state, "trip", {"pier", "onboard", "arrival"})
assert(not sequence.at("pier") and not state.trip)
sequence.start()
assert(state.trip == 1 and not sequence.advance("onboard"))
assert(sequence.advance("pier") and state.trip == 2 and not sequence.advance("pier"))
assert(sequence.advance("onboard") and sequence.at("arrival") and not sequence.advance("arrival"))
sequence.reset()
assert(sequence.idle() and state.trip == 0)
state.trip = 2 -- Simulate a reload of the same campaign.
assert(sequence.at("onboard"))
assert(not pcall(sequence.at, "missing"))
assert(not pcall(P.sequence, state, "bad", {"a","a"}))
assert(not pcall(P.define, "permit", checks))
assert(not pcall(P.define, "empty", {}))
assert(not pcall(P.define, "invalid", {[1]=checks[1], [3]=checks[3]}))
assert(not pcall(P.badge, 8, "Outside the bank"))
assert(not package.loaded["mods.scenario-kit.quest"])
local function serializable(v)
    if type(v) == "table" then
        for key, value in pairs(v) do
            assert(type(key) == "string" or math.type(key) == "integer")
            serializable(value)
        end
    else assert(type(v) == "string" or type(v) == "boolean") end
end
serializable(P.inspect())
assert(#P.inspect() == 2 and state.trip == 2 and state.spent and state.power)
print("Progression Kit OK")
