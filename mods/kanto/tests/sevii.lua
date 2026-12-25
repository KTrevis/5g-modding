-- Run from the repository root with lua mods/kanto/tests/sevii.lua
package.path = "mods/kanto/?.lua;" .. package.path
local people, maps, s, choices = {}, {}, {}, {}
local ok, dex, full, last, ready, party = false, 0, true, "", false, 6
local first = {friendship=254,isEgg=0,personality=77,Name=function() return "Pikachu" end}
local actor = {Face=function() end,Inspect=function() return {object=7} end}
local function ask() return assert(table.remove(choices,1)) end
local function map(zone)
    maps[zone] = maps[zone] or {
        onEnter=function(self,f) self.enter=f end, onIdle=function(self,f) self.idle=f end,
        onStep=function(self,f) self.step=f end,
        onInteract=function(self,x,z,f,when) self[x]={talk=f,closed=when} end,
        npc=function() return zone end,
    }
    return maps[zone]
end
local messages,position,bag={},nil,{}
local I=require("items")
Mod={Game={}}
local codec = require("mods.scenario-kit.storage")({sevii={flat=true,fields=require("sevii_fields")}})
local function reload()
    local saved = codec.decode(codec.encode(s))
    for k in pairs(require("sevii_fields")) do assert(saved[k]==s[k],k) end
end
local G = {
    GetPlayer=function() return {name="Test"} end, NationalDex=function() return dex end,
    GetPartyMember=function() return first end, PartyCount=function() return party end,
    GiveEgg=function(id) assert(id==175) return ok end,
    DaycareEggReady=function() return ready end,ReceiveDaycareEgg=function() ready=false return true end,
    GetDaycare=function(pair) assert(pair) return nil,"empty" end,
}
Mod = {Game=G,On=function() end}
package.loaded.actors = {place=function(spec)
    assert(not people[spec.id],spec.id)
    people[spec.id]=spec
end,onEnter=function() end}
package.loaded["mods.actors.patrol"] = {GetNPC=function() end}
package.loaded["mods.world-kit.world"] = {warp=function(dest) return function()
    if ok and dest.accepted then dest.accepted() end
    return ok
end end}
package.loaded["mods.scenario-kit.scene"]={onEnd=function() end,onDisplay=function() end}
package.loaded.encounter_music=function() end
package.loaded.scene_retry=function() end
package.loaded["mods.scenario-kit.quest"] = {
    onReady=function() end,onBeforeSave=function() end,
    data=s,say=function(text) last=text messages[#messages+1]=text end,ask=ask,choose=ask,map=map,
    choosePokemon=function() return first,1 end,
    reward=function(id) assert(bag[id]) end,run=function(_,f) f() end,
    player={receiveItem=function(_,id)
            if full and id==I.townMap then return false end
            bag[id]=true
            return true
        end,hasItem=function(_,id) return bag[id] end,
        handOverItem=function(_,id) if bag[id] then bag[id]=nil return true end end,
        position=function() return position end,walkTo=function() end},
}
package.loaded.trainer = {fight=function() return ok end}
package.loaded.heal_party = function() end
package.loaded["mods.shop-kit.shop"] = function() return {counter=function() return function() end end} end
local network=require("sevii_network")
require("sevii")
local function talk(id, ...)
    choices={...}
    people["sevii-"..id].talk(actor)
    assert(#choices==0)
end
assert(not network.access(5) and network.access(23))
s.beatBlaine=true
choices={2}
map(726).enter(739)
map(726).idle()
assert(s.seviiInvited and not s.seviiArrival)
choices={1,1}
people["island-pilot"].talk()
assert(not s.seviiArrival)
ok=true
people["island-pilot"].talk()
assert(s.seviiArrival and not network.access(3))
map(810).enter()
map(810).idle()
map(829).enter()
map(829).idle()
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
s.seviiTrip,ok=2,false
map(829).enter()
map(829).idle()
assert(s.seviiTrip==2)
ok=true
talk("bill")
assert(s.seviiTrip==3 and network.access(23) and s.seviiFarewell)
map(726).idle()
assert(not s.seviiFarewell)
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
-- Re-enter the actual map callbacks for each presentation and return.
for i,point in ipairs({{8,15},{10,15},{9,16},{55,395}}) do
    bag={}
    for key in pairs(s) do s[key]=nil end
    s.beatBlaine,s.leagueChampion,s.townMapReceived=true,i%2==0,i>2
    messages,choices,position={},{1},{x=point[1],z=point[2]}
    full=i>2
    if i==4 then
        map(726).enter(739)
        map(726).idle()
    else
        people["island-pilot"].talk()
    end
    assert(s.seviiArrival and #choices==0)
    map(829).enter()
    map(829).idle()
    assert(s.seviiMap and s.seviiTrip==1 and s.townMapReceived)
    local text=table.concat(messages," ")
    assert(text:find(s.leagueChampion and "reigning" or "rising"))
    if i>2 then assert(text:find("add a page")) end
    position={x=6,z=10+i}
    s.seviiTrip=2
    map(829).enter()
    map(829).idle()
    assert(s.seviiTrip==3 and s.seviiFarewell)
end
print("Sevii travel, network, Day Care and rewards OK")
