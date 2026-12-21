local Q, G = Mod.Quest(), Mod.Game
local state, M = Q.data, G.Move
local actors, fight, rocket, items = require("actors"), require("pewter_npcs"), require("rocket"), require("items")
local TOWN, HOME, TOP = 496, 498, 508
local tower = Q.map(TOP)

-- The aisle narrows to x=13..15 by the foot of the stairs. Step around a
-- player directly south of the guard, or go south first to avoid crossing them.
local function leave(actor)
    local p, a = Q.player:position(), actor:Inspect()
    if p and a then
        local inward = a.x == 12 and M.right or M.left
        local steps = p.x == a.x and {inward(1), M.down(17 - a.z)}
            or {M.down(1), inward(1), M.down(16 - a.z)}
        if actor:Play(M.sequence(steps)) then
            for _ = 1, 240 do
                local info = actor:Inspect()
                if not info or info.state ~= "playing" then break end
                G.HoldDirections()
                coroutine.yield()
            end
        end
    end
    actor:Despawn()
end

local function guard(n, x, z, kind, team, before, after)
    local id = "towerRocket" .. n
    local function present() return not state[id] and not state.rescuedFuji end
    local function challenge(actor)
        local a = actor:Inspect()
        if not a or not present() then return end
        Q.say(before)
        if not fight(tower:npc(a.object), "Grunt", kind[2], team) then return end
        state[id] = true
        Q.say(after)
        leave(actor)
    end
    actors.place {zone = TOP, id = id, x = x, z = z, dir = x == 12 and 3 or 2,
        sprite = kind[1], talk = challenge, when = present}
    tower:onStep(function(e)
        if e.z ~= z or e.x < 12 or e.x > 16 or e.x == x or not present() or Q.active() then return end
        local actor = G.GetNPC(id)
        if actor then Q.run(id, function() challenge(actor) end) end
    end)
end

local function bat(level) return {41, level, 39, 44, 48, 17} end
guard(1, 12, 13, rocket.male, {bat(25), bat(25), {42, 25, 39, 17, 44, 109}},
    "This floor is off limits. Who let you up here?",
    "Fine, I'm going! The old man is still up there with the others.")
guard(2, 16, 11, rocket.female, {{109, 26, 26, 124, 108, 33}, {96, 26, 15, 93, 95, 29}},
    "Fuji won't stop asking us to leave the Cubone alone. Make him stop!",
    "There's money in those skulls. Try telling that to Fuji!")
guard(3, 12, 9, rocket.male, {bat(23), {19, 23, 50, 98, 44, 39}, {20, 23, 50, 98, 158, 44}, bat(23)},
    "You'll have to get past me to reach that old man!",
    "The boss will hear about this! I'm out of here!")

local function rescue()
    if not (state.towerRocket1 and state.towerRocket2 and state.towerRocket3) then
        Q.say("Mr. Fuji: Please help me drive Team Rocket out of this place.")
        return
    end
    Q.say("Mr. Fuji: You came looking for me? I came here to pray for Cubone's mother.")
    Q.say("Mr. Fuji: Marowak can rest now. Thank you for giving her peace.")
    Q.say("Mr. Fuji: Come home with me. I live at the Pokémon House, just below the tower.")
    if G.Warp(HOME, 7, 8, 0) then
        state.rescuedFuji = true
    else
        Q.say("Mr. Fuji: Let's catch our breath before we go. Speak to me when you're ready.")
    end
end
actors.place {zone = TOP, id = "tower-fuji", x = 14, z = 7, sprite = 69, dir = 1,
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
actors.place {zone = HOME, id = "home-fuji", x = 5, z = 5, sprite = 69, dir = 1,
    when = function() return state.rescuedFuji end, talk = flute}

local function resident(zone, id, x, z, sprite, dir, talk)
    actors.place {zone = zone, id = id, x = x, z = z, sprite = sprite, dir = dir, talk = talk}
end
resident(HOME, "fuji-helper", 4, 7, 13, 3, function()
    Q.say(state.rescuedFuji and "Mr. Fuji went all that way to pray for Cubone's mother."
        or "Mr. Fuji missed feeding time. He's never this late. Where could he be?")
end)
resident(HOME, "fuji-girl", 11, 6, 14, 1, function()
    Q.say(state.rescuedFuji and "Psyduck feels so warm when I hug it!"
        or "Mr. Fuji shares his house with Pokémon who have nowhere else to go.")
end)
resident(HOME, "fuji-psyduck", 11, 7, 4151, 0, function() Q.say("Psyduck: Gwaaa?") end)
resident(HOME, "fuji-nidorino", 3, 6, 4130, 3, function() Q.say("Nidorino: Grrraoh!") end)
Q.map(HOME):onInteract(7, 7, function()
    Q.say("Pokémon Monthly is open to a prize draw. Someone has cut out the entry form.")
end)

-- Lavender Town starts at (256,160) on the shared field matrix.
resident(TOWN, "lavender-girl", 275, 175, 14, 2, function()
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
