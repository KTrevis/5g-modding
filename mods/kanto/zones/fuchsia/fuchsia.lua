local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Gym = require("mods.gym-kit.gym")
local Patrol = require("mods.actors.patrol")
local playFlute = require("systems.services.poke_flute")
local finishAlert = require("systems.field.scene_retry")(90)
local scene = require("mods.scenario-kit.scene")
local effects = require("mods.visual-effects.field")
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, gym, SOUL = Q.data, Q.map(621), 4
local actors, items = require("characters.actors"), require("data.items")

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

-- The north pose lies asleep. The others stand, once the flute has played.
local function snorlax(zone, x, z, flag)
    local extraTiles = {{x + 1, z}}
    local id = "snorlax" .. zone
    local cleared = P.define("snorlax." .. zone, {P.flag(state, flag, L("fuchsia.wake_snorlax"))})
    local function sleeping() return not cleared() end
    local barrier = World.barrier(extraTiles, sleeping)
    local refresh
    local function wake(actor)
        if not Q.player:hasItem(items.pokeFlute) then
            Q.say(L("fuchsia.a_sleeping_pok_mon_fills_the"))
            return
        end
        if G.PartyCount() == 0 then return Q.say(L("fuchsia.bring_a_pok_mon_before_you")) end
        if Q.ask(L("fuchsia.play_the_pok_flute")) ~= 1 then return end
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
                if result ~= G.OUTCOME_CAUGHT then Q.say(L("fuchsia.snorlax_wanders_off_to_find_a")) end
            end
        elseif G.Zone() == zone then
            if actor:IsValid() then actor:Face(0) else refresh() end
        end
    end
    refresh = actors.place {zone = zone, id = id, x = x, z = z, dir = 0, sprite = 12566,
        when = sleeping, talk = wake}
    actors.onEnter(zone, barrier)
    for _, tile in ipairs(extraTiles) do
        Q.map(zone):onInteract(tile[1], tile[2], function()
            local actor = Patrol.GetNPC(id)
            if actor then wake(actor) end
        end, sleeping)
    end
end
-- The sprite is two tiles wide. The actor owns the west tile and the other
-- one shares its collision and interaction. As in FireRed, the first blocks
-- the junction with Route 11 and the second the gap between the bushes.
snorlax(524, 268, 256, "clearedRoute12Snorlax")
snorlax(536, 53, 203, "clearedRoute16Snorlax")

actors.place {zone = 629, id = "pondAngler", x = 10, z = 6, dir = 1, sprite = 12574, talk = function()
    if state.gotGoodRod then return Q.say(L("fuchsia.try_the_pond_behind_my_house")) end
    if Q.ask(L("fuchsia.i_have_a_spare_good_rod")) ~= 1 then
        return Q.say(L("fuchsia.even_on_a_quiet_day_i"))
    end
    if not Q.player:receiveItem(items.goodRod) then return Q.say(L("fuchsia.make_room_in_your_bag_first")) end
    state.gotGoodRod = true
    Q.reward(items.goodRod, L("fuchsia.good_rod"), L("fuchsia.fishing"), items.keyItemJingle)
    Q.say(L("fuchsia.you_received_the_good_rod"))
end}

actors.place {zone = 621, id = "fuchsiaGuide", x = 13, z = 20, dir = 1, sprite = 82, talk = function()
    if state.beatKoga then return Q.say(L("fuchsia.you_saw_through_kogas_tricks")) end
    Q.say(L("fuchsia.invisible_walls_divide_the_room_keep"))
    Q.say(L("fuchsia.koga_relies_on_poison_bring_antidotes"))
end}
local function plaque()
    Q.say(L("fuchsia.fuchsia_city_pok_mon_gym_leader"))
    if state.beatKoga then Q.say(L("fuchsia.your_name_is_on_the_list")) end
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
trainer(1, 14, 18, 1, 2, L("fuchsia.nate"), {{96,34,15,29,139,96,94}, {64,34,28,115,105,248,272}},
    L("fuchsia.follow_the_pendulum_with_your_eyes"), L("fuchsia.you_kept_your_eyes_on_the"))
trainer(2, 4, 9, 2, 2, L("fuchsia.kirk"), {{96,31,15,29,139,96,94}, {96,31,15,29,139,96,94}, {64,31,28,60,115,105,248}, {96,31,15,29,139,96,94}},
    L("fuchsia.guess_which_ball_holds_my_kadabra"), L("fuchsia.its_the_third_one_every_time"))
trainer(3, 16, 13, 2, 3, L("fuchsia.harry"), {{96,34,15,29,139,96,94}, {97,34,15,93,29,139,96}},
    L("fuchsia.you_found_the_gap_can_you"), L("fuchsia.koga_is_just_a_few_steps"))
trainer(4, 15, 6, 1, 2, L("fuchsia.phil"), {{28,34,8,28,40,163,129}, {24,34,22,40,44,137,103}},
    L("fuchsia.my_partners_track_you_by_scent"), L("fuchsia.glass_walls_cant_hide_your_trail"))
trainer(5, 6, 8, 2, 2, L("fuchsia.edgar"), {{24,33,22,40,44,137,103}, {28,33,8,28,40,163,129}, {24,33,22,40,44,137,103}},
    L("fuchsia.arbok_can_feel_your_footsteps"), L("fuchsia.even_i_have_to_tiptoe_around"))
