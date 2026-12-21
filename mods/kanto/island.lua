local Q, G = Mod.Quest(), Mod.Game
local state, player = Q.data, Q.player
local actors, items, fight = require("actors"), require("items"), require("pewter_npcs")

local function resident(zone, id, sprite, x, z, talk)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = 1, talk = talk}
end

resident(726, "island-local", 31, 45, 396, function()
    Q.say("The old mansion lost its roof in a fire. On a clear night you can see the stars through the attic.")
end)
resident(726, "island-guide", 73, 42, 406, function()
    Q.say("See that orange roof? We brought a fossil back to life in there. It bit straight through my glove!")
end)
resident(728, "island-clerk", 77, 7, 6, function()
    local index, why = Q.shop("Stock up before you sail?", {
        {item = 2, label = "Ultra Ball", price = 1200},
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 28, label = "Revive", price = 1500},
        {item = 78, label = "Escape Rope", price = 550},
    })
    if index then Q.say("Keep it dry out there!")
    elseif why == "funds" then Q.say("You need a little more money.")
    elseif why ~= "cancelled" then Q.say("Your Bag is full. Here's your money back.") end
end)
resident(729, "lab-guide", 74, 9, 6, function()
    Q.say("Looking for a trade? Take the left stairs. The middle stairs lead to move research. Fossil restoration is on the right.")
end)

local fossils = {
    {items.domeFossil, "Dome Fossil", 140, "Kabuto"},
    {items.helixFossil, "Helix Fossil", 138, "Omanyte"},
    {items.oldAmber, "Old Amber", 142, "Aerodactyl"},
}
Q.map(726):onEnter(function()
    if state.islandFossil then state.islandReady = true end
end)

