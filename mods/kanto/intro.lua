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
        Q.say(G.GetPlayer().sex == 1 and "Mom: My little girl is off on her first adventure! I packed extra socks."
            or "Mom: I packed an extra pair of socks. Adventures get muddy!")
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

actors.place {zone = 428, id = "pallet-girl", sprite = 14, x = 41, z = 264, dir = 1,
    talk = function()
        Q.say("I'm raising Pokémon too! When they get strong, they can protect me!")
    end}
actors.place {zone = 428, id = "pallet-fisher", sprite = 63, x = 50, z = 272, dir = 2,
    talk = function()
        Q.say("Technology is incredible! You can store items and Pokémon on a PC and get them back anywhere!")
    end}

local function townSign()
    Q.say("Pallet Town. North to Route 1. Professor Oak's lab is southeast of here.")
    state.readPalletSign = true
end
Q.map(428):onInteract(46, 264, townSign)
actors.place {zone = 428, id = "pallet-reader", sprite = 26, x = 47, z = 264, dir = 2,
    talk = function(actor)
        if state.readPalletSign then
            return Q.say("I painted that arrow twice. The first one pointed straight into the pond!")
        end
        Q.say("Lost? Stand next to a sign, face it and press A. I'll read this one to you.")
        actor:Face(2)
        townSign()
    end}

local lab = Q.map(433)
actors.onTalk(lab:npc(2), function()
    Q.say("Prof. Oak is the authority on Pokémon! Many Pokémon trainers hold him in high regard!")
end)
for id = 3, 4 do
    actors.onTalk(lab:npc(id), function()
        if not state.leagueChampion then return Q.say("I study Pokémon as Prof. Oak's aide.") end
        Q.say(id == 3 and "The professor is recording a radio show. My job is to keep the Pokémon away from the microphone!"
            or "Daisy can groom a Pokémon for you. Even the shy ones lean into her brush.")
    end)
end

-- After returning to town with the map, Daisy switches to her care advice.
local blueHouse = Q.map(432)
Q.map(428):onEnter(function()
    if state.townMapReceived then state.daisyAdvice = true end
end)
blueHouse:onInteract(7, 6, function() Q.say("It's a big map! This looks useful!") end,
    function() return not state.townMapReceived and not player:hasItem(items.townMap) end)
Mod.On("player.step", function()
    if state.groomingSteps then
        state.groomingSteps = state.groomingSteps > 1 and state.groomingSteps - 1 or nil
    end
end)
local function groom()
    if state.groomingSteps then
        return Q.say("I'm washing my brushes. Take a walk and come back in " .. state.groomingSteps .. " steps.")
    end
    if Q.ask("You've come a long way, Champion! May I groom one of your Pokémon?") ~= 1 then
        return Q.say("I'll put the brush away for now.")
    end
    local mon, why = Q.choosePokemon("Who needs a little care?", function(p) return p:Name() end)
    if why == "empty" then return Q.say("Bring a Pokémon with you next time!") end
    if not mon then return end
    if mon.isEgg == 1 then return Q.say("Let's wait until it hatches.") end
    if mon.friendship == 255 then return Q.say(mon:Name() .. " already feels completely at home with you!") end
    mon.friendship = math.min(255, mon.friendship + 10)
    state.groomingSteps = 256
    Q.say("Daisy gently brushes " .. mon:Name() .. ". It nestles closer to you!")
end
actors.onTalk(blueHouse:npc(0), function()
    if state.leagueChampion and (state.townMapReceived or player:hasItem(items.townMap)) then return groom() end
    if state.daisyAdvice then
        Q.say("Pokémon are living things! If they get tired, give them a rest!")
    elseif state.townMapReceived or player:hasItem(items.townMap) then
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
