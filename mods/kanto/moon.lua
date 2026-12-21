local rocket = require("rocket")
local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local fight, items = require("pewter_npcs"), require("items")
local ROAD, WEST, CENTER, EAST, GROUND, DEEP = 451, 452, 453, 454, 455, 457

-- Les plans de plein air partagent les coordonnées de la matrice.
local origins = {[ROAD] = {64, 32}, [WEST] = {128, 0}, [EAST] = {64, 64}}
local function place(zone, id, sprite, x, z, dir, talk, when)
    local offset = origins[zone]
    if offset then x, z = x + offset[1], z + offset[2] end
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z,
        dir = dir, talk = talk, when = when}
    return x, z
end

-- Le nombre de Pokémon vient de la ligne native. Seule l'équipe du duel en
-- cours est remplacée. Les victoires sont attachées aux PNJ, jamais à la ligne.
local boy, lass, hiker, scientist = {11, 2}, {15, 3}, {64, 74}, {73, 52}
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
local function trainer(zone, key, kind, name, x, z, dir, range, party, before, defeat, after)
    local map = Q.map(zone)
    local function challenge(actor)
        if state[key] then Q.say(after) return end
        local pos = actor:Inspect()
        if not pos then return end
        Q.say(before)
        if fight(map:npc(pos.object), name, kind[2], party) then
            state[key] = true
            Q.say(defeat)
        end
    end
    local tx, tz = place(zone, key, kind[1], x, z, dir, challenge)
    local dx, dz = vectors[dir][1], vectors[dir][2]
    -- Les portées s'arrêtent aux parois et aux rebords du plan local.
    map:onStep(function(e)
        if state[key] or Q.active() then return end
        local distance = (e.x - tx) * dx + (e.z - tz) * dz
        if distance < 1 or distance > range or tx + dx * distance ~= e.x or tz + dz * distance ~= e.z then return end
        local actor = G.GetNPC(key)
        if actor then Q.run(key, function() challenge(actor) end) end
    end)
end

local function pickup(zone, key, x, z, item, name)
    place(zone, key, 110, x, z, 1, function(actor)
        if not Q.player:receiveItem(item) then Q.say("Your Bag is full.") return end
        state[key] = true
        actor:Despawn()
        Q.say(G.GetPlayer().name .. " found " .. name .. "!")
    end, function() return not state[key] end)
end

local function caterpie(level) return {10, level, 19, 33, 81} end
local function weedle(level) return {13, level, 19, 40, 81} end
local function rattata(level) return {19, level, 50, 33, 39, 98} end
local function zubat(level) return {41, level, 39, 141, 48, 44} end
local function ekans(level) return {23, level, 22, 35, 43, 40} end

trainer(ROAD, "moonRoute3_1", boy, "Colton", 22, 10, 3, 2,
    {caterpie(10), weedle(10), caterpie(10)},
    "Can your team get through all this silk?", "You tore through it!", "I caught these three back in the forest.")
trainer(ROAD, "moonRoute3_2", boy, "Ben", 27, 8, 1, 2,
    {rattata(11), ekans(11)},
    "Shorts are the best for running up this trail!", "I ran out of steam.", "Watch out for Ekans in the grass.")
trainer(ROAD, "moonRoute3_3", lass, "Janice", 27, 13, 2, 2,
    {{16, 9, 51, 33, 28, 16}, {16, 9, 51, 33, 28, 16}},
    "Were you looking at my Pidgey?", "They both need a rest.", "I can tell them apart by their feathers.")
trainer(ROAD, "moonRoute3_4", boy, "Greg", 35, 9, 1, 1,
    {weedle(9), {14, 9, 61, 106}, caterpie(9), {11, 9, 61, 106}},
    "My bugs are about to change. Want to see?", "Maybe tomorrow!", "Kakuna and Metapod are almost ready.")
trainer(ROAD, "moonRoute3_5", lass, "Sally", 40, 8, 2, 4,
    {rattata(10), {32, 10, 38, 43, 64, 116}},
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
    Q.say("Some people in black went into the cave with shovels. What are they digging for?")
end)

