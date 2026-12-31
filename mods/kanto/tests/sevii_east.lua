-- Run from the repository root with lua mods/kanto/tests/sevii_east.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local s, maps, specs, live, bag, party, flags = {}, {}, {}, {}, {}, {}, require("campaign.fields.sevii_east_fields")
local p, last, full, yes, destination, strength, cut, step, challenge
local function map(zone)
    if maps[zone] then return maps[zone] end
    local m = {entries={},idle={},tiles={}}
    function m:onIdle(fn) table.insert(self.idle,fn) end
    function m:onInteract(x,z,fn,when)
        local k=x..","..z
        assert(not self.tiles[k],k)
        self.tiles[k]=function() if not when or when() then fn() end end
    end
    maps[zone]=m
    return m
end
local function enter(zone,fn) table.insert(map(zone).entries,fn) end
local function place(spec)
    local id = spec.id
    assert(not specs[id],id)
    specs[id]=spec
    local function refresh()
        if spec.when and not spec.when() then live[id]=nil return end
        live[id]=live[id] or {Despawn=function() live[id]=nil return true end}
    end
    enter(spec.zone,refresh)
    return refresh
end
local function trainer(spec)
    local id=spec.id
    party[id]=spec.party
    assert(flags[id]=="boolean",id)
    return place(spec),function() challenge=id end
end
Mod={Game={GetPlayerFacing=function() return 2 end}}
local Q={data=s,map=map,say=function(text) last=text end,reward=function() end,
    ask=function() return yes and 1 or 0 end,walk=function(_,steps) step=steps[1] return true end,
    player={position=function() return p end,receiveItem=function(_,id)
        if full then return false end
        bag[id]=(bag[id] or 0)+1
        return true
    end}}
package.loaded["mods.scenario-kit.quest"]=Q
package.loaded["systems.travel.ferry_boarding"]=function(stop,side)
    assert(side==2 and (stop==6 or stop==7))
    return function() destination={zone=828,x=1+2*stop} return true end,808+stop,stop,155
end
package.loaded["characters.actors"]={place=place,onEnter=enter}
package.loaded["systems.trainers.trainer"]={place=trainer,watch=function() end}
package.loaded["systems.field.field_moves"]={cutTreeSprite=108,cut=function() return cut end,strength=function() return strength end}
local movement={}
for _,dir in ipairs({"up","down","left","right"}) do movement[dir]=function(n) return dir..n end end
package.loaded["mods.actors.patrol"]={Move=movement}
package.loaded["mods.world-kit.world"]={warp=function(dest) return function() destination=dest return true end end}
package.loaded["systems.field.scene_retry"]=function() return function() end end
require("zones.sevii.sevii_east")
local function move(zone,x,z,group,n,first)
    p={x=x,z=z}
    if first then
        live={}
        for _,fn in ipairs(map(zone).entries) do fn() end
    end
    for _,fn in ipairs(map(zone).idle) do fn() end
    local count=0
    for id in pairs(live) do
        assert(id:sub(1,6)=="east"..group,id)
        count=count+1
    end
    assert(count==n,group..": "..count)
end
local function talk(id) specs[id].talk(live[id]) end
move(814,64,59,"5V",7,true)
talk("east5V2")
assert(live.east5V2 and not s.east5V2)
cut=true
talk("east5V2")
assert(not live.east5V2 and s.east5V2)
full=true
talk("east5V5")
assert(live.east5V5 and not bag[24])
full=false
talk("east5V5")
assert(s.east5V5 and bag[24]==1)
move(814,91,15,"5N",8)
move(814,110,110,"5M",4)
move(814,63,56,"5V",5)
move(815,76,151,"6C",7,true)
move(815,95,111,"6C",5)
talk("east6C6")
assert(challenge=="east6C5")
move(815,25,53,"6W",8)
talk("east6W5")
assert(challenge=="east6W4")
move(815,65,194,"6R",15)
talk("east6R6")
assert(not step)
strength=true
for i=6,13 do step=nil talk("east6R"..i) assert(step=="left1") end
s.depotClear=true
move(815,25,53,"6W",7)
assert(not live.east6W6)
map(815).tiles["82,201"]()
map(815).tiles["82,201"]()
assert(bag[80]==1 and s.eastSun)
s.selphyStage=2
assert(not specs.eastCave10.when())
s.selphyStage=3
assert(specs.eastCave10.when())
for id,cabin in pairs({east5V7=13,east6C12=15}) do
    destination=nil
    s.seviiNetwork,yes=2,true
    talk(id)
    assert(not destination)
    s.seviiNetwork,yes=3,false
    talk(id)
    assert(not destination)
    yes=true
    talk(id)
    assert(destination.zone==828 and destination.x==cabin)
end
local count=0
for id,team in pairs(party) do
    count=count+1
    for _,mon in ipairs(team) do assert(mon[2]>=46 and mon[2]<=50 and #mon>=6,id) end
end
assert(count==30,count)
assert(party.east6C5[1][1]==25 and party.east6C5[2][1]==25)
assert(party.east6W4[1][1]==61 and party.east6W4[2][1]==121)
print("Sevii east: seven outdoor sectors, shared doubles, ferry access, Strength, Cut, pickup retries and 30 teams OK")
