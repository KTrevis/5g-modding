-- Permission checks and party selection share the same regional policy.
-- awaitField retries until the animation releases the field or times out.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local PARTY_MENU = 2 -- move.known site that asks about each member separately.
local function buildFieldMoves(region, awaitField)
    local moves = {}
    -- Badge and region only. Selecting a party member is a separate check.
    function moves.canUseFieldMove(move)
        local permit = region.permits[move]
        if not permit or not region.contains(G.Zone()) then return false, "unmanaged" end
        if permit.badge and G.BadgeHas(permit.badge) ~= 1 then return false, "badge" end
        return true
    end

    local function knows(mon, move)
        for i = 1, 4 do
            if mon["move" .. i] == move then return true end
        end
        return false
    end

    -- A machine in the Bag replaces learning the move.
    local function hasMachine(move)
        local item = region.permits[move].item
        return item and Q.player:hasItem(item)
    end
    local function compatible(mon, move)
        local how = G.SpeciesLearns(mon.species, mon.form, move, 0) or 0
        return how > 0 and how & 3 ~= 0 -- Level-up 1, machine 2.
    end

    function moves.user(move, selected)
        local allowed, reason = moves.canUseFieldMove(move)
        if not allowed then return nil, reason end
        local party = selected and {} or G.GetParty()
        if selected then party[selected] = G.GetPartyMember(selected) end
        local function find(test)
            for slot = selected or 1, selected or #party do
                local mon = party[slot]
                if mon and mon.isEgg == 0 and test(mon, move) then return mon, slot end
            end
        end
        -- Prefer a member that learned the move, then any compatible one.
        local mon, slot = find(knows)
        if not mon and hasMachine(move) then mon, slot = find(compatible) end
        if mon then return mon, slot end
        return nil, "party"
    end

    Mod.On("move.known", function(e)
        local allowed, reason = moves.canUseFieldMove(e.move)
        if not allowed then
            if reason ~= "unmanaged" then e.known = 0 end
            return
        end
        if e.known ~= 0 then return end
        -- The field check and its script both take the first match, so only
        -- the preferred member answers. The party menu asks for one member.
        local selected = e.site == PARTY_MENU and e.slot + 1 or nil
        local _, slot = moves.user(e.move, selected)
        if slot == e.slot + 1 then e.known = 1 end
    end)

    function moves.use(mon, slot, name, prompt, onStart)
        if Q.ask(prompt) ~= 1 then return false end
        local user = mon:Name()
        Q.say(moves.usedText and moves.usedText(user, name) or (user or "Your Pokémon") .. " used " .. name .. "!")
        if not G.StartFieldMoveCutIn(slot) then return false end
        local applied = not onStart or onStart()
        -- Never apply Cut, Strength or a warp if the cut-in did not finish.
        return awaitField(G.FieldReady) and applied
    end

    return moves
end

return buildFieldMoves --[[@as BuildFieldMoves]]
