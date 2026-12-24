-- Run from the repository root with lua mods/kanto/tests/sevii_tower.lua.
package.path="mods/kanto/?.lua;"..package.path
local s,people,maps,hooks,choices,bag={},{},{},{},{},{}
local seconds,duels,party,zone=20,0,2,956
local lose,full,last,format=false,false
local function choose() return table.remove(choices,1) end
local function map(id)
    maps[id]=maps[id] or {
        onStep=function(self,f) self.step=f end,
        onInteract=function(self,x,z,f) self[x..","..z]=f end,
        onEnter=function(self,f) self.enter=f end,
        npc=function(_,obj) assert(obj==15) return id end,
    }
    return maps[id]
end
Mod={On=function(k,fn) hooks[k]=fn end,Game={
    PlaySeconds=function() return seconds end,
    GetParty=function()
        local result={}
        for i=1,party do result[i]={isEgg=0,hp=1} end
        return result
    end,
}}
local codec=require("mods.scenario-kit.storage")({tower={flat=true,fields=require("sevii_tower_fields")}})
local function reload()
    local back=codec.decode(codec.encode(s))
    for k in pairs(require("sevii_tower_fields")) do
        assert(s[k]==back[k],k)
        s[k]=back[k]
    end
end
package.loaded["mods.scenario-kit.quest"]={data=s,choose=choose,ask=choose,map=map,say=function(text) last=text end}
package.loaded["mods.world-kit.world"]={warp=function(dest) return function() zone=dest.zone return true end end}
package.loaded.scene_retry=function() end
package.loaded.heal_party=function() end
package.loaded["mods.shop-kit.shop"]=function() return {counter=function() return function() end end} end
package.loaded["mods.actors.patrol"]={GetNPC=function() return {Inspect=function() return {object=15} end} end}
package.loaded["mods.scenario-kit.quest"].run=function(_,fn) fn() end
package.loaded.trainer={fight=function(floor,name,class,team,spec)
    assert(floor==957+s.towerWins and spec.moneyRate==0)
    for _,mon in ipairs(team) do assert(#mon==7 and mon[3]>=1 and mon[3]<=164) end
    assert(spec.double==(format==2) and #team==(format==2 and 2 or 1))
    assert(hooks["battle.exp"]()==false)
    local money={delta=55}
    hooks["money.change"](money)
    assert(money.delta==0)
    seconds=seconds+9
    duels=duels+1
    if lose then spec.onDefeat() return false end
    return true
end}
require("sevii_tower")(function(_,id,_,_,_,talk) people[id]=talk end,function(id,_,key)
    if full then return end
    assert(not bag[id])
    bag[id],s[key]=true,true
end)
local function talk(who,...)
    choices={...}
    people[who]({Inspect=function() return {object=15} end})
    assert(#choices==0)
end
talk("tower",1)
assert(not s.towerMode)
party=1
talk("tower",1,2)
assert(not s.towerMode)
party=2
talk("tower",1,1)
talk("referee")
talk("coach-964")
assert(s.towerWins==0 and not s.towerResult and duels==0)
talk("tower",2,2)
assert(s.towerMode==1)
talk("tower",2,1)
assert(not s.towerMode)
talk("tower",1,4)
maps[816].enter()
assert(s.towerInterrupted and not s.towerMode)
talk("tower",1,3)
lose,format=true,3
talk("coach-957",1)
assert(zone==956 and s.towerInterrupted and not s.towerMode)
lose=false
for _,course in ipairs({1,2,3,4,1}) do
    local start=seconds
    choices={1,course}
    maps[956].step({x=10,z=9,dir=1})
    assert(#choices==2)
    maps[956].step({x=10,z=9,dir=0})
    assert(#choices==0)
    assert(s.towerMode==course and zone==957)
    for round=1,8 do
        local id="coach-"..(956+round)
        format=course==4 and (round-1)%3+1 or course
        if format==2 then
            party=1
            talk(id)
            assert(s.towerWins==round-1)
            party=2
        end
        local before=duels
        talk(id,2)
        assert(duels==before)
        if round%2==0 then
            choices={1,1}
            maps[956+round].step({x=format==2 and 7 or 6,z=13})
            assert(#choices==0)
        else
            talk(format==2 and "partner-"..(956+round) or id,1,1)
        end
        talk(id)
        assert(duels-before==(format==3 and 3 or 1) and s.towerWins==round and zone==957+round)
        assert(hooks["battle.exp"]()==nil)
        reload()
    end
    local best=s["towerBest"..course]
    if best then seconds=seconds+90 end
    full=true
    talk("referee")
    assert(s.towerTime==seconds-start and s["towerBest"..course]==(best or seconds-start))
    assert(not s.towerMode and s.towerResult==course)
    reload()
    if not best then
        talk("tower")
        assert(not s.towerMode and not s["towerAward"..course])
    end
    full=false
    talk("referee")
    talk("referee")
    assert(s["towerAward"..course])
end
talk("tower",2)
assert(last:find("Mixed") and bag[252] and bag[235] and bag[233] and bag[221])
print("Trainer Tower: all four courses, 8 floors, rewards, records, losses and interruptions OK")

map(956)["7,10"]()
assert(last:find("Mixed"))
map(966).enter(956)
choices={1}
map(966)["3,4"]()
assert(zone==965)
map(966).enter(965)
choices={2}
map(966)["4,4"]()
assert(zone==956)
