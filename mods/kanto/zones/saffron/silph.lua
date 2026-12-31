local L = require("campaign.kanto_text")
local slidingGate = require("systems.field.sliding_gate")
local lighting = require("systems.field.field_lighting")
local cutscene = require("mods.cutscene-kit.cutscene")
local Patrol = require("mods.actors.patrol")
local healParty = require("systems.services.heal_party")
local Trainer = require("systems.trainers.trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("characters.actors")
local rocket, items = require("characters.rocket"), require("data.items")

-- Stairs, lift entrances and warp panels are native connections. The lift
-- panel handles return trips. A double security door has one reader.
local function door(index, floor, x, z, width)
    local open
    local reader = width==2 and {x-1,z+1} or {x+1,z-1}
    -- The side shutter retracts north. Keep its reader on the adjacent
    -- wall so it stays visible throughout the opening animation.
    open = slidingGate {
        key="silphDoor" .. index, zone=480 + floor, x=x, z=z, width=width,
        panels=width==2 and {{x+.5,z+.75,-1.25,0}, {x+1.5,z+.8125,1.25,0}}
                         or {{x+.6875,z+.8125,0,-1.75}},
        reader=reader, silentLatch=true,
        inspect=function()
            local valid = Q.player:hasItem(items.cardKey)
            lighting.shot(reader[1],reader[2],10,function(camera,_,glow)
                if not camera then return end
                cutscene.wait(18)
                Mod.Game.PlaySound(1367)
                cutscene.animate(22,function(t)
                    glow(valid and 0x28ff86 or 0xff241a, 2, 8, math.min(200,t*40,(23-t)*32), 0, -6)
                end)
                local player = Q.player:position()
                if player then
                    camera.pan(player.x,player.z,10)
                    cutscene.wait(18)
                end
            end)
            if not valid then
                return Q.say(L("silph.the_security_light_is_red_you"))
            end
            open()
            Q.say(L("silph.the_reader_beeps_your_card_key"))
        end,
    }
end
door(1, 2, 18, 8, 2)
door(2, 2, 18, 15, 2)
door(3, 3, 26, 12, 1)
door(4, 3, 37, 12, 1)
door(5, 4, 26, 16, 2)
door(6, 4, 37, 11, 2)
door(7, 5, 25, 9, 1)
door(8, 5, 25, 18, 1)
door(9, 5, 36, 13, 1)
door(10, 6, 22, 15, 1)
door(11, 7, 28, 8, 2)
door(12, 7, 41, 7, 2)
door(13, 7, 42, 13, 2)
door(14, 8, 24, 10, 1)
door(15, 9, 14, 10, 1)
door(16, 9, 24, 16, 1)
door(17, 9, 33, 6, 2)
door(18, 9, 33, 12, 2)
door(19, 10, 19, 11, 2)
door(20, 11, 12, 16, 2)

local groundItem = require("systems.field.pickup")
local function pickup(index, floor, x, z, item, name)
    local flag = index == 7 and "gotCardKey" or "silphItem" .. index
    groundItem(480 + floor, flag, x, z, item, name, {
        key = index == 7 and {title = L("silph.card_key"), location = L("silph.silph_co")},
        full = L("silph.your_bag_is_full_leave_this"),
    })
end
pickup(1, 3, 25, 10, 25, L("silph.a_hyper_potion"))
pickup(2, 4, 25, 13, 27, L("silph.a_full_heal"))
pickup(3, 4, 26, 11, 29, L("silph.a_max_revive"))
pickup(4, 4, 27, 12, 78, L("silph.an_escape_rope"))
pickup(5, 5, 19, 18, items.tm09, L("silph.tm09_take_down"))
pickup(6, 5, 22, 9, 46, L("silph.a_protein"))
pickup(7, 5, 40, 21, items.cardKey, L("silph.the_card_key"))
pickup(8, 6, 19, 14, 45, L("silph.an_hp_up"))
pickup(9, 6, 18, 17, 60, L("silph.an_x_accuracy"))
pickup(10, 7, 17, 12, 49, L("silph.a_calcium"))
pickup(11, 7, 47, 11, items.tm03, L("silph.tm03_swords_dance"))
pickup(12, 10, 9, 15, function()
    -- Before the swap Giovanni gave Fissure, even if this ball was still here.
    if Q.player:hasItem(items.tm27) then return items.tm26, L("silph.tm26_earthquake") end
    return items.tm27, L("silph.tm27_fissure")
end)
pickup(13, 10, 10, 17, 50, L("silph.a_rare_candy"))
pickup(14, 10, 12, 15, 48, L("silph.a_carbos"))

local function hidden(zone, x, z, flag, item, title, label)
    groundItem(zone, flag, x, z, item, label, {hidden = true, title = title, full = L("silph.your_bag_is_full")})
end
hidden(485, 30, 4, "silphElixir", 40, L("silph.elixir"), L("silph.an_elixir_under_the_desk"))
hidden(489, 14, 15, "silphMaxPotion", 24, L("silph.max_potion"), L("silph.a_max_potion_behind_the_bed"))

local scientist, juggler = {73, 52}, {54, 32}
local m, f = rocket.male, rocket.female
local function trainer(index, floor, x, z, dir, range, role, name, party, before, after)
    local flag, zone = "silphTrainer" .. index, 480 + floor
    Trainer.place {zone = zone, id = flag, x = x, z = z, dir = dir, sprite = role[1],
        when = function() return not state.beatSilphBoss end, sight = range,
        name = name, class = role[2], party = party, fieldText = true, before = before, after = after}
end

trainer(1, 2, 18, 18, 3, 3, scientist, L("silph.connor"), {{88,26,1,103,107,124,50}, {110,26,26,108,124,123,33}, {109,26,26,108,124,123,120}, {110,26,26,108,124,123,33}},
    L("silph.the_labs_closed_for_a_little"), L("silph.i_should_have_checked_the_ventilation"))
trainer(2, 2, 41, 18, 1, 3, scientist, L("silph.jerry"), {{81,28,42,48,49,86,209}, {100,28,43,103,49,209,120}, {82,28,42,48,49,86,209}},
    L("silph.how_did_you_get_past_security"), L("silph.those_warp_panels_put_us_all"))
trainer(3, 2, 33, 13, 0, 2, m, L("silph.grunt"), {{104,29,69,43,116,155,99}, {41,29,39,48,44,17,109}},
    L("silph.team_rocket_runs_this_place_now"), L("silph.i_was_supposed_to_watch_the"))
trainer(4, 2, 42, 11, 0, 2, f, L("silph.grunt"), {{42,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {20,25,50,39,98,158,184}, {41,25,39,310,48,44,17}},
    L("silph.think_you_can_handle_a_whole"), L("silph.even_the_bats_are_hiding_from"))

trainer(5, 3, 42, 9, 2, 3, m, L("silph.grunt"), {{20,28,50,39,98,158,184}, {97,28,15,50,93,29,139}, {20,28,50,39,98,158,184}},
    L("silph.the_next_room_is_off_limits"), L("silph.theres_a_panel_to_the_seventh"))
trainer(6, 3, 20, 12, 1, 2, scientist, L("silph.jose"), {{101,29,43,209,49,103,33}, {110,29,26,108,124,123,33}},
    L("silph.a_visitor_just_in_time_for"), L("silph.i_need_a_new_test_plan"))
trainer(7, 4, 33, 19, 3, 4, f, L("silph.grunt"), {{66,29,62,2,69,193,279}, {96,29,15,93,29,139,96}},
    L("silph.were_taking_every_last_prototype"), L("silph.the_storeroom_still_needs_a_card"))
trainer(8, 4, 37, 8, 2, 3, scientist, L("silph.rodney"), {{101,33,43,103,49,209,120}},
    L("silph.this_power_cell_has_a_nasty"), L("silph.i_can_hear_it_humming_through"))
trainer(9, 4, 56, 16, 0, 4, m, L("silph.grunt"), {{23,28,22,40,44,137,103}, {41,28,39,48,44,17,109}, {104,28,69,29,43,116,155}},
    L("silph.you_picked_the_wrong_panel"), L("silph.how_did_you_find_this_little"))

trainer(10, 5, 32, 20, 1, 1, m, L("silph.grunt"), {{24,33,22,40,44,137,103}},
    L("silph.whats_that_shining_behind_you"), L("silph.someone_dropped_a_key_down_this"))
trainer(11, 5, 29, 6, 3, 3, scientist, L("silph.beau"), {{82,26,42,209,86,49,48}, {109,26,26,108,124,123,33}, {110,26,26,108,124,123,33}, {81,26,42,209,86,49,48}},
    L("silph.i_sold_our_research_to_the"), L("silph.dont_tell_the_president"))
trainer(12, 5, 41, 13, 0, 2, juggler, L("silph.dalton"), {{64,29,28,50,60,115,105}, {122,29,43,115,345,227,60}},
    L("silph.watch_my_hands_which_ball_comes"), L("silph.you_saw_right_through_my_trick"))
trainer(13, 5, 53, 7, 0, 3, f, L("silph.grunt"), {{97,33,15,93,29,139,96}},
    L("silph.youre_getting_sleepy"), L("silph.no_luck_youre_still_wide_awake"))
trainer(14, 6, 39, 5, 1, 3, f, L("silph.grunt"), {{66,29,62,2,69,193,279}, {67,29,62,2,69,193,279}},
    L("silph.clear_the_way_weve_got_heavy"), L("silph.i_could_use_a_hand_with"))
trainer(15, 6, 26, 11, 1, 3, scientist, L("silph.taylor"), {{100,25,43,209,49,103,33}, {109,25,26,108,124,123,33}, {82,25,42,86,49,48,84}, {81,25,42,86,49,48,84}, {109,25,26,108,124,123,120}},
    L("silph.i_know_every_trick_these_machines"), L("silph.that_wasnt_in_the_manual"))
trainer(16, 6, 34, 17, 2, 4, m, L("silph.grunt"), {{41,28,39,48,44,17,109}, {41,28,39,48,44,17,109}, {42,28,39,48,44,17,109}},
    L("silph.the_whole_floor_belongs_to_us"), L("silph.those_workers_wont_tell_us_a"))

trainer(17, 7, 30, 4, 1, 2, m, L("silph.grunt"), {{20,26,50,184,158,98,39}, {24,26,22,137,44,40,43}, {109,26,26,108,124,123,33}, {42,26,39,17,44,310,48}},
    L("silph.im_guarding_the_offices"), L("silph.the_employees_are_still_inside"))
trainer(18, 7, 20, 13, 1, 3, scientist, L("silph.joshua"), {{101,29,43,103,49,209,120}, {89,29,1,50,124,107,103}},
    L("silph.did_the_board_send_you_to"), L("silph.my_lab_notes_are_a_mess"))
trainer(19, 7, 41, 5, 2, 4, f, L("silph.grunt"), {{104,29,69,43,116,155,99}, {104,29,69,43,116,155,99}},
    L("silph.did_you_come_up_in_the"), L("silph.the_boss_is_across_the_building"))
trainer(20, 7, 41, 15, 3, 4, m, L("silph.grunt"), {{27,29,8,111,28,40,163}, {28,29,8,111,28,40,163}},
    L("silph.you_stepped_right_into_my_patrol"), L("silph.this_panel_goes_back_to_the"))

trainer(21, 8, 47, 4, 2, 5, m, L("silph.grunt"), {{20,26,50,39,98,158,184}, {41,26,39,48,44,17,109}, {42,26,39,310,48,44,17}, {19,26,50,39,98,158,116}},
    L("silph.you_cant_sneak_past_me"), L("silph.so_much_for_my_lookout_post"))
trainer(22, 8, 28, 5, 1, 2, scientist, L("silph.parker"), {{88,29,1,50,124,107,103}, {101,29,43,103,49,209,120}},
    L("silph.the_boss_promised_me_my_own"), L("silph.maybe_i_should_have_asked_for"))
trainer(23, 8, 29, 17, 3, 5, f, L("silph.grunt"), {{110,28,26,123,120,124,108}, {42,28,39,48,44,17,109}, {109,28,26,123,120,124,108}},
    L("silph.a_little_smoke_should_slow_you"), L("silph.i_lost_sight_of_the_panel"))
trainer(24, 9, 13, 6, 0, 2, f, L("silph.grunt"), {{96,28,15,93,29,139,96}, {88,28,1,50,124,107,103}, {66,28,62,2,69,193,279}},
    L("silph.no_breaks_until_we_have_the"), L("silph.the_rest_area_is_just_downstairs"))
trainer(25, 9, 38, 16, 1, 2, scientist, L("silph.ed"), {{100,28,43,209,49,103,33}, {109,28,26,108,124,33,123}, {82,28,42,209,86,49,48}},
    L("silph.i_wont_let_you_interrupt_our"), L("silph.the_president_refused_to_sign_over"))
trainer(26, 9, 27, 18, 0, 5, m, L("silph.grunt"), {{42,28,39,48,44,17,109}, {96,28,15,93,29,139,96}, {97,28,15,50,93,29,139}},
    L("silph.you_look_tired_let_me_help"), L("silph.the_room_with_the_beds_is"))

trainer(27, 10, 7, 13, 3, 4, m, L("silph.grunt"), {{67,33,62,69,193,279,233}},
    L("silph.hands_off_our_supplies"), L("silph.fine_leave_me_here_to_count"))
trainer(28, 10, 9, 7, 2, 2, scientist, L("silph.travis"), {{81,29,42,48,49,86,209}, {109,29,26,123,120,124,108}},
    L("silph.youre_too_young_to_be_on"), L("silph.i_wish_i_had_your_nerve"))
trainer(29, 11, 23, 12, 0, 5, f, L("silph.grunt"), {{19,25,50,39,98,158,116}, {19,25,50,39,98,158,116}, {41,25,39,310,48,44,17}, {19,25,50,39,98,158,116}, {23,25,22,40,44,137,103}},
    L("silph.end_of_the_line_theres_no"), L("silph.you_need_a_warp_panel_to"))
trainer(30, 11, 9, 17, 0, 5, m, L("silph.grunt"), {{104,32,69,43,116,155,99}, {96,32,15,29,139,96,94}, {105,32,69,43,116,155,99}},
    L("silph.nobody_gets_past_me_to_the"), L("silph.the_office_is_still_locked"))

local interview = require("systems.field.field_journal").interview
local function staff(floor, x, z, sprite, dir, before, after, when)
    local function talk() Q.say(state.beatSilphBoss and after or before) end
    local page = sprite == 73 and ({[5]=11, [8]=12})[floor]
    actors.place {zone = 480 + floor, id = "silphStaff-" .. floor .. "-" .. x .. "-" .. z,
        x = x, z = z, dir = dir, sprite = sprite, when = when, talk = page and interview(page, talk) or talk}
end

local lobby = Q.map(481)
local function reception()
    Q.say(state.beatSilphBoss and L("silph.welcome_back_the_president_is_expecting")
        or L("silph.team_rocket_took_over_the_offices"))
end
actors.onTalk(lobby:npc(0), reception)
-- Both sides of the L-shaped counter are within earshot.
for x = 21, 23 do lobby:onInteract(x, 7, reception) end
lobby:onInteract(21, 6, reception)
actors.place {id = "silphTechnician", zone = 482, x = 23, z = 4, dir = 1, sprite = 53,
    talk = function()
        if state.gotTM36 then
            Q.say(L("silph.self_destruct_makes_the_user_faint"))
            return
        end
        if not Q.player:receiveItem(items.tm36) then Q.say(L("silph.make_room_in_your_bag_for")) return end
        state.gotTM36 = true
        Q.say(L("silph.this_tm_was_meant_for_our"))
        Q.reward(items.tm36, L("silph.tm36"), L("silph.self_destruct"))
        Q.say(L("silph.self_destruct_knocks_out_the_user"))
    end}
local specialists = require("characters.move_specialists")
actors.place {zone = 482, id = "silph-tutor", x = 21, z = 5, dir = 3, sprite = 74,
    talk = specialists.tutor("taughtThunderWave", 86, L("silph.thunder_wave"),
        L("silph.thunder_wave_paralyzes_its_target_it"), specialists.machine(86))}
staff(3, 47, 13, 52, 2, L("silph.our_card_key_works_on_every"), L("silph.im_changing_every_door_code_tomorrow"))
staff(4, 28, 5, 52, 1, L("silph.the_storeroom_is_just_south_of"), L("silph.the_supplies_are_safe_now"))
staff(5, 34, 13, 52, 2, L("silph.the_key_went_missing_in_the"), L("silph.did_you_find_the_card_key"))
staff(5, 20, 7, 73, 1, L("silph.our_own_researchers_let_them_in"), L("silph.ill_rebuild_the_lab_with_people"))
staff(6, 40, 9, 52, 0, L("silph.their_boss_wants_our_prototype"), L("silph.our_work_belongs_to_everyone"))
staff(6, 41, 9, 53, 0, L("silph.theyre_after_a_ball_that_never"), L("silph.we_can_get_back_to_testing"))
staff(6, 39, 13, 52, 1, L("silph.i_hid_the_blueprints"), L("silph.time_to_get_the_blueprints_back"))
staff(6, 31, 9, 52, 1, L("silph.the_lift_doesnt_reach_the_presidents"), L("silph.i_can_use_the_lift_in"))
staff(6, 32, 12, 53, 2, L("silph.try_the_warp_panel_behind_the"), L("silph.you_found_the_right_panel"))
staff(7, 27, 10, 53, 1, L("silph.theyre_searching_every_desk"), L("silph.thanks_for_getting_us_out_of"))
staff(7, 29, 14, 52, 0, L("silph.one_of_our_people_is_hiding"), L("silph.i_hope_that_lapras_is_all"))
staff(7, 26, 14, 52, 0, L("silph.if_they_seize_this_floor_they"), L("silph.the_west_wing_is_safe_again"))
staff(8, 21, 5, 52, 1, L("silph.the_panels_can_take_you_past"), L("silph.those_panels_saved_us"))
staff(8, 48, 9, 73, 2, L("silph.a_colleague_is_helping_the_injured"), L("silph.the_rest_room_is_still_open"))
actors.place {id = "silphMedic", zone = 489, x = 16, z = 16, sprite = 51, dir = 1,
    talk = function()
        if state.beatSilphBoss then return Q.say(L("silph.you_got_everyone_out_safely_thank")) end
        Q.say(L("silph.take_a_break_ill_look_after"))
        healParty()
        Q.say(L("silph.your_team_is_feeling_better_now"))
    end}
staff(10, 17, 17, 53, 3, L("silph.please_help_the_president_upstairs"), L("silph.hed_like_to_thank_you_in"))

local function liberate()
    if not state.beatSilphBoss then return end
    for i = 1, 30 do
        local actor = Patrol.GetNPC("silphTrainer" .. i)
        if actor then actor:Despawn() end
    end
end
return {liberate = liberate}
