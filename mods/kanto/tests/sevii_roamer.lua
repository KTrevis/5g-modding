package.path="mods/kanto/?.lua;"..package.path
local s,events,entries,roll,zone={},{},{},1,429
package.loaded["mods.scenario-kit.quest"]={data=s,map=function(id)
    return {onEnter=function(_,fn) entries[id]=fn end}
end}
Mod={On=function(k,fn) events[k]=fn end,OnRoamer=function(fn) events.roamer=fn end,
Game={ENCOUNTER_GRASS=0,ENCOUNTER_SURF=2,OUTCOME_WIN=0,OUTCOME_CAUGHT=3,Zone=function() return zone end}}
math.random=function(n) return math.min(roll,n) end
require("sevii_roamer")
entries[429](428)
assert(not s.roamerRoute)
s.seviiNetwork=7
entries[429](428)
assert(s.roamerRoute==429)
roll=2
entries[440](429)
assert(s.roamerRoute==725)
entries[451](440)
assert(s.roamerRoute==741) -- exclude Route 1 from the 21 -> 1/20 fork
entries[747](741)
assert(s.roamerRoute==741)
entries[429](nil,"load")
assert(s.roamerRoute==741)
roll=1
local codec=require("mods.scenario-kit.storage")({sevii={flat=true,fields=require("sevii_fields")}})
for i,id in ipairs({244,245,243}) do
    s.starterChoice1g,s.roamerRoute,s.roamerDone=i,429,nil
    local e={zone=429,method=3,double_=0,species=16,level=3}
    events["encounter.wild"](e) assert(e.species==16)
    e.method,e.double_=i==2 and 2 or 0,1
    events["encounter.wild"](e) assert(e.species==16)
    e.double_=0
    roll=2
    events["encounter.wild"](e) assert(e.species==16 and e.level==3)
    roll=1
    events["encounter.wild"](e) assert(e.species==id and e.level==50)
    local mon={species=id,finished=0,personality=0xffffffff,ivs=0x32341234,nature=11,hp=172,status=0}
    events.roamer(mon)
    assert(mon.roaming==1)
    -- Returning from battle can rebuild map state before settlement.
    entries[429](429)
    mon.finished,mon.hp,mon.status=1,17,5
    events.roamer(mon)
    events["battle.end"]({wild=1,outcome=2})
    assert(not s.roamerDone and s.roamerRoute~=429)
    local reload=codec.decode(codec.encode(s))
    s.roamerRoute,s.roamerIdentity=429,reload.roamerIdentity
    events["encounter.wild"](e)
    local nextMon={species=id,finished=0}
    events.roamer(nextMon)
    for _,k in ipairs({"personality","ivs","nature","hp","status"}) do assert(mon[k]==nextMon[k],k) end
    if i==3 then
        nextMon.finished,nextMon.hp=1,0
        events.roamer(nextMon)
    end
    events["battle.end"]({wild=1,outcome=i==2 and 3 or i==3 and 2 or 0})
    assert(s.roamerDone and not s.roamerRoute and not s.roamerIdentity)
end
print("Sevii roaming: route graph, history, species, persisted HP, status, PID, IVs and nature OK")
