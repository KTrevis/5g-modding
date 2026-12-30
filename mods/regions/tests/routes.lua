-- A one-way connection is visible in both the map and the fallback picker.
local ready, allowed, idle, landed
local Q = {data={pass=true}, onReady=function(fn) ready=fn end,
    run=function(_, fn) fn() end, choose=function(_, labels)
        assert(#labels == 1 and labels[1] == "Port")
        return 1
    end}
function Q.map(zone)
    return {onEnter=function() end, onIdle=function(_, fn) if zone == 1 then idle=fn end end}
end
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.regions.registry"] = {SetRegions=function(_, _, fn) allowed=fn end}
Mod = {Game={SetCustomFly=function() return true end,
    TakeFlyRequest=function() return 1 end, Zone=function() return 1 end,
    Warp=function(zone) landed=zone return true end}}
local function region(i, name)
    return {id=name, visits=name, initialVisits=1, outdoor={i},
            towns={{name=name, bit=1, zone=i, x=1, z=1}}}
end
local a, b, c = region(1, "Home"), region(2, "Port"), region(3, "Closed")
require("mods.regions.fly")({a,b,c}, {user=function() return {} end, fly=function() return true end},
    function(from, to, data) return from == a and to == b and data.pass end)
ready()
assert(allowed(a,a) and allowed(a,b) and not allowed(b,a) and not allowed(a,c))
idle()
idle()
assert(landed == 2)
Q.data.pass=false
ready()
assert(not allowed(a,b))
