-- lua mods/kanto/tests/editor_actors.lua
package.path = "mods/kanto/?.lua;" .. package.path
local entries, actors, hooks, fields = {}, {}, {}, {}
local zone, player, ready = 451, {x=60,z=42}, true
local talk, tick, spawn, message, saved
local function step(dx,dz) return function(n) return {dx*n, dz*n} end end
local function yes() return true end
Mod = {
    Session = {}, DeferReload = yes,
    Storage = {Load=function() return saved or "" end, Store=function(bytes) saved=bytes return true end},
    On=function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Move = {left=step(-1,0), right=step(1,0), up=step(0,-1), down=step(0,1), sequence=function(s) return s end},
        HoldDirections=yes, FieldReady=function() return ready end, Zone=function() return zone end,
        GetInventory=function() return {} end, GetPlayer=function() return {position=player} end,
        OnZoneEnter=function(z, fn) assert(z==zone and not spawn) spawn=fn end,
        GetNPC=function(id) return actors[id] end,
        ShowMessage=function(text) message=text return true end,
        SpawnNPC=function(s)
            local a={object=32768+#actors, x=s.x, z=s.z, dir=s.dir, count=0}
            actors[#actors+1], actors[s.id] = a, a
            function a:IsValid() return true end
            function a:Inspect() return self end
            function a:Face(dir) self.dir=dir self.count=self.count+1 return true end
            function a:Play(steps)
                local d=steps[1]
                self.x, self.z=self.x+d[1], self.z+d[2]
                assert(math.abs(self.x-s.x)<=s.radius and math.abs(self.z-s.z)<=s.radius)
                if s.behavior=="horizontal" then assert(self.z==s.z) end
                if s.behavior=="vertical" then assert(self.x==s.x) end
                self.count=self.count+1
                self.state="done"
                return true
            end
            return a
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, interact, update)
    talk, tick=interact, update
end, {})
local Q=require("mods.scenario-kit.quest")
for i,behavior in ipairs({"horizontal","vertical","wander","turn","still"}) do
    entries[i]={zone=zone,id="kenon_"..behavior,x=10*i,z=10,dir=3,sprite=11,behavior=behavior,
                radius=2,text="Hello "..behavior}
end
entries[6]={zone=zone,id="kenon_duel",x=96,z=47,sprite=11,dir=3,behavior="still",radius=1,
    name="Jo",class=2,range=3,before="Ready?",after="Hi!",defeat="Well played!",party={{21,14,51,64,45,31,43}}}
package.loaded.kenon_npcs=entries
require("systems.trainers.trainer").fight=function(_, name, class, party)
    assert(name=="Jo" and class==2 and party[1][7]==43 and message=="Ready?")
    return true
end
local editor=require("characters.editor_actors")
editor.declare(fields)
assert(fields.kenon_duel=="boolean" and not fields.kenon_turn)
assert(not pcall(editor.declare,fields))
Q.state {fields=fields}
editor.place()
Q.register()
assert(spawn())
local function run(n) for _=1,n do tick() end end
run(1200)
for i=1,4 do assert(actors[i].count>5) end
assert(actors[5].count==0 and actors[6].count==0)
local a=actors[1]
local count=a.count
ready=false
run(200)
ready=true
assert(Q.run("pause",function() for _=1,200 do coroutine.yield() end end))
run(200)
assert(a.count==count)
player={x=a.x,z=a.z+1}
run(300)
assert(a.count==count)
assert(talk {zone=zone,object_id=a.object})
run(4)
assert(message=="Hello horizontal" and a.dir==3)
local duel={zone=zone,object_id=actors[6].object}
assert(talk(duel))
run(5)
assert(message=="Well played!" and Q.data.kenon_duel)
for _,event in ipairs({"save.begin","game.new","save.load"}) do
    for _,fn in ipairs(hooks[event]) do fn() end
end
assert(talk(duel))
run(5)
assert(message=="Hi!" and Q.data.kenon_duel)

local mover={state="playing"}
function mover:Inspect() return self end
function mover:Pause() self.state="paused" end
function mover:Play() return true end
local function checkWalk(expected)
    assert(Q.run("walk",function()
        local ok,why=Q.walk(mover,{{1,0}},3)
        assert(ok==(expected=="done") and why==(not ok and expected or nil))
    end))
    run(6)
    assert(not Q.active())
end
checkWalk("timeout")
assert(mover.state=="paused")
mover.state="blocked"
checkWalk("blocked")
mover.state="done"
checkWalk("done")
print("Kenon actors, movement bounds, scene suspension, direct talk, duel, reload and walk outcomes OK")
