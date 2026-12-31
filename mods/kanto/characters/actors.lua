local placeNearby = require("zones.sevii.sevii_nearby")
local placement = require("mods.actors.placement")
local Q = require("mods.scenario-kit.quest")
local fx = require("mods.visual-effects.field")
local actors = {onEnter = placement.onEnter, onTalk = placement.onTalk}

local fixed = {
    [108] = true, [110] = true, [181] = true, [12547] = true, [206] = true, -- scenery
    [12566] = true, [4240] = true, -- Snorlax turns only when the flute wakes it.
}

function actors.place(spec)
    if spec.behavior and spec.behavior ~= "still" then
        assert(not fixed[spec.sprite], "Scenery cannot roam: " .. spec.id)
        require("systems.wildlife.ambient")(spec)
    end
    return placeNearby(spec, spec.noTurn or fixed[spec.sprite])
end

-- Walk beyond the camera before releasing the model. Stairs and warp pads
-- stop NPCs at the threshold. Cover the transfer, also if a route is blocked.
function actors.leave(actor, steps, transition, finish)
    local walked = Q.walk(actor, steps, 540)
    local function release()
        if finish then return finish(actor) end
        return actor:Despawn()
    end
    if walked and not transition then return release() end
    local removed
    if not fx.run(26, function(t, rect)
        local alpha = math.min(255, t * 26, (27 - t) * 26)
        rect(-256, 0, 896, 216, transition == "warp" and 0xffffff or 0, alpha)
        if t == 13 then removed = release() end
    end) then return release() end
    return removed
end

return actors
