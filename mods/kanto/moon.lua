local Economy = require("mods.shop-kit.economy")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("partner_reward")
local Trainer = require("trainer")
local rocket = require("rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local items = require("items")
local ROAD, WEST, CENTER, EAST, GROUND, DEEP = 451, 452, 453, 454, 455, 457

-- Outdoor maps share matrix coordinates.
local origins = {[ROAD] = {64, 32}, [WEST] = {128, 0}, [EAST] = {64, 64}}
local function world(zone, x, z)
    local offset = origins[zone]
    if offset then x, z = x + offset[1], z + offset[2] end
    return x, z
end
local function place(zone, id, sprite, x, z, dir, talk, when)
    x, z = world(zone, x, z)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z,
        dir = dir, talk = talk, when = when}
end

-- The native row sets the party size. Only the current battle changes teams.
-- Each NPC tracks victories independently of the row.
local boy, lass, hiker, scientist = {11, 2}, {15, 3}, {64, 74}, {73, 52}
local function trainer(zone, key, kind, name, x, z, dir, range, party, before, defeat, after)
    x, z = world(zone, x, z)
    Trainer.place {zone = zone, id = key,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after, defeat = defeat}
end

local groundItem = require("pickup")
local function pickup(zone, key, x, z, item, name)
    x, z = world(zone, x, z)
    groundItem(zone, key, x, z, item, name, {named = true})
end

local function caterpie(level) return {10, level, 19, 33, 81} end
local function weedle(level) return {13, level, 19, 40, 81} end
local function rattata(level) return {19, level, 50, 33, 39, 98} end
local function zubat(level) return {41, level, 39, 141, 48, 44} end
local function ekans(level) return {23, level, 22, 35, 43, 40} end

trainer(ROAD, "moonRoute3_1", boy, "Colton", 22, 10, 3, 3,
    {caterpie(10), weedle(10), caterpie(10)},
    "Can your team get through all this silk?", "You tore through it!", "I caught these three back in the forest.")
trainer(ROAD, "moonRoute3_2", boy, "Ben", 27, 8, 1, 2,
    {rattata(11), ekans(11)},
    "Shorts are the best for running up this trail!", "I ran out of steam.", "Watch out for Ekans in the grass.")
trainer(ROAD, "moonRoute3_3", lass, "Janice", 27, 13, 2, 3,
    {{16, 9, 51, 33, 28, 16}, {16, 9, 51, 33, 28, 16}},
    "Were you looking at my Pidgey?", "They both need a rest.", "I can tell them apart by their feathers.")
trainer(ROAD, "moonRoute3_4", boy, "Greg", 35, 9, 2, 3,
    {weedle(9), {14, 9, 61, 106}, caterpie(9), {11, 9, 61, 106}},
    "My bugs are about to change. Want to see?", "Maybe tomorrow!", "Kakuna and Metapod are almost ready.")
trainer(ROAD, "moonRoute3_5", lass, "Sally", 40, 8, 2, 4,
    {{19,10,50,33,39,98}, {29,10,38,45,10,39}},
    "It's a long way to the mountain. How about a battle?", "That was quick!", "The Pokémon Center is just before the cave.")
trainer(ROAD, "moonRoute3_6", boy, "Calvin", 37, 14, 2, 3,
    {{21, 14, 51, 64, 45, 31}},
    "One Spearow is all I need!", "Just one wasn't enough.", "I'll work on my Spearow's speed.")
trainer(ROAD, "moonRoute3_7", boy, "James", 42, 10, 3, 2,
    {caterpie(11), {11, 11, 61, 106}},
    "I train my bugs on this hill.", "That was a steep climb!", "Butterfree can learn moves that put you to sleep.")
trainer(ROAD, "moonRoute3_8", lass, "Robin", 50, 15, 0, 2,
    {{39, 14, 56, 47, 1, 50}},
    "My Jigglypuff has a song for you!", "You stayed awake!", "Jigglypuff lives in the grass nearby.")
place(ROAD, "moonHiker", 48, 78, 16, 2, function()
    Q.say("I just made it down Mt. Moon. Pack some Potions before you head up!")
end)
Q.map(ROAD):onInteract(144, 47, function() Q.say("Route 3 — Pewter City to Mt. Moon") end)
Q.map(WEST):onInteract(150, 23, function() Q.say("Mt. Moon — Tunnel to Cerulean City") end)
place(WEST, "moonWalker", 15, 13, 24, 3, function()
    Q.say("I tripped over a Geodude! While I was picking myself up, a crowd in black coats hurried into the cave with shovels.")
end)

