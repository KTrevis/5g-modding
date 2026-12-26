local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local keys, crossing = require("sevii_items"), require("ferry_scene")
local retry, s = require("scene_retry")(16), Q.data
local piers = require("piers")
local byZone = {}
for i,pier in ipairs(piers) do byZone[pier.zone]=i end

local function land(index, sail)
    local pier = piers[index]
    local warp = World.warp{zone=pier.zone,x=pier.x,z=pier.gangway-1,dir=0,retry=retry}
    local ok
    if sail then ok = crossing(warp) else ok = warp() end
    if not ok then Q.say("The gangway is blocked. Speak to the purser to try again.") end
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
            Q.say("You'll need a pass to sail. Bill can help you on Cinnabar Island.")
            return leave()
        end
        options[#options+1]="Disembark"
        local choice = Q.choose("Departing from "..piers[s.ferryPort].name..". Where to?",options)
        local destination = destinations[choice]
        if not destination then return leave() end
        Q.say("All aboard! Next stop, "..piers[destination].name.."!")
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
