-- Run from the repository root with lua mods/kanto/tests/sevii_sapphire.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local s, maps, specs, live, bag, party, blocks = {}, {}, {}, {}, {}, {}, {}
local pos, facing, last, won, full, cut, answer, cry, lastFight, ticks = {},0,nil,false,false,false,1,nil,nil,0
local function at(x,z) pos={x=x,z=z} end
local function run(fn,...)
    local co = coroutine.create(fn)
    local ok,reason = coroutine.resume(co,...)
    while ok and coroutine.status(co)~="dead" do
        ticks=ticks+1
        assert(ticks<1000)
        ok,reason=coroutine.resume(co)
    end
    assert(ok,reason)
end
local function map(zone)
    if maps[zone] then return maps[zone] end
    local m={tiles={},steps={},entries={},idle={}}
    function m:onStep(fn) table.insert(self.steps,fn) end
    function m:onEnter(fn) table.insert(self.entries,fn) end
    function m:onIdle(fn) table.insert(self.idle,fn) end
    function m:onInteract(x,z,fn,when)
        self.tiles[x..","..z]=function() if not when or when() then run(fn) end end
    end
    function m:npc(id) return id end
    maps[zone]=m
    return m
end
local function step(zone,x,z)
    at(x,z)
    for _,fn in ipairs(map(zone).steps) do fn(pos) end
end
local function enter(zone)
    for _,fn in ipairs(map(zone).entries) do fn() end
end
local function spawn(spec)
    local actor={x=spec.x,z=spec.z}
    function actor:Face(d) self.dir=d end
    function actor:Despawn() live[spec.id]=nil return true end
    function actor:Teleport(tx,tz) self.x,self.z=tx,tz return true end
    function actor:Inspect() return {object=spec.id} end
    live[spec.id]=actor
    return actor
end
local function place(spec) assert(not specs[spec.id]) specs[spec.id]=spec end
local function talk(id) run(specs[id].talk,live[id] or spawn(specs[id])) end
local M={}
for _,dir in ipairs({"left","right","up","down"}) do M[dir]=function(n) return {dir,n} end end
function M.run(dir,n) return {({"up","down","left","right"})[dir+1],n} end
local function walk(actor,steps)
    for _,action in ipairs(steps) do
        local d,n=table.unpack(action)
        assert(n>0)
        for _=1,n do
            actor.x=actor.x+(d=="left" and -1 or d=="right" and 1 or 0)
            actor.z=actor.z+(d=="up" and -1 or d=="down" and 1 or 0)
            assert(actor.x~=pos.x or actor.z~=pos.z,"walked through player")
        end
    end
    return true
end
local leaf = 88.5
Mod={Game={MoveProp=function(x,_,toX) if x~=leaf then return false end leaf=toX return true end,
    SeenSpeciesName=function(id) if id==52 then return "Meowth" end end,
    ItemName=function(id) return "item "..id end, GetPlayerFacing=function() return facing end, HoldDirections=function(d) if d then facing=d end end,
    FocusCamera=function() end, FollowPlayer=function() end, PlayCry=function(id) cry=id end, PlaySound=function() return true end, SetTileCollision=function() return true end,
    GetParty=function() return party end}}
package.loaded["mods.scenario-kit.quest"]={data=s,map=map,say=function(text) last=text end,
    ask=function() return answer end, run=function(_,fn) run(fn) end, walk=walk,reward=function() end,
    player={position=function() return pos end,spinTo=function(_,x,z) at(x,z) return true end,
        hasItem=function(_,id) return (bag[id] or 0)>0 end,
        handOverItem=function(_,id) bag[id]=bag[id]-1 return true end,
        receiveItem=function(_,id) if full then return false end bag[id]=(bag[id] or 0)+1 return true end}}
package.loaded["mods.actors.patrol"]={GetNPC=function(id) return live[id] end,SpawnNPC=spawn,Move=M}
package.loaded["mods.world-kit.world"]={block=function(x,z,b) blocks[x..","..z]=b return true end,
    warp=function(spec) return function() at(spec.x,spec.z) spec.accepted() return true end end}
package.loaded["characters.actors"]={place=place,onEnter=function(zone,fn) map(zone):onEnter(fn) end,
    leave=function(actor,steps,_,finish) walk(actor,steps) if finish then finish(actor) else actor:Despawn() end end}
package.loaded["systems.field.field_moves"]={cut=function() return cut end}
package.loaded["mods.visual-effects.field"]={run=function(n,fn) for i=1,n do fn(i,function() end) end return true end}
package.loaded["systems.field.scene_retry"]=function() return function() end end
package.loaded["systems.trainers.rival_music"]=function() return function() end end
package.loaded["systems.trainers.trainer"]={place=place,fight=function(_,_,_,team) lastFight=team return won end}
require("zones.sevii.sevii_sapphire")
require("zones.sevii.sevii_resort")