place(CENTER, "moonSalesman", 77, 4, 16, 3, function()
    if state.boughtMagikarp then Q.say("A deal's a deal. No refunds!") return end
    if Q.ask("A Lv. 5 Magikarp for just 500! Interested?") ~= 1 then
        Q.say("I'll be here if you change your mind.")
        return
    end
    local destination, why = Economy.transaction(Economy.money, 500, function()
        return G.GivePokemon(129, 5)
    end)
    if why == "funds" then Q.say("You'll need 500 to buy it.") return end
    if not destination then Q.say("Make room in your party or PC first.") return end
    state.boughtMagikarp = true
    partnerReward(129, "Magikarp", 5)
    if destination == "box" then return Q.say("Your new Magikarp was sent to the PC!") end
    Q.say("Magikarp joined your team!")
    if Q.ask("Would you like to give Magikarp a nickname?") ~= 1 then return end
    local mon = G.GetPartyMember(G.PartyCount())
    local name = Q.textInput("Nickname for Magikarp?", 10)
    if not name or not name:find("%S") then return end
    if not mon or mon.species ~= 129 or not mon:Rename(name) then
        return Q.say("That nickname didn't stick. The Name Rater in Lavender can help.")
    end
    Q.say("Take good care of " .. name .. "!")
end)

trainer(GROUND, "moonGround1", hiker, "Marcos", 15, 22, 1, 2,
    {{74, 10, 69, 33, 111}, {74, 10, 69, 33, 111}, {95, 10, 69, 33, 103}},
    "You're deep in my mountain now!", "You rock!", "That ladder leads to the lower tunnels.")
trainer(GROUND, "moonGround2", boy, "Josh", 19, 30, 3, 3,
    {rattata(10), rattata(10), zubat(10)},
    "I came here to catch a Zubat!", "Mine needs more training.", "I can hear them even when I can't see them.")
trainer(GROUND, "moonGround3", lass, "Miriam", 41, 16, 1, 3,
    {{43, 11, 34, 71, 230}, {69, 11, 34, 22, 74, 35}},
    "Does a plant need sunlight to win?", "I think it does!", "The way out is on the other side of the mountain.")
trainer(GROUND, "moonGround4", scientist, "Jovan", 38, 47, 0, 3,
    {{81, 11, 42, 33, 48, 84}, {100, 11, 43, 33, 103}},
    "Careful! My equipment carries a charge.", "Short circuit!", "My magnets keep picking up bits of rock.")
trainer(GROUND, "moonGround5", lass, "Iris", 28, 38, 1, 2,
    {{35, 14, 56, 1, 45, 47}},
    "I found a Clefairy in this cave!", "My little star!", "I've heard a Moon Stone makes Clefairy evolve.")
trainer(GROUND, "moonGround6", boy, "Kent", 15, 38, 1, 3,
    {weedle(11), {14, 11, 61, 106}},
    "Looking for bugs down here too?", "No luck today.", "Paras likes dark places like this.")
trainer(GROUND, "moonGround7", boy, "Robby", 44, 42, 3, 2,
    {caterpie(10), {11, 10, 61, 106}, caterpie(10)},
    "I'll show you my best catch!", "Back to the forest for me.", "Metapod can take a lot of hits.")
pickup(GROUND, "moonPotion1", 10, 34, items.potion, "a Potion")
pickup(GROUND, "moonPotion2", 34, 40, items.potion, "a Potion")
pickup(GROUND, "moonStone", 11, 19, 81, "a Moon Stone")
pickup(GROUND, "moonCandy", 50, 47, 50, "a Rare Candy")
pickup(GROUND, "moonRope", 52, 33, 78, "an Escape Rope")
pickup(GROUND, "moonWaterGun", 19, 47, items.tm12, "TM12 Water Gun")

trainer(DEEP, "moonRocket1", rocket.male, "Grunt", 20, 31, 1, 4,
    {rattata(13), zubat(13)},
    "You're trespassing on a Team Rocket dig!", "You got past me!", "We're here for the fossils.")
trainer(DEEP, "moonRocket2", rocket.female, "Grunt", 26, 39, 1, 4,
    {{27, 11, 8, 10, 111, 28}, rattata(11), zubat(11)},
    "Hand over whatever you found!", "Keep it!", "A fossil could make us rich.")
trainer(DEEP, "moonRocket3", rocket.male, "Grunt", 43, 24, 0, 4,
    {{41,11,39,141,310,48}, {23,11,22,35,43,40}},
    "This tunnel belongs to Team Rocket!", "Who sent you?", "Someone beat us to the dig.")
trainer(DEEP, "moonRocket4", rocket.female, "Grunt", 45, 33, 2, 4,
    {{19,13,50,33,39,98,158}, {27,13,8,10,111,28}},
    "Turn back. You saw nothing!", "I won't forget this!", "Team Rocket has bigger plans.")
