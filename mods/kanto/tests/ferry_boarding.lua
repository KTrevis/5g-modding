-- Run from the repository root with lua mods/kanto/tests/ferry_boarding.lua
package.path="mods/kanto/?.lua;"..package.path
-- Walk Z first, then X, like the player. Never cross the sailor's tile.
local position, sailor, warped
local function walkTo(_,x,z)
    while position.x~=x or position.z~=z do
        if position.z~=z then position.z=position.z+(position.z<z and 1 or -1)
        else position.x=position.x+(position.x<x and 1 or -1) end
        assert(position.x~=sailor or position.z~=10,"walked into the sailor")
    end
    return true
end
package.loaded["mods.scenario-kit.quest"]={player={walkTo=walkTo,
    position=function() return {x=position.x,z=position.z} end}}
package.loaded.scene_retry=function() end
package.loaded["mods.world-kit.world"]={warp=function(dest) return function()
    warped=dest
    return true
end end}
local board=require("ferry_boarding")(11)
for _,x in ipairs({15,18}) do
    for _,side in ipairs({{-1,0},{1,0},{0,-1}}) do
        sailor,position,warped=x,{x=x+side[1],z=10+side[2]},nil
        assert(board())
        assert(position.x==16 and position.z==14)
        assert(warped.zone==828 and warped.x==11 and warped.z==4)
    end
end
print("Boarding on foot from every side of both sailors OK")
