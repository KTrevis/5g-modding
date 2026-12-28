local World = require("mods.world-kit.world")
local classes = require("classes")
local Gym = require("mods.gym-kit.gym")
local Patrol = require("mods.actors.patrol")
local playFlute = require("poke_flute")
local finishAlert = require("scene_retry")(90)
local scene = require("mods.scenario-kit.scene")
local effects = require("mods.visual-effects.field")
local region = require("region")
local registry = require("mods.regions.registry")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, gym, SOUL = Q.data, Q.map(621), 4
local actors, items = require("actors"), require("items")

local P = require("mods.progression-kit.progression")
local function clearedRoad(result)
    return result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT or result == G.OUTCOME_FLED
end

-- The field starts fading in before it accepts actor commands. Keep the
-- return black until the sleeping sprite and its collision are both gone.
local fighting, returning
local black = string.pack("<i2i2I2I2>I3B", -256, 0, 896, 216, 0, 255)
Mod.On("battle.end", function(e)
    if fighting and e.wild == 1 and clearedRoad(e.outcome) then returning = true end
end)
scene.onDisplay(function()
    if returning and G.FieldOverlay then G.FieldOverlay(black) end
end)

local function snorlax(zone, x, z, flag, sprite, extraTiles)
    local id = "snorlax" .. zone
    local cleared = P.define("snorlax." .. zone, {P.flag(state, flag, "Wake Snorlax")})
    local function sleeping() return not cleared() end
    local barrier = World.barrier(extraTiles, sleeping)
    local refresh
    local function wake(actor)
        if not Q.player:hasItem(items.pokeFlute) then
            Q.say("A sleeping Pokémon fills the path. Its snores shake the ground.")
            return
        end
        if G.PartyCount() == 0 then return Q.say("Bring a Pokémon before you wake it up!") end
        if Q.ask("Play the Poké Flute?") ~= 1 then return end
        playFlute(actor, x, z)
        -- Keep Snorlax on the field throughout the native battle transition.
        fighting = true
        scene.onEnd(function() fighting, returning = nil, nil end)
        local result = Q.wildBattle(143, 30)
        fighting = nil
        if clearedRoad(result) then
            state[flag] = true
            if G.Zone() == zone then
                local current = Patrol.GetNPC(id)
                if current then finishAlert(current.Despawn, current) end
                barrier()
                returning = nil
                effects.run(12, function(t, rect)
                    rect(-256, 0, 896, 216, 0, (12-t)*21)
                end)
                if result ~= G.OUTCOME_CAUGHT then Q.say("Snorlax wanders off to find a quieter spot.") end
            end
        elseif G.Zone() == zone then
            if actor:IsValid() then actor:Face(1) else refresh() end
        end
    end
    refresh = actors.place {zone = zone, id = id, x = x, z = z, dir = 1, sprite = sprite,
        when = sleeping, talk = wake}
    if #extraTiles > 0 then actors.onEnter(zone, barrier) end
    for _, tile in ipairs(extraTiles) do
        Q.map(zone):onInteract(tile[1], tile[2], function()
            local actor = Patrol.GetNPC(id)
            if actor then wake(actor) end
        end, sleeping)
    end
end
-- The wide sprite is anchored at the southwest corner. The actor owns
-- that cell and the three other cells share its collision and interaction.
snorlax(524, 268, 258, "clearedRoute12Snorlax", 12566, {{269, 258}, {268, 257}, {269, 257}})
snorlax(536, 53, 203, "clearedRoute16Snorlax", 4240, {})

actors.place {zone = 629, id = "pondAngler", x = 10, z = 6, dir = 1, sprite = 63, talk = function()
    if state.gotGoodRod then return Q.say("Try the pond behind my house. Watch for a tug!") end
    if Q.ask("I have a spare Good Rod. Do you like fishing?") ~= 1 then
        return Q.say("Even on a quiet day I like to watch the water.")
    end
    if not Q.player:receiveItem(items.goodRod) then return Q.say("Make room in your Bag first.") end
    state.gotGoodRod = true
    Q.reward(items.goodRod, "Good Rod", "Fishing", items.keyItemJingle)
    Q.say("You received the Good Rod!")
end}

