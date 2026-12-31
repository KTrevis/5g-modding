-- Run from the repository root with lua mods/kanto/tests/moon_square.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local monday, hour, weekday, date = 739978, 19, 1, 739978
local state, entered, npcs, hooks, tiles, steps = {}, {}, {}, {}, {}, {}
local player = {x=9, z=15}
local stock, sale, full, blocked, reward, item, cries, spawned, wild, repel
local function noop() end
local function yes() return true end
Mod = {Game={
    ClockDay=function() return date end, ClockWeekday=function() return weekday end,
    ClockHour=function() return hour end, RepelSteps=function() return repel or 0 end,
    SetTileBlocked=function(x,z,b) assert(x==18 and z==10) blocked=b return true end,
    MoveProp=yes, PlayCry=function(id) assert(id==35) cries=cries+1 end,
}, On=function(name, fn) hooks[name]=fn end}
local codec = require("mods.scenario-kit.storage")({moon={flat=true,fields=require("campaign.fields.moon_fields")}})
local Q = {data=state, active=function() return false end, say=noop, waitForWalk=noop,
    player={position=function() return player end, walkTo=function(_,x,z) player={x=x,z=z} return true end,
        receiveItem=function(_,id) if not full then item=id return true end end},
    reward=function(id) assert(item==id) reward=(reward or 0)+1 end,
    run=function(_,fn) fn() end, wildBattle=function(species,level) wild={species,level} end}
local maps = {}
function Q.map(zone)
    maps[zone]=maps[zone] or {onIdle=noop,onStep=function(_,fn) steps[zone]=fn end,
        onInteract=function(_,x,z,fn,when) tiles[x..","..z]={fn,when} end}
    return maps[zone]
end
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.speaker"] = function(_,fn) fn() end
package.loaded["mods.shop-kit.shop"] = function()
    return {counter=function(spec) stock=spec.offers return function() sale=true end end}
end
package.loaded["characters.actors"] = {onEnter=function(zone,fn) if zone==983 then entered[#entered+1]=fn end end,
    place=function(spec)
        npcs[spec.id]=spec
        return noop
    end}
local M={sequence=function(path) return path end,run=yes,left=yes,right=yes,up=yes,down=yes}
package.loaded["mods.actors.patrol"] = {Move=M, SpawnNPC=function(spec)
    assert(spec.sprite==4132)
    spawned=spawned+1
    return {Play=yes,Face=yes,Alert=yes,Despawn=yes}
end}
require("zones.moon.moon_square")
local function load()
    local saved = codec.decode(codec.encode(state))
    for k in pairs(state) do state[k]=nil end
    for k,v in pairs(saved) do state[k]=v end
    for _,fn in ipairs(entered) do fn() end
end
local gift=npcs["moon-gift"]
local function visit()
    spawned,cries=0,0
    steps[983]({x=9,z=15})
end
for _,h in ipairs({9,10,17,18}) do
    hour,sale=h,nil
    load()
    tiles["5,6"][1]()
    assert(blocked==(h<10 or h>=18) and (not sale)==blocked)
end
assert(#stock==6)
for i,pair in ipairs({{30,200},{32,350},{31,300},{678,50},{79,350},{63,1000}}) do
    assert(stock[i].item==pair[1] and stock[i].price==pair[2])
end
player={x=18,z=11}
load()
assert(blocked and player.z==11 and tiles["18,10"][2]())
hour=19
visit()
assert(spawned==0)
hour=20
visit()
assert(spawned==6 and cries==4 and gift.when())
weekday,date,hour=2,monday+1,3
load()
assert(gift.when())
full=true
gift.talk({Despawn=yes})
assert(not reward and gift.when())
full=false
gift.talk({Despawn=yes})
assert(reward==1 and item==81 and not gift.when())
load()
visit()
assert(spawned==0 and not gift.when())
weekday,date,hour=1,monday+7,23
visit()
assert(gift.when())
date=monday+14
load()
assert(not gift.when())
visit()
assert(spawned==6 and gift.when())
hooks["route.change"]({prev_zone=983,zone=455})
load()
visit()
assert(spawned==0 and not gift.when())
weekday,date,hour=2,monday+22,4
visit()
assert(spawned==0)
local hidden=tiles["35,9"]
assert(hidden[2]())
hidden[1]()
load()
assert(item==29 and not hidden[2]())
local random=math.random
math.random=function(n) assert(n==100) return 1 end
local flowers={x=14,z=8}
steps[983](flowers)
assert(not wild)
state.leagueChampion,repel=true,10
steps[983](flowers)
assert(not wild)
repel=0
steps[983](flowers)
math.random=random
assert(wild[1]==36 and wild[2]==42)
print("Mt. Moon Square: hours, stock, weekly dance, reload, pickup and wild encounter OK")
