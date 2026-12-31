-- Run from the repository root with lua mods/kanto/tests/eon_museum.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local eon = {steven=1, latios=2, stone=3, dew=4}
local state, bag, player, actors = {}, {}, {}, {}
local full, locked, reward, cry, accept, outcome, caught, removed, attempts
function player:position() return {x=15, z=9} end
function player:hasItem(id) return (bag[id] or 0)>0 end
function player:receiveItem(id)
    assert(id==eon.dew)
    if full then return false end
    bag[id] = bag[id]+1
    return true
end
function player:handOverItem(id)
    if locked and id==eon.stone then return false end
    assert(self:hasItem(id))
    bag[id] = bag[id]-1
    return true
end
package.loaded["quests.eon_config"] = eon
package.loaded["characters.actors"] = {place=function(spec) actors[spec.id]=spec end}
package.loaded["systems.field.field_lighting"] = {shot=function(x,z,_,fn)
    assert(x==15 and z==9 and reward)
    fn(nil,nil,function() end)
end}
package.loaded["mods.cutscene-kit.cutscene"] = {animate=function(n,fn) for t=1,n do fn(t) end end}
Mod = {Game={OUTCOME_CAUGHT=3, DexCaught=function(id) assert(id==381) return caught end,
    PlayCry=function(id) assert(id==381) cry=(cry or 0)+1 end}}
package.loaded["mods.scenario-kit.quest"] = {
    data=state, player=player, say=function(text) assert(#text>0) end,
    reward=function(id,title)
        assert(state.eonIdentified and not reward and id==eon.dew and title=="Soul Dew")
        assert(bag[eon.stone]==0 and bag[id]==2)
        reward=true
    end,
    ask=function() return accept end,
    wildBattle=function(id,level,profile,music)
        assert(id==381 and level==65 and profile==nil and music==1143)
        attempts=(attempts or 0)+1
        return outcome
    end,
}
local codec = require("mods.scenario-kit.storage")({eon={flat=true,fields=require("campaign.fields.eon_fields")}})
local function reload()
    local saved = codec.decode(codec.encode(state))
    for k in pairs(state) do state[k]=nil end
    for k,v in pairs(saved) do state[k]=v end
end
local wins, challenges = false, 0
local expected = {
    {227,65,5,191,413,211,18}, {344,66,26,414,94,58,115},
    {306,66,69,457,89,231,38}, {346,67,21,202,246,105,92},
    {348,67,4,404,157,401,14}, {376,70,29,309,428,89,418,item=158},
}
package.loaded["mods.scenario-kit.quest"].map = function(zone)
    assert(zone == 444)
    return {npc=function(_,id) assert(id==7) return id end}
end
package.loaded["systems.trainers.trainer"] = {fight=function(npc,name,class,team,spec)
    assert(npc==7 and name=="Steven" and class==126 and spec.ai==7)
    assert(state.eonCaught and #team==#expected)
    for i,mon in ipairs(team) do
        assert(mon.item==expected[i].item)
        for j=1,7 do assert(mon[j]==expected[i][j]) end
    end
    challenges=challenges+1
    return wins
end}
require("quests.eon_museum")
local steven, latios = actors["museum-steven"], actors["pewter-latios"]
assert(steven.zone==444 and latios.zone==443 and not steven.when() and not latios.when())
state.eonIntro=true
assert(steven.when())
steven.talk()
assert(not state.eonIdentified and not latios.when())
-- A full Bag or failed handover must preserve both items, including an older Soul Dew.
bag[eon.stone],bag[eon.dew]=1,1
for _,fault in ipairs({"full","locked"}) do
    full,locked=fault=="full",fault=="locked"
    steven.talk()
    assert(not reward and not state.eonIdentified and bag[eon.stone]==1 and bag[eon.dew]==1)
end
full,locked=false,false
steven.talk()
reload()
steven.talk()
assert(reward and cry==1 and latios.when() and bag[eon.dew]==2)
local actor = {Despawn=function() removed=true end}
accept=0
latios.talk(actor)
assert(not attempts and latios.when())
accept=1
for result=0,3 do
    outcome=result
    caught=result==3 and 1 or 0
    latios.talk(actor)
    assert(attempts==result+1 and latios.when()==not removed)
    assert((not state.eonCaught)==(result~=3))
end
reload()
assert(removed and steven.when() and not latios.when())
local pierre = {Inspect=function() return {object=7} end}
accept=0
steven.talk(pierre)
assert(challenges==0)
accept=1
steven.talk(pierre)
assert(challenges==1 and not state.beatSteven)
wins=true
steven.talk(pierre)
reload()
steven.talk(pierre)
assert(challenges==2 and state.beatSteven and not latios.when())
print("Pewter Museum: Enigma Stone exchange, rollback, Soul Dew, Latios capture and Steven challenge OK")