trainer(6, 4, 18, 1, 2, L("fuchsia.kayden"), {{97,38,15,29,139,96,94}},
    L("fuchsia.one_wrong_turn_and_youre_in"), L("fuchsia.try_the_far_right_side"))

actors.place {zone = 621, id = "koga", sprite = 12562, x = 9, z = 14, dir = 1,
    when = require("systems.trainers.vs_seeker").home(5),
    talk = Gym.leader {
        id = "beatKoga", badge = SOUL, region = region, receiveBadge = registry.receiveBadge,
        challenge = function(actor)
            Q.say(L("fuchsia.koga_you_found_your_way_through"))
            return Trainer.fight(gym:npc(actor:Inspect().object), L("fuchsia.koga"), classes.koga, {{109,37,26,120,124,108,92}, {89,39,1,107,124,151,92}, {109,37,26,120,124,108,92}, {110,43,26,33,124,108,92}})
        end,
        victory = function()
            Q.say(L("fuchsia.koga_you_struck_before_the_poison"))
        end,
        retry = L("fuchsia.koga_come_back_for_your_badge"),
        earned = function() Q.say(L("fuchsia.you_received_the_soul_badge_you")) end,
        prize = {
            flag = "gotTM06", item = items.tm06, title = L("fuchsia.tm06"), caption = L("fuchsia.toxic"), jingle = items.keyItemJingle,
            full = L("fuchsia.koga_make_room_in_your_bag"),
            received = function() Q.say(L("fuchsia.you_received_tm06_toxic_its_poison")) end,
        },
        after = function() Q.say(L("fuchsia.koga_a_patient_trainer_can_turn")) end,
    }}

-- Outdoor placements use the city's matrix origin (64, 320).
local city = Q.map(620)
local function sign(x, z, line)
    city:onInteract(64 + x, 320 + z, function() Q.say(line) end)
end
sign(13, 56, L("fuchsia.fuchsia_gym_leader_koga_master_of"))
sign(39, 55, L("fuchsia.safari_zone_wardens_home"))
sign(30, 31, L("fuchsia.safari_game_admission_500_take_up"))
sign(34, 42, L("fuchsia.safari_zone_office_ask_us_about"))
sign(39, 42, L("fuchsia.fuchsia_city_the_park_is_just"))
sign(43, 34, L("fuchsia.voltorb_if_it_looks_like_a"))
sign(49, 34, L("fuchsia.chansey_its_eggs_are_a_gift"))
sign(25, 34, L("fuchsia.kangaskhan_look_for_a_second_face"))
sign(46, 40, L("fuchsia.slowpoke_it_fishes_with_the_tip"))
sign(25, 42, L("fuchsia.lapras_a_gentle_swimmer_that_carries"))
city:onInteract(83, 354, function()
    if state.moonFossil == "Dome" then Q.say(L("fuchsia.omanyte_this_ancient_swimmer_lived_in"))
    elseif state.moonFossil == "Helix" then Q.say(L("fuchsia.kabuto_its_hard_shell_kept_it"))
    else Q.say(L("fuchsia.a_fossil_exhibit_is_coming_soon")) end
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
resident(620, "parkKid", 8, 98, 365, L("fuchsia.i_thought_there_were_two_kangaskhan"), 2)
resident(620, "parkVisitor", 14, 101, 371, L("fuchsia.the_warden_dropped_something_in_the"), 3)
resident(620, "parkFriend", 18, 88, 377, L("fuchsia.erik_wheres_sara_i_told_her"), 3, "turn")
resident(624, "parkClerk", 24, 6, 6, L("fuchsia.the_far_side_of_the_park"))
resident(624, "parkScout", 36, 12, 8, L("fuchsia.head_east_first_then_loop_around"), 0)
resident(626, "parkNeighbour", 26, 10, 6, L("fuchsia.the_zoo_lets_you_see_rare"))
resident(627, "billGrandpa", 28, 10, 6, L("fuchsia.my_grandson_bill_lives_up_on"), 2)
resident(628, "pondNeighbour", 21, 10, 6, L("fuchsia.my_neighbor_keeps_spare_fishing_rods"), 2)
resident(620, "park-voltorb-fan", 14, 105, 355, L("fuchsia.see_that_pok_ball_in_the"), 0)
resident(620, "park-regular", 8, 91, 360, L("fuchsia.the_zoos_free_if_you_want"), 3)
resident(624, "park-warden-fan", 28, 17, 8, L("fuchsia.we_call_the_warden_slowpoke_they"), 2)
resident(624, "park-researcher", 73, 14, 6, L("fuchsia.the_warden_keeps_fossils_of_extinct"), 2)
resident(627, "bill-family", 26, 5, 5, L("fuchsia.the_safari_zone_warden_is_still"), 3)
resident(627, "bill-student", 8, 4, 8, L("fuchsia.bill_keeps_all_his_pok_mon"), 3)
actors.place {zone=620, id="park-janine", sprite=14, x=89, z=374, dir=2,
    when=function() return state.leagueChampion end,
    talk=function() Q.say(L("fuchsia.dad_keeps_asking_who_will_guard")) end}

local specialists = require("characters.move_specialists")
actors.place {zone = 620, id = "park-substitute", sprite = 18, x = 101, z = 355, dir = 2,
    talk = specialists.tutor("taughtSubstitute", 164, L("fuchsia.substitute"),
        L("fuchsia.substitute_uses_some_of_your_pok"), specialists.machine(164))}
actors.place {zone = 628, id = "move-deleter", sprite = 28, x = 5, z = 5, dir = 3, talk = specialists.forget}
