local Q, G = Mod.Quest(), Mod.Game
local state, M = Q.data, G.Move
local actors, fight = require("actors"), require("pewter_npcs")
local LOBBY, UPPER = 502, 503

local function visitor(zone, id, x, z, dir, sprite, text)
    actors.place {zone = zone, id = id, x = x, z = z, dir = dir, sprite = sprite,
        talk = function() Q.say(text) end}
end

visitor(LOBBY, "tower-host", 21, 14, 0, 80,
    "Welcome to Pokémon Tower. People come here to remember the Pokémon they've lost.")
visitor(LOBBY, "tower-woman", 18, 9, 0, 26,
    "Are you here to pay your respects, too? That's kind of you.")
visitor(LOBBY, "tower-man", 11, 15, 1, 25,
    "I came to say a prayer for Clefairy. I thought I was all cried out...")
visitor(LOBBY, "tower-girl", 10, 11, 3, 14,
    "Growlithe used to wait for me at the door. I still look for him when I come home.")
visitor(LOBBY, "tower-channeler", 21, 10, 2, 184,
    "I'm a Channeler. Some of the spirits upstairs are stirring up trouble.")
visitor(UPPER, "tower-scope-hint", 7, 10, 3, 184,
    "Even we Channelers can't tell who's haunting this tower. A Silph Scope could reveal their true forms.")

-- Party order follows the player's choice in Pallet Town.
local function growlithe(level) return {58, level, 18, 44, 52, 46} end
local function gyarados(level) return {130, level, 22, 44, 82} end
local function exeggcute(level) return {102, level, 34, 140, 95, 73} end
local teams = {
    {exeggcute(23), gyarados(22), {5, 25, 66, 10, 52, 82}},
    {growlithe(23), exeggcute(22), {8, 25, 67, 55, 44, 110}},
    {gyarados(23), growlithe(22), {2, 25, 65, 22, 73, 75}},
}

local function leave(actor, east)
    -- Clear the player's tile before following the aisle above the graves.
    local path = east and {M.down(2), M.right(3), M.down(1)}
        or {M.right(1), M.down(2), M.right(2), M.down(1)}
    if actor:Play(M.sequence(path)) then
        for _ = 1, 240 do
            local pos = actor:Inspect()
            if not pos or pos.state ~= "playing" then break end
            G.HoldDirections()
            coroutine.yield()
        end
    end
    actor:Despawn()
end

local function challenge(actor)
    local info, p = actor:Inspect(), Q.player:position()
    if not info or not p or state.beatTowerRival then return end
    local east = p.x > info.x
    local dir = east and 3 or p.x < info.x and 2 or p.z < info.z and 0 or 1
    actor:Face(dir)
    -- Turning towards an occupied square cannot move the player.
    local opposite = ({[0] = 1, 0, 3, 2})[dir]
    for _ = 1, 24 do
        if G.GetPlayerFacing() == opposite then break end
        G.HoldDirections(opposite)
        coroutine.yield()
    end
    G.HoldDirections()
    local name = state.rivalName or "Blue"
    Q.say(name .. ": " .. G.GetPlayer().name .. "? What are you doing here? Your Pokémon look alive and kicking!")
    Q.say(name .. ": Let's see if they're still standing after a battle!")
    while not teams[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local team = teams[state.starterChoice1g]
    if not fight(Q.map(UPPER):npc(info.object), name, 103, {
        {17, 25, 51, 16, 28, 98}, team[1], team[2], {64, 20, 28, 93, 50, 100}, team[3],
    }) then return end
    state.beatTowerRival = true
    Q.say(name .. ": I should've gone all out from the start!")
    Q.say(name .. ": How's your Pokédex? I caught a Cubone, but I haven't seen a single Marowak.")
    Q.say(name .. ": Maybe they're all gone. Anyway, I've got places to be. See you around!")
    leave(actor, east)
end

actors.place {id = "tower-rival", zone = UPPER, x = 19, z = 9, dir = 0, sprite = 202,
    when = function() return not state.beatTowerRival end, talk = challenge}
Q.map(UPPER):onStep(function(e)
    if state.beatTowerRival or not (e.x == 20 and e.z == 9 or e.x == 19 and e.z == 10) then return end
    local rival = G.GetNPC("tower-rival")
    if rival then Q.run("tower-rival", function() challenge(rival) end) end
end)
