-- Run from the repository root with lua mods/kanto/tests/sevii_items.lua
package.path="mods/kanto/?.lua;"..package.path
local I=require("items")
local function read(path)
    local f=assert(io.open("mods/kanto/"..path,"rb"))
    local bytes=f:read("a")
    f:close()
    return bytes
end
local icons=read("eidos/tables/item_icons.txt")
local limit=tonumber(read("eidos_mod.json"):match('"limit.items"%s*:%s*(%d+)'))
local template=read("a/0/2/4/"..I.ssTicket)
local used={}
for i,key in ipairs({"meteorite","triPass","rainbowPass","ruby","sapphire","mysticTicket","auroraTicket"}) do
    local id=I[key]
    assert(id==666+i and id<=limit and read("a/0/2/4/"..id)==template)
    for _,msg in ipairs({53,54,279,280}) do
        local text=read("a/0/0/2/"..msg..".msg")
        local _,n=text:gsub("\n"..id.." = [^\n]+","")
        assert(n==1,key)
    end
    local tile,pal=icons:match("\n"..id.." = (%d+) (%d+)")
    assert(tonumber(tile)>=1005 and tonumber(pal)==tonumber(tile)+1)
    local pixels=read("a/0/2/5/"..tile)
    local colors=read("a/0/2/5/"..pal)
    assert(#pixels==560 and pixels:sub(1,4)=="RGCN" and #colors==552 and colors:sub(1,4)=="RLCN")
    assert(not used[tile] and not used[colors])
    used[tile],used[colors]=true,true
end

local state,bag,people,full,locked,choice,ready={},{},{}
local player={}
function player:hasItem(id) return bag[id]~=nil end
function player:receiveItem(id)
    assert(not bag[id],"duplicate "..id)
    if full==id then return false end
    bag[id]=1
    return true
end
function player:handOverItem(id)
    if locked==id or not bag[id] then return false end
    bag[id]=nil
    return true
end
local shown=0
package.loaded["mods.scenario-kit.quest"]={
    data=state,player=player,say=function() end,ask=function() return choice end,
    onReady=function(f) ready=f end,reward=function(id) assert(bag[id]) shown=shown+1 end,
}
package.loaded.actors={place=function(spec) people[spec.zone]=spec end}
local keys=require("sevii_items")
require("sevii_delivery")
local function load(trip,stage)
    for k in pairs(state) do state[k]=nil end
    bag={}
    state.seviiTrip,state.seviiNetwork=trip,stage
end
for _,case in ipairs({
    {0,0},{1,0,I.meteorite,I.triPass},{2,0,I.triPass},{3,0,I.triPass},
    {3,1,I.triPass},{3,2,I.triPass,I.ruby},{3,3,I.rainbowPass},
    {3,4,I.rainbowPass},{3,5,I.rainbowPass},{3,6,I.rainbowPass,I.sapphire},{3,7,I.rainbowPass}
}) do
    load(case[1],case[2])
    assert(ready() and ready())
    local expected={}
    for i=3,#case do expected[case[i]]=1 end
    for id=667,673 do assert(bag[id]==expected[id]) end
end
load(3,2)
full=I.ruby
assert(not ready() and not state.seviiBagReady and bag[I.triPass])
full=nil
assert(ready() and bag[I.ruby])
local function trade() return keys.exchange({I.ruby,I.triPass},I.rainbowPass) end
locked=I.triPass
assert(not trade() and bag[I.ruby] and bag[I.triPass])
locked,full=nil,I.rainbowPass
assert(not trade() and bag[I.ruby] and bag[I.triPass])
full=nil
assert(trade() and bag[I.rainbowPass] and not bag[I.triPass] and not bag[I.ruby])
assert(ready() and not bag[I.ruby] and not trade())
load(3,7)
state.auroraTicket,state.mysticTicket=true,true
assert(ready() and bag[I.auroraTicket] and bag[I.mysticTicket] and not people[830].when())
load(3,6)
assert(ready() and not people[830].when())
assert(keys.exchange({I.sapphire}) and not keys.exchange({I.sapphire}))
state.seviiNetwork=7
for _,zone in ipairs({830,834,839,847,854,859,865}) do assert(people[zone].when()) end
local removed=false
local actor={Despawn=function() removed=true end}
choice=2
people[830].talk(actor)
assert(not state.mysticTicket and not bag[I.mysticTicket])
choice,full=1,I.mysticTicket
people[839].talk(actor)
assert(not state.mysticTicket and not bag[I.mysticTicket])
full=nil
people[854].talk(actor)
assert(state.mysticTicket and not removed and bag[I.mysticTicket])
people[865].talk(actor)
people[830].talk(actor)
assert(removed and bag[I.auroraTicket] and not people[834].when() and shown==2)
print("Seven Sevii items, migrations, exchanges, refusals and shared deliveries OK")
