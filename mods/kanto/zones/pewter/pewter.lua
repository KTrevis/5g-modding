local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Movement = require("mods.actors.movement")
local Gym = require("mods.gym-kit.gym")
local Patrol = require("mods.actors.patrol")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local Seeker = require("systems.trainers.vs_seeker")
local Trainer, items = require("systems.trainers.trainer"), require("data.items")
local city, gym = Q.map(443), Q.map(446)
local brock, trainer, hiker = gym:npc(0), gym:npc(1), gym:npc(2)
local BOULDER = 0
local moves = require("systems.field.field_moves")

actors.place {id = "museumTree", zone = 443, sprite = moves.cutTreeSprite, x = 48, z = 31, dir = 1,
    when = function() return not state.museumTreeCut end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.museumTreeCut = true end
    end}

brock:visibleWhen(Seeker.home(1))
actors.onTalk(brock, Gym.leader {
    id = "beatBrock", badge = BOULDER, region = region, receiveBadge = registry.receiveBadge,
    retire = {"beatPewterTrainer", "beatPewterHiker"},
    challenge = function()
        Q.say(L("pewter.im_brock_im_pewters_gym_leader"))
        Q.say(L("pewter.thats_why_my_pok_mon_are"))
        return Trainer.fight(brock, L("pewter.brock"), classes.brock, {{74,12,69,33,111}, {95,14,69,33,20,317}})
    end,
    victory = function()
        Q.say(L("pewter.i_took_you_for_granted_as"))
    end,
    retry = L("pewter.please_talk_to_me_again_to"),
    earned = function()
        Q.say(L("pewter.1_received_the_boulder_badge", G.GetPlayer().name))
        Q.say(L("pewter.thats_an_official_pok_mon_league"))
    end,
    prize = {
        flag = "gotTM34", item = items.tm34, title = L("pewter.tm34"), caption = L("pewter.rock_tomb"), jingle = items.keyItemJingle,
        full = L("pewter.you_dont_have_room_for_this"),
        before = function() Q.say(L("pewter.wait_take_this_with_you")) end,
        received = function()
            Q.say(L("pewter.a_tm_contains_a_technique_that"))
            Q.say(L("pewter.it_drops_rocks_on_the_target"))
        end,
    },
    after = function()
        Q.say(L("pewter.there_are_all_kinds_of_trainers"))
        Q.say(L("pewter.go_to_the_gym_in_cerulean"))
    end,
})

Trainer.place {npc = trainer, zone = 446, id = "beatPewterTrainer", leader = "beatBrock",
    scene = "pewter-trainer", lane = 22, dir = 3, sight = 5, name = L("pewter.liam"), class = 74,
    ai = 7, moneyRate = 15,
    party = {{74,10,69,33,111}, {27,11,8,10,111,28}},
    before = L("pewter.stop_right_there_kid_youre_still"),
    fieldText = true, defeat = L("pewter.darn_light_years_isnt_time_it"),
    after = L("pewter.youre_pretty_hot_but_not_as")}

-- Optional. He stands on the curb by the rock and watches the central path.
-- The east loop (rows 16 and 12) goes around the rock, out of his sight.
Trainer.place {npc = hiker, zone = 446, id = "beatPewterHiker", leader = "beatBrock",
    lane = 14, dir = 2, sight = 1, name = L("pewter.edwin"), class = 74,
    ai = 7, moneyRate = 15,
    party = {{74,10,69,33,111}, {111,10,69,30,39,23}},
    before = L("pewter.nobody_walks_past_my_rock"),
    fieldText = true, defeat = L("pewter.you_cracked_my_solid_rock"),
    after = L("pewter.you_could_have_gone_around")}

actors.place {id = "gym-guide", zone = 446, x = 9, z = 26, sprite = 82, dir = 2,
    talk = function()
        if state.beatBrock then
            Q.say(L("pewter.just_as_i_thought_youre_pok"))
            return
        end
        Q.say(L("pewter.hiya_i_can_tell_you_have"))
        if Q.ask(L("pewter.im_no_trainer_but_i_can")) == 1 then
            Q.say(L("pewter.all_right_lets_get_happening"))
        else
            Q.say(L("pewter.its_a_free_service_lets_get"))
        end
        Q.say(L("pewter.the_1st_pok_mon_out_in"))
    end}

