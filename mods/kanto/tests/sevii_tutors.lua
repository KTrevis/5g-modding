-- Run from the repository root with lua mods/kanto/tests/sevii_tutors.lua.
package.path="mods/kanto/?.lua;" .. package.path
local actors,bag,state,answers,choices={},{},{},{},{}
local dex,fail,last=0,false
local mon={isEgg=0,species=25,form=0,level=40,Name=function() return "Test" end,
    IsValid=function() return true end, move1=15,move2=5,move3=6,move4=0,pp1=5,pp2=7,pp3=9,ppUp1=2,ppUp4=0}
function bag:Count(id) return self[id] or 0 end
function bag:Remove(id,n)
    if fail or self:Count(id)<n then return false end
    self[id]=self[id]-n
    return true
end
Mod={Game={
    NationalDex=function() return dex end, GetPartyMember=function(i) assert(i==1) return mon end,
    GetInventory=function() return bag end, MoveName=function(id) return "Move"..id end,
    GetMove=function() return {pp=5} end,
    SpeciesLearns=function(s,form,id,level)
        assert(s==9 and form==0 and level==40)
        return id<=2 and 2 or id<=4 and 4 or id<=12 and 1 or 0
    end,
}}
package.loaded["characters.actors"]={place=function(a) actors[a.id]=a end}
package.loaded["data.items"]={nugget=92}
package.loaded["mods.scenario-kit.quest"]={
    data=state, say=function(s) last=s end,
    ask=function() return table.remove(answers,1) end,
    choose=function(_,options)
        local i=table.remove(choices,1)
        if i then assert(options[i]) end
        return i
    end,
    choosePokemon=function(_,label) if label(mon) then return mon end end,
    reward=function(id) assert(id==92) bag[id]=bag:Count(id)+1 end,
    player={receiveItem=function(_,id) assert(id==92) return not fail end},
}
require("zones.sevii.sevii_tutors")
local teach,remind=actors["brink-master"].talk,actors["island-reminder"].talk
teach()
assert(mon.move4==0 and last:match("Venusaur"))
mon.species,answers=6,{1,2}
teach()
assert(mon.move4==0 and not state.taughtBlastBurn)
for _,t in ipairs({{6,307},{3,338},{9,308}}) do
    mon.species,answers=t[1],{1,1}
    teach()
    assert(mon.move4==t[2] and mon.pp4==5)
    mon.move4=0
    teach()
    assert(mon.move4==0)
end
assert(state.taughtBlastBurn and state.taughtHydroCannon and state.taughtFrenzyPlant)
bag[86]=1
remind()
assert(last:match("TinyMushrooms") and bag[86]==1)
bag[86],bag[87]=2,1
answers={2}
remind()
assert(bag[86]==2 and bag[87]==1)
answers,choices={1,2},{1,1}
remind()
assert(mon.move4==0 and bag[86]==2)
fail,answers,choices=true,{1,1},{1,1}
remind()
assert(mon.move4==0 and bag[86]==2)
fail,answers,choices=false,{1,1},{6,1,1}
remind()
assert(mon.move4==12 and bag[86]==0 and bag[87]==1)
answers,choices={1,1},{1,1}
remind()
assert(mon.move1==15 and bag[87]==1)
answers,choices={1,1,1},{1,4}
mon.ppUp4=2
remind()
assert(mon.move4==7 and mon.ppUp4==0 and mon.pp4==5 and bag[87]==0)
local before,after=actors["path-digger"],actors["path-prospector"]
assert(before.when() and not after.when())
dex,fail=1,true
assert(not before.when() and after.when())
after.talk()
assert(not state.threeIsleNugget)
fail=false
after.talk()
after.talk()
assert(bag[92]==1)
for k,t in pairs(require("campaign.fields.sevii_tutors_fields")) do assert(type(state[k])==t,k) end
print("Sevii tutors and prospecting OK")
