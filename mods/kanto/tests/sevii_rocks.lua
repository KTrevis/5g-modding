package.path="mods/kanto/?.lua;"..package.path
local pos={x=10,z=10}
local actors,enter,step,idle={},{}
local Q={player={position=function() return pos end},map=function()
    return {onStep=function(_,fn) step=fn end,onIdle=function(_,fn) idle=fn end}
end}
package.loaded["mods.scenario-kit.quest"]=Q
local placement={
    onEnter=function(zone,fn) enter[zone]=fn end,
    place=function(spec) actors[spec.id]=spec end,
}
package.loaded["characters.actors"]=placement
package.loaded["mods.actors.placement"]=placement
local accept,despawns,walks=false,0,0
local who={Despawn=function() despawns=despawns+1 return true end}
local hooks={}
Mod={On=function(k,f) hooks[k]=f end,Game={GetPlayerFacing=function() return 2 end}}
package.loaded["mods.actors.patrol"]={Move={left=function(n) return -n end}}
package.loaded["systems.field.field_moves"]={
    strength=function() return accept end,
    user=function(id) assert(id==249) return {},1 end,
    use=function(_,slot,name) assert(slot==1 and name=="Rock Smash") return accept end,
}
function Q.walk(actor,path) assert(actor==who and path[1]==-1) walks=walks+1 return true end
require("zones.sevii.sevii_rocks")
local zones={}
for _,spec in pairs(actors) do
    hooks["route.change"]()
    pos={x=-1,z=-1}
    enter[spec.zone]()
    assert(spec.when())
    accept=false
    spec.talk(who)
    assert(walks==0 and despawns==0 and spec.when())
    accept=true
    spec.talk(who)
    assert(walks+despawns==1 and spec.when()==(walks==1))
    zones[spec.zone]=true
    enter[spec.zone]()
    assert(spec.when()==(walks==1))
    hooks["route.change"]()
    pos={x=spec.x,z=spec.z}
    enter[spec.zone]()
    assert(not spec.when())
    hooks["route.change"]()
    pos={x=-1,z=-1}
    enter[spec.zone]()
    assert(spec.when())
    who.total=(who.total or 0)+despawns
    who.moved=(who.moved or 0)+walks
    despawns,walks=0,0
end
assert(who.total==57 and who.moved==17)
local active,busy={},false
function placement.place(spec)
    return function()
        if not spec.when() then
            if busy then return false end
            active[spec.id]=nil
        else
            assert(not next(active))
            active[spec.id]=true
        end
    end
end
local place=require("zones.sevii.sevii_nearby")
local first=place({zone=810,id="first",x=0,z=0})
local second=place({zone=810,id="second",x=25,z=0})
pos={x=12,z=0}
enter[810]()
first()
second()
assert(active.first)
busy=true
step({x=13,z=0})
assert(active.first and not active.second)
busy=false
idle()
assert(active.second and not active.first)
step({x=12,z=0})
assert(active.first and not active.second)
print("Sevii rocks, reload, busy retry and slot reuse OK")
