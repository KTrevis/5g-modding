-- Fallback for older Eidos builds. Special VS scenes keep their dedicated rows.
local profile = require("trainer_profile")
local rowsBySize = {26, 33, 34, 42, 575, 434}
-- Each leader uses an exclusive intro and a fixed native party size.
local leaderRows = {
    [78] = {row = 228, size = 5}, -- Lorelei
    [79] = {row = 229, size = 5}, -- Bruno
    [80] = {row = 230, size = 5}, -- Agatha
    [81] = {row = 231, size = 5}, -- Lance
    [104] = {row = 11, size = 2}, -- Brock
    [11] = {row = 12, size = 2},  -- Misty
    [19] = {row = 21, size = 4}, -- Koga
    [20] = {row = 22, size = 3},  -- Lt. Surge
    [21] = {row = 23, size = 3},  -- Erika
    [23] = {row = 25, size = 4}, -- Sabrina
    [54] = {row = 131, size = 4}, -- Blaine
    [22] = {row = 24, size = 3},  -- Giovanni
}
local Q, G = Mod.Quest(), Mod.Game
local duel
Mod.On("battle.trainer_mon", function(e)
    if not duel or Q.active() ~= duel.scene or e.trainer_id ~= duel.row then return end
    local mon = duel.party[e.index + 1]
    if not mon then return end
    e.species, e.level, e.ability = mon[1], mon[2], mon[3]
    e.form, e.item = 0, 0
    e.move1, e.move2, e.move3, e.move4 = mon[4], mon[5] or 0, mon[6] or 0, mon[7] or 0
end)

return function(npc, name, class, party, spec)
    if G.PartyCount() == 0 then
        Q.say("You need a Pokémon to battle!")
        return false
    end
    local leader = leaderRows[class]
    local row
    local custom = G.DefineTrainer and spec and spec.id
    if custom then
        row = profile(spec, name, class, party)
    elseif class == 103 and name == "Blue" and #party == 4 then
        row = 90 -- Same VS portrait as the lab duel, with four party slots.
    elseif class == 103 and name == "Blue" and #party == 5 then
        row = 91 -- Dedicated Tower duel with one extra party slot.
    elseif class == 22 and #party == 5 then
        row = rowsBySize[5] -- Viridian Gym
    elseif class == 22 and #party == 4 then
        row = 13 -- Silph Co. uses Giovanni’s intro with a fourth party slot.
    elseif leader then
        assert(#party == leader.size, "Wrong party size for this leader introduction")
        row = leader.row
    else
        row = assert(rowsBySize[#party], "Unsupported Kanto trainer party size")
    end
    duel = {scene = Q.active(), row = row, party = party}
    local result = npc:battle(row, name, class)
    duel = nil
    if result == G.OUTCOME_WIN then
        return true, custom and (spec.defeat or spec.after) ~= nil
    end
    if result == G.OUTCOME_LOSS or result == G.OUTCOME_DRAW then
        if spec and spec.onDefeat then spec.onDefeat() return false end
        if G.Whiteout() ~= 0 then Q.player:heal() end
    end
    return false
end
