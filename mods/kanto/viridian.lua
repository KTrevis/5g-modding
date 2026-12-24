local World = require("mods.world-kit.world")
local Q = require("mods.scenario-kit.quest")
local battles = require("battles")
local state, player = Q.data, Q.player
local items, actors = require("items"), require("actors")
local route, city = Q.map(429), Q.map(434)
local P = require("mods.progression-kit.progression")
local delivered = P.define("viridian.north", {{label="Deliver Oak's parcel", test=Q.completed("parcel")}})

-- Route 1. Leave the sample available when the bag refuses it.
local function sample()
    if state.route1Potion then
        Q.say("We also carry Poké Balls for catching Pokémon!")
        return
    end
    Q.say("Hi! I work at a Pokémon Mart. It's a convenient shop, so please visit us in Viridian City.")
    Q.say("I know, I'll give you a sample! Here you go!")
    if not player:receiveItem(items.potion) then
        Q.say("You have too much stuff with you!")
        return
    end
    state.route1Potion = true
    Q.reward(items.potion, "Potion", "Medicine", 1302)
    Q.say("You got a Potion!")
end

actors.place {id = "sample", behavior = "still", zone = 429, sprite = 77, x = 42, z = 235, dir = 3, talk = sample}
actors.place {id = "ledges", behavior = "horizontal", zone = 429, sprite = 11, x = 53, z = 217, dir = 2, talk = function()
    Q.say("See those ledges along the road? It's a bit scary, but you can jump from them.")
    Q.say("You can get back to Pallet Town quicker that way.")
end}
route:onInteract(45, 236, function() Q.say("Route 1 — Pallet Town to Viridian City") end)

local moves, groundItem = require("field_moves"), require("pickup")
actors.place {id = "viridianTree", zone = 434, sprite = moves.cutTreeSprite, x = 41, z = 164, dir = 1,
    when = function() return not state.viridianTreeCut end,
    talk = function(actor)
        if moves.cut("Use Cut on this tree?") and actor:Despawn() then
            state.viridianTreeCut = true
        end
    end}
groundItem(434, "viridianPotion", 40, 164, items.potion, "a Potion", {location = "Medicine"})

-- Viridian's north exit has two paved lanes and two grass tiles.
-- Guard all four tiles as a fallback for saves made behind the old man or a blocked return step.
local function sleepy()
    Q.say("You can't go through here! This is private property!")
end

local gymOpen = P.define("viridian.gym", P.badges(require("region").badgeNames, 7))
local function gymLocked() return not gymOpen() end

city:onInteract(56, 168, function()
    Q.say("The Gym's doors are locked...")
end, gymLocked)

city:onStep(function(e)
    if e.dir == 0 and e.z == 166 and (e.x == 43 or e.x == 44) and not delivered() then
        Q.run("privateProperty", function()
            sleepy()
            player:walkTo(e.x, e.z + 1)
        end)
    end
end)

local northExit = World.line(42, 161, 4, false, function() return not delivered() end)
actors.onEnter(434, function()
    return World.block(56, 168, gymLocked()) and northExit()
end)

actors.place {id = "sleepy", zone = 434, sprite = 69, x = 43, z = 165, dir = 1,
    when = function() return not delivered() end, talk = sleepy}
actors.place {id = "coffee", zone = 434, sprite = 69, x = 42, z = 163, dir = 3,
    when = delivered, talk = function()
        if state.beatBrock then
            Q.say("A Boulder Badge! Remember our catching lesson? A sleeping Pokémon is easier to catch. I can show you the basics again.")
        else
            Q.say("Ahh, I've had my coffee now and I feel great! Sure you can go through!")
        end
        if Q.ask("Are you in a hurry?") == 1 then
            Q.say("Time is money... Go along then.")
            return
        end
        Q.say("I see you're using a Pokédex. When you catch a Pokémon, your Pokédex is automatically updated.")
        Q.say("Watch closely! I'll use one of my own Poké Balls.")
        -- Skin 6 shares Black's throw animation, without a partner or a Bag menu.
        if not Q.wildBattle(13, 5, battles.lesson) then
            return Q.say("Looks like the Pokémon got away. Let's try again later!")
        end
        Q.say("Got it! If a Pokémon keeps breaking free, weaken it a little before you throw.")
    end}
actors.place {id = "granddaughter", zone = 434, sprite = 14, x = 42, z = 166, dir = 3, talk = function()
    Q.say(delivered() and "When I go shop in Pewter City, I have to take the winding trail in Viridian Forest."
        or "Oh Grandpa! Don't be so mean! He hasn't had his coffee yet.")
end}

city:onInteract(42, 174, function() Q.say("Viridian City — The Eternally Green Paradise") end)
city:onInteract(50, 169, function() Q.say("Viridian City Pokémon Gym") end)
city:onInteract(42, 187, function()
    Q.say("Trainer Tips: The battle moves of Pokémon are limited by their Power Points, PP.")
    Q.say("To replenish PP, rest your tired Pokémon at a Pokémon Center!")
end)
city:onInteract(45, 162, function()
    Q.say("Trainer Tips: Catch Pokémon and expand your collection! The more you have, the easier it is to fight!")
end)

