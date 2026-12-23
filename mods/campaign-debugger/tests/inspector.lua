local frame, pauses = 42, 0
Mod = {Loaded={},Session={},Game={
    Zone=function() return 7 end, GetPlayerFacing=function() return 0 end,
    FieldReady=function() return true end,
    GetPlayer=function() return {position={x=10,z=15}} end,
    TileCollision=function() return 0 end,
}}
local inspector = require("mods.campaign-debugger.inspector")({
    current=function() return nil end, blocked=function() return false end, active=function() return false end,
})
local function debug(...)
    return inspector.command({...},function() pauses=pauses+1 end,function() return frame end)
end
local map = {}
inspector.register(7,map)
map.trackTrainer("guard",10,13,1,4,nil,true,{position=function() return {x=10,z=13} end})
map.trackTrainer("missing",nil,nil,1,4,nil,false,{position=function() return nil end})
assert(debug("why","missing").code=="absent" and #debug().nearby==1)
assert(debug().nearby[1].dz==-2 and debug("why","guard").code=="visible")
assert(debug("why","unknown").code=="no_evidence")
assert(not pcall(debug,"since","-1"))
debug("break","area","door")
map.trackEvent("area","other","accepted")
assert(pauses==0)
map.trackEvent("area","door","guard")
map.trackEvent("area","door","guard")
assert(pauses==1 and inspector.stopped() and debug().hit.seq==2)
frame=frame+1
assert(not inspector.stopped() and debug("why","door").code=="guard_rejected")
for n=1,130 do inspector.event("step",tostring(n)) end
local delta=debug("since","0")
assert(delta.truncated and #delta.events==128 and delta.events[1].seq==6 and delta.cursor==133)
assert(debug("since","134").reset and #debug("since","133").events==0)
assert(#debug().recent==5 and debug("since","132").events[1].id=="130")
assert(debug("why","door").code=="no_evidence")

Mod.Game.Money=function() return 100 end
Mod.Game.PartyCount=function() return 1 end
assert(debug("diff","mark").marked)
assert(debug("trace","on").active)
for i=1,130 do Mod.Session.score=i inspector.tick() end
local trace = debug("trace")
assert(trace.truncated and #trace.changes==128 and trace.changes[1].before==2)
assert(debug("diff").flags[1].after==130)
Mod.Session.score=nil
Mod.Session._internal=true
assert(debug("trace","130").changes[1].op=="remove" and #debug("diff").flags==0)
assert(not debug("trace","off").active)
