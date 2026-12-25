package.path="mods/kanto/?.lua;"..package.path
-- The mod item keeps its own ID. Members 357/358 belong to the Super Rod.
local icons=assert(io.open("mods/kanto/eidos/tables/item_icons.txt"))
local rows=icons:read("a")
icons:close()
assert(rows:match("\n674 = 441 442\n"))
assert(not rows:match("\n443 = ") and not rows:match("\n447 = "))
local s, maps, actors, npc = {}, {}, {}, {}
local ready,use,answer,bag,room,alert,zone,roll
local function map(id)
    maps[id]=maps[id] or {
        onIdle=function(self,fn) self.idle=fn end,
        onStep=function(self,fn) self.step=fn end,
        onEnter=function(self,fn) self.enter=fn end,
    }
    return maps[id]
end
local Q={data=s,map=map,player={
    hasItem=function(_,id) return id==674 and bag end,
    receiveItem=function(_,id) assert(id==674) bag=room return room end,
    position=function() return {x=5,z=8} end,
},onReady=function(fn) ready=fn end,run=function(_,fn) fn() end,ask=function() return answer end,
say=function() end,reward=function(id) assert(id==674 and bag) end}
Mod={Game={Zone=function() return zone end,PlaySound=function() end},OnFieldItem=function(fn) use=fn end}
package.loaded["mods.scenario-kit.quest"]=Q
package.loaded.actors={place=function(p) actors[p.id]=p end}
package.loaded["mods.actors.patrol"]={GetNPC=function(id) return npc[id] end}
package.loaded["mods.cutscene-kit.cutscene"]={wait=function() end}
math.random=function(n) assert(n==100) return roll end
local rematches=require("rematches")
rematches.register()
local trainer=rematches.install({place=function(spec) return spec,42 end})
local calls=0
local r, extra=trainer.place{zone=451,id="shorts",name="Ben",party={{19,11,50,33,39,98},{23,11,22,35,43,40}},onVictory=function() calls=calls+1 end}
assert(extra==42 and not r.rematch())
assert(not trainer.place({zone=756}).rematch and not trainer.place({zone=451,leader="badge"}).rematch)
local coach=actors["vs-coach"].talk
answer=2 coach() assert(not bag and not s.vsSeeker)
answer=1 coach() assert(not bag and not s.vsSeeker)
room=true coach() assert(bag and s.vsSeeker)
bag=nil ready() assert(bag)
assert(not use({item=673}))
local function scan(id)
    zone=id
    assert(use({item=674}))
    maps[zone].idle()
end
scan(756) scan(451)
assert(s.seekerSteps==0)
local pos={x=20,z=8,dir=1}
local facing
npc.shorts={Inspect=function() return pos end,Alert=function() assert(facing==2) alert=true end,
    Face=function(_,dir) facing=dir end}
scan(451) assert(s.seekerSteps==0)
pos.x=6
scan(451) assert(s.seekerSteps==100 and not r.rematch())
s.shorts=true
r.onVictory(false)
for i=1,99 do maps[756].step() end
scan(451) assert(s.seekerSteps==1 and not r.rematch())
maps[451].step()
roll=30 scan(451)
assert(not alert and not r.rematch())
roll=31
local function charge()
    for i=1,100 do maps[451].step() end
    scan(451)
end
charge()
assert(facing==pos.dir and r.rematch() and alert and r.rematchParty[1][1]==20 and r.rematchParty[1][2]==20)
assert(r.party[1][1]==19 and r.party[1][2]==11 and #r.party==2)
r.onVictory(true)
assert(not r.rematch() and calls==2 and s.returnWins==1 and s.seekerSteps==100)
for _,stage in ipairs({{64,28},{256,36},{0,50},{0,60}}) do
    s.flyTowns,s.leagueChampion,s.seviiComplete=stage[1],stage[2]>=50,stage[2]>=60
    charge()
    assert(r.rematch() and r.rematchParty[2][1]==24 and r.rematchParty[2][2]==stage[2])
    if stage[2]>=36 then assert(#r.rematchParty==3) end
    maps[451].enter() assert(not r.rematch())
end
charge()
for i=1,100 do maps[451].step() end
assert(not r.rematch())
print("VS Seeker: gift, migration, range, response, charge, expiry, five tiers and evolution OK")