-- A defeat retires the gym trainers. The exit requires the badge itself.
local P = require("mods.progression-kit.progression")
local east = P.define("pewter.east", {P.badge(BOULDER, L("pewter.boulder_badge"))})
local function closed() return not east() end
actors.onEnter(443, World.line(63, 46, 2, true, closed))
local function guide()
    Q.say(L("pewter.youre_a_trainer_right_brocks_looking"))
    local actor, move = Patrol.GetNPC("pewter-guide"), Patrol.Move
    -- Walk around the fences to the north, then head to the Gym door.
    Movement.escort {
        actor = actor, optional = true, timeout = 540,
        steps = {move.left(15), move.up(9), move.left(16), move.down(8), move.right(9)},
        waypoints = {{45, 46}, {45, 36}, {29, 36}, {29, 44}, {37, 44}},
    }
    if actor then actor:Face(2) end
    Q.say(L("pewter.if_you_have_the_right_stuff"))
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
    talk = function()
        if Q.ask(L("pewter.looking_for_brock_shall_i_walk")) ~= 1 then
            return Q.say(L("pewter.look_for_the_stone_steps_west"))
        end
        -- Leave the first westbound tile clear for the guide.
        local p = Q.player:position()
        if p.x == 59 and p.z == 45 then Q.player:walkTo(59, 46) end
        guide()
    end}
-- This campaign enables running from the start. The aide only relays Mom's note.
actors.place {id = "pewter-running-aide", zone = 443, x = 59, z = 45,
    sprite = 12576, dir = 1, when = function() return state.beatBrock end,
    talk = function()
        Q.say(L("pewter.im_professor_oaks_aide_your_mom"))
    end}
city:onStep(function(e)
    if closed() and e.x == 62 and (e.z == 46 or e.z == 47) then Q.run("pewter-guide", guide) end
end)
city:onInteract(41, 33, function() Q.say(L("pewter.pewter_museum_of_science")) end)
city:onInteract(33, 41, function() Q.say(L("pewter.pewter_city_pok_mon_gym_leader")) end)
city:onInteract(42, 56, function() Q.say(L("pewter.pewter_city_a_stone_gray_city")) end)
city:onInteract(61, 45, function() Q.say(L("pewter.notice_thieves_have_been_stealing_pok")) end)
city:onInteract(53, 51, function() Q.say(L("pewter.trainer_tips_any_pok_mon_that")) end)

actors.place {zone = 443, id = "pewter-moon", sprite = 15, x = 31, z = 37, dir = 3,
    talk = function()
        Q.say(L("pewter.some_say_clefairy_came_from_the"))
    end}
actors.place {zone = 443, id = "pewter-fan", sprite = 12, x = 43, z = 53, dir = 1,
    talk = function()
        Q.say(L("pewter.most_trainers_around_here_are_bug"))
    end}
actors.place {zone = 443, id = "pewter-gardener", sprite = 11, x = 54, z = 55, dir = 2,
    talk = function()
        if Q.ask(L("pewter.pssst_do_you_know_what_im")) == 1 then
            Q.say(L("pewter.thats_right_its_hard_work"))
        else
            Q.say(L("pewter.im_spraying_repel_to_keep_pok"))
        end
    end}
actors.place {zone = 443, id = "pewter-museum-guide", sprite = 12576, x = 44, z = 38, dir = 1,
    talk = function(actor)
        if Q.ask(L("pewter.did_you_check_out_the_museum")) == 1 then
            return Q.say(L("pewter.werent_those_fossils_from_mt_moon"))
        end
        Q.say(L("pewter.really_you_absolutely_have_to_go"))
        local move, p = Patrol.Move, Q.player:position()
        -- Leave the northbound path clear even when approached from behind.
        if p.z == 37 then Q.player:walkTo(45, 37) end
        Movement.escort {actor = actor, steps = {move.up(4), move.left(5)}, headStart = 12,
            waypoints = {{44, 38}, {44, 35}, {40, 35}, {40, 34}}}
        actor:Face(3)
        Q.say(L("pewter.its_right_here_you_have_to"))
        Q.walk(actor, {move.down(1), move.right(5), move.down(3)})
        actor:Face(1)
    end}

local north, eastHouse = Q.map(448), Q.map(449)
actors.onTalk(north:npc(0), function()
    Q.say(L("pewter.we_got_our_pok_mon_in"))
    Q.say(L("pewter.if_only_we_had_some_badges"))
end)
actors.onTalk(north:npc(1), function()
    Q.say(L("pewter.nidoran_sit"))
    G.PlayCry(32)
    Q.say(L("pewter.did_you_see_that_it_sat"))
end)
actors.place {zone = 448, id = "pewter-nidoran", sprite = 4129, x = 6, z = 8, dir = 2,
    talk = function()
        G.PlayCry(32)
        Q.say(L("pewter.nidoran_bowbow"))
    end}
-- The old Mart's doorway leads to the east house in this map.
actors.onTalk(eastHouse:npc(0), function()
    Q.say(L("pewter.looking_for_the_pok_mart_the"))
end)
actors.place {zone = 450, id = "pewter-teacher", sprite = 44, x = 10, z = 5, dir = 2,
    talk = function()
        Q.say(L("pewter.pok_mon_learn_new_moves_as"))
    end}
actors.place {zone = 450, id = "pewter-catcher", sprite = 8, x = 5, z = 8, dir = 3,
    talk = function()
        Q.say(L("pewter.its_easier_to_catch_a_pok"))
    end}

require("zones.pewter.pewter_museum")
