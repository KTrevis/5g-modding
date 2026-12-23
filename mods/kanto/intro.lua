local Movement = require("mods.actors.movement")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local healParty = require("heal_party")
local actors = require("actors")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local npcs, player, M = require("npcs"), Q.player, Patrol.Move
local met = Q.completed("intro")
local needsPartner = Q.notCompleted("starter")

local state, items = Q.data, require("items")
local names = {}
function names.player() return G.GetPlayer().name or "Red" end
function names.rival() return state.rivalName or "Blue" end

Q.map(431):onInteract(3, 3, (require("item_pc")))

npcs.oak:visibleWhen(met)
actors.onTalk(npcs.blue, function()
    if not met() then
        Q.say(names.rival() .. ": Yo " .. names.player() .. "! Gramps isn't around!")
    elseif needsPartner() then
        Q.say(names.rival() .. ": Go ahead and choose, " .. names.player() .. "!")
    else
        Q.say(names.rival() .. ": My Pokémon looks a lot stronger.")
    end
end, Q.notCompleted("blue"))

local function restAtHome()
    Q.say("Mom: " .. names.player() .. "! You should take a quick rest.")
    healParty()
    Q.say("Mom: Oh good! You and your Pokémon are looking great! Take care now!")
end

actors.onTalk(npcs.mom, function()
    if needsPartner() then
        Q.say("Mom: Right. All boys leave home some day. It said so on TV.")
        Q.say("Prof. Oak, next door, is looking for you.")
    else
        restAtHome()
    end
end)

-- Only a blackout arrives beside Mom. The door and stairs lead elsewhere.
Q.map(430):onEnter(function(previous, reason)
    if reason ~= "route" or not previous then return end
    local function besideMom()
        local p = player:position()
        return p and p.x == 10 and p.z == 6
    end
    if G.FieldReady() and not besideMom() then return end
    Q.run("home-recovery", function()
        if not besideMom() then return end
        local before = npcs.mom:position()
        npcs.mom:face(3)
        for _ = 1, 24 do
            if G.GetPlayerFacing() == 2 then break end
            G.HoldDirections(2)
            coroutine.yield()
        end
        G.HoldDirections()
        restAtHome()
        if before and before.dir then npcs.mom:face(before.dir) end
    end)
end)

-- Daisy is the only NPC in the rival's house.
actors.onTalk(Q.map(432):npc(0), function()
    if state.townMapReceived or player:hasItem(items.townMap) then
        state.townMapReceived = true
        Q.say("Use the Town Map to find out where you are.")
    elseif state.chenParcel ~= "delivered" then
        Q.say("Hi " .. names.player() .. "! " .. names.rival() .. " is out at Grandpa's lab.")
    else
        Q.say("Grandpa asked you to run an errand? Here, this will help you!")
        if not player:receiveItem(items.townMap) then
            Q.say("You have too much stuff with you.")
            return
        end
        state.townMapReceived = true
        Q.reward(items.townMap, "Town Map", "Key Items", items.keyItemJingle)
        Q.say(names.player() .. " got a Town Map!")
    end
end)

-- The outdoor maps share world coordinates. Route 1 starts at the north
-- edge of town (z=256). Its first tall grass is at z=243 in both lanes.
local function guide(zone, x, z, dir, nextZone)
    local spec = {id = "guide", zone = zone, nextZone = nextZone, sprite = 203, x = x, z = z, dir = dir}
    for _ = 1, 90 do
        local actor, why = Patrol.SpawnNPC(spec)
        if why ~= "busy" then return actor end
        G.HoldDirections()
        coroutine.yield()
    end
end

local function pause(frames)
    for _ = 1, frames do
        G.HoldDirections()
        coroutine.yield()
    end
end

local function walkToLab(oak, x, z)
    oak:Play(M.sequence({M.down(269 - z), M.right(54 - x)}))
end

local oakTheme = 2093 -- PROFESSOR_OAK in wb_sound_data.sdat/sdat.txt

local function meet()
    local x = player:position().x
    -- The next outdoor boundary restores the town theme automatically.
    G.ChangeMusic(oakTheme, 4, 0)
    Q.say("Oak: Hey! Wait! Don't go out!")
    local oak = guide(429, x, 249, 0, 428)
    if oak and not oak:ApproachPlayer(5, 0) then
        -- If the alert was interrupted, only walk the remaining distance.
        local pos = oak:Inspect()
        if pos and pos.z > 245 then Q.walk(oak, {M.up(pos.z - 245)}, 600) end
        G.HoldDirections(1)
        coroutine.yield()
        G.HoldDirections()
    end
    Q.say("Oak: It's unsafe! Wild Pokémon live in tall grass!")
    Q.say("You need your own Pokémon for your protection. I know! Here, come with me!")

    -- The same movement continues while the player crosses into town.
    if oak then walkToLab(oak, x, 245) end
    return player:walkTo(x, 254)
end

local function backToTown()
    player:walkTo(player:position().x, 256)
end

Q.define {
    id = "intro", title = "Leaving Pallet Town",
    description = "Explore the town and follow the path north.",
    start = {
        zone = 429, step = function(e) return e.z == 244 end,
        scene = meet, onStarted = backToTown,
    },
    objectives = {{id = "meet", kind = "scene", text = "Explore the north exit"}},
    read = function() return Q.data.metChen and "REWARDED" or nil end,
    write = function() Q.data.metChen = true end,
}

-- Crossing the map boundary ends the route scene. Resume in the village.
World.connection(Q, 429, 428, function()
    if not met() or not needsPartner() then return end
    Q.run("escort", function()
        local x = player:position().x
        local oak = Patrol.GetNPC("guide")
        if not oak then
            -- A save resumed on Route 1 can have no active escort.
            oak = guide(428, x, 258, 1)
            if oak then walkToLab(oak, x, 258) end
        end
        local arrived = Movement.escort {
            actor = oak, optional = true, timeout = 600,
            waypoints = {{x, 269}, {53, 269}},
        }
        if oak then
            local pos = oak:Inspect()
            if arrived and pos and pos.x == 54 and pos.z == 269 and oak:Face(0) then
                pause(10)
                if oak:OpenDoor() then
                    pause(20)
                    Q.walk(oak, {M.up(1)}, 600)
                    pause(16) -- Let the door close before releasing the model.
                end
            end
            oak:Despawn()
        end
        if not arrived then return end
        if player:walkTo(54, 269) then player:walkTo(54, 268) end
    end)
end)

-- A player who left the escort early still needs a partner to go north.
Q.map(429):onStep(function(e)
    if e.z == 244 and met() and needsPartner() then
        Q.run("return", backToTown)
    end
end)

return names
