local Patrol = require("mods.actors.patrol")
local actors = require("actors")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local player, state, move = Q.player, Q.data, Patrol.Move
local oak = require("npcs").oak
local items, names = require("items"), require("intro")

-- Black's upstairs receptionists check this flag separately from the Pokédex.
local wirelessClub = 0x73
local function unlockWirelessClub()
    if G.Flag(wirelessClub) == 0 then G.FlagSet(wirelessClub, 1) end
end

-- The desk owns the collision. Move only the two devices out of view.
local function clearDesk()
    for x = 7, 8 do G.MoveProp(x, 2.5, x, 64) end
end

actors.onEnter(433, function()
    if state.chenParcel == "delivered" then clearDesk() end
end)

local function navdexItem()
    local packet = Mod.Published and Mod.Published("navdex.item")[1]
    return packet and tonumber(packet.data)
end

local function publishHandover()
    if Mod.Publish then Mod.Publish("navdex.handover", state.navdexPending and "433" or nil) end
end

local lab = Q.map(433)
local aide = lab:npc(3)
lab:onStep(function(e)
    -- Cover sideways approaches as well as all three lanes of the exit.
    if not state.navdexPending or e.z ~= 11 or e.x < 6 or e.x > 8 then return end
    local item = navdexItem()
    if not item or player:hasItem(item) then
        state.navdexPending = nil
        publishHandover()
        return
    end
    Q.run("navdex", function()
        local home = aide:position()
        aide:face(3)
        Q.say("Oak's aide: Wait up, " .. names.player() .. "!")
        aide:walkTo(e.x - 1, 11)
        for _ = 1, 24 do
            if G.GetPlayerFacing() == 2 then break end
            G.HoldDirections(2)
            coroutine.yield()
        end
        G.HoldDirections()
        Q.say("Prof. Oak forgot to give you this!")
        if player:receiveItem(item, "NavDex", "Key Items", items.keyItemJingle) then
            state.navdexPending = nil
            publishHandover()
            Q.say("The NavDex helps you find Pokémon you've caught before. Try it in the tall grass on Route 1!")
        else
            Q.say("Your Bag is full! Make room for the NavDex and come back.")
            player:walkTo(e.x, 10)
        end
        if home then
            aide:walkTo(home.x, home.z)
            if home.dir then aide:face(home.dir) end
        end
    end)
end)

-- The original lab actor has left after the duel. Use the same sprite for
-- the visit, without changing its visibility rule or the battle state.
local function handover()
    local item = navdexItem()
    if item and not player:hasItem(item) then
        state.navdexPending = true
        publishHandover()
    end
    unlockWirelessClub()
    Q.say("You delivered Oak's Parcel.")
    Q.say("Oak: Ah! This is the custom Poké Ball I ordered! Thank you!")
    local rival = names.rival()
    local blue = Patrol.SpawnNPC({id = "dexRival", zone = 433, sprite = 12548, x = 6, z = 11, dir = 0})
    Q.say(rival .. ": Gramps!")
    if blue then Q.walk(blue, {move.up(7)}, 600) end
    Q.say(rival .. ": What did you call me for?")
    Q.say("Oak: Oh right! I have a request of you two.")
    Q.say("On the desk there is my invention, Pokédex!")
    Q.say("It automatically records data on Pokémon you've seen or caught! It's a hi-tech encyclopedia!")
    Q.say("Oak: " .. names.player() .. " and " .. rival .. "! Take these with you!")
    clearDesk()
    Q.say("Oak: To make a complete guide on all the Pokémon in the world... That was my dream!")
    Q.say("But, I'm too old! I can't do it! So, I want you two to fulfill my dream for me!")
    Q.say(rival .. ": Alright Gramps! Leave it all to me!")
    Q.say("I know! I'll borrow a Town Map from my sis! I'll tell her not to lend you one, " .. names.player() .. "! Hahaha!")
    if blue then
        local pos = blue:Inspect()
        if pos and pos.z < 11 then Q.walk(blue, {move.down(11 - pos.z)}, 600) end
        blue:Stop()
    end
end

