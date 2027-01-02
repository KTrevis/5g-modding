local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")
local scene = require("mods.scenario-kit.scene")
local startRivalMusic = require("systems.trainers.rival_music")
local state, actors, Trainer = Q.data, require("characters.actors"), require("systems.trainers.trainer")
local route, gate = Q.map(748), Q.map(749)

-- Indexed by the player's choice in Pallet Town.
local starters = {{4,9,66,10,45}, {7,9,67,33,39}, {1,9,65,33,45}}
local teams = {
    {{102,45,34,76,79,77,78}, {130,45,22,56,239,43,240}, {6,53,66,53,17,163,184}},
    {{58,45,22,172,36,43,97}, {102,45,34,76,79,77,78}, {9,53,67,55,240,44,229}},
    {{130,45,22,56,239,43,240}, {58,45,22,172,36,43,97}, {3,53,65,75,230,74,235}},
}

local P = require("mods.progression-kit.progression")
local early = P.define("route22.rival-first", {
    P.flag(state, "beatGiovanniGym", L("route22.before_the_final_gym_victory"), false),
    P.value(state, "chenParcel", "delivered", L("route22.deliver_oaks_parcel")),
    P.flag(state, "beatBrock", L("route22.before_defeating_brock"), false),
    P.flag(state, "beatRoute22Early", L("route22.first_rival_battle_still_available"), false),
})
local rematch = P.define("route22.rival-final", {
    P.flag(state, "beatGiovanniGym", L("route22.defeat_giovanni_at_the_gym")),
    P.flag(state, "beatRoute22Final", L("route22.final_rival_battle_still_available"), false),
})
local function waiting() return early() or rematch() end

-- Hold Blue in place until the exclamation mark above his head is gone.
local function notice(actor)
    if not actor:Alert() then return end
    for _ = 1, 240 do
        local info = actor:Inspect()
        if not info or not info.moving then return end
        scene.pause("Blue's alert")
    end
end

local function challenge(actor)
    local p, info, M = Q.player:position(), actor:Inspect(), Patrol.Move
    if not p or not info or not waiting() then return end
    local late, name = state.beatGiovanniGym, state.rivalName or L("character.blue")
    local restoreMusic, battleMusic = startRivalMusic()
    if p.x == 25 and info.x < 24 then
        notice(actor)
        local steps = {}
        if p.z ~= info.z then steps[1] = (p.z == 177 and M.down or M.up)(1) end
        steps[#steps + 1] = M.right(24 - info.x)
        Q.walk(actor, steps)
    end
    Q.say(late and L("route22.eight_badges_each_that_puts_us", name)
        or L("route22.they_stopped_me_at_the_gate", name))
    if not late then Q.say(L("route22.ive_got_time_for_a_battle")) end
    while not starters[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("route22.which_pok_mon_did_you_choose"),
            {L("route22.bulbasaur"), L("route22.charmander"), L("route22.squirtle")})
    end
    local team = teams[state.starterChoice1g]
    local party = late and {
        {18,47,51,297,17,16,98}, {111,45,31,36,32,350,31}, team[1], team[2],
        {65,47,28,94,347,248,50}, team[3],
    } or {{16,9,51,33,28}, starters[state.starterChoice1g]}
    local won = Trainer.fight(route:npc(info.object), name, classes.blue, party, {music = battleMusic})
    restoreMusic()
    if not won then return end
    state[late and "beatRoute22Final" or "beatRoute22Early"] = true
    Q.say(late and L("route22.you_got_me_but_theres_one", name)
        or L("route22.guess_my_team_needs_a_little", name))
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
        steps[#steps + 1] = M.run(3, 26 - pos.x)
        -- Run round the trees, then onto the road into Viridian, far enough
        -- to leave a wide screen.
        steps[#steps + 1] = M.run(1, 182 - lane)
        steps[#steps + 1] = M.run(3, 3)
        steps[#steps + 1] = M.run(0, 5)
        steps[#steps + 1] = M.run(3, 12)
    end
    -- The west fence limits the walk when a direct talk starts near the gate.
    actors.leave(actor, steps, late and p.x < 23 and "fade" or nil)
end

actors.place {id = "route22-rival", zone = 748, x = 19, z = 176, sprite = 12548, dir = 3,
    when = waiting, talk = challenge}
route:onStep(function(e)
    if e.x ~= 25 or (e.z ~= 176 and e.z ~= 177) or not waiting() then return end
    local actor = Patrol.GetNPC("route22-rival")
    if actor then Q.run("route22-rival", function() challenge(actor) end) end
end)
route:onInteract(7, 172, function() Q.say(L("route22.pok_mon_league_checkpoint_have_your")) end)

local passed = P.define("route22.boulder", {P.badge(0, L("route22.boulder_badge"))})
local function closed() return not passed() end
local function check()
    Q.say(closed() and L("route22.officer_i_need_to_see_a")
        or L("route22.officer_thats_the_boulder_badge_follow"))
end
actors.onEnter(749, function() return World.block(8, 4, closed()) end)
actors.place {id = "route22-officer", zone = 749, x = 7, z = 5, sprite = 72, dir = 3, talk = check}
gate:onInteract(8, 4, check, closed)
gate:onStep(function(e)
    if e.x ~= 8 or e.z ~= 5 or e.dir == 1 then return end
    Q.run("boulder-check", function()
        check()
        if closed() then Q.player:walkTo(8, 6) end
    end)
end)
