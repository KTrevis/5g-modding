local effects = require("mods.visual-effects.field")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local build = require("mods.adventure.field_moves")
local region = require("region")
---@class KantoFieldMoves: AdventureFieldMoves
---@field strength fun(prompt:string, hint?:string, badgeHint?:string, partyHint?:string):boolean?
local moves = build(region --[[@as FieldMoveRegion]], require("scene_retry")(600))
moves.cutTreeSprite = 108

local function check(move, hint, badgeHint, partyHint)
    local mon, slot = moves.user(move)
    if not mon then
        if slot == "badge" then Q.say(badgeHint)
        elseif slot == "party" then Q.say(partyHint) end
        return
    end
    return mon, slot
end

function moves.cut(prompt, hint)
    local mon, slot = check(15, hint or "A Pokémon can use Cut to clear the way.",
        "You'll need the Cascade Badge from Cerulean to use Cut here.",
        "You'll need HM01 and a Pokémon that can learn Cut.")
    ---@cast slot integer
    return mon and moves.use(mon, slot, "Cut", prompt or "Use Cut?")
end

function moves.strength(prompt, hint, badgeHint, partyHint)
    local mon, slot = check(70, hint or "This boulder needs Strength.",
        badgeHint or "You need the Rainbow Badge to use Strength.",
        partyHint or "You'll need HM04 and a Pokémon that can learn Strength.")
    ---@cast slot integer
    return mon and moves.use(mon, slot, "Strength", prompt)
end

function moves.fly(mon, slot, destination)
    return moves.use(mon, slot, "Fly", "Fly to " .. destination .. "?")
end

function moves.flashUser()
    return moves.user(148)
end

function moves.flash(prompt)
    local mon, slot = moves.flashUser()
    -- Lift the overlay when the event begins so it cannot hide the Pokémon.
    ---@cast slot integer
    return mon and moves.use(mon, slot, "Flash", prompt, function()
        return effects.radialLight()
    end)
end

return moves --[[@as KantoFieldMoves]]
