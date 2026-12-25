-- Cut to the sea south of the cabin. The hull and foam are the same
-- c03_ship_05 model as at the piers, with the waterline set for open sea.
local G = Mod.Game
local scene = require("mods.scenario-kit.scene")
local fx = require("mods.visual-effects.field")

return function(warp)
    local leaving = false
    local x, z = 29, 25
    local owned = false
    scene.onEnd(function()
        -- Keep the camera on the sea throughout the native fade. Eidos
        -- releases it on map change. Restore here only if we stay aboard.
        if leaving then return end
        if owned then G.FollowPlayer() end
        if x ~= 29 then G.MoveProp(x, z, 29, 25) end
    end)
    fx.run(180, function(t, rect)
        if t == 14 then owned = G.FocusCamera(21, 24) end
        if t == 18 and owned then G.FocusCamera(10, 24, 78) end
        if owned then
            local nextX = 29 - (t - 14) * .16
            if G.MoveProp(x, z, nextX, z) then x = nextX end
        end
        local opacity = math.min(255, 22*t, 22*(29-t))
        if opacity > 0 then rect(-256, 0, 896, 216, 0, opacity) end
    end)
    leaving = warp()
    return leaving
end
