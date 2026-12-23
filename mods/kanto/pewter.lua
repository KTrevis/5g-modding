local World = require("mods.world-kit.world")
local Movement = require("mods.actors.movement")
local Gym = require("mods.gym-kit.gym")
local Patrol = require("mods.actors.patrol")
local region = require("region")
local registry = require("mods.regions.registry")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local Trainer, items = require("trainer"), require("items")
local city, gym = Q.map(443), Q.map(446)
local brock, trainer = gym:npc(0), gym:npc(1)
local BOULDER = 0
local moves = require("field_moves")

actors.place {id = "museumTree", zone = 443, sprite = moves.cutTreeSprite, x = 48, z = 31, dir = 1,
    when = function() return not state.museumTreeCut end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.museumTreeCut = true end
    end}

actors.onTalk(brock, Gym.leader {
    id = "beatBrock", badge = BOULDER, region = region, receiveBadge = registry.receiveBadge,
    retire = {"beatPewterTrainer"},
    challenge = function()
        Q.say("I'm Brock! I'm Pewter's Gym Leader! I believe in rock hard defense and determination!")
        Q.say("That's why my Pokémon are all the rock-type! Do you still want to challenge me? Fine then! Show me your best!")
        return Trainer.fight(brock, "Brock", 104, {
            {74, 12, 69, 33, 111}, -- Geodude, Tackle / Defense Curl
            {95, 14, 69, 33, 103, 117}, -- Onix, Tackle / Screech / Bide
        })
    end,
    victory = function()
        Q.say("I took you for granted. As proof of your victory, here's the Boulder Badge!")
    end,
    retry = "Please talk to me again to collect your Boulder Badge.",
    earned = function()
        Q.say(G.GetPlayer().name .. " received the Boulder Badge!")
        Q.say("That's an official Pokémon League Badge! Its bearer's Pokémon become more powerful!")
    end,
    prize = {
        flag = "gotTM34", item = items.tm34, title = "TM34", caption = "Bide", jingle = items.keyItemJingle,
        full = "You don't have room for this!",
        before = function() Q.say("Wait! Take this with you!") end,
        received = function()
            Q.say("A TM contains a technique that can be taught to Pokémon! TM34 contains Bide!")
            Q.say("Your Pokémon will absorb damage in battle then pay it back double!")
        end,
    },
    after = function()
        Q.say("There are all kinds of trainers in the world! You appear to be very gifted as a Pokémon trainer!")
        Q.say("Go to the Gym in Cerulean and test your abilities!")
    end,
})

Trainer.place {npc = trainer, zone = 446, id = "beatPewterTrainer", leader = "beatBrock",
    scene = "pewter-trainer", lane = 22, dir = 3, sight = 5, name = "Jr. Trainer", class = 27,
    ai = 7, moneyRate = 15,
    party = {
        {50, 11, 8, 10}, -- Diglett
        {27, 11, 8, 10, 28}, -- Sandshrew
    },
    before = "Stop right there, kid! You're still light years from facing Brock!",
    fieldText = true, defeat = "Darn! Light years isn't time! It measures distance!",
    after = "You're pretty hot, but not as hot as Brock!"}

actors.place {id = "gym-guide", zone = 446, x = 9, z = 26, sprite = 135, dir = 2,
    talk = function()
        if state.beatBrock then
            Q.say("Just as I thought! You're Pokémon champ material!")
            return
        end
        Q.say("Hiya! I can tell you have what it takes to become a Pokémon champ!")
        if Q.ask("I'm no trainer, but I can tell you how to win! Let me take you to the top!") == 1 then
            Q.say("All right! Let's get happening!")
        else
            Q.say("It's a free service! Let's get happening!")
        end
        Q.say("The 1st Pokémon out in a match is at the top of the Pokémon list! By changing the order of Pokémon, matches could be made easier!")
    end}

-- A defeat retires the gym trainers. The exit requires the badge itself.
local P = require("mods.progression-kit.progression")
local east = P.define("pewter.east", {P.badge(BOULDER, "Boulder Badge")})
local function closed() return not east() end
actors.onEnter(443, World.line(63, 46, 2, true, closed))
local function guide()
    Q.say("You're a trainer right? Brock's looking for new challengers! Follow me!")
    local actor, move = Patrol.GetNPC("pewter-guide"), Patrol.Move
    -- Walk around the fences to the north, then head to the Gym door.
    Movement.escort {
        actor = actor, optional = true, timeout = 540,
        steps = {move.left(15), move.up(9), move.left(16), move.down(8), move.right(9)},
        waypoints = {{45, 46}, {45, 36}, {29, 36}, {29, 44}, {37, 44}},
    }
    if actor then actor:Face(2) end
    Q.say("If you have the right stuff, go take on Brock!")
    if actor then
        -- Pass behind the player along the south side of the Gym.
        actors.leave(actor, {move.down(1), move.left(10), move.up(11)}, nil, function(guide)
            guide:Teleport(60, 45)
            guide:Face(1)
        end)
    end
end
actors.place {id = "pewter-guide", zone = 443, x = 60, z = 45,
    sprite = 11, dir = 1, when = closed,
    talk = function() Q.say("If you have the right stuff, go take on Brock!") end}
city:onStep(function(e)
    if closed() and e.x == 62 and (e.z == 46 or e.z == 47) then Q.run("pewter-guide", guide) end
end)
city:onInteract(41, 33, function() Q.say("Pewter Museum of Science") end)
city:onInteract(33, 41, function() Q.say("Pewter City Pokémon Gym — Leader Brock, the Rock Solid Pokémon Trainer!") end)
city:onInteract(42, 56, function() Q.say("Pewter City — A Stone Gray City") end)
city:onInteract(61, 45, function() Q.say("NOTICE! Thieves have been stealing Pokémon fossils at Mt. Moon! Please call Pewter Police with any info!") end)
city:onInteract(53, 51, function() Q.say("Trainer Tips — Any Pokémon that takes part in battle, however short, earns EXP!") end)
