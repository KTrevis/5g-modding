local Q, G = Mod.Quest(), Mod.Game
local player, items = Q.player, require("items")
local moves = {cutTreeSprite = 108}

-- Eidos asks this hook only for field actions, never for battle moves.
local permits = {
    [19] = {items.hm02, 2}, [57] = {items.hm03, 4}, [70] = {items.hm04, 3},
}
Mod.On("move.known", function(e)
    local permit = permits[e.move]
    if not permit or e.known == 0 then return end
    local zone = G.Zone()
    if zone >= 428 and zone <= 765 and
        (G.BadgeHas(permit[2]) ~= 1 or not player:hasItem(permit[1])) then
        e.known = 0
    end
end)

local function cutter()
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then
            for slot = 1, 4 do
                if mon["move" .. slot] == 15 then return mon end
            end
        end
    end
end

function moves.cut(prompt, hint)
    if not player:hasItem(items.hm01) then
        Q.say(hint or "A Pokémon can use Cut to clear the way.")
        return false
    end
    if G.BadgeHas(1) ~= 1 then
        Q.say("You'll need the Cascade Badge from Cerulean to use Cut here.")
        return false
    end
    local mon = cutter()
    if not mon then
        Q.say("Teach Cut to a Pokémon with HM01, then bring it here.")
        return false
    end
    if Q.ask(prompt or "Use Cut?") ~= 1 then return false end
    Q.say((mon:Name() or "Your Pokémon") .. " used Cut!")
    return true
end

return moves
