-- Run from the repository root with lua mods/kanto/tests/sevii_lostelle.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local actors, maps, state, bag, party, visits = {}, {}, {}, {}, {}, 0
local answer, failure, full, warp, outcome, encounters = 1, nil, nil, true, 1, 0
local p = {x=7,z=9,dir=0}
local function play(fn, ...)
    local thread = coroutine.create(fn)
    for _=1,500 do
        local ok, err = coroutine.resume(thread, ...)
        assert(ok,err)
        if coroutine.status(thread) == "dead" then return end
    end
    error("scene stalled")
end
local function actor(a)
    a.object = a.id
    function a:Inspect() return self end
    function a:Face(dir) self.dir = dir end
    function a:Despawn() actors[self.id] = nil end
    function a:ApproachPlayer() end
    actors[a.id] = a
    return a
end
local function talk(id)
    local a = assert(actors["lostelle-" .. id])
    assert(not a.when or a.when())
    play(a.talk, a)
end
local function map(zone)
    if not maps[zone] then
        maps[zone] = {
            onIdle=function(self, fn) self.idle=fn end,
            onStep=function(self, fn) self.step=fn end,
            onEnter=function(self, fn) self.enter=fn end,
            npc=function(_, id) return actors[id] end,
        }
    end
    return maps[zone]
end
local Q = {
    data=state, map=map, run=function(_, fn) play(fn) end,
    walk=function(a,steps)
        for _,d in ipairs(steps) do a.x,a.z = a.x+d[1],a.z+d[2] end
        return true
    end,
    player={
        position=function() return p end,
        walkTo=function(_, x,z) p.x,p.z=x,z return true end,
        hasItem=function(_,id) return bag[id]~=nil end,
        handOverItem=function(_,id) if bag[id] then bag[id]=nil return true end end,
        receiveItem=function(_,id)
            if full == id then return false end
            bag[id]=(bag[id] or 0)+1
            return true
        end,
    },
    ask=function() return answer end, say=function() end, reward=function() end,
    wildBattle=function(species, level)
        assert(species==97 and level==30)
        encounters=encounters+1
        return outcome
    end,
}
Mod = {Game={
    GetPlayerFacing=function() return p.dir end,
    HoldDirections=function(dir) p.dir=dir or p.dir end,
    PlaySound=function() end, PlayCry=function(id) assert(id==97) end,
    GetPlayer=function() return {name="Test"} end,
    OUTCOME_WIN=1, OUTCOME_CAUGHT=2, OUTCOME_FLED=3,
}}
package.loaded["characters.actors"]={place=actor}
package.loaded["mods.actors.patrol"]={
    Move={
        up=function(n) return {0,-n} end,down=function(n) return {0,n} end,
        left=function(n) return {-n,0} end,right=function(n) return {n,0} end,
    },
    SpawnNPC=function(a) visits=visits+1 assert(p.x~=a.x) return actor(a) end,
    GetNPC=function(id) return actors[id] end,
}
package.loaded["mods.scenario-kit.quest"]=Q
package.loaded["mods.world-kit.world"]={warp=function(spec)
    return function()
        if warp then assert(spec.zone==835) spec.accepted() end
        return warp
    end
end}
package.loaded["mods.visual-effects.field"]={run=function() return false end}
local items=require("data.items")
package.loaded["systems.field.scene_retry"]=function() end
package.loaded["systems.trainers.trainer"]={fight=function(a, name, class, roster)
    assert(a and class==72)
    for _,mon in ipairs(roster) do assert(#mon==7 and mon[3]>=1 and mon[3]<=164) end
    party[#party+1]=roster
    return name~=failure
end}
require("zones.sevii.sevii_lostelle")
local room, town=maps[835], maps[812]
maps[812].enter()
assert(not state.seviiDetour)
state.seviiTrip=1
maps[812].enter()
assert(state.seviiDetour and not state.lostelleStage)
talk("bike-1")
room.idle()
room.idle()
talk("dad")
assert(state.lostelleStage==1 and visits==1)
talk("bike-7")
assert(state.lostelleStage==1 and #party==0)
answer=2
for x=117,126 do
    state.lostelleStage=1
    town.step{x=x,z=69,dir=0}
    assert(state.lostelleStage==2)
    town.step{x=x,z=68,dir=0}
    local m=actors["lostelle-bike-1"]
    assert(m.x==121 and m.z==66 and m.dir==2 and p.x==math.max(119,math.min(123,x)) and p.z==69 and #party==0)
end
answer,failure=1,"Len"
town.step{x=121,z=68,dir=0}
assert(#party==2 and state.lostelleStage==2)
failure,party=nil,{}
town.step{x=121,z=68,dir=0}
assert(state.lostelleStage==3 and #party==4)
for i,team in ipairs({{{109,37},{88,37}},{{109,38}},{{88,38}},{{110,39},{89,39}}}) do
    assert(#party[i]==#team)
    for j,m in ipairs(team) do assert(party[i][j][1]==m[1] and party[i][j][2]==m[2]) end
end
for i=1,7 do assert(not actors["lostelle-bike-"..i]) end
full=23
talk("defender")
assert(not state.lostelleRestore)
full=nil
talk("defender")
talk("defender")
assert(bag[23]==1)
outcome=4
talk("forest")
assert(state.lostelleStage==3 and not state.lostelleEscorted)
outcome,warp=2,false
talk("forest")
assert(state.lostelleEscorted and state.lostelleStage==3 and bag[163]==1)
warp=true
talk("forest")
assert(state.lostelleStage==4 and not actors["lostelle-guide"].when() and encounters==2 and bag[163]==1)
room.idle()
assert(state.lostelleStage==5 and state.seviiTrip==1)
state.seviiBagReady=true
talk("dad")
assert(state.seviiTrip==1 and not bag[81])
bag[items.meteorite]=1
full=81
talk("dad")
assert(not bag[items.meteorite])
assert(state.seviiTrip==2 and not state.lostelleStone)
state.seviiTrip,full=3,nil
talk("dad")
talk("dad")
assert(state.seviiTrip==3 and bag[81]==1 and state.lostelleStone)
assert(not actors["lostelle-back"].when() and actors["lostelle-home"].when())
state.seviiTrip,state.lostelleStage,state.lostelleEscorted,full,outcome=1,3,nil,163,3
talk("forest")
assert(bag[163]==1 and state.lostelleStage==4)
for key,kind in pairs(require("campaign.fields.sevii_lostelle_fields")) do assert(type(state[key])==kind,key) end
print("Lostelle OK")
