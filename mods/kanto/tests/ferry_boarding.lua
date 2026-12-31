-- Run from the repository root with lua mods/kanto/tests/ferry_boarding.lua
package.path="mods/kanto/?.lua;"..package.path
-- Walk Z first, then X, like the player. Never cross the sailor's tile and
-- never leave the paved quay.
local piers=require("systems.travel.piers")
local position, sailor, warped, pier
local function walkTo(_,x,z)
    while position.x~=x or position.z~=z do
        if position.z~=z then position.z=position.z+(position.z<z and 1 or -1)
        else position.x=position.x+(position.x<x and 1 or -1) end
        assert(position.x~=sailor.x or position.z~=sailor.z,"walked into the sailor")
        assert(math.abs(position.x-pier.x)<=1 or position.z<math.min(pier.quay+3,pier.gangway),"left the quay")
    end
    return true
end
local maps={}
local ready=false
package.loaded["mods.scenario-kit.quest"]={player={walkTo=walkTo,
    position=function() return {x=position.x,z=position.z} end},
    run=function(_,f) f() end,
    map=function(zone) maps[zone]={onEnter=function(self,f) self.enter=f end,
        onIdle=function(self,f) self.idle=f end} return maps[zone] end}
package.loaded["systems.field.scene_retry"]=function() end
package.loaded["mods.world-kit.world"]={warp=function(dest) return function()
    warped=dest
    return ready
end end}
local boarding=require("systems.travel.ferry_boarding")
ready=true
for stop=1,10 do
    pier=piers[stop]
    for _,side in ipairs({-1,2}) do
        local board,zone,x,z=boarding(stop,side)
        assert(zone==pier.zone and z<pier.gangway and z>=pier.quay)
        sailor={x=x,z=z}
        for _,from in ipairs({{-1,0},{1,0},{0,-1},{0,1}}) do
            local px,pz=x+from[1],z+from[2]
            if math.abs(px-pier.x)<=1 and pz<pier.gangway or pz<math.min(pier.quay+3,pier.gangway) then
                position,warped={x=px,z=pz},nil
                assert(board())
                assert(position.x==pier.x and position.z==pier.gangway)
                assert(warped.zone==828 and warped.x==1+2*stop and warped.z==4)
            end
        end
    end
end
-- Saves on the old pier maps come ashore in town, even after a refused warp.
require("systems.travel.old_piers")
for i,zone in ipairs({804,819,820,821,822,823,824,825,826,827}) do
    ready,warped=false,nil
    maps[zone].enter()
    maps[zone].idle()
    ready=true
    maps[zone].idle()
    assert(warped.zone==piers[i].zone and warped.x==piers[i].x and warped.z==piers[i].gangway-1)
    warped=nil
    maps[zone].idle()
    assert(not warped)
end
print("Boarding on foot from every side of both sailors on ten piers and old pier saves OK")
