local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")
local startRivalMusic = require("rival_music")
local state, actors, Trainer = Q.data, require("actors"), require("trainer")
local route, gate = Q.map(748), Q.map(749)

-- Indexed by the player's choice in Pallet Town.
local starters = {{4, 8, 66, 10, 45, 52}, {7, 8, 67, 33, 39, 145}, {1, 8, 65, 33, 45, 73}}
local teams = {
    {{102, 45, 34, 140, 95, 73}, {130, 47, 22, 44, 82, 56}, {6, 53, 66, 53, 163, 17}},
    {{58, 45, 18, 44, 52, 36}, {102, 47, 34, 140, 95, 73}, {9, 53, 67, 56, 44, 130}},
    {{130, 45, 22, 44, 82, 56}, {58, 47, 18, 44, 52, 36}, {3, 53, 65, 75, 73, 77}},
}

local P = require("mods.progression-kit.progression")
local early = P.define("route22.rival-first", {
    P.flag(state, "beatGiovanniGym", "Before the final Gym victory", false),
    P.value(state, "chenParcel", "delivered", "Deliver Oak's parcel"),
    P.flag(state, "beatBrock", "Before defeating Brock", false),
    P.flag(state, "beatRoute22Early", "First rival battle still available", false),
})
local rematch = P.define("route22.rival-final", {
    P.flag(state, "beatGiovanniGym", "Defeat Giovanni at the Gym"),
    P.flag(state, "beatRoute22Final", "Final rival battle still available", false),
})
local function waiting() return early() or rematch() end

local function challenge(actor)
    local p, info, M = Q.player:position(), actor:Inspect(), Patrol.Move
    if not p or not info or not waiting() then return end
    local late, name = state.beatGiovanniGym, state.rivalName or "Blue"
    if p.x == 25 and info.x < 24 then
        local steps = {}
        if p.z ~= info.z then steps[1] = (p.z == 177 and M.down or M.up)(1) end
        steps[#steps + 1] = M.right(24 - info.x)
        Q.walk(actor, steps)
    end
    local restoreMusic = startRivalMusic()
    Q.say(name .. (late and ": Eight badges each. That puts us even, right? Let's fix that!"
        or ": They stopped me at the gate! Turns out you need a Gym Badge just to get through the door."))
    if not late then Q.say("I've got time for a battle before I head to Pewter. How about you?") end
    while not starters[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local team = teams[state.starterChoice1g]
    local party = late and {
        {18, 47, 51, 17, 28, 98}, {111, 45, 31, 30, 39, 32}, team[1], team[2],
        {65, 50, 28, 94, 50, 105}, team[3],
    } or {{16, 9, 51, 33, 28, 16}, starters[state.starterChoice1g]}
    local won = Trainer.fight(route:npc(info.object), name, 103, party)
    restoreMusic()
    if not won then return end
    state[late and "beatRoute22Final" or "beatRoute22Early"] = true
    Q.say(name .. (late and ": You got me. But there's one race I can still win. See you at the League!"
        or ": Guess my team needs a little work. I'm taking the forest road to Pewter!"))
    local pos = actor:Inspect()
    if not pos then return end
    local steps = {}
    -- A direct conversation can start before Blue approaches the player.
    if pos.z == p.z and (late and p.x < pos.x or not late and p.x > pos.x) then
        steps[1] = pos.z == 176 and M.down(1) or M.up(1)
    end
    if late then
        steps[#steps + 1] = M.left(pos.x - math.max(11, p.x - 12))
    else
        local lane = steps[1] and (pos.z == 176 and 177 or 176) or pos.z
        steps[#steps + 1] = M.right(26 - pos.x)
        -- Round the trees, then continue onto the road into Viridian.
        steps[#steps + 1] = M.down(182 - lane)
        steps[#steps + 1] = M.right(3)
        steps[#steps + 1] = M.up(5)
        steps[#steps + 1] = M.right(8)
    end
    -- The west fence limits the walk when a direct talk starts near the gate.
    actors.leave(actor, steps, late and p.x < 23 and "fade" or nil)
end

actors.place {id = "route22-rival", zone = 748, x = 19, z = 176, sprite = 202, dir = 3,
    when = waiting, talk = challenge}
route:onStep(function(e)
    if e.x ~= 25 or (e.z ~= 176 and e.z ~= 177) or not waiting() then return end
    local actor = Patrol.GetNPC("route22-rival")
    if actor then Q.run("route22-rival", function() challenge(actor) end) end
end)
route:onInteract(7, 172, function() Q.say("Pokémon League checkpoint - Have your badges ready.") end)

local passed = P.define("route22.boulder", {P.badge(0, "Boulder Badge")})
local function closed() return not passed() end
local function check()
    Q.say(closed() and "Officer: I need to see a Boulder Badge. Try the Gym in Pewter City."
        or "Officer: That's the Boulder Badge. Follow the trail north to the next checkpoint.")
end
actors.onEnter(749, function() return World.block(8, 7, closed()) end)
actors.place {id = "route22-officer", zone = 749, x = 7, z = 8, sprite = 72, dir = 3, talk = check}
gate:onInteract(8, 7, check, closed)
gate:onStep(function(e)
    if e.x ~= 8 or e.z ~= 8 or e.dir == 1 then return end
    Q.run("boulder-check", function()
        check()
        if closed() then Q.player:walkTo(8, 9) end
    end)
end)
