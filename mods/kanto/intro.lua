local actors = require("actors")
local Q, G = Mod.Quest(), Mod.Game
local npcs, player, M = require("npcs"), Q.player, G.Move
local met = Q.completed("intro")
local needsPartner = Q.notCompleted("starter")

local state, items = Q.data, require("items")
local names = {}
function names.player() return G.GetPlayer().name or "Red" end
function names.rival() return state.rivalName or "Blue" end

-- Legacy saves record whether the initial Potion was withdrawn.
Q.map(431):onInteract(3, 3, function()
    local stored = state.pcPotions or (state.bedroomPotion and 0 or 1)
    local option = Q.choose("Item Storage - Potion x" .. stored, {"Withdraw", "Deposit", "Pokémon Storage", "Log off"})
    if option == 3 then
        if not G.OpenPC() then Q.say("The Pokémon Storage System is busy.") end
    elseif option == 1 then
        if stored == 0 then return Q.say("There is nothing stored.") end
        if not player:receiveItem(items.potion) then return Q.say("Your Bag is full!") end
        state.pcPotions, state.bedroomPotion = stored - 1, true
        Q.say("Withdrew Potion.")
    elseif option == 2 then
        if stored >= 99 then return Q.say("There is no room for another Potion.") end
        if not player:handOverItem(items.potion) then return Q.say("You don't have a Potion.") end
        state.pcPotions = stored + 1
        Q.say("Deposited Potion.")
    end
end)

npcs.chen:visibleWhen(met)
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
    player:heal()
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
        local actor, why = G.SpawnNPC(spec)
        if why ~= "busy" then return actor end
        G.HoldDirections()
        coroutine.yield()
    end
end

local function waitForGuide(actor)
    for _ = 1, 600 do
        local pos = actor:Inspect()
        if not pos or pos.state ~= "playing" then return end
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

local function walkToLab(chen, x, z)
    chen:Play(M.sequence({M.down(269 - z), M.right(54 - x)}))
end

local function meet()
    local x = player:position().x
    Q.say("Oak: Hey! Wait! Don't go out!")
    local chen = guide(429, x, 249, 0, 428)
    if chen then
        chen:Play(M.sequence({M.up(4)}))
        waitForGuide(chen)
        -- Turn towards Chen while he blocks the tile behind the player.
        G.HoldDirections(1)
        coroutine.yield()
        G.HoldDirections()
    end
    Q.say("Oak: It's unsafe! Wild Pokémon live in tall grass!")
    Q.say("You need your own Pokémon for your protection. I know! Here, come with me!")

    -- The same movement continues while the player crosses into town.
    if chen then walkToLab(chen, x, 245) end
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
Q.map(428):onEnter(function(from)
    if from ~= 429 or not met() or not needsPartner() then return end
    Q.run("escort", function()
        local x = player:position().x
        local chen = G.GetNPC("guide")
        if not chen then
            -- A save resumed on Route 1 can have no active escort.
            chen = guide(428, x, 258, 1)
            if chen then walkToLab(chen, x, 258) end
        end
        local arrived = player:walkTo(x, 269) and player:walkTo(53, 269)
        if chen then
            waitForGuide(chen)
            local pos = chen:Inspect()
            if arrived and pos and pos.x == 54 and pos.z == 269 and chen:Face(0) then
                pause(10)
                if chen:OpenDoor() then
                    pause(20)
                    chen:Play(M.sequence({M.up(1)}))
                    waitForGuide(chen)
                    pause(16) -- Let the door close before releasing the model.
                end
            end
            chen:Despawn()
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