-- Local interiors reuse the residents already placed in Kenon.
local house, school = Q.map(435), Q.map(436)
actors.onTalk(house:npc(0), function()
    Q.say("Coming up with nicknames is fun, but hard. Simple names are the easiest to remember.")
end)
actors.onTalk(house:npc(1), function() Q.say("My daddy loves Pokémon too.") end)
actors.onTalk(Q.map(437):npc(0), function() Q.say("The Poké Mart in the Pokémon Center sells Antidotes.") end)
actors.onTalk(Q.map(439):npc(7), function()
    Q.say("There's a Pokémon Center in every town ahead. They don't charge any money either!")
end)

actors.onTalk(school:npc(0), function() Q.say("Okay! Be sure to read the blackboard carefully!") end)
actors.onTalk(school:npc(1), function() Q.say("Whew! I'm trying to memorize all my notes.") end)
local function caterpillars()
    if Q.ask("You want to know about the two kinds of caterpillar Pokémon?") == 1 then
        Q.say("Caterpie has no poison, but Weedle does. Watch out for its Poison Sting!")
    else
        Q.say("Oh, OK then!")
    end
end
actors.onTalk(school:npc(2), caterpillars)
actors.place {id = "viridian-bugs", zone = 434, sprite = 12, x = 57, z = 183, dir = 2, talk = caterpillars}
actors.place {id = "viridian-boy", zone = 434, sprite = 11, x = 41, z = 179, dir = 1,
    talk = function()
        Q.say("Those Poké Balls at your waist! You have Pokémon! Isn't it great to have them with you anywhere you go?")
    end}
actors.place {id = "viridian-elder", zone = 434, sprite = 69, x = 59, z = 169, dir = 2,
    talk = function()
        Q.say(gymOpen() and "Viridian Gym's Leader has returned!"
            or "This Pokémon Gym is always closed. I wonder who the Leader is?")
    end}

-- Black teaches Dream Eater with its native TM85, not Kanto's TM42.
local dreamEater = 412
actors.place {id = "viridian-dreamer", zone = 434, sprite = 63, x = 36, z = 183, dir = 1,
    talk = function()
        if not state.gotDreamEater then
            Q.say("Yawn! I must have dozed off in the sun. I dreamed a Drowzee was eating my dream!")
            Q.say("Where did this TM come from? Spooky! Here, you can have it.")
            if not player:receiveItem(dreamEater) then return Q.say("You have too much stuff already.") end
            state.gotDreamEater = true
            Q.reward(dreamEater, "TM85", "Dream Eater", items.keyItemJingle)
        end
        Q.say("TM85 contains Dream Eater... Snore...")
    end}
actors.place {id = "viridian-speary", zone = 435, sprite = 4117, x = 9, z = 8, dir = 2,
    talk = function()
        Mod.Game.PlayCry(21)
        Q.say("Speary: Tetweet!")
    end}
house:onInteract(7, 3, function() Q.say("Spearow named Speary") end)

school:onInteract(5, 7, function()
    Q.say("You looked at the notebook!")
    Q.say("First page... Poké Balls are used to catch Pokémon. Up to 6 Pokémon can be carried.")
    Q.say("People who raise and make Pokémon fight are called Pokémon trainers.")
    if Q.ask("Turn the page?") ~= 1 then return end
    Q.say("Second page... A healthy Pokémon may be hard to catch, so weaken it first!")
    Q.say("Poison, burns and other damage are effective!")
    if Q.ask("Turn the page?") ~= 1 then return end
    Q.say("Third page... Pokémon trainers seek others to engage in Pokémon fights.")
    Q.say("Battles are constantly fought at Pokémon Gyms.")
    if Q.ask("Turn the page?") ~= 1 then return end
    Q.say("Fourth page... The goal for Pokémon trainers is to beat the top 8 Pokémon Gym Leaders.")
    Q.say("Do so to earn the right to face... The Elite Four of Pokémon League!")
    Q.say("Girl: Hey! Don't look at my notes!")
end)

local function blackboard()
    local topics = {"Sleep", "Poison", "Paralysis", "Burn", "Frozen", "Exit"}
    local notes = {
        "A Pokémon can't attack if it's asleep! Use an Awakening to wake it up!",
        "When poisoned, a Pokémon's health steadily drops. Use an Antidote to cure poison!",
        "Paralysis could make Pokémon moves misfire! Use a Parlyz Heal for treatment!",
        "A burn reduces power. It also causes ongoing damage. Use a Burn Heal to cure a burn!",
        "If frozen, a Pokémon becomes totally immobile! Use an Ice Heal to thaw it out!",
    }
    Q.say("The blackboard describes Pokémon status changes during battles.")
    while true do
        local index = Q.choose("Which heading do you want to read?", topics)
        if not notes[index] then return end
        Q.say(notes[index])
    end
end
-- The board hangs on the wall north of the last walkable row.
for x = 6, 7 do
    school:onInteract(x, 2, blackboard)
end

require("early_visitors")
