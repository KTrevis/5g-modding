-- Run from the repository root with lua mods/kanto/tests/transports.lua.
package.path="mods/kanto/?.lua;"..package.path
local maps, s, bag = {}, {}, {}
local choice, labels, position, last, pending, result, frames
local function map(zone)
    if not maps[zone] then
        maps[zone]={
            onEnter=function(self,f) self.enter=f end,
            onStep=function(self,f) self.step=f end,
            onIdle=function(self,f) self.idle=f end,
            onInteract=function(self,x,z,f)
                assert(not self[x.."/"..z])
                self[x.."/"..z]=f
            end,
        }
    end
    return maps[zone]
end
-- A ride must not take over the field camera, even at the attendant.
Mod={Game={PlaySound=function() end}}
package.loaded["mods.scenario-kit.quest"]={
    data=s,map=map,say=function(text) last=text end,
    run=function(_,f) f() return true end,
    choose=function(_,list,cursor) labels=list position=cursor return choice end,
    player={position=function() return {x=4,z=5} end,walkTo=function() end,
        hasItem=function(_,id) return bag[id] end},
}
package.loaded["mods.world-kit.world"]={warp=function(dest) return function()
    if pending then return false end
    result=dest
    return true
end end}
package.loaded["systems.field.scene_retry"]=function() end
local codec=require("mods.scenario-kit.storage")({travel={flat=true,fields=require("campaign.fields.travel_fields")}})
local function reload()
    local loaded=codec.decode(codec.encode(s))
    for k in pairs(require("campaign.fields.travel_fields")) do s[k]=loaded[k] end
end
local active,cleanup
Mod.Game.MoveProp=function(x,z,tx,tz)
    if active then
        assert(x==16 and z==16.25 and tx==active and tz==30)
        active=nil
    else
        assert((x==29 or x==30) and z==30 and tx==16 and tz==16.25)
        active=x
        frames=0
    end
    return true
end
Mod.Game.GetPlayerFacing=function() return 1 end
package.loaded["mods.scenario-kit.scene"]={
    onEnd=function(fn) cleanup=fn end,
    pause=function(reason) if reason=="elevator" then assert(active) frames=frames+1 end end,
}
package.loaded["mods.scenario-kit.quest"].onReady=function() end
local keys=require("data.items")
local hooks={}
Mod.On=function(name,f) assert(name=="map.warp") hooks[#hooks+1]=f end
local function leave(zone,default)
    local event={zone=zone,dest_zone=default}
    for _,hook in ipairs(hooks) do hook(event) end
    return event.dest_zone
end
local attendant
package.loaded["characters.actors"]={place=function(spec)
    assert(spec.zone==583 and spec.x==1 and spec.z==6 and spec.dir==3)
    attendant=spec.talk
end}
require("systems.field.elevators")
assert(attendant and not map(583)["3/2"])
map(590).enter(586)
choice=3
map(590)["3/2"]()
assert(last:find("Lift Key") and s.liftFloor==586 and not result)
bag[keys.liftKey]=true
for _,case in ipairs({
    {583,{582,581,580,579,578}},
    {494,{481,482,483,484,485,486,487,488,489,490,491}},
    {590,{586,587,589}},
}) do
    local zone,floors=case[1],case[2]
    local m=map(zone)
    for i,origin in ipairs(floors) do
        m.enter(origin)
        result=nil
        local panel=zone==583 and attendant or m["3/2"]
        local function pick(n) return zone==583 and #floors+1-n or n end
        choice=nil
        if zone==583 then panel() else m.idle() end
        assert(s.liftFloor==origin and not result and position==pick(i) and #labels==#floors+1)
        choice=pick(i)
        panel()
        assert(s.liftFloor==origin and last:find("already"))
        choice=pick(i%#floors+1)
        panel()
        assert(not result and frames==60*math.abs(i-pick(choice)) and s.liftFloor==floors[pick(choice)])
        assert(not active)
        cleanup()
        assert(not active)
        reload()
        m.enter(nil)
        assert(leave(zone,floors[1])==floors[pick(choice)])
        assert(leave(zone,999)==999)
    end
end
local lift=map(966)
result=nil
lift.enter(956)
choice=2
lift["3/2"]()
assert(not result and last:find("Down service"))
lift.enter(965)
choice=1
lift["3/2"]()
assert(s.liftFloor==956 and leave(966,956)==956)
-- The open-sea shot shares the cabin map. Restore both the ship and
-- the camera when the scene ends, even if disembarking failed.
local ship, camera, sailings = 29, false, 0
Mod.Game.FocusCamera=function(x,z)
    assert(z==24 and (x==21 or x==10))
    camera=true
    return true
end
Mod.Game.FollowPlayer=function() camera=false end
Mod.Game.MoveProp=function(x,z,tx,tz)
    assert(z==25 and tz==25 and x==ship and (tx<=x or tx==29))
    ship=tx
    return true
end
package.loaded["mods.visual-effects.field"]={run=function(n,draw)
    assert(ship==29 and not camera)
    for t=1,n do draw(t,function() end) end
    assert(camera and ship<10)
    sailings=sailings+1
end}
local sail=require("systems.travel.ferry_scene")
package.loaded["systems.travel.ferry_scene"]=function(warp)
    local ok=sail(warp)
    cleanup()
    if ok then
        assert(camera and ship<10) -- keep the shot until the native fade
        camera,ship=false,29 -- unload the map
    else
        assert(ship==29 and not camera)
    end
    return ok
end
local pass=true
package.loaded["zones.sevii.sevii_items"]={migrate=function() return true end,hasPass=function() return pass end}
local menu=require("systems.travel.ferry")(function(x)
    return x>=5 and x<=9 or s.late and x~=21
end)
local ferry=map(828)
s.seviiTrip=1
ferry.enter(810)
choice=2
ferry.idle()
assert(table.concat(labels,",")=="Two Island,Three Island,Disembark")
assert(result.zone==812 and sailings==1)
result=nil
ferry.idle()
assert(not result)
s.late=true
s.seviiTrip=3
s.shipLeft=true
ferry.enter(650)
choice=9
ferry.idle()
assert(result.zone==817 and #labels==10 and labels[9]=="Navel Rock")
reload()
ferry.enter(nil)
choice=nil
menu()
assert(result.zone==650 and result.x==164 and result.z==325)
local ports={726,810,811,812,813,814,815,816,817,818,650}
local piers=require("systems.travel.piers")
for index,origin in ipairs(ports) do
    ferry.enter(origin)
    choice=nil
    local before=sailings
    ferry.idle()
    assert(sailings==before)
    assert(result.zone==origin and result.dir==0)
    local pier=piers[index]
    assert(pier.zone==origin and result.x==pier.x and result.z==pier.gangway-1)
    for i=1,#labels-1 do
        choice=i
        menu()
        assert(result.zone~=origin and result.zone~=818)
    end
end
pending=true
menu()
assert(last:find("gangway"))
pending=false
menu()
assert(result.zone==817)
pass=false
ferry.enter(726)
ferry.idle()
assert(result.zone==726)
s.ferryPort,s.seviiTrip=nil,1
ferry.enter(nil)
ferry.step({x=12,z=9,dir=1})
assert(result.zone==810)
print("All lift stops, saved destinations, locked panel, roof descent, ferry menu, returns and retries OK")
