-- Run from the repository root with lua mods/kanto/tests/sevii_north.lua.
package.path="mods/kanto/?.lua;"..package.path
local s,registry,events,visibles,maps,teams={},{},{},{},{},{}
local answer,party,heals,z,heading,bag,won=1,3,0,85,2,{},false
local last,warp,challenge,cry,entry
local function map(zone)
    maps[zone]=maps[zone] or {
        onInteract=function(self,x,y,fn) self[x.."/"..y]=fn end,
        onStep=function(self,fn) self.step=fn end,onIdle=function(self,fn) self.idle=fn end,
        npc=function(_,id) return id end,
    }
    return maps[zone]
end
local actor={Face=function() end,Despawn=function() end,Inspect=function() return {object=7} end}
local Q={run=function(_,fn) fn() end,data=s,map=map,say=function(text) last=text end,reward=function() end,ask=function() return answer end,
    player={position=function() return {x=60,z=z} end,heal=function() heals=heals+1 end,
        receiveItem=function(_,id) if not bag then return false end bag[id]=(bag[id] or 0)+1 return true end}}
Mod={Game={PlayCry=function(id) cry=id end,PlaySound=function() end,PartyCount=function() return party end,
    GetPlayerFacing=function() return heading end,HoldDirections=function(d) heading=d or heading end},
    On=function(event,fn) events[event]=fn end}
package.loaded["mods.scenario-kit.quest"]=Q
package.loaded["mods.world-kit.world"]={warp=function(dest) return function() warp=dest.zone return true end end}
package.loaded["mods.actors.patrol"]={GetNPC=function() return actor end}
package.loaded["systems.field.scene_retry"]=function() end
package.loaded["systems.travel.ferry_boarding"]=function(stop,side)
    assert(side==-1 and (stop==5 or stop==8))
    return function() warp=828 return true end,808+stop,stop,0
end
local function place(spec)
    assert(not registry[spec.id],spec.id)
    registry[spec.id]=spec
    return function()
        if not spec.when or spec.when() then visibles[spec.id]=true else visibles[spec.id]=nil end
        local count=0
        for _ in pairs(visibles) do count=count+1 end
        assert(count<=16)
    end
end
package.loaded["characters.actors"]={place=place,onEnter=function(zone,fn) assert(zone==816) entry=fn end}
package.loaded["systems.trainers.trainer"]={
    place=function(spec)
        assert(spec.sight==2 and #spec.party>0)
        teams[spec.id]=spec
        return place(spec),function() challenge=spec.id end
    end,watch=function() end,
    fight=function(npc,name,_,team) assert(npc==7 and name=="Fern" and #team==3) return won end,
}
local fields=require("campaign.fields.sevii_north_fields")
local codec=require("mods.scenario-kit.storage")({north={flat=true,fields=fields}})
require("zones.sevii.sevii_north")
local function talk(id)
    local spec=assert(registry["north-"..id])
    local thread=coroutine.create(spec.talk)
    repeat local ok,msg=coroutine.resume(thread,actor) assert(ok,msg) until coroutine.status(thread)=="dead"
end
local count=0
for id in pairs(teams) do assert(fields[id]=="boolean",id) count=count+1 end
assert(count==21)
entry()
local seven=map(816)
seven.step({z=104})
assert(visibles["north-s13"] and not visibles["north-n1"])
talk("s8")
assert(challenge=="north-s7")
seven.step({z=103})
assert(visibles["north-n1"] and not visibles["north-s1"])
talk("n11")
assert(challenge=="north-n10")
s.beatCeruleanRival=true
answer=2
talk("neighbor")
assert(s.fieldNotes==nil)
s.seviiNetwork=7
talk("neighbor")
talk("dolls")
talk("s9")
assert(s.fieldNotes==7<<12)
talk("pet54")
assert(cry==54)
assert(registry["north-toy6"].when() and not registry["north-toy7"].when())
for i=1,9 do events["game.cleared"]({team_count=1}) end
assert(registry["north-toy14"].when())
s.northWins,s.leagueChampion=nil,true
events["game.cleared"]({team_count=1})
assert(s.northWins==2 and registry["north-toy7"].when())
s.leagueChampion=nil
talk("stickers")
assert(not s.northStickers)
events["egg.hatch"]({species=175})
s.leagueChampion,s.returnWins=true,1
talk("stickers")
assert(s.northStickers==7)
talk("dancer")
assert(heals==0 and not s.northDanced)
answer=1
talk("dancer")
talk("dancer")
assert(heals==2 and s.northDanced)
talk("chansey")
assert(cry==113)
s.seviiNetwork=2
talk("sailor4")
assert(not warp)
s.seviiNetwork=3
talk("sailor7")
assert(warp==828)
party=4
talk("hostess")
assert(not s.northGuestInvited)
party=3
talk("hostess")
assert(warp==868 and s.northGuestInvited)
talk("visitor")
assert(warp==867 and not s.northGuest and s.northGuestResult==2)
map(867).idle()
assert(not s.northGuestResult and last:find("lost"))
s.northGuestResult=3
map(867).idle()
assert(not s.northGuestResult and last:find("draw"))
won=true
talk("visitor")
assert(s.northGuest and heals==4 and s.northGuestResult==1)
map(867).idle()
assert(last:find("won"))
talk("hostess")
assert(last:find("splendid"))
for i=1,12 do
    local id="northBall"..i
    local spec=registry[id]
    bag=false
    spec.talk(actor)
    assert(spec.when())
    bag={}
    spec.talk(actor)
    assert(next(bag) and s[id] and not spec.when())
end
local saved=codec.decode(codec.encode(s))
for key in pairs(fields) do assert(saved[key]==s[key],key) end
print("Sevii north: 21 outdoor teams, 2 partners, sectors, journal, dolls, host, dance, ferry, 12 pickups and save OK")