actors.place {zone = 621, id = "fuchsiaGuide", x = 13, z = 20, dir = 1, sprite = 12554, talk = function()
    if state.beatKoga then return Q.say("You saw through Koga's tricks!") end
    Q.say("Invisible walls divide the room. Keep right, then follow the back wall to the left.")
    Q.say("Koga relies on poison. Bring Antidotes and try a Psychic attack!")
end}
local function plaque()
    Q.say("Fuchsia City Pokémon Gym. Leader: Koga. Specialty: Poison Pokémon.")
    if state.beatKoga then Q.say("Your name is on the list of winning Trainers!") end
end
gym:onInteract(6, 20, plaque)
gym:onInteract(12, 20, plaque)

local function trainer(i, x, z, dir, range, name, party, before, after)
    local tamer = i == 4 or i == 5
    Trainer.place {zone = 621, id = "beatFuchsiaTrainer" .. i,
        x = x, z = z, dir = dir, sight = range, sprite = tamer and 36 or 54,
        name = name, class = tamer and 24 or 32, party = party,
        before = name .. ": " .. before, after = name .. ": " .. after, leader = "beatKoga"}
end
local function drowzee(level) return {96, level, 15, 93, 95, 29} end
local function hypno(level) return {97, level, 15, 60, 95, 29} end
local function kadabra(level) return {64, level, 28, 60, 105, 115} end
local function arbok(level) return {24, level, 22, 44, 137, 51} end
local function sandslash(level) return {28, level, 8, 163, 28, 91} end
trainer(1, 14, 18, 1, 2, "Nate", {hypno(38)},
    "Follow the pendulum with your eyes.", "You kept your eyes on the battle.")
trainer(2, 4, 9, 2, 2, "Kirk", {drowzee(31), drowzee(31), kadabra(31), drowzee(31)},
    "Guess which ball holds my Kadabra!", "It's the third one. Every time.")
trainer(3, 16, 13, 2, 3, "Harry", {drowzee(34), kadabra(34)},
    "You found the gap. Can you get past me?", "Koga is just a few steps away.")
trainer(4, 15, 6, 1, 2, "Phil", {sandslash(34), arbok(34)},
    "My partners track you by scent.", "Glass walls can't hide your trail.")
trainer(5, 6, 8, 2, 2, "Edgar", {arbok(33), sandslash(33), arbok(33)},
    "Arbok can feel your footsteps.", "Even I have to tiptoe around it.")
trainer(6, 4, 18, 1, 2, "Kayden", {drowzee(34), hypno(34)},
    "One wrong turn and you're in a battle!", "Try the far right side.")

actors.place {zone = 621, id = "koga", sprite = 12562, x = 9, z = 14, dir = 1,
    when = require("vs_seeker").home(5),
    talk = Gym.leader {
        id = "beatKoga", badge = SOUL, region = region, receiveBadge = registry.receiveBadge,
        challenge = function(actor)
            Q.say("Koga: You found your way through my walls. Now try to see through the smoke!")
            return Trainer.fight(gym:npc(actor:Inspect().object), "Koga", classes.koga, {
                {109, 37, 26, 124, 108, 120}, {89, 39, 1, 124, 107, 50},
                {109, 37, 26, 124, 108, 120}, {110, 43, 26, 92, 124, 120},
            })
        end,
        victory = function()
            Q.say("Koga: You struck before the poison could take hold. You have earned my respect.")
        end,
        retry = "Koga: Come back for your Badge.",
        earned = function() Q.say("You received the Soul Badge! You can now use Surf outside battle.") end,
        prize = {
            flag = "gotTM06", item = items.tm06, title = "TM06", caption = "Toxic", jingle = items.keyItemJingle,
            full = "Koga: Make room in your Bag for my TM.",
            received = function() Q.say("You received TM06, Toxic! Its poison grows stronger with each turn.") end,
        },
        after = function() Q.say("Koga: A patient Trainer can turn time into an ally.") end,
    }}

-- Outdoor placements use the city's matrix origin (64, 320).
local city = Q.map(620)
local function sign(x, z, line)
    city:onInteract(64 + x, 320 + z, function() Q.say(line) end)
