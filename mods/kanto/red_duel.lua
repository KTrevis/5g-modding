local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local trainer, red = require("trainer"), require("rival_sprites").red

-- Index by the player's choice, just like Blue's teams. Red took the remaining Ball.
local partners = {
    forest = {{7,8,67,33,39,145}, {1,8,65,33,45,73}, {4,8,66,10,45,52}},
    league = {{9,53,67,57,58,399,182}, {3,53,65,202,188,79,73}, {6,53,66,53,403,337,355}},
    mansion = {{9,46,67,57,58,44,182}, {3,46,65,202,188,79,73}, {6,46,66,53,403,337,355}},
    ship = {{8,21,67,55,44,229,110}, {2,21,65,75,73,79,36}, {5,21,66,52,82,108,10}},
}
local function team(stage, starter)
    if stage == "forest" then
        return {{16,7,51,33,28}, starter, {25,9,9,84,45,39}, {12,10,14,93,33,81,106}}
    end
    if stage == "league" then
        return {
            {25,51,9,85,98,231,86,item=236}, {18,49,51,413,98,297,355},
            {131,50,11,57,58,85,109}, {143,50,47,34,242,156,214},
            {196,50,28,94,247,347,234}, starter,
        }
    end
    if stage == "mansion" then
        return {
            {18,43,51,332,98,297,355}, {12,43,14,79,483,405,94},
            {131,44,11,57,58,34,109}, {143,45,47,34,242,156,214},
            starter, {25,47,9,85,98,231,86,item=236},
        }
    end
    return {{17,19,51,16,98,28,18}, {12,20,14,93,79,16,78}, starter, {25,22,9,486,86,98,104}}
end

-- nil means no battle started. A loss consumes the challenge before the blackout.
return function(stage, npc, flag, restore)
    local state = Q.data
    while not partners[stage][state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    Q.say(stage == "league" and "Red: ..." or "Red: ...!")
    local lost = false
    local won = trainer.fight(npc, "Red", red.class, team(stage, partners[stage][state.starterChoice1g]), {
        music = 2158, -- HG_1124
        onDefeat = function() lost = true end,
    })
    if won then return true end
    if not lost then return nil end
    state[flag] = true
    restore()
    G.Whiteout()
    return false
end
