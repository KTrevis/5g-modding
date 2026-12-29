package.path="mods/kanto/?.lua;"..package.path
local pins,ready,reset
local dex={}
local s,events,entries,roll,zone={},{},{},1,429
package.loaded["mods.scenario-kit.quest"]={data=s,onReady=function(f) ready=f end,onReset=function(f) reset=f end,map=function(id)
    return {onEnter=function(_,fn) entries[id]=fn end}
end}
Mod={Field={setMapRoamers=function(rows) pins=rows return true end},On=function(k,fn) events[k]=fn end,OnRoamer=function(fn) events.roamer=fn end,
Game={ENCOUNTER_GRASS=0,ENCOUNTER_SURF=2,OUTCOME_WIN=0,OUTCOME_CAUGHT=3,Zone=function() return zone end,
DexCaught=function(id) return dex[id] or 0 end}}
math.random=function(n) return math.min(roll,n) end
require("sevii_roamer")
ready() assert(#pins==0)
entries[429](428)
assert(not s.roamerRoute)
s.seviiNetwork=7
entries[429](428)
assert(s.roamerRoute==429 and #pins==3 and pins[1].zone==429)
Mod.Published=function(topic)
    assert(topic=="navdex.search")
    return {{data="429"}}
end
local targeted={zone=429,method=0,double_=0,species=16,level=3}
events["encounter.wild"](targeted)
assert(targeted.species==16 and targeted.level==3)
Mod.Published=nil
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
    events["encounter.wild"](e) assert(e.species==id and e.level==65)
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
    -- Only a capture retires it. After a knockout it returns healed elsewhere.
    if i==2 then dex[id]=1 end
    events["battle.end"]({wild=1,outcome=i==2 and 3 or i==3 and 2 or 0})
    assert(not s.roamerIdentity)
    if i==2 then assert(s.roamerDone and not s.roamerRoute)
    else assert(not s.roamerDone and s.roamerRoute and s.roamerRoute~=429) end
end
dex={}
print("Sevii roaming: route graph, history, species, persisted HP, status, PID, IVs and nature OK")

-- An old save has already caught Raikou (Squirtle). Loading must activate
-- both remaining beasts without bringing Raikou back.
s.roamer2Route,s.roamer3Route=nil,nil
s.roamerDone,s.roamerRoute,dex[243]=true,nil,1
ready()
entries[429](429,"load")
assert(s.roamerDone and not s.roamerRoute and s.roamer2Route==429 and s.roamer3Route==429)
local function encounter()
    local e={zone=429,method=0,double_=0,species=16,level=3}
    events["encounter.wild"](e)
    return e.species
end
assert(encounter()==244)
events.roamer({species=244,finished=0,personality=31,ivs=8,nature=2,hp=90,status=0})
events["battle.end"]({wild=1,outcome=2})
assert(s.roamer2Route~=429 and s.roamer3Route==429)
assert(encounter()==245)
events.roamer({species=245,finished=0,personality=42,ivs=7,nature=3,hp=100,status=0})
entries[429](429)
events.roamer({species=245,finished=1,personality=42,ivs=7,nature=3,hp=12,status=4})
events["battle.end"]({wild=1,outcome=2})
local saved=codec.decode(codec.encode(s))
assert(string.unpack("<I4",saved.roamer2Identity)==31)
assert(string.unpack("<I4",saved.roamer3Identity)==42)
s.roamer2Route,s.roamer3Route=429,429
math.random=function(n) return n==2 and 2 or 1 end
assert(encounter()==245)
dex[245]=1
events["battle.end"]({wild=1,outcome=3})
assert(s.roamer3Done and not s.roamer3Identity and not s.roamer3Route)
assert(#pins==1 and pins[1].species==244)
assert(encounter()==244)
events["battle.end"]({wild=1,outcome=0})
assert(not s.roamer2Done and s.roamer2Route~=429 and #pins==1)
-- An old save retired it after a knockout. Loading brings it back.
s.roamer2Done,s.roamer2Route=true,nil
ready()
assert(not s.roamer2Done and s.roamer2Route and #pins==1 and pins[1].species==244)
s.roamer2Route=429
assert(encounter()==244)
dex[244]=1
events["battle.end"]({wild=1,outcome=3})
entries[429](428)
assert(s.roamerDone and s.roamer2Done and s.roamer3Done and encounter()==16)
print("Sevii trio: legacy completion, shared route, separate identities and captures OK")
assert(#pins==0)
reset() assert(#pins==0)

-- Steven releases Latias independently of Celio's network.
for key in pairs(s) do s[key]=nil end
dex={}
math.random=function() return 1 end
ready()
assert(#pins==0 and not s.latiasRoute and encounter()==16)
s.eonIntro=true
local refresh=require("sevii_roamer")
refresh()
assert(#pins==1 and pins[1].species==380 and pins[1].zone==429)
entries[440](429)
assert(s.latiasRoute==440 and not s.roamerRoute and not s.roamer2Route and not s.roamer3Route)
local wild={zone=440,method=0,double_=0,species=16,level=3}
events["encounter.wild"](wild)
assert(wild.species==380 and wild.level==60)
local latias={species=380,finished=0,personality=123,ivs=321,nature=7,hp=110,status=0}
events.roamer(latias)
assert(latias.roaming==1)
entries[440](440)
latias.finished,latias.hp,latias.status=1,13,4
events.roamer(latias)
events["battle.end"]({wild=1,outcome=2})
local campaign=require("save")
local function reload()
    local loaded=campaign.decode(campaign.encode(s))
    reset()
    for key in pairs(s) do s[key]=nil end
    for key,value in pairs(loaded) do s[key]=value end
    ready()
end
reload()
assert(s.eonIntro and s.latiasRoute==429 and #pins==1 and encounter()==380)
local after={species=380,finished=0}
events.roamer(after)
for _,key in ipairs({"personality","ivs","nature","hp","status"}) do
    assert(after[key]==latias[key],key)
end
events["battle.end"]({wild=1,outcome=2})

-- All four can occupy one route. Catching Latias leaves each beast intact.
s.seviiNetwork,s.latiasRoute=7,429
refresh()
assert(#pins==4 and encounter()==244)
-- The encounter roll and the species selection both use a denominator of four.
local rolls={1,4}
math.random=function(n) assert(n==4) return table.remove(rolls,1) end
assert(encounter()==380 and #rolls==0)
dex[380]=1
events["battle.end"]({wild=1,outcome=3})
reload()
assert(s.latiasDone and not s.latiasIdentity and not s.latiasRoute and #pins==3)
for i,id in ipairs({244,245,243}) do assert(pins[i].species==id and pins[i].zone==429) end
print("Latias: independent unlock, four shared markers, save round trip and capture OK")
