-- Permission checks and party selection share the same regional policy.
-- awaitField retries until the animation releases the field or times out.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local function buildFieldMoves(region, awaitField)
    local moves = {}
    -- Only check access here. The native menu has already verified the move.
    -- Direct interactions and the fallback picker also need a non-egg user.
    function moves.canUseFieldMove(move)
        local permit = region.permits[move]
        if not permit or not region.contains(G.Zone()) then return false, "unmanaged" end
        if G.BadgeHas(permit.badge) ~= 1 then return false, "badge" end
        return true
    end

    Mod.On("move.known", function(e)
        if e.known == 0 then return end
        local allowed, reason = moves.canUseFieldMove(e.move)
        if not allowed and reason ~= "unmanaged" then e.known = 0 end
    end)

    local function knows(mon, move)
        if not mon or mon.isEgg ~= 0 then return false end
        for i = 1, 4 do
            if mon["move" .. i] == move then return true end
        end
        return false
    end

    function moves.user(move, selected)
        local allowed, reason = moves.canUseFieldMove(move)
        if not allowed then return nil, reason end
        if selected then
            local mon = G.GetPartyMember(selected)
            if knows(mon, move) then return mon, selected end
        else
            for slot, mon in ipairs(G.GetParty()) do
                if knows(mon, move) then return mon, slot end
            end
        end
        return nil, "party"
    end

    function moves.use(mon, slot, name, prompt, onStart)
        if Q.ask(prompt) ~= 1 then return false end
        Q.say((mon:Name() or "Your Pokémon") .. " used " .. name .. "!")
        if not G.StartFieldMoveCutIn(slot) then return false end
        local applied = not onStart or onStart()
        -- Never apply Cut, Strength or a warp if the cut-in did not finish.
        return awaitField(G.FieldReady) and applied
    end

    return moves
end

return buildFieldMoves --[[@as BuildFieldMoves]]
