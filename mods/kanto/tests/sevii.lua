-- Run from the repository root with lua mods/kanto/tests/sevii.lua
package.path = "mods/kanto/?.lua;" .. package.path
local people, maps, s, choices = {}, {}, {}, {}
local ok, dex, full, last, ready, party = false, 0, true, "", false, 6
local first = {friendship=254,isEgg=0,personality=77,Name=function() return "Pikachu" end}
local actor = {Face=function() end,Inspect=function() return {object=7} end}
local function ask() return assert(table.remove(choices,1)) end
local function chain(old,f)
    return old and function(...) old(...) f(...) end or f
end
local function map(zone)
    maps[zone] = maps[zone] or {
        onEnter=function(self,f) self.enter=chain(self.enter,f) end,
        onIdle=function(self,f) self.idle=chain(self.idle,f) end,
        onStep=function(self,f) self.step=f end,
        onInteract=function(self,x,z,f,when) self[x]={talk=f,closed=when} end,
        npc=function() return zone end,
    }
    return maps[zone]
end
local messages,position,bag={},nil,{}
local I=require("data.items")
Mod={Game={}}
local codec = require("mods.scenario-kit.storage")({sevii={flat=true,fields=require("campaign.fields.sevii_fields")}})
local seviiFields = require("campaign.fields.sevii_fields")
local function reload()
    local saved = codec.decode(codec.encode(s))
    for k in pairs(seviiFields) do assert(saved[k]==s[k],k) end
end
local G = {
    GetPlayer=function() return {name="Test"} end, NationalDex=function() return dex end,
    GetPartyMember=function() return first end, PartyCount=function() return party end,
    GiveEgg=function(id) assert(id==175) return ok end,
    DaycareEggReady=function() return ready end,ReceiveDaycareEgg=function() ready=false return true end,
    GetDaycare=function(pair) assert(pair) return nil,"empty" end,
}
Mod = {Game=G,On=function() end}
package.loaded["characters.actors"] = {place=function(spec)
    assert(not people[spec.id],spec.id)
    people[spec.id]=spec
end,onEnter=function() end}
local function none() end
package.loaded["mods.actors.patrol"] = {GetNPC=none,Move={up=none,down=none,left=none,right=none}}
-- Doors and gangways of the maps between Cinnabar and the Center. Stepping
-- on one cancels the scene and enters the next map, as the field does.
local doors = {
    [726]={["48,417"]={828,3,4}}, [727]={["8,20"]={726,48,406}},
    [810]={["22,134"]={829,7,18},["20,154"]={828,5,4}}, [829]={["7,20"]={810,22,135}},
}
local zone, route, moved = 0, {}, {}
-- Bill appears after the native fade, so his maps must start covered.
local overlay, display, dark = "", nil, {}
local function walkTo(_,x,z)
    position={x=x,z=z}
    local door=doors[zone] and doors[zone][x..","..z]
    if door then error(door) end
    return true
end
local function scene(fn,...)
    local fine,why=pcall(fn,...)
    if not fine then
        assert(type(why)=="table",why)
        moved=why
    end
