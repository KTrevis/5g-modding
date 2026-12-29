local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local Q = require("mods.scenario-kit.quest")
local state, M = Q.data, Patrol.Move
local actors, rocket, items = require("actors"), require("rocket"), require("items")
local TOWN, HOME, TOP = 496, 498, 508
local tower = Q.map(TOP)

-- The aisle narrows to x=13..15 by the foot of the stairs. Step around a
-- player directly south of the guard, or go south first to avoid crossing them.
local function leave(actor)
    local p, a = Q.player:position(), actor:Inspect()
    if p and a then
        local inward = a.x <= 14 and M.right or M.left
        local steps = p.x == a.x and {inward(1), M.down(17 - a.z)}
            or {M.down(1), inward(1), M.down(16 - a.z)}
        local x = a.x <= 14 and a.x + 1 or a.x - 1
        if x ~= 13 then steps[#steps + 1] = M.left(x - 13) end
        steps[#steps + 1] = M.down(1)
        actors.leave(actor, steps, "stairs")
    end
end

local function guard(n, x, z, kind, team, before, after)
    local id = "towerRocket" .. n
    local function present() return not state[id] and not state.rescuedFuji end
    local function challenge(actor)
        local a = actor:Inspect()
        if not a or not present() then return end
        Q.say(before)
        if not Trainer.fight(tower:npc(a.object), "Grunt", kind[2], team, {id = id}) then return end
        state[id] = true
        Q.say(after)
        leave(actor)
    end
    actors.place {zone = TOP, id = id, x = x, z = z, dir = x == 12 and 3 or 2,
        sprite = kind[1], talk = challenge, when = present}
    Trainer.watch(tower, id, x, z, x == 12 and 3 or 2, 4, challenge, function() return not present() end, false, kind[1])
end

guard(1, 12, 13, rocket.male, {{41,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {42,25,39,310,48,44,17}},
    "This floor is off limits. Who let you up here?",
    "Fine, I'm going! The old man is still up there with the others.")
guard(2, 16, 11, rocket.female, {{109,26,26,123,120,124,108}, {96,26,15,50,93,29,139}},
    "Fuji won't stop asking us to leave the Cubone alone. Make him stop!",
    "There's money in those skulls. Try telling that to Fuji!")
guard(3, 12, 9, rocket.male, {{41,23,39,310,48,44,17}, {19,23,50,39,98,158,116}, {20,23,50,39,98,158,184}, {41,23,39,310,48,44,17}},
    "You'll have to get past me to reach that old man!",
    "The boss will hear about this! I'm out of here!")

local escortHome = World.warp {
    zone=HOME, x=7, z=8, dir=0, accepted=function() state.rescuedFuji = true end,
}

local function rescue()
    if not (state.towerRocket1 and state.towerRocket2 and state.towerRocket3) then
        Q.say("Mr. Fuji: Please help me drive Team Rocket out of this place.")
        return
    end
    Q.say("Mr. Fuji: You came looking for me? I came here to pray for Cubone's mother.")
    Q.say("Mr. Fuji: Marowak can rest now. Thank you for giving her peace.")
    Q.say("Mr. Fuji: Come home with me. I live at the Pokémon House, just below the tower.")
    if not escortHome() then
        Q.say("Mr. Fuji: Let's catch our breath before we go. Speak to me when you're ready.")
    end
end
actors.place {zone = TOP, id = "tower-fuji", x = 14, z = 7, sprite = 12572, dir = 1,
    when = function() return not state.rescuedFuji end, talk = rescue}

local function flute()
    if state.gotPokeFlute then
        Q.say("Mr. Fuji: Has the flute helped you on your travels?")
        return
    end
    Q.say("Mr. Fuji: A Pokédex can teach you a lot. But caring for Pokémon takes a kind heart.")
    Q.say("Mr. Fuji: I want you to have my Poké Flute.")
    if not Q.player:hasItem(items.pokeFlute) and not Q.player:receiveItem(items.pokeFlute) then
        Q.say("Mr. Fuji: Make room in your Bag. I'll keep it here for you.")
        return
    end
    state.gotPokeFlute = true
    Q.reward(items.pokeFlute, "Poké Flute", "Key Items", items.keyItemJingle)
    Q.say("You received the Poké Flute from Mr. Fuji!")
    Q.say("Mr. Fuji: Play a tune beside a sleeping Pokémon. Even the soundest sleeper will wake up!")
end
actors.place {zone = HOME, id = "home-fuji", x = 5, z = 5, sprite = 12572, dir = 1,
    when = function() return state.rescuedFuji end, talk = flute}

local function resident(zone, id, x, z, sprite, dir, talk)
    actors.place {zone = zone, id = id, x = x, z = z, sprite = sprite, dir = dir, talk = talk}
end
resident(HOME, "fuji-helper", 4, 7, 13, 3, function()
    Q.say(state.rescuedFuji and "Mr. Fuji went all that way to pray for Cubone's mother."
        or "Mr. Fuji missed feeding time. He's never this late. Where could he be?")
end)
resident(HOME, "fuji-girl", 11, 6, 154, 1, function()
    Q.say(state.rescuedFuji and "Psyduck feels so warm when I hug it!"
        or "Mr. Fuji shares his house with Pokémon who have nowhere else to go.")
end)
resident(HOME, "fuji-psyduck", 11, 7, 4151, 0, function() Q.say("Psyduck: Gwaaa?") end)
resident(HOME, "fuji-nidorino", 3, 6, 4130, 3, function() Q.say("Nidorino: Grrraoh!") end)
Q.map(HOME):onInteract(7, 7, function()
    Q.say("Pokémon Monthly is open to a prize draw. Someone has cut out the entry form.")
end)

-- Lavender Town starts at (256,160) on the shared field matrix.
resident(TOWN, "lavender-girl", 275, 175, 9, 2, function()
    if Q.ask("Do you think ghosts live in the tower?") == 1 then
        Q.say("Oh, good! I thought I was the only one who saw them.")
    else
        Q.say("Then I won't tell you about the pale hand on your shoulder.")
    end
end)
resident(TOWN, "lavender-mourner", 268, 175, 30, 1, function()
    Q.say("People bring flowers to the tower to remember the Pokémon they've lost.")
end)
resident(TOWN, "lavender-boy", 265, 172, 10, 2, function()
    Q.say("I heard the ghosts in the tower are Pokémon that Team Rocket hurt.")
end)
local function sign(x, z, line)
    Q.map(TOWN):onInteract(256 + x, 160 + z, function() Q.say(line) end)
end
sign(10, 10, "Silph Co. presents the Silph Scope. See what your eyes alone can't see!")
sign(19, 13, "Pokémon Tower. May our dear friends rest in peace.")
sign(5, 17, "Lavender Volunteer Pokémon House")
sign(13, 17, "Lavender Town. A town of violet blossoms.")

resident(HOME, "fuji-volunteer", 10, 8, 11, 2, function()
    Q.say(state.rescuedFuji and "Mr. Fuji's back! I'll finish feeding the Pokémon so he can rest."
        or "Mr. Fuji looks after Pokémon that lost their homes. Today it's my turn to feed them.")
end)
resident(500, "lavender-cubone", 9, 6, 4201, 2, function()
    Mod.Game.PlayCry(104)
    Q.say("Cubone: Kyarugoo!")
end)
resident(500, "lavender-caretaker", 5, 5, 26, 3, function()
    Q.say(state.rescuedFuji and "The ghost in Pokémon Tower is gone. Someone finally put Cubone's mother to rest."
        or "Poor Cubone. Its mother died trying to escape from Team Rocket.")
end)

local function rateName()
    if Q.ask("Hello, hello! I'm the Name Rater. Shall I rate one of your Pokémon's nicknames?") ~= 1 then
        return Q.say("Come back any time!")
    end
    local mon, why = Q.choosePokemon("Which Pokémon shall I look at?", function(member)
        if member.isEgg == 0 then return member:Name() end
    end)
    if not mon then
        return Q.say(why == "empty" and "Bring me a Pokémon after it hatches." or "Come back any time!")
    end
    local old = mon:Name()
    if not old then return end
    if Q.ask(old .. ", is it? That's a fine name! Would you like to give it a new one?") ~= 1 then
        return Q.say("Take good care of " .. old .. "!")
    end
    local name = Q.textInput("New nickname?", 10)
    if not name or not name:find("%S") or name == old then return Q.say(old .. " it is, then!") end
    -- Rename checks the original Trainer's identity and rejects stale party slots.
    if not mon:Rename(name) then
        return Q.say("I can't change that name. Only a Pokémon's original Trainer can rename it.")
    end
    Q.say("There! Your Pokémon is now called " .. name .. ". What a splendid name!")
end
resident(499, "lavender-name-rater", 7, 5, 28, 1, rateName)
