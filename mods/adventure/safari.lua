local G, Q = Mod.Game, require("mods.scenario-kit.quest")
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

-- Keep the ball counter in the caller's save. Fishing attaches to an
-- existing native battle. Grass encounters start their own battle.
local function buildSafari(rules, ballsField, menu, warn)
    return function(species, level, onReturn, traits)
        if not hasRoom() then
            if onReturn then Q.run("safari-full", warn) else warn() end
            return false
        end
        local visit = Q.data
        local s = rules.new(G.GetSpecies(species), level)
        local profile = menu(visit[ballsField], function(action)
            local caught, shakes, flee = false, 0, false
            if action ~= 4 then
                local cost = rules.cost(action)
                assert(math.type(cost) == "integer" and cost >= 0, "invalid Safari cost")
                visit[ballsField] = math.max(0, visit[ballsField] - cost)
                caught, shakes = rules.throw(s, action)
                flee = not caught and visit[ballsField] > 0 and rules.flees(s)
            end
            local stock = visit[ballsField]
            local ball, escape = rules.resolve(action, stock, caught or false, flee)
            return {caught = caught, shakes = shakes, state = moods[s.mood], stock = stock,
                    ball = ball, escape = escape}
        end)
        if onReturn then return Q.attachBattle(profile, onReturn) end
        return Q.wildBattle(species, level, profile, nil, traits)
    end
end

return buildSafari --[[@as BuildSafari]]
