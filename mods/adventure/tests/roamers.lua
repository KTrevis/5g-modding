local state, entries, callbacks = {}, {}, {}
local pins, ready, reset
package.loaded["mods.scenario-kit.quest"] = {
    data=state, onReady=function(f) ready=f end, onReset=function(f) reset=f end,
    map=function(zone) return {onEnter=function(_, f) entries[zone]=f end} end,
}
Mod = {
    Game={OUTCOME_CAUGHT=3,OUTCOME_WIN=0},
    Field={setMapRoamers=function(rows) pins=rows return true end},
    On=function(event, f) callbacks[event]=f end,
    OnRoamer=function(f) callbacks.mon=f end,
}
local api = require("mods.adventure.roamers")
local fields = api.fields("lake",1)
assert(fields.lakeRoute=="number" and fields.lakeIdentity=="string" and fields.lakeDone=="boolean")
local refresh = api.register {
    prefix="lake", zones={901,902}, links={{2},{1}}, aliases={[903]=2},
    outdoor={901,902,903}, pokemon={{species=481,level=35}}, encounter=1,
    enabled=function(s) return s.open end,
    visible=function(s,id) return id==481 and s.seen end,
    accept=function(e) return e.method==5 end,
}
ready()
assert(#pins==0 and not state.lakeRoute)
state.open,state.lakeRoute=true,902
refresh()
assert(#pins==0)
state.seen=true
entries[903](902)
assert(#pins==1 and pins[1].zone==902 and pins[1].species==481)
reset()
assert(#pins==0)
ready()
assert(#pins==1 and pins[1].zone==902)
local e={zone=903, double_=0, species=10, method=0}
callbacks["encounter.wild"](e)
assert(e.species==10)
e.method=5
callbacks["encounter.wild"](e)
assert(e.species==481 and e.level==35)
callbacks.mon({species=481,finished=0,personality=1,ivs=2,nature=3,hp=4,status=0})
callbacks["battle.end"]({wild=1,outcome=2})
assert(#pins==1 and pins[1].zone==901)
e.zone=901
callbacks["encounter.wild"](e)
callbacks["battle.end"]({wild=1,outcome=3})
assert(state.lakeDone and #pins==0)
