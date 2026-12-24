-- Run from repository root with lua mods/kanto/tests/sevii_west.lua.
package.path="mods/kanto/?.lua;"..package.path
local maps,people,trainers,stock,state,answers={}, {}, {}, {}, {}, {}
local last,heal,warped,cry,full="",0,false
local inventory={}
local function map(zone)
    if not maps[zone] then
        maps[zone]={
            onEnter=function(self,f) self.enter=f end,
            onStep=function(self,f) self.step=f end,
            onInteract=function(self,x,z,f) self[x.."/"..z]=f end,
        }
    end
    return maps[zone]
end
local function choose() return table.remove(answers,1) end
local events={}
Mod={On=function(id,fn) events[id]=fn end,Game={PlayCry=function(id) cry=id end}}
local codec=require("mods.scenario-kit.storage")({west={flat=true,fields=require("sevii_west_fields")}})
package.loaded["mods.scenario-kit.quest"]={map=map,data=state,choose=choose,ask=choose,
    say=function(line) last=line end,run=function(_,f) f() end,reward=function() end,
    player={receiveItem=function(_,id)
        if full then return false end
        inventory[id]=(inventory[id] or 0)+1
        return true
    end},
}
package.loaded.actors={place=function(t) assert(not people[t.id],t.id) people[t.id]=t end}
package.loaded.trainer={
    place=function(t) assert(not trainers[t.id]) trainers[t.id]=t return nil,function() last=t.name end end,
    watch=function() end,
}
package.loaded["mods.shop-kit.shop"]=function()
    return {counter=function(spec) return function() stock[#stock+1]=#spec.offers end end}
end
package.loaded["mods.world-kit.world"]={warp=function(dest) return function() warped=dest return true end end}
package.loaded.scene_retry=function() end
package.loaded.heal_party=function() heal=heal+1 end
package.loaded.field_moves={cutTreeSprite=108,cut=function() return not full end}
require("sevii_west")
local function talk(id,...)
    local p=assert(people["west-"..id])
    assert(not p.when or p.when())
    answers={...}
    p.talk()
end
local battles,doubles=0,0
for id,t in pairs(trainers) do
    assert(require("sevii_west_fields")[id]=="boolean" and t.sight==2 and t.seviiRematch)
    battles=battles+1
    if t.double then doubles=doubles+1 assert(#t.party==2) end
end
assert(battles==19 and doubles==2)
talk("kia")
assert(last=="Mik & Kia")
talk("meg")
assert(last=="Joy & Meg")
state.seviiArrival=true
assert(not trainers["west-amara"].when())
state.seviiArrival=nil
for _,zone in ipairs({830,834,839,847,854,859,865}) do
    for _,prefix in ipairs({"union","wireless","direct"}) do
        assert(not people["west-"..prefix..zone])
    end
end
for n=1,3 do
    state.seviiTrip=0
    warped=nil
    talk("sailor"..n)
    assert(not warped)
    state.seviiTrip=1
    talk("sailor"..n,2)
    assert(not warped)
    talk("sailor"..n,1)
    assert(warped.zone==828 and warped.x==3+n*2)
end
assert(not people["west-doduo"].when() and people["west-port-biker1"].when())
talk("friend")
assert(last:find("not Lostelle"))
state.lostelleStage=3
talk("doduo")
assert(cry==84 and not people["west-port-biker1"].when())
state.lostelleStage=4
talk("friend")
assert(last:find("together"))
state.seviiNetwork=7
for i=1,4 do
    maps[811].enter()
    talk("stall")
    talk("stall")
    assert(state.westShop==i and stock[#stock]==2*i)
end
state.beatCeruleanRival=true
talk("fan")
talk("bruno")
talk("beauty")
local mask=state.fieldNotes
assert(mask and mask~=0)
talk("beauty")
assert(state.fieldNotes==mask)
maps[889].enter()
maps[889].step{x=15,z=32}
maps[889].step{x=15,z=32}
assert(heal==1)
maps[889].enter()
maps[889].step{x=15,z=32}
assert(heal==2)
assert(not people["west-games"])
assert(not maps[835] or not (maps[835]["5/5"] or maps[835]["9/5"]))
-- An old save can still contain both versions of the scores.
local old=require("mods.scenario-kit.storage")({west={flat=true,fields={
    westShop="number",westJump="number",westBerries="number",jumpBest="number",
    berryBest="number",jumpCount="number",berryCount="number",
}}})
local restored=codec.decode(old.encode({westShop=3,westJump=4,westBerries=6,
    jumpBest=10,berryBest=20,jumpCount=3,berryCount=4}))
assert(restored.westShop==3 and not restored.jumpBest and not restored.westJump)
for _,t in ipairs({{810,"44/71",38},{810,"43/106",77},{810,"43/117",48},{812,"118/43",52}}) do
    local take=maps[t[1]][t[2]]
    full=true
    take()
    assert(not inventory[t[3]])
    full=false
    take()
    take()
    assert(inventory[t[3]]==1)
end
for _,id in ipairs({"westRevive","westMaxEther","westHeal","westMaxElixir"}) do
    local p=people[id]
    assert(p.when())
    p.talk({Despawn=function() end})
    assert(not p.when())
end
local cleared=0
for i=1,14 do
    local tree=assert(people["west-tree-"..i])
    local actor={Despawn=function() cleared=cleared+1 return true end}
    full=true
    tree.talk(actor)
    full=false
    tree.talk(actor)
    assert(cleared==i and not tree.when())
end
events["route.change"]()
assert(people["west-tree-1"].when())
local save=codec.decode(codec.encode(state))
for key in pairs(require("sevii_west_fields")) do assert(save[key]==state[key],key) end
print("Sevii 1-3: routes, sailors, native centers, shop, spa, loot and persistence OK")
