package.path = "mods/kanto/?.lua;" .. package.path
local s, actors, ready, dex, accept, outcome, attempts = {}, {}, nil, 0, 0, nil, 0
local save
local function reload()
    local loaded = save.decode(save.encode(s))
    for k in pairs(s) do s[k] = nil end
    for k,v in pairs(loaded) do s[k] = v end
    ready()
end
local mon, approach, position
local splashes, jumps, cue = 0, 0, nil
Mod = {Game={OUTCOME_CAUGHT=3, DexCaught=function(species) assert(species==245) return dex end,
    PlayCry=function(species)
        assert(species==245)
        if mon.id=="suicune-coast" then
            assert(cue=="visible")
            cue="cry"
        end
    end}}
save = require("campaign.save")
package.loaded["characters.actors"] = {place=function(spec) actors[spec.id]=spec end}
package.loaded["mods.actors.patrol"] = {
    GetNPC=function(id) if not mon or id=="suicune-port-eusine" or id=="suicune-coast" then return nil end assert(id==mon.id) return mon end,
    SpawnNPC=function(spec)
        assert(spec.decoration)
        if spec.id=="suicune-coast" then
            assert(cue=="arrived" and spec.x==213 and spec.z==358)
            cue="rising"
        end
        local a={id=spec.id,x=spec.x,z=spec.z,Inspect=function(self) return self end,Face=function() end,
            Despawn=function(self) self.removed=true end}
        if spec.sprite==4374 then mon=a end
        function a:Pose(dir,x,y,z)
            assert(dir>=0 and dir<=3 and z==0)
            if spec.id=="suicune-coast" and dir==1 and y==0 and cue~="visible" then
                assert(cue=="rising")
                cue="visible"
            end
            if spec.sprite==0x3702 and y==-42 and x~=self.lastX then
                self.lastX=x
                splashes=splashes+1
            end
            if spec.sprite==4374 and math.abs(x)==1024 then
                assert(y==-42 and x==(spec.zone==650 and -1024 or 1024))
                jumps=jumps+1
            end
        end
        return a
    end,
}
package.loaded["mods.cutscene-kit.cutscene"] = {wait=function(n)
    assert(cue=="panning" and n==48)
    cue="arrived"
end, animate=function(n,fn) for i=1,n do fn(i) end end}
package.loaded["systems.field.field_lighting"] = {shot=function(x,z,_,fn)
    if x==213 and z==358 then
        assert(mon.removed and not cue)
        cue="panning"
    else
        assert(x==mon.x and z==mon.z)
    end
    fn(nil,function() end)
end}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone==650) return {onIdle=function(_,fn) approach=fn end} end,
    run=function(_,fn) fn() end,
    data=s, onReady=function(fn) ready=fn end,
    player={position=function() return position or {x=mon.x+1,z=mon.z+1} end},
    say=function(text) assert(#text>0) end,
    ask=function() return accept end,
    wildBattle=function(species,level,profile,music,traits)
        assert(species==245 and level==65 and profile==nil and music==1143)
        if s.roamer2Identity then
            assert(table.concat(traits.ivs,",")=="1,2,3,5,6,4")
        else
            assert(traits==nil)
        end
        attempts=attempts+1
        return outcome
    end,
}
require("quests.suicune")
local port, coast, cape = actors["suicune-port-eusine"], actors["suicune-coast-eusine"], actors["cape-suicune"]
local function visit(spec)
    assert(spec.when() and spec.sprite==4374)
    mon={id=spec.id,x=spec.x,z=spec.z,Inspect=function(a) return a end,Face=function() end,
        Despawn=function(a) a.removed=true end}
end
for starter,key in ipairs({"roamer2","roamer","roamer3"}) do
    for k in pairs(s) do s[k]=nil end
    s.starterChoice1g, s.seviiNetwork = starter, 7
    for _,prefix in ipairs({"roamer","roamer2","roamer3","latias"}) do
        s[prefix.."Route"],s[prefix.."Identity"]=429,prefix
    end
    dex=0
    reload()
    assert(port.when() and not coast.when() and not cape.when())
    for _,prefix in ipairs({"roamer","roamer2","roamer3","latias"}) do
        assert((s[prefix.."Route"]==nil)==(prefix==key))
        assert(s[prefix.."Identity"]==prefix)
    end
    s[key.."Done"]=true
    reload()
    assert(port.when())
    dex=1
    reload()
    assert(not port.when() and not coast.when() and not cape.when())
    assert(s.suicuneStage==4 and not s[key.."Identity"])
end
for k in pairs(s) do s[k]=nil end
dex=0
reload()
assert(not port.when() and not coast.when() and not cape.when())
s.seviiNetwork=7
assert(port.when() and not actors["suicune-port"])
position={x=143,z=289}
approach()
assert(mon and mon.id=="suicune-port" and not mon.removed)
local pierMon=mon
position={x=142,z=289}
approach()
position=nil
assert(mon==pierMon and mon.removed and s.suicuneStage==1 and jumps==1)
reload()
assert(actors["suicune-port-eusine"].when() and not cape.when())
assert(coast.when() and not actors["suicune-coast"])
coast.talk()
assert(cue=="cry" and mon.removed and splashes==6 and jumps==2)
reload()
assert(not actors["suicune-port-eusine"].when() and actors["suicune-coast-eusine"].when())
visit(cape)
cape.talk(mon)
assert(not mon.removed and attempts==0 and s.suicuneStage==3)
accept=1
for result=0,3 do
    if result==1 then
        local packed=1 | (2<<5) | (3<<10) | (4<<15) | (5<<20) | (6<<25)
        s.roamer2Identity=string.pack("<I4I4BI2I4",123,packed,2,90,0)
        reload()
    end
    outcome=result
    cape.talk(mon)
    assert(attempts==result+1)
    if result==3 then dex=1 end
    reload()
    assert(cape.when()==(result~=3))
end
assert(mon.removed and s.roamer2Done and actors["cape-eusine"].when())
assert(not port.when() and not coast.when())
print("Suicune: three save layouts, progression, refusal, retries and permanent capture OK")