Q.define {
    id = "parcel", title = "A Visit to Viridian City", requires = {"blue"},
    description = "Visit the Poké Mart inside the Viridian City Pokémon Center.",
    start = {
        zone = 439,
        scene = function()
            Q.say("Clerk: Hey! You came from Pallet Town?")
            -- A save loaded inside the Center can be far from the entrance.
            local pos = player:position()
            if pos and pos.x == 7 and pos.z >= 17 then player:walkTo(9, 16) end
        end,
        give = {item = items.parcel, title = "Oak's Parcel", caption = "Key Items", jingle = items.keyItemJingle},
        full = {"Clerk: Your Bag is full! Come back when you have room."},
        dialogue = {
            "Clerk: You know Prof. Oak, right? His order came in. Will you take it to him?",
        },
        after = {"You got Oak's Parcel!", "Clerk: Okay! Say hi to Prof. Oak for me!"},
    },
    objectives = {{id = "parcel", kind = "deliverItem", text = "Return to Prof. Oak after visiting the Mart", item = items.parcel}},
    turnIn = oak,
    remindWhen = Q.completed("starter"),
    missing = {"Oak: I haven't received my order yet. Make room in your Bag and come back!"},
    incomplete = {"Oak: Route 1 leads to Viridian City. You'll find a Poké Mart in the Pokémon Center."},
    beforeTurnIn = function()
        local pos = player:position()
        if pos then oak:face(pos.x < 7 and 2 or pos.x > 7 and 3 or 1) end
        Q.say("Oak: Oh, " .. names.player() .. "! How is my old Pokémon?")
        Q.say("Well, it seems to like you a lot. You must be talented as a Pokémon trainer!")
        Q.say("What? You have something for me?")
    end,
    reward = {kind = "pokedex", title = "Kanto Pokédex", caption = "Kanto Region", jingle = items.keyItemJingle},
    failure = {"Oak: My Pokédex isn't ready yet. Please come back in a little while."},
    onGranted = handover,
    after = {"You got a Pokédex from Oak!", "Oak: Get moving, you two! This is a great undertaking in Pokémon history!"},
    read = function()
        if state.chenParcel == "carrying" then return "ACTIVE" end
        if state.chenParcel == "delivered" then return "REWARDED" end
    end,
    write = function(phase) state.chenParcel = phase == "ACTIVE" and "carrying" or "delivered" end,
}

-- Return both counters to the native shop after the delivery.
for id = 5, 6 do
    actors.onTalk(Q.map(439):npc(id), function()
        Q.say("Clerk: Okay! Say hi to Prof. Oak for me!")
    end, function() return state.chenParcel == "carrying" end)
end

-- Old saves only recorded "carrying". Repair the bag once the field is ready.
Q.onReady(function()
    publishHandover()
    if state.chenParcel == "delivered" then unlockWirelessClub() end
    if state.chenParcel == "carrying" and not player:hasItem(items.parcel) and not player:receiveItem(items.parcel) then
        state.chenParcel = nil
        Q.run("full", function() Q.say("Your Bag is full! Return to the Viridian City Pokémon Center for Oak's Parcel.") end)
    end
end)

-- The quest owns the conversation until the handover is complete.
local caught, Challenge = require("kanto_caught"), require("oak_challenge")
-- One appraisal for each ten-species bracket, including 150 and 151.
local ratings = {
    "Start by looking in the tall grass on Route 1.",
    "You're on the right track! My aide on Route 2 has Flash for you.",
    "Try catching some different species. Have you checked the caves?",
    "Good work! Ask my aide on Route 11 about the Dowsing MCHN.",
    "Looking good! Visit my aide on Route 15 when you reach 50.",
    "Fifty species already! Be sure to collect the Exp. Share from my aide on Route 15.",
    "Your collection keeps getting better!",
    "Very good! Try fishing for Pokémon in the sea.",
    "Wonderful! Do you collect other things, too?",
    "I'm impressed! That must have taken a lot of work.",
    "A hundred species already! I can't believe how good you are!",
    "You've even found evolved forms of Pokémon! Super!",
    "Excellent! Try trading with friends to get some more.",
    "Outstanding! You've become a real pro at this!",
    "What can I teach you now? You're the authority on Pokémon!",
    "You've completed my dream! What a magnificent Pokédex!",
}
actors.onTalk(oak, function()
    if Challenge.talk(oak) then return end
    local count = caught()
    if not count then return Q.say("Oak: Let me check your Pokédex again in a moment.") end
    if count < 2 and not state.oakBalls then
        if state.beatRoute22Early and not player:hasItem(4) then
            if not G.GetInventory():Add(4, 5) then
                return Q.say("Oak: Make room in your Bag for five Poké Balls, then come back.")
            end
            state.oakBalls = true
            Q.say("Oak: You beat " .. names.rival() .. " with just one Pokémon? Here, catch a few more!")
            return Q.say("You received five Poké Balls from Oak!")
        end
        return Q.say("Oak: Come back and show me your Pokédex when you've caught some Pokémon!")
    end
    Q.say("Oak: Let's see how your Pokédex is coming along. You've caught " .. count .. " different species in Kanto!")
    Q.say("Oak: " .. ratings[1 + count // 10])
    -- The lab can extend the native Pokédex. Kanto rewards still count
    -- only local species, even if an older save already has this upgrade.
    if not state.leagueChampion or G.NationalDex() ~= 0 then return end
    if count < 60 then
        return Q.say("Oak: Bring me records of 60 different species from Kanto and I can expand your Pokédex.")
    end
    if state.seviiTrip ~= 3 then
        return Q.say("Oak: Finish your trip to One Island with Bill first. Look for him at the Cinnabar Pokémon Center.")
    end
    if Q.ask("Oak: Ready to add pages for Pokémon from other regions?") ~= 1 then
        return Q.say("Oak: Come back when you're ready. Your records are safe.")
    end
    if G.NationalDexSet() ~= 0 then return Q.say("Oak: The update failed. Let's try again later.") end
    Q.reward("pokedex", "National Pokédex", "New regions", items.keyItemJingle)
    Q.say("Oak: There! You can keep your Kanto records and study species from farther afield.")
end, function() return state.chenParcel == "delivered" end)
