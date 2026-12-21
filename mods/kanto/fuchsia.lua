local Q, G = Mod.Quest(), Mod.Game
local state, gym, SOUL = Q.data, Q.map(621), 4
local actors, fight, items = require("actors"), require("pewter_npcs"), require("items")

local function snorlax(zone, x, z, flag, sprite, extraTiles)
    local id = "snorlax" .. zone
    local function sleeping() return not state[flag] end
    local function barrier()
        for _, tile in ipairs(extraTiles) do
            if not G.SetTileBlocked(tile[1], tile[2], sleeping()) then return false end
        end
        return true
    end
    local refresh
    local function wake(actor)
        if not Q.player:hasItem(items.pokeFlute) then
            Q.say("A sleeping Pokémon fills the path. Its snores shake the ground.")
            return
        end
        if G.PartyCount() == 0 then return Q.say("Bring a Pokémon before you wake it up!") end
        if Q.ask("Play the Poké Flute?") ~= 1 then return end
        Q.say("The last note trails off. Snorlax opens one eye, then lunges at you!")
        if not actor:Despawn() then return end
        local result = Q.wildBattle(143, 30)
        if result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT or result == G.OUTCOME_FLED then
            state[flag] = true
            if G.Zone() == zone then
                barrier()
                if result ~= G.OUTCOME_CAUGHT then Q.say("Snorlax wanders off to find a quieter spot.") end
            end
        elseif G.Zone() == zone then
            refresh()
        end
    end
    refresh = actors.place {zone = zone, id = id, x = x, z = z, dir = 1, sprite = sprite,
        when = sleeping, talk = wake}
    if #extraTiles > 0 then actors.onEnter(zone, barrier) end
    for _, tile in ipairs(extraTiles) do
        Q.map(zone):onInteract(tile[1], tile[2], function()
            local actor = G.GetNPC(id)
            if actor then wake(actor) end
        end, sleeping)
    end
end
-- The wide sprite is anchored at the southwest corner. The actor owns
-- that cell and the three other cells share its collision and interaction.
snorlax(524, 268, 258, "clearedRoute12Snorlax", 123, {{269, 258}, {268, 257}, {269, 257}})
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

actors.place {zone = 621, id = "fuchsiaGuide", x = 13, z = 20, dir = 1, sprite = 135, talk = function()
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
    local flag = "beatFuchsiaTrainer" .. i
    local tamer = i == 4 or i == 5
    local function challenge(actor)
        if not state[flag] and not state.beatKoga then
            Q.say(name .. ": " .. before)
            if not fight(gym:npc(actor:Inspect().object), name, tamer and 24 or 32, party) then return end
            state[flag] = true
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {zone = 621, id = flag, sprite = tamer and 36 or 54, x = x, z = z, dir = dir, talk = challenge}
    gym:onStep(function(e)
        if state[flag] or state.beatKoga then return end
        -- Spawned actors have no native sight script. Stop at the first wall.
        local distance
        if dir == 1 and e.x == x then distance = e.z - z
        elseif dir == 2 and e.z == z then distance = x - e.x end
        if not distance or distance < 1 or distance > range then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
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

actors.place {zone = 621, id = "koga", sprite = 151, x = 9, z = 14, dir = 1, talk = function(actor)
    if not state.beatKoga then
        Q.say("Koga: You found your way through my walls. Now try to see through the smoke!")
        if not fight(gym:npc(actor:Inspect().object), "Koga", 19, {
            {109, 37, 26, 124, 108, 120}, {89, 39, 1, 124, 107, 50},
            {109, 37, 26, 124, 108, 120}, {110, 43, 26, 92, 124, 120},
        }) then return end
        state.beatKoga = true
        Q.say("Koga: You struck before the poison could take hold. You have earned my respect.")
    end
    if G.BadgeHas(SOUL) ~= 1 then
        G.BadgeSet(SOUL)
        if G.BadgeHas(SOUL) ~= 1 then return Q.say("Koga: Come back for your Badge.") end
        Q.say("You received the Soul Badge! You can now use Surf outside battle.")
    end
    if state.gotTM06 then return Q.say("Koga: A patient Trainer can turn time into an ally.") end
    if not Q.player:receiveItem(items.tm06) then return Q.say("Koga: Make room in your Bag for my TM.") end
    state.gotTM06 = true
    Q.reward(items.tm06, "TM06", "Toxic", items.keyItemJingle)
    Q.say("You received TM06, Toxic! Its poison grows stronger with each turn.")
end}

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
local function exhibit(id, sprite, x, z, when)
    actors.place {zone = 620, id = id, sprite = sprite, x = 64 + x, z = 320 + z, dir = 1, when = when}
end
exhibit("parkOmanyte", 4235, 18, 33, function() return state.moonFossil == "Dome" end)
exhibit("parkKabuto", 4237, 18, 33, function() return state.moonFossil == "Helix" end)
exhibit("parkKangaskhan", 4212, 23, 33)
exhibit("parkVoltorb", 4197, 41, 33)
exhibit("parkChansey", 4210, 48, 33)
exhibit("parkSlowpoke", 4176, 45, 39)
exhibit("parkLapras", 4228, 23, 44)

local function resident(zone, id, sprite, x, z, line)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = 1, talk = function() Q.say(line) end}
end
resident(620, "parkKid", 10, 98, 365, "I thought there were two Kangaskhan. Then one of them hopped into the other's pouch!")
resident(620, "parkVisitor", 25, 101, 371, "The Warden dropped something in the Safari Zone. Now I can't understand a word he says.")
resident(620, "parkFriend", 18, 88, 377, "Erik: My friends came down Cycling Road. I took the seaside path. We met here!")
resident(624, "parkClerk", 24, 6, 6, "The far side of the park has a Secret House. Reach it before time runs out to claim a prize.")
resident(624, "parkScout", 36, 12, 8, "Head east first, then loop around the north to reach the western area on foot.")
resident(626, "parkNeighbour", 26, 10, 6, "The zoo lets you see rare Pokémon even if you don't enter the Safari Game.")
resident(627, "billGrandpa", 28, 10, 6, "My grandson Bill lives up on the cape. He used to bring me every Pokémon he caught!")
resident(628, "pondNeighbour", 21, 10, 6, "My neighbor keeps spare fishing rods. His house has a back door leading to the pond.")