resident(732, "lab-restore", 73, 5, 6, function()
    if state.islandFossil then
        if not state.islandReady then return Q.say("Still growing! Take a walk outside the lab.") end
        local fossil = fossils[state.islandFossil]
        local destination = G.GivePokemon(fossil[3], 30)
        if not destination then return Q.say("Make room in your party or PC. I'll look after it here.") end
        state.islandFossil, state.islandReady = nil, nil
        Q.say("It hatched! " .. fossil[4] .. (destination == "box" and " went to your PC!" or " joined your team!"))
        return
    end
    local labels, choices = {}, {}
    for i, fossil in ipairs(fossils) do
        if player:hasItem(fossil[1]) then
            labels[#labels + 1], choices[#choices + 1] = fossil[2], i
        end
    end
    if #choices == 0 then return Q.say("Bring me a fossil or a piece of Old Amber. One tiny sample can rebuild a whole Pokémon!") end
    local i = #choices == 1 and choices[1] or choices[Q.choose("Which sample shall we study?", labels)]
    if not i then return end
    local fossil = fossils[i]
    if Q.ask("Restore " .. fossil[4] .. " from your " .. fossil[2] .. "?") ~= 1 then return end
    if not player:handOverItem(fossil[1]) then return Q.say("I can't find the sample.") end
    state.islandFossil, state.islandReady = i, nil
    Q.say("The cells are dividing! Step outside the lab and come back in a bit.")
end)

resident(731, "lab-metronome", 73, 6, 6, function()
    if state.islandTM35 then return Q.say("One wag of a finger and even I can't predict the move!") end
    if not player:receiveItem(items.tm35) then return Q.say("Clear a space for my TM, then come back.") end
    state.islandTM35 = true
    Q.say("I tried to demonstrate a little splash and tore a hole in the ceiling! Try TM35 outdoors.")
    Q.reward(items.tm35, "TM35", "Metronome", items.keyItemJingle)
end)

local function trade(zone, key, sprite, x, z, wanted, request, species, offer, trainer, id, nickname)
    resident(zone, key, sprite, x, z, function()
        if state[key] then return Q.say("How's " .. nickname .. "? My " .. request .. " feels right at home.") end
        if Q.ask("Trade your " .. request .. " for my " .. offer .. ", " .. nickname .. "?") ~= 1 then return end
        local mon, why = Q.choosePokemon("Choose a " .. request .. ".", function(member)
            if member.isEgg == 0 then return (member:Name() or "Pokémon") .. " Lv. " .. member.level end
        end)
        if why == "empty" then return Q.say("Bring a Pokémon with you next time.") end
        if not mon then return end
        if mon.species ~= wanted then return Q.say("I need a " .. request .. " for my research.") end
        if not mon:Trade {wanted = wanted, species = species, trainer = trainer, trainerId = id,
                female = sprite == 74, nickname = nickname} then
            return Q.say("The trade failed. Check for held items and try again.")
        end
        state[key] = true
        Q.say("Trade complete! You received " .. nickname .. ", a " .. offer .. "!")
    end)
end
trade(730, "islandDoris", 73, 4, 6, 26, "Raichu", 101, "Electrode", "Roy", 50730, "DORIS")
trade(730, "islandCrinkles", 74, 10, 7, 48, "Venonat", 114, "Tangela", "Ada", 50731, "CRINKLES")
trade(732, "islandSailor", 74, 11, 7, 77, "Ponyta", 86, "Seel", "May", 50732, "SAILOR")

-- Route 21 starts at (32,288). Fishermen talk on shore. Swimmers also
-- challenge passing surfers in the direction of their initial pose.
local road = Q.map(725)
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
local sets = {
    [8]={67,55,44,110}, [61]={11,55,95,34}, [72]={29,51,48,35}, [73]={29,61,51,35},
    [90]={75,55,48,110}, [91]={75,62,48,110}, [117]={38,55,108,239},
    [118]={33,64,48,30}, [119]={33,31,48,30}, [120]={35,55,105,129},
    [121]={35,61,105,129}, [129]={33,150,33},
}
local function trainer(i, name, x, z, dir, range, level, species, before, after)
    local flag = "beatRoute21Trainer" .. i
    local party = {}
    for _, id in ipairs(species) do
        local set = sets[id]
        party[#party + 1] = {id, level, set[1], set[2], set[3], set[4]}
    end
    x, z = x + 32, z + 288
    local function challenge(actor)
        if state[flag] then return Q.say(after) end
        local pos = actor:Inspect()
        if not pos then return end
        Q.say(before)
        if fight(road:npc(pos.object), name, range == 0 and 29 or 84, party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {zone = 725, id = flag, sprite = range == 0 and 63 or 40,
        x = x, z = z, dir = dir, talk = challenge}
    if range == 0 then return end
    local dx, dz = vectors[dir][1], vectors[dir][2]
    road:onStep(function(e)
        if state[flag] or Q.active() then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > range or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

trainer(1,"Reed",8,24,2,0,28,{119,118,119,119},
    "Count the horns sticking out of my net!", "Four horns. Three of them poked holes in it.")
trainer(2,"Cal",11,27,1,0,27,{129,129,129,129,129,129},
    "Six bites on one line! What are the odds?", "I should try a different bait.")
trainer(3,"Bram",16,31,0,4,33,{117,73},
    "The current turned me around. Race you to the next rock!", "Which way is north again?")
trainer(4,"Gus",18,30,3,4,31,{72,72,73},
    "Left my bike ashore. My team wanted a swim.", "Try tying a sidecar to a Tentacruel!")
trainer(5,"Lou",22,63,1,4,37,{121},
    "I follow the red light on my partner's back.", "It shines even on the seabed.")
trainer(6,"Dell",11,71,3,4,33,{120,8},
    "I've been practising my turns. Watch!", "My Wartortle spins faster with its ears tucked in.")
trainer(7,"Kit",21,71,2,3,32,{61,72,117},
    "Can you hear that whistle underwater?", "That's how I call my team.")
trainer(8,"Nico",18,56,2,0,31,{90,91},
    "I thought I'd hooked a treasure chest.", "It snapped shut on my thumb!")
trainer(9,"Hal",24,57,3,0,33,{119,118},
    "Look at the ripples. Something big is coming!", "Oh. That was your wake.")
