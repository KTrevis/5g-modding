package.path = "mods/kanto/?.lua;" .. package.path
local s, events, entries = {}, {}, {}
package.loaded["mods.scenario-kit.quest"]={data=s,map=function(zone)
    return {onEnter=function(_,fn) entries[zone]=fn end}
end}
Mod={On=function(k,fn) events[k]=fn end,Game={ENCOUNTER_GRASS=0,OUTCOME_WIN=0,OUTCOME_CAUGHT=3,Zone=function() return 429 end}}
math.random=function() return 1 end
require("sevii_roamer")
entries[429](428)
assert(not s.roamerRoute)
s.seviiNetwork=7
entries[429](428)
assert(s.roamerRoute==429)
for i,id in ipairs({244,245,243}) do
    s.starterChoice1g,s.roamerRoute,s.roamerDone=i,429,nil
    local e={zone=429,method=2,double_=0,species=16,level=3}
    events["encounter.wild"](e)
    assert(e.species==16)
    e.method=0
    events["encounter.wild"](e)
    assert(e.species==id and e.level==50)
    events["battle.end"]({wild=1,outcome=({2,3,0})[i]})
    if i==1 then assert(not s.roamerDone and s.roamerRoute~=429)
    else assert(s.roamerDone and not s.roamerRoute) end
end
print("Sevii roaming encounters OK")
