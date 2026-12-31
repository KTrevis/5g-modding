local L = require("campaign.kanto_text")
-- Each native doorway brings the player into one cabin. Only its south
-- threshold can take them back out. Keep the selected floor across saves.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local scene = require("mods.scenario-kit.scene")
local items = require("data.items")
local s, actors = Q.data, require("characters.actors")

-- Land 372 and the moving surface (room 208) share the block origin.
-- Each SRT clip has 30 frames at the original 30 Hz, once per floor.
local function travel(from, to, basement)
    local up=(to>from) ~= (basement==true)
    local park=up and 29 or 30
    -- The rider stands still. Only the shaft and its reflection move.
    local active=G.MoveProp(park,30,16,16.25)
    local function stop()
        if active then active=not G.MoveProp(16,16.25,park,30) end
    end
    scene.onEnd(stop)
    G.PlaySound(1369)
    for _=1,60*math.abs(to-from) do scene.pause("elevator") end
    stop()
    G.PlaySound(1365)
end

-- Each building reserves the same native door index on all floors.
-- Only change the zone, preserving the engine's sliding door animation.
local function cabin(zone, floors, options)
    options=options or {}
    local labels=options.labels or {}
    local departments=options.departments
    local boarding=false
    local map, index = Q.map(zone), {}
    for i,id in ipairs(floors) do
        labels[i],index[id] = labels[i] or (i.."F"), i
    end
    labels[#labels+1]=L("elevators.cancel")
    local menu={}
    if departments then
        for i=#floors,1,-1 do menu[#menu+1]=labels[i] end
        menu[#menu+1]=L("elevators.cancel")
    end
    map:onEnter(function(previous)
        boarding=index[previous]~=nil
        if boarding then s.liftFloor=previous end
        if not index[s.liftFloor] then s.liftFloor=floors[1] end
    end)
    -- Old cabins were larger. Reposition only saves outside the new floor.
    Q.onReady(function()
        if G.Zone()~=zone then return end
        local p=Q.player:position()
        if p and (p.x<1 or p.x>5 or p.z<3 or p.z>6 or (departments and p.x==1 and p.z==6)) then
            G.Warp(zone,3,5,0)
        end
    end)
    Mod.On("map.warp",function(event)
        if event.zone==zone and event.dest_zone==floors[1] and index[s.liftFloor] then
            event.dest_zone=s.liftFloor
        end
    end)
    local function panel()
        local current = index[s.liftFloor]
        if options.key and not Q.player:hasItem(options.key) then
            return Q.say(L("elevators.the_panel_is_locked_youll_need"))
        end
        if options.downOnly and current==1 then
            return Q.say(L("elevators.down_service_only_take_the_stairs"))
        end
        local dest
        if departments then
            local pick=Q.choose(L("elevators.welcome_were_on_1_which_floor", labels[current]),menu,#floors+1-current)
            if not pick or not floors[pick] then return end
            dest=#floors+1-pick
        else
            dest=Q.choose(L("elevators.current_floor_1_where_to", labels[current]),labels,current)
        end
        if not floors[dest] then return end
        if current==dest then return Q.say(L("elevators.youre_already_on_this_floor")) end
        travel(current,dest,options.basement)
        s.liftFloor=floors[dest]
        if departments then
            Q.say(L("elevators.1_2_thank_you_for_riding", labels[dest], departments[dest]))
        elseif options.downOnly then
            Q.player:walkTo(3,6)
            scene.pause("step out of the elevator",1)
        end
    end
    if departments then
        actors.place{zone=zone,id="lift-attendant-"..zone,sprite=80,x=1,z=6,dir=3,talk=panel}
    else
        -- In unattended cabins HGSS runs the selector once on entry.
        -- The handrail remains usable after cancelling or changing floors.
        local function enter()
            Q.player:walkTo(3,4)
            for _=1,8 do scene.pause("stop in the cabin") end
            for _=1,24 do
                if G.GetPlayerFacing()==1 then break end
                scene.pause("face the doors",1)
            end
            panel()
        end
        map:onIdle(function()
            if boarding and Q.run("lift-boarding",enter) then boarding=false end
        end)
        map:onInteract(3,2,panel)
    end
end

cabin(583,{582,581,580,579,578},{
    departments={L("elevators.reception"),L("elevators.trainer_supplies"),L("elevators.games"),L("elevators.gifts"),L("elevators.vitamins")},
})
cabin(494,{481,482,483,484,485,486,487,488,489,490,491})
cabin(590,{586,587,589},{labels={L("elevators.b1f"),L("elevators.b2f"),L("elevators.b4f")},basement=true,key=items.liftKey})
cabin(966,{956,965},{labels={L("elevators.lobby"),L("elevators.roof")},downOnly=true})
