-- Run from the repository root with lua mods/kanto/tests/sevii_ember.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local entries, pier = {}, {}
local s, maps, specs, actors, tiles, steps = {}, {}, {}, {}, {}, {}
local moving, full, win, answer, strong, bag, party, hooks = true, false, false, 1, true, {}, {}, {}
local heading, count, cry, trainers = {}, 0, nil, {}
local G = {
    PlayCry=function(id) cry = id end, PlaySound=function() end, FocusCamera=function() end, FollowPlayer=function() end,
    GetParty=function() return party end, SetTileBlocked=function(x,z,closed)
        if z==49 then
            assert(x==17 or x==19)
            pier[x]=closed
        end
        return true
    end,
    GetPlayer=function() return {name="Test"} end,
}
Mod = {Game=G, On=function(key, fn) hooks[key]=fn end}
local function position(x,z) heading={x=x,z=z} end
local Q = {
    data=s, ask=function() return answer end, say=function() end, reward=function() end,
    run=function(_, fn) fn() end, waitForWalk=function() end,
    player={position=function() return heading end,
        walkTo=function(_,x,z) position(x,z) return moving end,
        hasItem=function(_,id) return bag[id] ~= nil end,
        receiveItem=function(_,id) if full then return false end bag[id]=(bag[id] or 0)+1 return true end},
    map=function(zone)
        if not maps[zone] then
            tiles[zone]={}
            maps[zone]={onStep=function(_,fn) steps[zone]=fn end,
                onInteract=function(_,x,z,fn) tiles[zone][x..","..z]=fn end,
                npc=function(_,id) return id end}
        end
        return maps[zone]
    end,
}
local Patrol = {GetNPC=function(id) return actors[id] end, Move={sequence=function(actions) return actions end}}
for _, name in ipairs({"left","right","up","down","wait"}) do
    Patrol.Move[name]=function(n) return {name,n} end
end
local function spawn(id)
    local spec = specs[id]
    local actor = {x=spec.x, z=spec.z, dir=spec.dir}
    function actor:Face(d) self.dir=d end
    function actor:Inspect() return {object=id,x=self.x,z=self.z,dir=self.dir} end
    function actor:Despawn() actors[id]=nil return true end
    function actor:Play(actions)
        for _, step in ipairs(actions) do
            local dir, n = table.unpack(step)
            self.x=self.x+(dir=="right" and n or dir=="left" and -n or 0)
            self.z=self.z+(dir=="down" and n or dir=="up" and -n or 0)
        end
        return true
    end
    actors[id]=actor
    return actor
end
function Q.walk(actor,actions)
    if not moving then return false end
    actor:Play(actions)
    return true,nil,actor:Inspect()
end
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = Patrol
package.loaded["characters.actors"] = {place=function(spec) assert(not specs[spec.id]) specs[spec.id]=spec end,
    onEnter=function(zone,fn) entries[zone]=fn end, leave=function(actor) actor:Despawn() end}
