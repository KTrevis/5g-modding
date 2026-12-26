local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local keys, crossing = require("sevii_items"), require("ferry_scene")
local retry, s = require("scene_retry")(16), Q.data
local names = {"Cinnabar Island","One Island","Two Island","Three Island","Four Island",
    "Five Island","Six Island","Seven Island","Navel Rock","Birth Island","Vermilion City"}
local docks = {804,819,820,821,822,823,824,825,826,827,650}
local byZone = {[545]=11} -- The sailor in town boards the Vermilion ferry.
for i,zone in ipairs(docks) do byZone[zone]=i end

local function land(index, sail)
    local vermilion = docks[index]==650
    local warp = World.warp{zone=docks[index],x=vermilion and 164 or 16,z=vermilion and 325 or 13,
        dir=0,retry=retry}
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
        if not docks[s.ferryPort] then
            s.ferryPort=(s.seviiTrip==1 or s.seviiTrip==2 or s.seviiArrival) and 2 or 1
        end
    end)
    local function leave() land(s.ferryPort) end
    local function travel()
        local options, destinations = {}, {}
        if keys.migrate() and keys.hasPass() and (s.seviiTrip or 0)>0 then
            for i,name in ipairs(names) do
                if i~=s.ferryPort and (i~=11 or s.shipLeft) and access(1+2*i) then
                    options[#options+1]=name
                    destinations[#options]=i
                end
            end
        end
        if #options==0 then
            Q.say("You'll need a pass to sail. Bill can help you on Cinnabar Island.")
            return leave()
        end
        options[#options+1]="Disembark"
        local choice = Q.choose("Departing from "..names[s.ferryPort]..". Where to?",options)
        local destination = destinations[choice]
        if not destination then return leave() end
        Q.say("All aboard! Next stop, "..names[destination].."!")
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
