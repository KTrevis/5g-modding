local tradeGift = require("trade_gift")
local Patrol = require("mods.actors.patrol")
local lighting = require("field_lighting")
local kit = require("mods.cutscene-kit.cutscene")
local scene = require("mods.scenario-kit.scene")
local partnerReward = require("partner_reward")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")

local function resident(zone, id, sprite, x, z, talk, dir)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir or 1, talk = talk}
end

resident(726, "island-local", 31, 45, 396, function()
    Q.say("The old mansion lost its roof in a fire. On a clear night you can see the stars through the attic.")
end, 3)
resident(726, "island-guide", 73, 42, 406, function()
    Q.say("See that orange roof? We brought a fossil back to life in there. It bit straight through my glove!")
end, 0)
resident(728, "island-clerk", 77, 7, 6, Shop.counter {
    prompt = "Stock up before you sail?",
    offers = {
        {item = 2, label = "Ultra Ball", price = 1200},
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 28, label = "Revive", price = 1500},
        {item = 78, label = "Escape Rope", price = 550},
        {item = 3, label = "Great Ball", price = 600},
        {item = 27, label = "Full Heal", price = 600},
        {item = 77, label = "Max Repel", price = 700},
    },
    success = "Keep it dry out there!",
    funds = "You need a little more money.",
    failed = "Your Bag is full. Here's your money back.",
})
resident(729, "lab-guide", 74, 9, 6, function()
    Q.say("Looking for a trade? Take the left stairs. The middle stairs lead to move research. Fossil restoration is on the right.")
end)

local fossils = {
    {items.domeFossil, "Dome Fossil", 140, "Kabuto", 4237},
    {items.helixFossil, "Helix Fossil", 138, "Omanyte", 4235},
    {items.oldAmber, "Old Amber", 142, "Aerodactyl", 4239},
}
Q.map(726):onEnter(function()
    if state.islandFossil then state.islandReady = true end
end)

local function openTank(scientist, fossil)
    local pos, facing = player:position(), scientist:Inspect()
    local origin, z = 3.1, 5.05
    local x, restored = origin, nil
    local function reset()
        if restored then restored:Despawn() restored = nil end
        if G.Zone() == 732 and x ~= origin then G.MoveProp(x, z, origin, z) end
    end
    scene.onEnd(reset)
    scientist:Face(2)
    lighting.shot(3, 5, 24, function(camera, _, glow)
        G.PlaySound(1372) -- PC login
        kit.wait(26)
        -- Move the tank around its fractional pivot without moving its collision.
        local shake = {-0.04, 0.04, 0, -0.07, 0.07, -0.05, 0.05, 0}
        kit.animate(48, function(t)
            if t <= 24 and t%3 == 1 then
                local target = origin + shake[(t+2)//3]
                if G.MoveProp(x, z, target, z) then x = target end
            end
            -- Let the native tank flare, then follow the specimen out.
            local pulse = math.min(1, t/24, (48-t)/18)
            glow(0xbafff9, 6, 12+math.floor(pulse*12), math.floor(215*pulse), -22, -24)
            if t == 30 then
                restored = Patrol.SpawnNPC {id = "lab-specimen", zone = 732, sprite = fossil[5], x = 3, z = 6, dir = 1}
            end
        end)
        if restored then
            if camera then camera.pan(3, 7, 20) end
            Q.walk(restored, {Patrol.Move.down(1)}, 60)
            restored:Face(3)
        end
        G.PlayCry(fossil[3])
        kit.wait(42)
        if camera and pos and camera.pan(pos.x, pos.z, 18) then kit.wait(20) end
    end)
    if facing then scientist:Face(facing.dir) end
    reset()
end

resident(732, "lab-restore", 12576, 5, 6, function(scientist)
    if state.islandFossil then
        if not state.islandReady then return Q.say("Still growing! Take a walk outside the lab.") end
        local fossil = fossils[state.islandFossil]
        local destination = G.GivePokemon(fossil[3], 5)
        if not destination then return Q.say("Make room in your party or PC. I'll look after it here.") end
        -- Commit before any dialogue or animation can yield.
        state.islandFossil, state.islandReady = nil, nil
        Q.say("Look at the tank! Something's moving in there!")
        openTank(scientist, fossil)
        partnerReward(fossil[3], fossil[4], 5)
        Q.say("Your " .. fossil[2] .. " came back to life! " .. fossil[4] .. (destination == "box" and " went to your PC!" or " joined your team!"))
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
    G.PlaySound(1371) -- PC on
    Q.say("The cells are dividing! Step outside the lab and come back in a bit.")
end, 2)

resident(731, "lab-metronome", 12576, 6, 6, function()
    if state.islandTM35 then return Q.say("One wag of a finger and even I can't predict the move!") end
    if not player:receiveItem(items.tm35) then return Q.say("Clear a space for my TM, then come back.") end
    state.islandTM35 = true
    Q.say("I tried to demonstrate a little splash and tore a hole in the ceiling! Try TM35 outdoors.")
    Q.reward(items.tm35, "TM35", "Metronome", items.keyItemJingle)
end, 3)

local function trade(zone, key, sprite, x, z, wanted, request, species, offer, trainer, id, nickname, dir)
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
        tradeGift(why, species)
        Q.say("Trade complete! You received " .. nickname .. ", a " .. offer .. "!")
    end, dir)
