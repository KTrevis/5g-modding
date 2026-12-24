local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local items = require("items")
local moves = require("field_moves")

-- Zone and origin of each outdoor plan in the Kanto matrix.
local routes = {
    [12] = {524,256,192}, [13] = {527,192,320},
    [14] = {530,192,352}, [15] = {533,128,352},
}
local fisher, camper, rocker = {63,29}, {11,2}, {56,30}
local keeper, girl, beauty, biker = {30,50}, {31,49}, {84,65}, {62,72}

local function trainer(route, index, kind, name, x, z, dir, range, party, before, after)
    local origin = routes[route]
    x, z = x + origin[2], z + origin[3]
    Trainer.place {zone = origin[1], id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

-- Species, ability, three moves. Keep the original route parties and levels.
local sets = {
    [1]={65,22,73,77}, [2]={65,75,73,79}, [16]={51,16,98,28}, [17]={51,17,98,28},
    [19]={50,98,44,39}, [21]={51,64,31,43}, [22]={51,31,119,43}, [25]={9,84,86,98},
    [26]={9,85,98,86}, [32]={38,24,64,40}, [33]={38,24,31,40}, [35]={56,3,47,107},
    [40]={56,3,47,111}, [43]={34,72,77,78}, [44]={34,72,78,79}, [52]={53,6,44,103},
    [60]={11,55,95,3}, [69]={34,22,35,79}, [72]={29,51,48,35}, [83]={51,64,210,14}, [84]={50,64,31,45},
    [85]={50,64,31,161}, [88]={1,124,1,50}, [89]={1,124,50,107}, [90]={75,55,48,110},
    [100]={43,49,33,103}, [101]={43,84,49,103}, [109]={26,123,33,108}, [110]={26,124,108,33},
    [114]={34,72,20,78}, [116]={33,55,108,43}, [118]={33,64,48,30}, [129]={33,150,33},
}
local function team(level, ...)
    local party = {}
    for _, species in ipairs({...}) do
        local set = sets[species]
        party[#party + 1] = {species,level,set[1],set[2],set[3],set[4]}
    end
    return party
end

trainer(12,1,fisher,"Ned", 15,25, 2,4, team(22,118,60,118),
    "Watch the float! A tiny tug can mean a big catch.", "Three bites in one morning. I got lucky.")
trainer(12,2,fisher,"Hank", 6,39, 0,4, team(24,72,118),
    "My line snagged on something soft. Want to see?", "Those tentacles nearly tied my rod in knots.")
trainer(12,3,camper,"Glen", 15,97, 2,3, team(29,32,33),
    "Mind the spikes when you walk past my tent!", "The little one chewed through my sleeping bag.")
trainer(12,4,rocker,"Lars", 13,87, 2,5, team(29,100,101),
    "Can you hear my amp from the other pier?", "One spark and the whole thing went quiet.")
trainer(12,5,fisher,"Neil", 15,43, 1,3, team(27,118),
    "One cast. One catch. One battle?", "A single fish kept me busy all day!")
trainer(12,6,fisher,"Finn", 7,48, 3,4, team(21,60,90,118,116),
    "I try a different bait on each hook.", "Horsea went for the bit of red ribbon.")
trainer(12,7,fisher,"Chip", 13,105, 3,4, team(24,129,129),
    "Two fish jumped right into my bucket!", "Think they'll ever learn to do that on cue?")

trainer(13,1,keeper,"Perry", 76,14, 3,5, team(29,16,17),
    "Watch my birds skim the water!", "Their wings barely touched the waves.")
trainer(13,2,girl,"Maya", 71,15, 3,3, team(24,16,52,19,25,52),
    "Everyone picked a different way through the fences.", "Counting tails is easier than counting heads!")
trainer(13,3,girl,"Gail", 40,10, 2,4, team(30,60,60),
    "I can tell my twins apart. Can you?", "The sleepy one always yawns first.")
trainer(13,4,girl,"Jo", 39,12, 2,3, team(27,16,52,16,17),
    "My cat thinks it belongs in a flock!", "It waits for the others to land before it eats.")
trainer(13,5,girl,"Lena", 88,9, 1,5, team(28,118,60,116),
    "I brought a little bit of the sea with me.", "The tide is coming in. I should head home.")
trainer(13,6,keeper,"Reed", 9,8, 3,5, team(25,21,16,16,21,21),
    "A whistle brings the whole flock back to me.", "It took weeks to teach them that tune.")
trainer(13,7,beauty,"Vera", 46,12, 3,4, team(27,19,25,19),
    "Keep an eye on the tail in the middle!", "The zigzag gives it away.")
trainer(13,8,beauty,"Faye", 54,12, 3,4, team(29,35,52),
    "One likes moonlight. The other likes shiny coins.", "We go looking for treasure after dark.")
trainer(13,9,biker,"Bert", 9,10, 3,4, team(28,109,109,109),
    "You followed that trail of smoke?", "I promise my bike runs clean!")
trainer(13,10,keeper,"Ari", 9,16, 3,5, team(26,16,17,21,22),
    "Two pairs of wings against two more. Pick a side!", "They race each other all the way to Fuchsia.")

trainer(14,1,keeper,"Sol", 11,3, 1,4, team(28,16,84,17),
    "The early bird gets the first battle!", "We've been up since dawn.")
trainer(14,2,keeper,"Ed", 18,5, 1,4, team(26,16,21,16,22),
    "Do you hear four different calls?", "Two voices sound almost the same.")
trainer(14,3,keeper,"Cal", 12,8, 1,4, team(29,17,22),
    "Which beak looks sharper?", "A strong wing matters just as much.")
trainer(14,4,keeper,"Ray", 16,14, 0,4, team(28,21,84,22),
    "Try running into a headwind!", "Doduo runs faster than I can pedal.")
trainer(14,5,keeper,"Lee", 21,16, 2,5, team(33,83),
    "That stalk is a sword in the right wings!", "We look for a fresh stalk every spring.")
trainer(14,6,keeper,"Ben", 6,24, 0,4, team(29,21,22),
    "This bend is perfect for a diving turn.", "The wind changes just above the fence.")
trainer(14,7,biker,"Mac", 9,18, 1,4, team(26,109,109,88,109),
    "You're on our practice track!", "We ride single file around that bend.")
trainer(14,8,biker,"Dale", 10,13, 3,3, team(28,88,88,109),
    "My tires keep sticking together!", "I should keep Grimer out of the garage.")
trainer(14,9,biker,"Rick", 19,19, 2,5, team(29,109,89),
    "Bet you can't get past my road crew!", "All clear. Take the road west for Fuchsia.")
trainer(14,10,biker,"Hugh", 11,15, 3,2, team(29,109,88),
    "A little dirt never hurt a bike.", "Maybe a little less next time.")

trainer(15,1,girl,"Nora", 43,19, 1,3, team(28,44,43,43),
    "I picked a shady spot for my garden.", "Their leaves perk up at sunset.")
trainer(15,2,girl,"Amy", 58,20, 2,4, team(29,25,26),
    "My partners can light the road at night.", "They like to flash their cheeks in time.")
trainer(15,3,keeper,"Will", 31,22, 0,3, team(26,17,83,84,16),
    "Four birds and five heads. Want to count?", "One always looks the other way.")
trainer(15,4,keeper,"Jay", 35,22, 0,3, team(28,85,84,84),
    "My runners are ready. Are you?", "Three heads make for a noisy finish.")
trainer(15,5,beauty,"Ivy", 53,22, 0,3, team(29,17,40),
    "Feel how soft their feathers and fur are!", "We spend hours brushing out the dust.")
trainer(15,6,beauty,"Rose", 41,18, 3,4, team(29,1,2),
    "See that big bud? It's nearly ready.", "I wonder what color the flower will be.")
trainer(15,7,biker,"Dan", 50,19, 1,3, team(25,109,109,110,109,88),
    "You made it through the haze!", "I should give the others a head start.")
trainer(15,8,biker,"Phil", 46,22, 0,3, team(28,109,88,110),
    "Think you can handle the last hill?", "The rest is downhill to the gate.")
trainer(15,9,girl,"Beth", 37,13, 3,4, team(33,35),
    "It's so quiet up here. We can practice our song.", "Clefairy needs a little more practice.")
trainer(15,10,girl,"Tess", 20,22, 0,3, team(29,69,43,114),
    "Watch your ankles in the tall grass!", "The vines curl around anything that moves.")

actors.place {zone = 714, id = "bridge-watch", sprite = 72, x = 6, z = 8, dir = 3,
    talk = function() Q.say("Take the stairs for a view of the tower and the fishing piers.") end}
local function fuchsiaWatch()
    Q.say("Filling out your Pokédex? Professor Oak sent someone to the room upstairs.")
end
actors.onTalk(Q.map(716):npc(0), fuchsiaWatch)
Q.map(716):onInteract(7, 5, fuchsiaWatch)
local observe = require("lookout")
local function binoculars(zone, x, z, scene, text)
    Q.map(zone):onInteract(x, z, function() observe(scene, text) end)
end
binoculars(715, 5,4, "fish", "A huge bite on Silence Bridge!")
binoculars(715, 9,4, "tower", "Pokémon Tower in Lavender Town.")
binoculars(717, 5,3, "bird", "A blue bird trails ice crystals!")
binoculars(717, 9,3, "island", "An island in the southern sea.")
local function view(zone, x, z, text)
    Q.map(zone):onInteract(x, z, function() Q.say(text) end)
end
view(524, 271,199, "Route 12 - Lavender Town to the north. Follow the piers south for Fuchsia City.")
view(524, 269,255, "Silence Bridge - Please keep quiet. Anglers at work!")
view(527, 259,335, "Route 13 - North to Silence Bridge. Follow the fences west to Route 14.")
view(527, 211,335, "Trainer Tips - Check the ground just to the left of this post.")
view(527, 255,329, "Trainer Tips - A winding path can hide more than one shortcut. Try the north side.")
view(527, 239,337, "Route 14 leads south, then west to Fuchsia City.")
view(533, 165,371, "Route 15 - Fuchsia City is just beyond the west gate.")

local function give(flag, item, name, subtitle)
    if not Q.player:receiveItem(item) then
        Q.say("Your Bag is full. Come back when you have room.")
        return false
    end
    state[flag] = true
    Q.say("You received the " .. name .. "!")
    Q.reward(item, name, subtitle, items.keyItemJingle)
    return true
end
actors.place {zone = 715, id = "bridge-swift", sprite = 31, x = 5, z = 7, dir = 1, talk = function()
    if not state.gotTM39 then
        Q.say("I come here to look at the tower. My Pokémon rests there now. Would you keep its favorite move alive?")
        if not give("gotTM39", items.tm39, "TM39", "Swift") then return end
    end
    Q.say("Swift sends out a shower of stars. They find their way even if your opponent is hard to hit.")
end}
-- Each Magikarp keeps its length when it levels up or changes owners.
-- The field API exposes personality, not individual values.
local function measure()
    local record = state.magikarpRecord or 0
    local prompt = record == 0 and "I keep a fishing log." or "My record is " .. record .. " mm."
    if Q.ask(prompt .. " Shall we measure a Magikarp for a chance at a Net Ball?") ~= 1 then return end
    local fish, why = Q.choosePokemon("Which Magikarp?", function(mon)
        if mon.isEgg == 0 and mon.species == 129 then return mon:Name() .. " Lv. " .. mon.level end
    end)
    if why == "empty" then return Q.say("Bring a Magikarp in your party and we'll get out the tape!") end
    if not fish then return end
    local size = 600 + ((fish.personality ~ (fish.personality >> 16)) % 601)
    Q.say("From its nose to the tip of its tail... " .. size .. " mm!")
    if size == record then return Q.say("An exact tie! Can you reel in a longer one?") end
    if size < record then return Q.say("Just " .. (record - size) .. " mm short. Keep fishing!") end
    if not Q.player:receiveItem(6) then return Q.say("Your Bag is full. Bring that fish back when you've made room!") end
    state.magikarpRecord = size
    Q.say("A new record! Here's a Net Ball to help you catch the next one.")
    Q.reward(6, "Net Ball", "Fishing record")
end

actors.place {zone = 525, id = "bridge-angler", sprite = 63, x = 4, z = 6, dir = 1, talk = function()
    if not state.gotSuperRod and not Q.player:hasItem(items.superRod) then
        if Q.ask("My brothers and I fish all over Kanto. Do you like fishing too?") ~= 1 then
            Q.say("You can still enjoy the view from the pier.")
            return
        end
        Q.say("Try my spare rod. It can handle the strongest fish in these waters.")
        if not give("gotSuperRod", items.superRod, "Super Rod", "Route 12") then return end
        return Q.say("Face the water to cast. Bring me a big Magikarp and I'll measure it!")
    end
    measure()
end}
actors.place {zone = 717, id = "bridge-aide", sprite = 73, x = 4, z = 6, dir = 1, talk = function()
    if not state.gotExpShare then
        if Q.ask("I'm Professor Oak's aide. Have you caught 50 different Kanto species? May I check your Pokédex?") ~= 1 then return end
        local count = 0
        for species = 1, 151 do
            local caught = G.DexCaught(species)
            if caught ~= 0 and caught ~= 1 then Q.say("I can't read the records right now. Please try again.") return end
            count = count + caught
        end
        if count < 50 then
            Q.say("You've caught " .. count .. " species. Only " .. (50 - count) .. " more to go!")
            return
        end
        Q.say(count .. " different species! Professor Oak asked me to give you this for your research.")
        if not give("gotExpShare", items.expShare, "Exp. Share", "Route 15") then return end
    end
    Q.say("Let a Pokémon hold it. It'll earn experience even when it stays out of battle.")
end}

local groundItem = require("pickup")
local function treasure(zone, x, z, flag, item, name, hidden)
    groundItem(zone, flag, x, z, item, name, {
        hidden = hidden, location = hidden and "Hidden item" or "Kanto",
    })
end
treasure(524, 272,223, "gotTM16", items.tm16, "TM16 Pay Day")
treasure(524, 262,286, "route12Iron", 47, "an Iron")
treasure(533, 141,368, "gotTM20", items.tm20, "TM20 Rage")
treasure(524, 258,255, "route12Potion", 25, "a Hyper Potion", true)
treasure(527, 210,335, "route13Calcium", 49, "a Calcium", true)
treasure(527, 201,337, "route13PPUp", 51, "a PP Up", true)

local function tree(zone, flag, x, z)
    actors.place {zone = zone, id = flag, sprite = moves.cutTreeSprite, x = x, z = z, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if moves.cut("Use Cut on this tree?") and actor:Despawn() then state[flag] = true end
        end}
end
tree(524, "cutRoute12Iron", 264,286)
tree(524, "cutRoute12Grass", 267,297)
-- Two approaches to the narrow corner of the upper ledge, one from each side.
tree(533, "cutRoute15", 142,368)
tree(533, "cutRoute15North", 141,367)
