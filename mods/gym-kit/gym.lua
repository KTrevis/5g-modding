local Q = require("mods.scenario-kit.quest")
local claim = require("mods.trainer-kit.claim")
local Gym = {}

-- A talk callback can be bound to a native or spawned NPC. The campaign
-- selects the battle, regional badge registry and all dialogue.
function Gym.leader(spec)
    assert(type(spec.id) == "string" and spec.id ~= "", "Missing gym victory flag")
    if spec.prize then
        local flag = spec.prize.flag
        assert(type(flag) == "string" and flag ~= "" and flag ~= spec.id, "Use distinct win and prize flags")
        for _, id in ipairs(spec.retire or {}) do
            assert(id ~= flag, "A retired trainer cannot be the prize receipt")
        end
    end
    return function(actor)
        if spec.enabled and not spec.enabled(actor) then return end
        local state = Q.data
        if not state[spec.id] then
            if not spec.challenge(actor) then return end
            state[spec.id] = true
            for _, id in ipairs(spec.retire or {}) do state[id] = true end
            if spec.victory then spec.victory(actor) end
        end
        local granted, received = spec.receiveBadge(spec.region, spec.badge)
        if not granted then return Q.say(spec.retry) end
        if received and spec.earned then spec.earned() end
        local prize = spec.prize
        if prize and not state[prize.flag] then
            if prize.before then prize.before() end
            local complete = claim(state, prize.flag, function()
                return (prize.unique and Q.player:hasItem(prize.item)) or Q.player:receiveItem(prize.item)
            end)
            if not complete then return Q.say(prize.full) end
            Q.reward(prize.item, prize.title, prize.caption, prize.jingle)
            if prize.received then return prize.received() end
        end
        if spec.after then spec.after(actor) end
    end
end

return Gym --[[@as GymKit]]
