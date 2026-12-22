local G, Q = Mod.Game, Mod.Quest()
local rules = require("safari_rules")
local moods = {watching=0, eating=2, angry=3}

-- The normal bag menu checks storage before a throw. Safari bypasses it.
local function hasRoom()
    if #G.GetParty() < 6 then return true end
    local index = 1
    while true do
        local box = G.GetBox(index)
        if not box then return false end
        for slot=1,30 do
            if not box[slot] then return true end
        end
        index = index + 1
    end
end

return function(species, level)
    if not hasRoom() then
        Q.say("Your party and PC are full. Make room before catching more Pokémon.")
        return
    end
    local visit = Q.data
    local s = rules.new(G.GetSpecies(species), level)
    return Q.wildBattle(species, level, {
        balls = visit.safariBalls,
        turn = function(action)
            if action == 4 then return false, 0, false, 0 end
            if action == 1 then visit.safariBalls = visit.safariBalls-1 end
            local caught, shakes = rules.throw(s, action)
            local flee = not caught and visit.safariBalls > 0 and rules.flees(s)
            return caught or false, shakes or 0, flee, moods[s.mood]
        end,
    })
end