end
trade(730, "islandDoris", 73, 4, 6, 26, "Raichu", 101, "Electrode", "Roy", 50730, "DORIS", 3)
trade(730, "islandCrinkles", 74, 10, 7, 48, "Venonat", 114, "Tangela", "Ada", 50731, "CRINKLES", 2)
trade(732, "islandSailor", 74, 11, 7, 77, "Ponyta", 86, "Seel", "May", 50732, "SAILOR", 2)

-- Route 21 starts at (32,288). Fishermen talk on shore. Swimmers also
-- challenge passing surfers in the direction of their initial pose.
local function trainer(i, name, x, z, dir, range, party, before, after)
    x, z = x + 32, z + 288
    Trainer.place {zone = 725, id = "beatRoute21Trainer" .. i,
        x = x, z = z, dir = dir, sight = range, sprite = range == 0 and 63 or 40,
        name = name, class = range == 0 and 29 or 84, party = party,
        before = before, after = after}
end

trainer(1,"Reed",8,24,2,0,{{119,28,33,346,48,30,175}, {118,28,33,346,48,30,175}, {119,28,33,346,48,30,175}, {119,28,33,346,48,30,175}},
    "Count the horns sticking out of my net!", "Four horns. Three of them poked holes in it.")
trainer(2,"Cal",11,27,1,0,{{129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}},
    "Six bites on one line! What are the odds?", "I should try a different bait.")
trainer(3,"Bram",16,31,0,4,{{117,33,38,108,43,55,239}, {73,33,29,132,51,61,35}},
    "The current turned me around. Race you to the next rock!", "Which way is north again?")
trainer(4,"Gus",18,30,3,4,{{72,31,29,51,48,35}, {72,31,29,51,48,35}, {73,31,29,61,51,35}},
    "Left my bike ashore. My team wanted a swim.", "Try tying a sidecar to a Tentacruel!")
trainer(5,"Lou",22,63,1,4,{{121,37,35,229,105,129,109}},
    "I follow the red light on my partner's back.", "It shines even on the seabed.")
trainer(6,"Dell",11,71,3,4,{{120,33,35,293,129,61,107}, {8,33,67,55,44,229,182}},
    "I've been practising my turns. Watch!", "My Wartortle spins faster with its ears tucked in.")
trainer(7,"Kit",21,71,2,3,{{61,32,11,95,55,3,240}, {72,32,29,132,51,61,35}, {117,32,38,108,43,55,239}},
    "Can you hear that whistle underwater?", "That's how I call my team.")
trainer(8,"Nico",18,56,2,0,{{90,31,75,333,48,62,182}, {91,31,75,110,48,62,182}},
    "I thought I'd hooked a treasure chest.", "It snapped shut on my thumb!")
trainer(9,"Hal",24,57,3,0,{{119,33,33,48,30,175,31}, {118,33,33,48,30,175,31}},
    "Look at the ripples. Something big is coming!", "Oh. That was your wake.")

resident(728, "island-battler", 26, 4, 8, function()
    Q.say("I came here looking for X Attack. It's great for a long battle!")
end, 3)
resident(728, "island-supplies", 73, 11, 10, function()
    Q.say("Always pack a few extra supplies. It's a long swim back to shore.")
end, 0)
resident(730, "lab-collector", 12576, 7, 9, function()
    Q.say("I found a strange fossil at Mt. Moon. Imagine holding a Pokémon that lived millions of years ago!")
end, 0)
resident(731, "lab-evolution", 74, 10, 7, function()
    Q.say("We gave three Eevee different stones. We ended up with Vaporeon, Jolteon and Flareon!")
end, 2)