end
sign(13, 56, "Fuchsia Gym. Leader: Koga, master of Poison Pokémon.")
sign(39, 55, "Safari Zone Warden's home.")
sign(30, 31, "Safari Game. Admission: 500. Take up to 30 Safari Balls!")
sign(34, 42, "Safari Zone office. Ask us about rare Pokémon!")
sign(39, 42, "Fuchsia City. The Park is just a short walk north.")
sign(43, 34, "Voltorb. If it looks like a spare ball, leave it alone!")
sign(49, 34, "Chansey. Its eggs are a gift for injured Pokémon.")
sign(25, 34, "Kangaskhan. Look for a second face peeking out of its pouch.")
sign(46, 40, "Slowpoke. It fishes with the tip of its tail.")
sign(25, 42, "Lapras. A gentle swimmer that carries people across the sea.")
city:onInteract(83, 354, function()
    if state.moonFossil == "Dome" then Q.say("Omanyte. This ancient swimmer lived in a spiral shell.")
    elseif state.moonFossil == "Helix" then Q.say("Kabuto. Its hard shell kept it safe on the ocean floor.")
    else Q.say("A fossil exhibit is coming soon.") end
end)
local function exhibit(id, sprite, x, z, dir, when)
    actors.place {zone = 620, id = id, sprite = sprite, x = 64 + x, z = 320 + z, dir = dir, when = when}
end
exhibit("parkOmanyte", 4235, 18, 33, 1, function() return state.moonFossil == "Dome" end)
exhibit("parkKabuto", 4237, 18, 33, 1, function() return state.moonFossil == "Helix" end)
exhibit("parkKangaskhan", 4212, 23, 33, 1)
exhibit("parkVoltorb", 4197, 41, 33, 1)
exhibit("parkChansey", 4210, 48, 33, 2)
exhibit("parkSlowpoke", 4176, 45, 39, 3)
exhibit("parkLapras", 4228, 23, 44, 2)

local function resident(zone, id, sprite, x, z, line, dir, behavior)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir or 1, behavior = behavior,
        talk = function() Q.say(line) end}
end
resident(620, "parkKid", 8, 98, 365, "I thought there were two Kangaskhan. Then one of them hopped into the other's pouch!", 2)
resident(620, "parkVisitor", 14, 101, 371, "The Warden dropped something in the Safari Zone. Now I can't understand a word he says.", 3)
resident(620, "parkFriend", 18, 88, 377, "Erik: Where's Sara? I told her to meet me here at the zoo!", 3, "turn")
resident(624, "parkClerk", 24, 6, 6, "The far side of the park has a Secret House. Reach it before time runs out to claim a prize.")
resident(624, "parkScout", 36, 12, 8, "Head east first, then loop around the north to reach the western area on foot.", 0)
resident(626, "parkNeighbour", 26, 10, 6, "The zoo lets you see rare Pokémon even if you don't enter the Safari Game.")
resident(627, "billGrandpa", 28, 10, 6, "My grandson Bill lives up on the cape. He used to bring me every Pokémon he caught!", 2)
resident(628, "pondNeighbour", 21, 10, 6, "My neighbor keeps spare fishing rods. His house has a back door leading to the pond.", 2)
resident(620, "park-voltorb-fan", 14, 105, 355, "See that Poké Ball in the pen? Look closely. It's watching us!", 0)
resident(620, "park-regular", 8, 91, 360, "The zoo's free. If you want to catch rare Pokémon, try the Safari Game through the gate.", 3)
resident(624, "park-warden-fan", 28, 17, 8, "We call the Warden Slowpoke. They both have that same faraway look!", 2)
resident(624, "park-researcher", 73, 14, 6, "The Warden keeps fossils of extinct Pokémon. Ask him about his collection sometime.", 2)
resident(627, "bill-family", 26, 5, 5, "The Safari Zone Warden is still active at his age. Every one of his teeth is false, though!", 3)
resident(627, "bill-student", 8, 4, 8, "Bill keeps all his Pokémon data on his PC. Did he show you how it works?", 3)
actors.place {zone=620, id="park-janine", sprite=14, x=89, z=374, dir=2,
    when=function() return state.leagueChampion end,
    talk=function() Q.say("Dad keeps asking who will guard the Gym while he's away. I'm going to show him my training paid off!") end}

local specialists = require("move_specialists")
actors.place {zone = 620, id = "park-substitute", sprite = 18, x = 101, z = 355, dir = 2,
    talk = specialists.tutor("taughtSubstitute", 164, "Substitute",
        "Substitute uses some of your Pokémon's HP to make a decoy.", specialists.machine(164))}
actors.place {zone = 628, id = "move-deleter", sprite = 28, x = 5, z = 5, dir = 3, talk = specialists.forget}