end
-- Run each map's callbacks until the party stands still.
local function travel(first)
    if first then moved=first end
    while moved[1] do
        local previous=zone
        zone,position,moved=moved[1],{x=moved[2],z=moved[3]},{}
        route[#route+1]=zone
        overlay=""
        if maps[zone].enter then maps[zone].enter(previous) end
        display()
        if overlay~="" then dark[#dark+1]=zone end
        if maps[zone].idle then maps[zone].idle() end
    end
    local text=table.concat(route," ")
    route={}
    return text
end
package.loaded["mods.actors.movement"]={escort=function(spec)
    for _,point in ipairs(spec.waypoints) do walkTo(nil,point[1],point[2]) end
end}
package.loaded["mods.cutscene-kit.cutscene"] = {wait=none}
package.loaded["systems.field.field_lighting"] = {shot=function(_,_,_,play) play(nil,none,none) end}
G.PlaySound=none
G.FieldOverlay=function(data) overlay=data end
G.FieldReady=function() return true end
G.Zone=function() return zone end
package.loaded["mods.world-kit.world"] = {warp=function(dest) return function()
    assert(not ok or zone==828,"unexpected warp from map "..zone)
    if ok then
        if dest.accepted then dest.accepted() end
        error({dest.zone,dest.x,dest.z})
    end
    return ok
end end}
package.loaded["mods.scenario-kit.scene"]={onEnd=function() end,
    onDisplay=function(f) display=f end}
package.loaded["mods.visual-effects.field"]={run=none}
package.loaded["systems.trainers.encounter_music"]=function() end
package.loaded["systems.field.scene_retry"]=function() end
package.loaded["mods.scenario-kit.quest"] = {
    onReady=function() end,onBeforeSave=function() end,
    walk=function() return true end,
    data=s,say=function(text) last=text messages[#messages+1]=text end,ask=ask,choose=ask,map=map,
    choosePokemon=function() return first,1 end,
    reward=function(id) assert(bag[id]) end,run=function(_,f) scene(f) end,
    player={receiveItem=function(_,id)
            if full and id==I.townMap then return false end
            bag[id]=true
            return true
        end,hasItem=function(_,id) return bag[id] end,
        handOverItem=function(_,id) if bag[id] then bag[id]=nil return true end end,
        position=function() return position end,walkTo=walkTo},
}
package.loaded["systems.trainers.trainer"] = {fight=function() return ok end}
package.loaded["systems.services.heal_party"] = function() end
package.loaded["mods.shop-kit.shop"] = function() return {counter=function() return function() end end} end
package.loaded["zones.sevii.sevii_roamer"]=function() assert(s.seviiNetwork==7) end
local network=require("zones.sevii.sevii_network")
require("zones.sevii.sevii")
require = nil -- The engine only allows it at load time.
local function talk(id, ...)
    choices={...}
    scene(people["sevii-"..id].talk,actor)
    assert(#choices==0)
end
assert(not network.access(5) and network.access(23))
s.beatBlaine=true
choices={2}
map(726).enter(739)
map(726).idle()
assert(s.seviiInvited and not s.seviiArrival and not s.seviiSailing)
zone,position,choices,ok=727,{x=9,z=14},{1},true
assert(people["island-pilot"].when())
scene(people["island-pilot"].talk)
assert(s.seviiSailing==1 and not s.seviiArrival and not people["island-pilot"].when())
reload()
-- Bill leaves the Center first, boards beside the player and waits aboard.
local bill=people["sevii-bill-shore"]
position={x=48,z=406}
assert(bill.when() and bill.z==408 and people["sevii-bill-cabin"].when() and people["sevii-bill-cabin"].x==4)
position={x=48,z=416} -- moved here from the old pier map
assert(bill.when() and bill.x==47 and bill.z==415)
assert(not people["sevii-bill-pier"].when() and not people["sevii-bill-return"].when())
assert(travel()=="726 828 810 829")
assert(table.concat(dark," ")=="726 828 810 829")
assert(s.seviiTrip==1 and not s.seviiMap)
assert(bag[I.triPass] and bag[I.meteorite])
map(829)[5].talk()
assert(last:find("Level 0"))
full=false
talk("celio")
assert(s.seviiMap and s.townMapReceived)
assert(network.access(5) and network.access(9) and not network.access(11) and not network.access(23))
for _,z in ipairs({829,833,838}) do assert(map(z)[4].closed()) end
s.seviiDetour=true
map(829)[5].talk()
assert(last:find("Level 1"))
assert(not map(829)[4].closed())
-- A crossing that cannot dock keeps the leg and resumes on the next visit.
s.seviiTrip,ok=2,false
assert(travel({829,7,18})=="829 810 828")
assert(s.seviiSailing==2 and s.seviiTrip==2 and last:find("can't dock"))
assert(people["sevii-bill-cabin"].when() and people["sevii-bill-cabin"].x==6 and not people["sevii-bill"].when())
reload()
ok=true
assert(travel({828,5,4})=="828 726")
assert(s.seviiTrip==3 and network.access(23) and not s.seviiFarewell and not s.seviiSailing)
assert(not s.seviiArrival and not people["sevii-bill-home"].when())
s.leagueChampion=true
talk("celio")
assert(not s.seviiNetwork)
dex=1
talk("celio",2)
assert(not s.seviiNetwork)
talk("celio",1)
assert(s.seviiNetwork==1)
s.seviiNetwork=2
talk("celio")
assert(s.seviiNetwork==2 and bag[I.triPass])
bag[I.ruby]=true
talk("celio",2,2,1)
assert(s.seviiNetwork==3 and network.access(17))
assert(not bag[I.ruby] and not bag[I.triPass] and bag[I.rainbowPass])
bag[I.rainbowPass]=nil
assert(not network.access(17) and not network.access(5))
bag[I.rainbowPass]=true
assert(not network.access(19) and not network.access(21))
s.mysticTicket=true
bag[I.mysticTicket]=true
assert(network.access(19) and not network.access(21))
s.seviiNetwork=6
talk("celio")
assert(s.seviiNetwork==6 and not s.seviiComplete)
bag[I.sapphire]=true
talk("celio")
reload()
assert(s.seviiNetwork==7 and s.seviiComplete and s.seviiLinkedNow)
assert(not bag[I.sapphire])
assert(s.vsLinked and s.vsSeeker and bag[674])
map(829)[5].talk()
assert(last:find("Level 2"))
map(829).enter()
talk("celio")
assert(last:find("Abra"))
talk("egg-gentleman")
assert(not s.seviiEggReserved)
first.friendship=255
talk("egg-gentleman")
assert(s.seviiEggReserved and not s.seviiEgg)
reload()
party,ok,first.friendship=3,false,0
talk("egg-gentleman")
assert(not s.seviiEgg)
ok=true
talk("egg-gentleman")
assert(s.seviiEgg and not s.seviiEggReserved)
local deposited=0
G.DepositDaycare=function(slot,id,pair)
    assert(slot==1 and id==77 and pair)
    deposited=deposited+1
    return true
end
talk("house-850",1,1,2)
G.GetDaycare=function(_,slot)
    if slot==2 then
        if deposited==2 then return {name="Eevee",level=15,price=100,gained=0,personality=81} end
        return nil,"empty"
    end
    return {name="Pikachu",level=20,price=300,gained=2,personality=77,compatibility=20}
end
talk("house-850",2,1)
assert(deposited==2)
talk("daycare-1")
assert(last:find("much"))
G.WithdrawDaycare=function(id,price,pair,index)
    assert(pair and ((index==2 and id==81 and price==100) or (index==1 and id==77 and price==300)))
    deposited=deposited-1
    return 1
end
talk("house-850",2,1)
talk("house-850",1,1)
ready=true
assert(people["sevii-daycare-2"].when() and not people["sevii-daycare-1"].when())
talk("house-850")
assert(last:find("outside"))
talk("daycare-2",2,3)
assert(ready)
G.DeclineDaycareEgg=function() ready=false return true end
talk("daycare-2",2,2)
assert(not ready)
ready=true
talk("daycare-2",1)
assert(not ready)
talk("spa-master")
assert(s.seviiSmash)
reload()
-- Leave from each side of Bill and check both presentations and returns.
for i,point in ipairs({{8,15},{10,15},{9,16},{55,395}}) do
    bag={}
    for key in pairs(s) do s[key]=nil end
    s.beatBlaine,s.leagueChampion,s.townMapReceived=true,i%2==0,i>2
    messages,choices,moved,route={},{1},{},{}
    full=i>2
    local path="726 828 810 829"
    if i==4 then
        zone=739
        assert(travel({726,55,395})==path)
    else
        zone,position=727,{x=point[1],z=point[2]}
        scene(people["island-pilot"].talk)
        assert(travel()==path)
    end
    assert(#choices==0 and s.seviiMap and s.seviiTrip==1 and s.townMapReceived and not s.seviiArrival)
    local text=table.concat(messages," ")
    assert(text:find(s.leagueChampion and "reigning" or "rising"))
    if i>2 then assert(text:find("add a page")) end
    s.seviiTrip=2
    dark={}
    assert(travel({829,7,18})=="829 810 828 726")
    assert(table.concat(dark," ")=="810 828 726")
    assert(s.seviiTrip==3 and not s.seviiFarewell)
end
print("Sevii travel, network, Day Care and rewards OK")
