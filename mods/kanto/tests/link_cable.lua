-- Run from the repository root with lua mods/kanto/tests/link_cable.lua
package.path="mods/kanto/?.lua;"..package.path
local cable=require("items").linkCable
local function read(path)
    local f=assert(io.open("mods/kanto/"..path,"rb"))
    local bytes=f:read("a")
    f:close()
    return bytes
end
assert(cable<=tonumber(read("eidos_mod.json"):match('"limit.items"%s*:%s*(%d+)')))
for _,msg in ipairs({53,54,279,280}) do
    local _,n=read("a/0/0/2/"..msg..".msg"):gsub("\n"..cable.." = [^\n]+","")
    assert(n==1,msg)
end

local on,party={},{}
Mod={On=function(name,f) on[name]=f end,Game={EVOLVE_LEVEL=0,EVOLVE_ITEM=1,
    GetParty=function() return party end,GetPartyMember=function(i) return party[i] end}}
dofile("mods/kanto/link_cable.lua")
-- The row the engine finds for the cable in the shipped evolution data.
local function use(slot)
    local mon=party[slot]
    local data=read("a/0/1/9/"..mon.species)
    assert(#data==42)
    for i=1,42,6 do
        local method,param,to=string.unpack("<I2I2I2",data,i)
        if method==8 and param==cable then
            local e={from=mon.species,to=to,method=1,mon={slot=slot-1}}
            return on["mon.evolve"](e)~=true and e.to
        end
    end
    error("no cable row for "..mon.species)
end
local function evolve(mon,to) mon.species=to on["dex.register"]({species=to}) end

for from,to in pairs({[64]=65,[67]=68,[75]=76,[93]=94,[525]=526,[533]=534,[588]=589,[616]=617}) do
    party={{species=from,item=5,personality=1}}
    assert(use(1)==to,from)
    evolve(party[1],to)
    assert(party[1].item==5)
end
for _,row in ipairs({{61,221,186},{79,221,199},{95,233,208},{112,321,464},{117,235,230},
    {123,233,212},{125,322,466},{126,323,467},{137,252,233},{233,324,474},{349,537,350},
    {356,325,477},{366,226,367},{366,227,368}}) do
    local from,item,to=table.unpack(row)
    party={{species=from,item=0,personality=1},{species=from,item=item,personality=2}}
    assert(not use(1),from)
    assert(use(2)==to,from)
    on["dex.register"]({species=to}) -- a wild one, before evolving
    assert(party[2].item==item)
    evolve(party[2],to)
    assert(party[2].item==0,from)
end
-- Poliwhirl's Water Stone and level evolutions stay untouched.
party={{species=61,item=0,personality=3}}
for _,e in ipairs({{from=61,to=62,method=1},{from=79,to=80,method=0},{from=349,to=350,method=0}}) do
    e.mon={slot=0}
    local to=e.to
    assert(not on["mon.evolve"](e) and e.to==to)
end
print("Link Cable data, held items and evolutions OK")
