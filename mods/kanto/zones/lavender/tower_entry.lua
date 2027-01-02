local L = require("campaign.kanto_text")
local Patrol = require("mods.actors.patrol")
local classes = require("data.classes")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local kit = require("mods.cutscene-kit.cutscene")
local startRivalMusic = require("systems.trainers.rival_music")
local state, M = Q.data, Patrol.Move
local actors, Trainer = require("characters.actors"), require("systems.trainers.trainer")
local LOBBY, UPPER = 502, 503

local function visitor(zone, id, x, z, dir, sprite, text)
    actors.place {zone = zone, id = id, x = x, z = z, dir = dir, sprite = sprite,
        talk = function() Q.say(text) end}
end

visitor(LOBBY, "tower-host", 21, 14, 0, 80,
    L("tower_entry.welcome_to_pok_mon_tower_people"))
actors.place {zone=LOBBY, id="tower-woman", x=18, z=9, dir=0, sprite=26,
    talk=function()
        local player = G.GetPlayer()
        local name = player.name
        if not name or name == "" then return Q.say(L("tower_entry.are_you_here_to_pay_your")) end
        local partner = ({L("tower_entry.bulbasaur"), L("tower_entry.charmander"), L("tower_entry.squirtle")})[state.starterChoice1g]
        if not partner then return Q.say(L("tower_entry.thank_you_for_visiting_1", name)) end
        local memory = player.sex == 1 and L("tower_entry.you_remind_me_of_my_granddaughter") or L("tower_entry.you_remind_me_of_my_grandson")
        Q.say(L("tower_entry.1_2_do_you_remember_the", memory, name, partner))
    end}
visitor(LOBBY, "tower-man", 11, 15, 1, 25,
    L("tower_entry.i_came_to_say_a_prayer"))
actors.place {zone = LOBBY, id = "tower-girl", x = 10, z = 11, dir = 3, sprite = 14,
    talk = function()
        if state.redTowerMemorial then
            Q.say(L("tower_entry.he_left_it_there_thank_you"))
            return Q.say(L("tower_entry.growlithe_used_to_bring_me_that"))
        end
        Q.say(L("tower_entry.growlithe_used_to_wait_for_me"))
        if not state.rescuedFuji then
            Q.say(L("tower_entry.i_asked_the_boy_in_the"))
        end
    end}
visitor(LOBBY, "tower-channeler", 21, 10, 2, 12570,
    L("tower_entry.im_a_channeler_some_of_the"))
visitor(UPPER, "tower-scope-hint", 7, 10, 3, 12570,
    L("tower_entry.even_we_channelers_cant_tell_whos"))

-- The girl downstairs entrusted Red with Growlithe's ball. It stays here
-- after Fuji returns home and can never be taken as a field item.
local function inscription()
    Q.say(L("tower_entry.the_pok_ball_is_covered_in"))
    Q.say(L("tower_entry.growlithes_name_is_on_the_tag"))
end
local placeBall = actors.place {zone = UPPER, id = "tower-keepsake", x = 14, z = 11, dir = 1, sprite = 110,
    when = function() return state.redTowerMemorial end, talk = inscription}

local function memorial(red)
    if state.redTowerMemorial then return Q.say(L("tower_entry.red")) end
    local p = Q.player:position()
    if not p then return end
    -- A save can resume on the tile where the offering will appear.
    if p.x == 14 and p.z == 11 and not Q.player:walkTo(14, 12) then return end
    local restore = startRivalMusic("red")
    red:Face(3)
    kit.wait(30)
    if Q.walk(red, {M.right(1)}) then
        red:Face(0)
        Q.say(L("tower_entry.red"))
        if Q.walk(red, {M.left(1)}) then
            red:Face(3)
            state.redTowerMemorial = true
            placeBall()
            kit.wait(45)
            inscription()
        end
    end
    restore()
end

actors.place {zone = UPPER, id = "tower-red", x = 13, z = 11, dir = 0, sprite = require("data.rival_sprites").red.sprite,
    when = function() return not state.rescuedFuji end, talk = memorial}
Q.map(UPPER):onStep(function(e)
    if state.redTowerMemorial or state.rescuedFuji then return end
    if not (e.x == 15 and e.z == 11 or e.z == 12 and e.x >= 13 and e.x <= 15) then return end
    local red = Patrol.GetNPC("tower-red")
    if red then Q.run("tower-memorial", function() memorial(red) end) end
end)

-- Party order follows the player's choice in Pallet Town.
local teams = {
    {{102,23,34,95,115,73,93}, {130,22,22,37,44}, {5,25,66,45,52,232,108}},
    {{58,23,18,46,52,43,316}, {102,22,34,95,115,73,93}, {8,25,67,110,55,44,229}},
    {{130,23,22,37,44}, {58,22,18,46,52,43,316}, {2,25,65,22,77,79,75}},
}

local function leave(actor, east)
    -- Clear the player's tile before following the aisle above the graves.
    local path = east and {M.down(2), M.right(3), M.down(1)}
        or {M.right(1), M.down(2), M.right(2), M.down(1)}
    actors.leave(actor, path, "stairs")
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
    local name = state.rivalName or L("character.blue")
    local restoreMusic, battleMusic = startRivalMusic()
    Q.say(L("tower_entry.1_2_what_are_you_doing", name, G.GetPlayer().name))
    Q.say(L("tower_entry.1_lets_see_if_theyre_still", name))
    while not teams[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("tower_entry.which_pok_mon_did_you_choose"),
            {L("tower_entry.bulbasaur"), L("tower_entry.charmander"), L("tower_entry.squirtle")})
    end
    local team = teams[state.starterChoice1g]
    local won = Trainer.fight(Q.map(UPPER):npc(info.object), name, classes.blue, {
        {17,25,51,28,16,98,18}, team[1], team[2], {64,20,28,100,134,93,50}, team[3],
    }, {music = battleMusic})
    restoreMusic()
    if not won then return end
    state.beatTowerRival = true
    Q.say(L("tower_entry.1_i_shouldve_gone_all_out", name))
    Q.say(L("tower_entry.1_hows_your_pok_dex_i", name))
    Q.say(L("tower_entry.1_maybe_theyre_all_gone_anyway", name))
    leave(actor, east)
end

actors.place {id = "tower-rival", zone = UPPER, x = 19, z = 9, dir = 0, sprite = 12548,
    when = function() return not state.beatTowerRival end, talk = challenge}
Q.map(UPPER):onStep(function(e)
    -- The north aisle opens two rows above Blue.
    local east = e.x == 20 and e.z >= 7 and e.z <= 9
    if state.beatTowerRival or not (east or e.x == 19 and e.z == 10) then return end
    local rival = Patrol.GetNPC("tower-rival")
    if rival then Q.run("tower-rival", function()
        if e.z < 9 then Q.player:walkTo(20, 9) end
        challenge(rival)
    end) end
end)
