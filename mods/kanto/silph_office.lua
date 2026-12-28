local World = require("mods.world-kit.world")
local classes = require("classes")
local Movement = require("mods.actors.movement")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("rival_music")
local state, actors = Q.data, require("actors")
local Trainer, silph, items = require("trainer"), require("silph"), require("items")
local SEVENTH, OFFICE = 487, 491
local seventh, office = Q.map(SEVENTH), Q.map(OFFICE)

-- The panel beyond the rival leads to the isolated west corridor on 11F.
local P = require("mods.progression-kit.progression")
local waiting = P.define("silph.rival", {
    P.flag(state, "beatSilphRival", "Rival battle still available", false),
    P.flag(state, "beatSilphBoss", "Before defeating Giovanni", false),
})
-- A directional warp fires before collision on the pad itself.
local function panel() return World.block(22, 7, (waiting())) end
seventh:onInteract(22, 7, function() Q.say("Your rival is waiting by the table.") end, waiting)
actors.onEnter(SEVENTH, panel)
local function growlithe(level) return {58, level, 18, 44, 52, 36} end
local function gyarados(level) return {130, level, 22, 44, 82, 56} end
local function exeggcute(level) return {102, level, 34, 140, 95, 73} end
local teams = {
    {exeggcute(38), gyarados(35), {6, 40, 66, 53, 163, 17}},
    {growlithe(38), exeggcute(35), {9, 40, 67, 55, 44, 130}},
    {gyarados(38), growlithe(35), {3, 40, 65, 75, 73, 77}},
}

local function rival(actor)
    local info = actor:Inspect()
    if not info or not waiting() then return end
    local name = state.rivalName or "Blue"
    local restoreMusic = startRivalMusic()
    Q.say(name .. ": I knew you'd get here! Team Rocket's looking for the president.")
    Q.say(name .. ": Before you rush in, show me how far you've come since Lavender!")
    while not teams[state.starterChoice1g] do
        state.starterChoice1g = Q.choose("Which Pokémon did you choose in Pallet Town?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    local team = teams[state.starterChoice1g]
    local won = Trainer.fight(seventh:npc(info.object), name, classes.blue, {
        {18, 37, 51, 17, 28, 98}, team[1], team[2], {65, 35, 28, 60, 50, 105}, team[3],
    })
    restoreMusic()
    if not won then return end
    state.beatSilphRival = true
    Q.say(name .. ": All right, the next panel is yours. I'm off to the Pokémon League!")
    local M = Patrol.Move
    local player = Q.player:position()
    local path = player and player.x == 19 and player.z == 7
        and {M.left(1), M.down(2), M.right(3)}
        or {M.down(2), M.right(2)}
    panel()
    actors.leave(actor, path, "warp")
end
actors.place {zone = SEVENTH, id = "silph-rival", x = 19, z = 6, dir = 0, sprite = 12548,
    when = waiting, talk = rival}
seventh:onStep(function(e)
    if not waiting() or e.z ~= 5 or e.x < 17 or e.x > 19 then return end
    local actor = Patrol.GetNPC("silph-rival")
    if actor then Q.run("silph-rival", function() rival(actor) end) end
end)

-- A native employee leaves the last dynamic slot available for Blue.
actors.onTalk(seventh:npc(0), function()
    if waiting() then Q.say("Your friend has been waiting for you by that panel.") return end
    if state.gotLapras then Q.say("Lapras loves to carry people across the sea. Take good care of it!") return end
    if Q.ask("I've kept Lapras safe here. Will you take it somewhere it can swim freely?") ~= 1 then return end
    local destination = G.GivePokemon(131, 25)
    if not destination then Q.say("Make some room first. Lapras can wait here with me.") return end
    state.gotLapras = true
    partnerReward(131, "Lapras", 25)
    Q.say(destination == "box" and "Lapras was sent to your PC!" or "Lapras joined your team!")
end)

local function occupied() return not state.beatSilphBoss end
local function boss(actor)
    local info = actor:Inspect()
    if not info or not occupied() then return end
    Q.say("Giovanni: You again! I was just explaining to the president how useful his new Poké Ball could be.")
    Q.say("Giovanni: I won't let you ruin another deal!")
    if not Trainer.fight(office:npc(info.object), "Giovanni", classes.giovanni, {
        {33, 37, 38, 31, 30, 40}, {115, 35, 48, 4, 44, 99},
        {111, 37, 69, 30, 23, 31}, {31, 41, 38, 34, 40, 24},
    }) then return end
    state.beatSilphBoss = true
    Q.say("Giovanni: The deal is off. All units, leave Silph Co.! We still have business elsewhere.")
    local M, p = Patrol.Move, Q.player:position()
    -- Both corridors can be visible. Send the east guard to the lift while
    -- the west guard walks back to the warp panel.
    local east = Patrol.GetNPC("silphTrainer29")
    local pos = east and east:Inspect()
    local routes = {}
    if pos and pos.z > 4 then
        routes[1] = {actor = east, optional = true, steps = {M.up(pos.z - 4), M.left(3)}}
    end
    Movement.parallel(routes, function()
        local guard = Patrol.GetNPC("silphTrainer30")
        local a = guard and guard:Inspect()
        if a and a.z > 6 then actors.leave(guard, {M.up(a.z - 6)}, "warp") end
    end)
    local path = p.x == 13 and {M.left(1), M.down(7)} or {M.down(7)}
    path[#path + 1] = M.left(p.x == 13 and 4 or 5)
    path[#path + 1] = M.up(12)
    path[#path + 1] = M.right(1)
    actors.leave(actor, path, "warp", function(boss)
        boss:Despawn()
        silph.liberate()
    end)
    Q.say("The building is quiet again. The president is waiting by his desk.")
end
actors.place {zone = OFFICE, id = "silph-boss", x = 13, z = 11, dir = 1, sprite = 12556,
    when = occupied, talk = boss}
office:onStep(function(e)
    if not occupied() or e.z ~= 14 or (e.x ~= 12 and e.x ~= 13) then return end
    local actor = Patrol.GetNPC("silph-boss")
    if actor then Q.run("silph-boss", function() boss(actor) end) end
end)

actors.onTalk(office:npc(0), function()
    if occupied() then Q.say("Please help us! Giovanni wants our prototype!") return end
    if state.gotMasterBall then Q.say("Thank you for saving everyone at Silph Co.!") return end
    Q.say("President: You saved our company. I'd like you to have our only working prototype.")
    if not Q.player:receiveItem(1) then Q.say("Your Bag is full. Come back when you have room.") return end
    state.gotMasterBall = true
    Q.reward(1, "Master Ball", "Silph Co.", items.keyItemJingle)
    Q.say("President: The Master Ball will catch any wild Pokémon without fail. Choose carefully!")
end)

actors.place {zone = OFFICE, id = "silph-secretary", x = 14, z = 12, dir = 1, sprite = 53,
    talk = function()
        Q.say(occupied() and "The president won't give Giovanni the Master Ball. Please help him!"
            or "You rescued everyone at Silph Co.! We all admire your courage.")
    end}
