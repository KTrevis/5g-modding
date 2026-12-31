local L = require("campaign.kanto_text")
local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local keys, crossing = require("zones.sevii.sevii_items"), require("systems.travel.ferry_scene")
local retry, s = require("systems.field.scene_retry")(16), Q.data
local piers = require("systems.travel.piers")
local byZone = {}
for i,pier in ipairs(piers) do byZone[pier.zone]=i end

local function land(index, sail)
    local pier = piers[index]
    local warp = World.warp{zone=pier.zone,x=pier.x,z=pier.gangway-1,dir=0,retry=retry}
    local ok
    if sail then ok = crossing(warp) else ok = warp() end
    if not ok then Q.say(L("ferry.the_gangway_is_blocked_speak_to")) end
end

return function(access)
    local map, boarding = Q.map(828), false
    map:onEnter(function(previous)
        local port = byZone[previous]
        boarding = port~=nil
        if port then s.ferryPort=port end
        -- Bill already chose the destination on his two voyages.
        if s.seviiSailing then boarding=false end
        -- A save aboard the old ferry has no origin. Never strand a player
        -- on the islands or let them leave before Bill's return voyage.
        if not piers[s.ferryPort] then
            s.ferryPort=(s.seviiTrip==1 or s.seviiTrip==2 or s.seviiArrival) and 2 or 1
        end
    end)
    local function leave() land(s.ferryPort) end
    local function travel()
        local options, destinations = {}, {}
        if keys.migrate() and keys.hasPass() and (s.seviiTrip or 0)>0 then
            for i,pier in ipairs(piers) do
                if i~=s.ferryPort and (i~=11 or s.shipLeft) and access(1+2*i) then
                    options[#options+1]=pier.name
                    destinations[#options]=i
                end
            end
        end
        if #options==0 then
            Q.say(L("ferry.youll_need_a_pass_to_sail"))
            return leave()
        end
        options[#options+1]=L("ferry.disembark")
        local choice = Q.choose(L("ferry.departing_from_1_where_to", piers[s.ferryPort].name),options)
        local destination = destinations[choice]
        if not destination then return leave() end
        Q.say(L("ferry.all_aboard_next_stop_1", piers[destination].name))
        land(destination, true)
    end
    map:onIdle(function()
        if boarding and Q.run("ferry-departure",travel) then boarding=false end
    end)
    map:onStep(function(e)
        if e.z==9 and math.abs(e.x-12)<=1 and e.dir==1 then Q.run("ferry-exit",leave) end
    end)
    for x=11,13 do map:onInteract(x,9,leave) end
    return travel
end