pickup(DEEP, "moonHpUp", 38, 38, 45, "an HP Up")
pickup(DEEP, "moonMegaPunch", 43, 17, items.tm01, "TM01 Mega Punch")

local function scientistBattle(actor)
    if state.moonFossil then
        Q.say("The lab on Cinnabar Island studies fossils. Take yours there!")
    elseif state.beatMoonScientist then
        Q.say("You pick one fossil. I'll take the other.")
    else
        local info = actor:Inspect()
        if not info then return end
        Q.say("Stop! I dug up those fossils. They're both mine!")
        if Trainer.fight(Q.map(DEEP):npc(info.object), "Miguel", scientist[2],
            {{88, 12, 1, 1, 139, 50}, {100, 12, 43, 33, 103}, {109, 12, 26, 33, 123}}, {id = "moonScientist"}) then
            state.beatMoonScientist = true
            Q.say("All right, we'll split the find. Choose one fossil!")
        end
    end
end
place(DEEP, "moonScientist", scientist[1], 21, 21, 3, scientistBattle)
Q.map(DEEP):onStep(function(e)
    if state.beatMoonScientist or state.moonFossil or Q.active() then return end
    if (e.x == 22 and e.z == 21) or ((e.x == 21 or e.x == 22) and e.z == 20) then
        local actor = Patrol.GetNPC("moonScientist")
        if actor then Q.run("moonScientist", function() scientistBattle(actor) end) end
    end
end)

local function takeOtherFossil(choseDome)
    local actor, M = Patrol.GetNPC("moonScientist"), Patrol.Move
    if actor then
        local steps = choseDome and {M.right(1), M.up(1)} or {M.up(1)}
        Q.walk(actor, steps, 90)
    end
    Q.say("I'll keep the other one for my collection.")
    local other = Patrol.GetNPC(choseDome and "moonHelix" or "moonDome")
    if other then other:Despawn() end
end

local function fossil(id, sprite, x, item, name)
    place(DEEP, id, sprite, x, 19, 1, function(actor)
        if not state.beatMoonScientist then
            local owner = Patrol.GetNPC("moonScientist")
            if owner then scientistBattle(owner) end
            return
        end
        if Q.ask("Take the " .. name .. " Fossil?") ~= 1 then return end
        if not Q.player:receiveItem(item) then Q.say("Make room in your Bag first.") return end
        state.moonFossil = name
        actor:Despawn()
        Q.say(G.GetPlayer().name .. " obtained the " .. name .. " Fossil!")
        Q.reward(item, name .. " Fossil", "Mt. Moon", items.keyItemJingle)
        takeOtherFossil(name == "Dome")
    end, function() return not state.moonFossil end)
end
fossil("moonDome", 143, 21, items.domeFossil, "Dome")
fossil("moonHelix", 144, 22, items.helixFossil, "Helix")

Q.map(EAST):onInteract(70, 80, function() Q.say("Route 4 — Mt. Moon to Cerulean City") end)
trainer(EAST, "moonRoute4", lass, "Crissy", 40, 12, 2, 3,
    {{46, 31, 27, 10, 78, 141}, {46, 31, 27, 10, 78, 141}, {47, 31, 27, 10, 78, 147}},
    "You climbed back up here? Let's see how strong you are!", "Even my mushrooms wilted.", "Paras grows mushrooms on its back.")
pickup(EAST, "moonWhirlwind", 30, 14, items.tm04, "TM04 Whirlwind")

-- The two rivals west of Cerulean teach one move each, as on FireRed's Route 4.
local specialists = require("move_specialists")
actors.place {zone=454, id="route4-punch", sprite=46, x=76, z=79, dir=1,
    talk=specialists.tutor("taughtMegaPunch", 5, "Mega Punch",
        "A punch packed with power! Don't let that kicker tell you otherwise.", specialists.machine(5))}
-- FireRed tutor learnset for Kanto species. Black has no Mega Kick machine.
local kick = {}
for _, species in ipairs({4,5,6,7,8,9,25,26,31,34,35,36,39,40,54,55,56,57,61,62,63,64,65,66,67,68,
    76,80,94,96,97,104,105,106,107,108,112,113,115,122,124,125,126,141,143,150,151}) do
    kick[species] = true
end
actors.place {zone=454, id="route4-kick", sprite=46, x=80, z=80, dir=1,
    talk=specialists.tutor("taughtMegaKick", 25, "Mega Kick",
        "Now that's a kick! Who needs a punch when you've got legs like these?",
        function(mon) return kick[mon.species] end)}
