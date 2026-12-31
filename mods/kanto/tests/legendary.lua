-- Test encounter policy independently of each map's choreography.
package.path = "mods/kanto/?.lua;" .. package.path
local npc, caught, outcome, music, gone
local state = {}
local Q = {data = state, ask = function() return 1 end}
local G = {OUTCOME_CAUGHT = 3, DexCaught = function() return caught end}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game = G}
package.loaded["characters.actors"] = {place = function(spec) npc = spec end}
local legendary = require("quests.legendary")
for _, species in ipairs({144,145,146,150}) do
    local level = species == 150 and 70 or 50
    function Q.wildBattle(id, lv, profile, theme)
        assert(id == species and lv == level and profile == nil)
        music = theme
        return outcome
    end
    legendary {species = species, level = level, flag = "done"}
    local actor = {Despawn = function() gone = true end}
    state.done, caught, gone = true, 1, false
    assert(not npc.when())
    caught = nil
    assert(not npc.when())
    caught = 0
    assert(npc.when() and not state.done)
    -- Owning a traded Pokémon alone does not consume a new encounter.
    caught = 1
    for _, result in ipairs({0, 1, 2, 3}) do
        assert(npc.when())
        outcome, music = result, nil
        npc.talk(actor)
        assert(music == (species == 150 and 1144 or 1143))
        assert(gone == (result == G.OUTCOME_CAUGHT) and npc.when() == not gone)
    end
end
