-- From the repository root, run lua mods/kanto/tests/trainer_profile.lua
package.path = "mods/kanto/?.lua;" .. package.path
local registered, scene, listener = {}, "trainer"
local Q = {active = function() return scene end}
local G = {
    OUTCOME_WIN = 0,
    CopyTrainer = function(name, source, slots, lines, intro, key)
        if name == "Red" then
            assert(source == 591 and key == 594 and intro == 38 and #slots == 6)
            for _, id in ipairs({1,17,19,20}) do assert(lines[id] == "..." or lines[id] == "...!") end
            return 720
        end
        assert(#slots == (source == 11 and 2 or 1) and lines[1])
        if source == 11 then assert(name == "Brock" and lines[17] and lines[19]) end
        return 700 + source
    end,
    PartyCount = function() return 1 end,
    DefineTrainer = function(name, class, party, line, ai, rate)
        local id = 616 + #registered
        registered[#registered + 1] = {name=name, class=class, party=party, line=line, ai=ai, rate=rate}
        return id
    end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {}
Mod = {
    Game = G,
    On = function(event, fn)
        assert(event == "battle.trainer_mon")
        listener = fn
    end,
}
local npc = {}
local chosen
function npc:battle(row, name, class)
    chosen = row
    assert(row >= 616)
    if row >= 700 then return 0 end
    local entry = registered[row - 615]
    assert(name == entry.name and class == entry.class)
    for i, mon in ipairs(entry.party) do
        local event = {trainer_id=row, index=i-1}
        listener(event)
        assert(event.species == mon[1] and event.level == mon[2] and event.ability == mon[3])
        assert(event.move1 == mon[4] and event.move4 == (mon[7] or 0))
        local unrelated = {trainer_id=row+1, index=i-1}
        listener(unrelated)
        assert(not unrelated.species)
    end
    return 0
end

local fight = require("systems.trainers.trainer").fight
local team = {{21,14,51,64,45,31,43}}
local a = {id="calvin", defeat="Just one wasn't enough."}
local b = {id="other", after="Back to training!", ai=0, moneyRate=12}
local won, spoke = fight(npc, "Calvin", 2, team, a)
assert(won and spoke and chosen == 616)
assert(registered[1].ai == 1 and registered[1].rate == 4 and registered[1].line == a.defeat)
assert(fight(npc, "Calvin", 2, team, b) and chosen == 617)
assert(registered[2].ai == 0 and registered[2].rate == 12 and registered[2].line == b.after)
assert(fight(npc, "Calvin", 2, team, a) and chosen == 616 and #registered == 2)
assert(fight(npc, "Brock", 105, {team[1],team[1]}) and chosen == 711)
assert(fight(npc, "Red", require("data.classes").red, {team[1],team[1],team[1],team[1],team[1],team[1]}) and chosen == 720)
G.DefineTrainer = nil
won, spoke = fight(npc, "Calvin", 2, team, a)
assert(won and not spoke and chosen == 726)
print("Trainer profiles: identity, fourth move, intro, AI, prize, text and fallback OK")