s.seviiNetwork=3
assert(specs.dottedGuard.when() and specs.blueSix.when())
at(7,18)
spawn(specs.blueSix)
map(858).idle[1]()
assert(s.seviiRivalSix and not specs.blueSix.when() and not live.blueSix)
enter(815)
assert(blocks["65,194"])
s.seviiNetwork=4
assert(not specs.dottedGuard.when())
map(815).tiles["65,194"]()
assert(not s.dottedDoor)
cut=true
map(815).tiles["65,194"]()
enter(815)
assert(s.dottedDoor and not blocks["65,194"])
enter(921)
assert(blocks["21,16"])
for i,hint in ipairs({"UP","LEFT","RIGHT","DOWN"}) do enter(921+i) assert(last:find(hint)) end
enter(814)
map(814).tiles["88,66"]()
assert(not s.depotDoor)
s.seviiPassword1=true
map(814).tiles["88,66"]()
assert(not s.depotDoor)
for _,p in ipairs({{15,15},{15,17},{14,16},{16,16}}) do
    s.seviiNetwork=4
    at(table.unpack(p))
    talk("dottedSapphire")
    assert(s.seviiNetwork==5 and not live.dottedThief and not live.dottedSapphire and not specs.dottedSapphire.when())
end
enter(921)
assert(not blocks["21,16"])
local start=ticks
map(814).tiles["88,66"]()
assert(s.depotDoor and ticks-start==120 and leaf==89.03125)
leaf=88.5 -- the block reloads with the leaf closed
enter(814)
assert(not blocks["88,66"] and leaf==89.03125)
enter(967)
assert(blocks["22,10"])
step(967,26,20)
assert(pos.z==21)
map(967).tiles["7,4"]()
assert(last:find("frightened"))
talk("depotChief")
assert(not lastFight)
s.depotSwitch=true
run(specs.depotSwitch.onVictory)
for x=26,27 do step(967,x,20) assert(pos.z==19) end
talk("depotChief")
assert(not s.depotClear and lastFight[3][1]==229)
won=true
talk("depotChief")
assert(s.depotClear and not live.depotChief and not blocks["22,10"] and not specs.meadowEast.when())
map(967).tiles["7,4"]()
assert(last:find("empty"))
won=false
talk("depotGideon")
assert(s.seviiNetwork==5)
for i,id in ipairs({100,101,81,82,137}) do assert(lastFight[i][1]==id and lastFight[i][2]==46) end
won=true
full=true
talk("depotGideon")
assert(s.seviiGideonWon and s.seviiNetwork==5 and not bag[671])
full,won=false,false
talk("depotGideon")
assert(s.seviiNetwork==6 and bag[671]==1)
won=true
talk("depotGideon")
assert(last:find("Hoenn"))
s.seviiNetwork=7
talk("depotGideon")
assert(last:find("red hair"))
local memorial=map(814).tiles["109,108"]
bag[32],answer=2,0
memorial()
assert(bag[32]==2)
answer,full=1,true
memorial()
assert(bag[32]==1 and s.memorialDrink and not s.memorialTM)
full=false
talk("memorialFriend")
memorial()
assert(s.memorialTM and bag[369]==1 and bag[32]==1)
at(15,16)
won=false
talk("selphyCave")
assert(not s.selphyStage)
spawn(specs.selphyCave)
won=true
talk("selphyCave")
assert(s.selphyStage==2 and specs.selphyDoor.when())
talk("selphyDoor")
assert(s.selphyStage==3 and specs.selphyHome.when())
spawn(specs.selphyButler)
talk("selphyHome")
assert(s.selphySteps==250)
for _=1,250 do step(814,90,16) end
talk("selphyHome")
assert(s.selphySpecies==52 and s.selphyName=="Meowth" and s.selphySteps==250)
local prize = s.selphyReward
assert(({[11]=true,[89]=true,[88]=true,[90]=true,[91]=true,[92]=true,[50]=true})[prize])
party[1]={species=52,isEgg=1}
talk("selphyHome")
assert(not bag[prize])
party[1].isEgg,full=0,true
at(4,4)
talk("selphyHome")
assert(s.selphyGift and not bag[prize] and s.selphyReward==prize and cry==52)
full=false
for i,p in ipairs({{4,6},{4,4},{3,5},{5,5}}) do
    at(table.unpack(p))
    if i>1 then
        s.selphyRequest=2 -- an existing save with an unfinished request
        s.selphySteps=100
    end
    talk("selphyHome")
    assert(not s.selphyGift and not s.selphySteps and not s.selphyReward)
    if i==1 then assert(bag[prize]==1)
    else assert(bag[11]==i-1+(prize==11 and 1 or 0)) end
    assert(live.selphyButler.x==10 and live.selphyButler.z==8)
end
print("Sevii Sapphire, warehouse, Memorial Pillar and Selphy OK")
