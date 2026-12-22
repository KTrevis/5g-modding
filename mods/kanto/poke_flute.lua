-- The score is a one-shot field track. The silent tail holds until battle music takes over.
local G, fx = Mod.Game, require("scene_fx")
local retry = require("scene_retry")(30)
local flute = 2104
local notes = {12,25,39,62,69,105,118,131,149,156}
local colors = {0xffe786, 0x85e9ff, 0xffb3c9}

local function musicNotes(t, rect)
    G.HoldDirections()
    for i, start in ipairs(notes) do
        local age = t - start
        if age >= 0 and age < 32 then
            local x = 192 + (i%2 == 0 and 1 or -1) * (12 + age*.6) + math.sin(age*.22)*3
            local y = 76 - age*.75
            local alpha = math.min(age*50, (32-age)*24, 255)
            for pad=1,0,-1 do
                local c = pad == 1 and 0x273753 or colors[1 + i%3]
                rect(x-pad,y-pad,5+2*pad,4+2*pad,c,alpha)
                rect(x+4-pad,y-8-pad,2+2*pad,11+2*pad,c,alpha)
                rect(x+6-pad,y-7-pad,2+2*pad,2+2*pad,c,alpha)
                rect(x+8-pad,y-6-pad,1+2*pad,3+2*pad,c,alpha)
            end
        end
    end
end

return function(actor, x, z, wide)
    local facing = G.GetPlayerFacing()
    local previous = G.FieldMusic()
    local playing = previous and retry(G.ChangeMusic, flute, 10, 0)
    local focused = G.FocusCamera(x, z, 22)
    if not fx.run(174, musicNotes) and playing then
        for _=1,174 do G.HoldDirections() coroutine.yield() end
    end
    fx.play("wake", 143, wide and 202 or 192, wide and 91 or 96, function()
        if facing then actor:Face(facing ~ 1) end
    end)
    if focused then G.FollowPlayer() end
    if playing then retry(G.ChangeMusic, previous, 0, 180) end
end
