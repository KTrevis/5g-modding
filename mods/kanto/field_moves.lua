local Q, G = Mod.Quest(), Mod.Game
local player = Q.player
local moves = {cutTreeSprite = 108}

-- Badge indices are zero-based. Flash is TM70 in Black and only needs the
-- Boulder Badge once learned. No check here can grant an unlearned move.
local region = require("region")
-- Only check access here. The native menu has already verified the move.
-- Direct interactions and the fallback picker also need a non-egg user.
function moves.canUseFieldMove(move)
    local permit = region.permits[move]
    if not permit or not region.contains(G.Zone()) then return false, "unmanaged" end
    if permit.item and not player:hasItem(permit.item) then return false, "machine" end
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

-- Cut, Strength and Flash have custom map effects. Fly uses the same
-- cut-in on custom routes. Surf keeps its own native event.
local awaitField = require("scene_retry")(600)
local function use(mon, slot, name, prompt, onStart)
    if Q.ask(prompt) ~= 1 then return false end
    Q.say((mon:Name() or "Your Pokémon") .. " used " .. name .. "!")
    if not G.StartFieldMoveCutIn(slot) then return false end
    local applied = not onStart or onStart()
    -- Never apply Cut, Strength or a warp if the cut-in did not finish.
    return awaitField(G.FieldReady) and applied
end

local function check(move, hint, badgeHint, partyHint)
    local mon, slot = moves.user(move)
    if not mon then
        if slot == "machine" then Q.say(hint)
        elseif slot == "badge" then Q.say(badgeHint)
        elseif slot == "party" then Q.say(partyHint) end
        return
    end
    return mon, slot
end

function moves.cut(prompt, hint)
    local mon, slot = check(15, hint or "A Pokémon can use Cut to clear the way.",
        "You'll need the Cascade Badge from Cerulean to use Cut here.",
        "Teach Cut to a Pokémon with HM01, then bring it here.")
    return mon and use(mon, slot, "Cut", prompt or "Use Cut?")
end

function moves.strength(prompt, hint, badgeHint, partyHint)
    local mon, slot = check(70, hint or "This boulder needs Strength.",
        badgeHint or "You need the Rainbow Badge to use Strength.",
        partyHint or "Bring a Pokémon that knows Strength.")
    return mon and use(mon, slot, "Strength", prompt)
end

function moves.fly(mon, slot, destination)
    return use(mon, slot, "Fly", "Fly to " .. destination .. "?")
end

function moves.flashUser()
    return moves.user(148)
end

function moves.flash(prompt)
    local mon, slot = moves.flashUser()
    -- Lift the overlay when the event begins so it cannot hide the Pokémon.
    return mon and use(mon, slot, "Flash", prompt, function()
        return G.SetCaveDarkness(false)
    end)
end

return moves