package.loaded["systems.field.field_moves"] = {user=function(move)
    assert(move==127)
    if party[1] and party[1].move1==127 then return party[1],1 end
    return nil,"party"
end,strength=function() return strong end,use=function() return answer==1 end}
package.loaded["mods.visual-effects.field"] = {run=function(n,fn) for i=1,n do fn(i,function() end) end return true end}
package.loaded["systems.trainers.rival_music"] = function() return function() end end
package.loaded["systems.trainers.trainer"] = {fight=function(id,_,class,partySpec,profile)
    assert(class==120 and profile.defeat and #partySpec==({emberBones=2,emberClaws=4,["ice-three"]=3})[id])
    count=count+1
    return win
end,place=function(spec) trainers[spec.id]=spec end}
require("zones.sevii.sevii_ember")
require("zones.sevii.sevii_ruins")
local function talk(id)
    local spec=assert(specs[id])
    assert(not spec.when or spec.when(),id)
    spec.talk(actors[id] or spawn(id))
end
for _, first in ipairs({"emberBones","emberClaws"}) do
    local second=first=="emberBones" and "emberClaws" or "emberBones"
    s.seviiNetwork,s.emberBones,s.emberClaws,s.seviiPassword1=nil,nil,nil,nil
    count,win=0,false
    spawn(first)
    spawn(second)
    talk(first)
    assert(count==0 and not s.seviiPassword1)
    s.seviiNetwork=1
    steps[870]({x=39,z=26})
    assert(s.seviiPassword1)
    talk(first)
    assert(not s[first])
    win=true
    talk(first)
    talk(first)
    assert(count==2 and s[first] and not s[second] and actors[first])
    talk(second)
    assert(count==3 and s[second] and not actors[first] and not actors[second])
end
position(15,17)
strong=false
talk("ember-boulder")
assert(not specs["ember-ruby"].when())
strong=true
talk("ember-boulder")
full=true
talk("ember-ruby")
assert(s.seviiNetwork==1 and specs["ember-ruby"].when() and not bag[670])
full=false
talk("ember-ruby")
assert(bag[670]==1)
assert(s.seviiNetwork==2 and not specs["ember-ruby"].when())
s.seviiNetwork,s.seviiRivalSix=3,true
assert(not specs["ember-rival"].when())
assert(entries[813]() and pier[17]==false and pier[19]==false)
s.seviiRivalSix=nil
assert(entries[813]() and pier[17] and pier[19])
spawn("ember-rival")
position(18,42)
steps[813](heading)
assert(s.seviiRivalFour and not actors["ember-rival"])
assert(pier[17]==false and pier[19]==false)
assert(entries[813]() and not pier[17] and not pier[19])
full=true
talk("icefallMachine")
assert(not s.icefallMachine)
full=false
talk("icefallMachine")
assert(s.icefallMachine and bag[424]==1)
position(18,29)
tiles[883]["18,28"]()
assert(not s.icefallClimbed)
party[1]={isEgg=0,move1=127}
tiles[883]["18,28"]()
assert(s.icefallClimbed and heading.z==27)
for _,won in ipairs({false,true}) do
    win,count=won,0
    for _,id in ipairs({"ice-one","ice-two","ice-three","ice-lorelei"}) do spawn(id) end
    position(16,24)
    steps[886](heading)
    assert(count==1 and s.seviiNetwork==(won and 4 or 3))
end
assert(cry==131 and not actors["ice-three"] and not actors["ice-lorelei"])
talk("ice-home")
s.seviiNetwork=7
assert(not specs["ice-home"].when())
print("Sevii: both guard orders, loss, Strength, Ruby, rival priority, Waterfall, Lorelei and home OK")

assert(not specs["heracross-judge"])
for _, zone in ipairs({861,862}) do
    assert(not (tiles[zone] and tiles[zone]["9,2"]))
end
position(15,21)
entries[948]()
position(15,15)
strong=false
talk("tanoby-rock-1")
assert(not s.tanobyStones and specs["tanoby-rock-1"].z==14)
strong=true
assert(not hooks["encounter.wild"]({zone=888}))
local offsets={U={0,1},L={1,0},R={-1,0}}
local function pushes(i,route)
    local id="tanoby-rock-"..i
    local r=specs[id]
    for k=1,#route do
        for zone=949,955 do assert(hooks["encounter.wild"]({zone=zone})) end
        local dx,dz=table.unpack(offsets[route:sub(k,k)])
        position(r.x+dx,r.z+dz)
        local x,z=r.x,r.z
        talk(id)
        assert(r.x==x-dx and r.z==z-dz and heading.x==x and heading.z==z)
    end
end
pushes(1,"UU")
entries[948]()
assert(specs["tanoby-rock-1"].z==12)
entries[816]()
position(15,21)
entries[948]()
assert(specs["tanoby-rock-1"].z==14)
spawn("tanoby-rock-1")
pushes(1,"UUUU")
pushes(7,"RUURRR")
pushes(2,"LUULLL")
pushes(3,"LUUURR")
pushes(6,"RUUULL")
pushes(4,"UUL")
pushes(5,"UUR")
assert(s.tanobyStones==127)
entries[816]()
entries[948]()
assert(s.tanobyStones==127 and specs["tanoby-rock-1"].z==10)
for zone=949,955 do assert(not hooks["encounter.wild"]({zone=zone})) end
for i=1,12 do assert(trainers["patternTrainer"..i].zone==888) end
print("Sevii: seven switches, chamber unlock and 12 Pattern Bush trainers OK")
