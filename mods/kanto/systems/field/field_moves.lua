local L = require("campaign.kanto_text")
local effects = require("mods.visual-effects.field")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local build = require("mods.adventure.field_moves")
local region = require("campaign.region")
---@class KantoFieldMoves: AdventureFieldMoves
---@field strength fun(prompt:string, hint?:string, badgeHint?:string, partyHint?:string):boolean?
local moves = build(region --[[@as FieldMoveRegion]], require("systems.field.scene_retry")(600))
moves.cutTreeSprite = 108
function moves.usedText(user, move)
    return L("field_moves.used", user or L("field_moves.your_pokemon"), move)
end
moves.flyText = {empty=L("fly.empty"), prompt=L("fly.prompt"), failed=L("fly.failed")}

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
    local mon, slot = check(15, hint or L("field_moves.a_pok_mon_can_use_cut"),
        L("field_moves.youll_need_the_cascade_badge_from"),
        L("field_moves.youll_need_hm01_and_a_pok"))
    ---@cast slot integer
    return mon and moves.use(mon, slot, L("field_moves.cut"), prompt or L("field_moves.use_cut"))
end

function moves.strength(prompt, hint, badgeHint, partyHint)
    local mon, slot = check(70, hint or L("field_moves.this_boulder_needs_strength"),
        badgeHint or L("field_moves.you_need_the_rainbow_badge_to"),
        partyHint or L("field_moves.youll_need_hm04_and_a_pok"))
    ---@cast slot integer
    return mon and moves.use(mon, slot, L("field_moves.strength"), prompt)
end

function moves.fly(mon, slot, destination)
    return moves.use(mon, slot, L("field_moves.fly"), L("field_moves.fly_to_1", destination))
end

function moves.flashUser()
    return moves.user(148)
end

function moves.flash(prompt)
    local mon, slot = moves.flashUser()
    -- Lift the overlay when the event begins so it cannot hide the Pokémon.
    ---@cast slot integer
    return mon and moves.use(mon, slot, L("field_moves.flash"), prompt, function()
        return effects.radialLight()
    end)
end

return moves --[[@as KantoFieldMoves]]