place(CENTER, "moonSalesman", 77, 4, 16, 3, function()
    if state.boughtMagikarp then Q.say("A deal's a deal. No refunds!") return end
    if Q.ask("A Lv. 5 Magikarp for just 500! Interested?") ~= 1 then
        Q.say("I'll be here if you change your mind.")
        return
    end
    local buyer = G.GetPlayer()
    if buyer.money < 500 then Q.say("You'll need 500 to buy it.") return end
    local destination = G.GivePokemon(129, 5)
    if not destination then Q.say("Make room in your party or PC first.") return end
    state.boughtMagikarp = true
    buyer.money = buyer.money - 500
    Q.say(destination == "box" and "Your new Magikarp was sent to the PC!" or "Magikarp joined your team!")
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
    {zubat(12), ekans(12)},
    "This tunnel belongs to Team Rocket!", "Who sent you?", "Someone beat us to the dig.")
trainer(DEEP, "moonRocket4", rocket.female, "Grunt", 45, 33, 2, 4,
    {{20, 16, 50, 98, 39, 158}},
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
        if fight(Q.map(DEEP):npc(info.object), "Miguel", scientist[2],
            {{88, 12, 1, 1, 139, 50}, {100, 12, 43, 33, 103}, {109, 12, 26, 33, 123}}) then
            state.beatMoonScientist = true
            Q.say("All right, we'll split the find. Choose one fossil!")
        end
    end
end
place(DEEP, "moonScientist", scientist[1], 21, 21, 3, scientistBattle)
Q.map(DEEP):onStep(function(e)
    if state.beatMoonScientist or state.moonFossil or Q.active() then return end
    if (e.x == 22 and e.z == 21) or ((e.x == 21 or e.x == 22) and e.z == 20) then
        local actor = G.GetNPC("moonScientist")
        if actor then Q.run("moonScientist", function() scientistBattle(actor) end) end
    end
end)

local function takeOtherFossil(choseDome)
    local actor, M = G.GetNPC("moonScientist"), G.Move
    if actor then
        local steps = choseDome and {M.right(1), M.up(1)} or {M.up(1)}
        if actor:Play(M.sequence(steps)) then
            for _ = 1, 90 do
                local info = actor:Inspect()
                if not info or info.state ~= "playing" then break end
                G.HoldDirections()
                coroutine.yield()
            end
        end
    end
    Q.say("I'll keep the other one for my collection.")
    local other = G.GetNPC(choseDome and "moonHelix" or "moonDome")
    if other then other:Despawn() end
end

local function fossil(id, sprite, x, item, name)
    place(DEEP, id, sprite, x, 19, 1, function(actor)
        if not state.beatMoonScientist then
            local owner = G.GetNPC("moonScientist")
            if owner then scientistBattle(owner) end
            return
        end
        if Q.ask("Take the " .. name .. " Fossil?") ~= 1 then return end
        if not Q.player:receiveItem(item) then Q.say("Make room in your Bag first.") return end
        state.moonFossil = name
        actor:Despawn()
        Q.say(G.GetPlayer().name .. " obtained the " .. name .. " Fossil!")
        takeOtherFossil(name == "Dome")
    end, function() return not state.moonFossil end)
end
fossil("moonDome", 143, 21, items.domeFossil, "Dome")
fossil("moonHelix", 144, 22, items.helixFossil, "Helix")

Q.map(EAST):onInteract(70, 80, function() Q.say("Route 4 — Mt. Moon to Cerulean City") end)
trainer(EAST, "moonRoute4", lass, "Crissy", 40, 12, 3, 1,
    {{46, 31, 27, 10, 78, 141}, {46, 31, 27, 10, 78, 141}, {47, 31, 27, 10, 78, 147}},
    "You climbed back up here? Let's see how strong you are!", "Even my mushrooms wilted.", "Paras grows mushrooms on its back.")
pickup(EAST, "moonWhirlwind", 30, 14, items.tm04, "TM04 Whirlwind")
