local L = require("campaign.kanto_text")
local speak = require("mods.actors.speaker")
local Economy = require("mods.shop-kit.economy")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("systems.services.partner_reward")
local Trainer = require("systems.trainers.trainer")
local rocket = require("characters.rocket")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local classes = require("data.classes")
local ROAD, WEST, CENTER, EAST, GROUND, DEEP = 451, 452, 453, 454, 455, 457

-- Outdoor maps share matrix coordinates.
local origins = {[ROAD] = {64, 32}, [WEST] = {128, 0}, [EAST] = {64, 64}}
local function world(zone, x, z)
    local offset = origins[zone]
    if offset then x, z = x + offset[1], z + offset[2] end
    return x, z
end
local function place(zone, id, sprite, x, z, dir, talk, when)
    x, z = world(zone, x, z)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z,
        dir = dir, talk = talk, when = when}
end

-- The native row sets the party size. Only the current battle changes teams.
-- Each NPC tracks victories independently of the row.
local boy, lass, hiker, scientist = {11, 2}, {15, 3}, {64, 74}, {73, 52}
local bug, youngster = {0x3129, classes.bugCatcher}, {0x312B, classes.youngster}
local function trainer(zone, key, kind, name, x, z, dir, range, party, before, defeat, after)
    x, z = world(zone, x, z)
    Trainer.place {zone = zone, id = key,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after, defeat = defeat}
end

local groundItem = require("systems.field.pickup")
local function pickup(zone, key, x, z, item, name)
    x, z = world(zone, x, z)
    groundItem(zone, key, x, z, item, name, {named = true})
end

trainer(ROAD, "moonRoute3_1", bug, L("moon.colton"), 22, 10, 3, 3,
    {{10,10,19,33,81}, {13,10,19,40,81}, {10,10,19,33,81}},
    L("moon.can_your_team_get_through_all"), L("moon.you_tore_through_it"), L("moon.i_caught_these_three_back_in"))
trainer(ROAD, "moonRoute3_2", boy, L("moon.ben"), 27, 8, 1, 2,
    {{19,11,50,33,39,98}, {23,11,22,35,43,40}},
    L("moon.shorts_are_the_best_for_running"), L("moon.i_ran_out_of_steam"), L("moon.watch_out_for_ekans_in_the"))
trainer(ROAD, "moonRoute3_3", lass, L("moon.janice"), 27, 13, 2, 3,
    {{16, 9, 51, 33, 28, 16}, {16, 9, 51, 33, 28, 16}},
    L("moon.were_you_looking_at_my_pidgey"), L("moon.they_both_need_a_rest"), L("moon.i_can_tell_them_apart_by"))
trainer(ROAD, "moonRoute3_4", bug, L("moon.greg"), 35, 9, 2, 3,
    {{13,9,19,40,81}, {14,9,61,106}, {10,9,19,33,81}, {11,9,61,106}},
    L("moon.my_bugs_are_about_to_change"), L("moon.maybe_tomorrow"), L("moon.kakuna_and_metapod_are_almost_ready"))
trainer(ROAD, "moonRoute3_5", lass, L("moon.sally"), 40, 8, 2, 4,
    {{19,10,50,33,39,98}, {29,10,38,45,10,39}},
    L("moon.its_a_long_way_to_the"), L("moon.that_was_quick"), L("moon.the_pok_mon_center_is_just"))
trainer(ROAD, "moonRoute3_6", youngster, L("moon.calvin"), 37, 14, 2, 3,
    {{21,14,51,64,45,43,31}},
    L("moon.one_spearow_is_all_i_need"), L("moon.just_one_wasnt_enough"), L("moon.ill_work_on_my_spearows_speed"))
trainer(ROAD, "moonRoute3_7", bug, L("moon.james"), 42, 10, 3, 2,
    {{10,11,19,33,81}, {11,11,61,106}},
    L("moon.i_train_my_bugs_on_this"), L("moon.that_was_a_steep_climb"), L("moon.butterfree_can_learn_moves_that_put"))
trainer(ROAD, "moonRoute3_8", lass, L("moon.robin"), 50, 15, 0, 2,
    {{39,14,56,47,111,1,50}},
    L("moon.my_jigglypuff_has_a_song_for"), L("moon.you_stayed_awake"), L("moon.jigglypuff_lives_in_the_grass_nearby"))
place(ROAD, "moonHiker", 48, 78, 16, 2, function()
    Q.say(L("moon.i_just_made_it_down_mt"))
end)
Q.map(ROAD):onInteract(144, 47, function() Q.say(L("moon.route_3_pewter_city_to_mt")) end)
Q.map(WEST):onInteract(150, 23, function() Q.say(L("moon.mt_moon_tunnel_to_cerulean_city")) end)
place(WEST, "moonWalker", 15, 13, 24, 3, function()
    Q.say(L("moon.i_tripped_over_a_geodude_while"))
end)

place(CENTER, "moonSalesman", 77, 4, 16, 3, function()
    if state.boughtMagikarp then Q.say(L("moon.a_deals_a_deal_no_refunds")) return end
    if Q.ask(L("moon.a_lv_5_magikarp_for_just")) ~= 1 then
        Q.say(L("moon.ill_be_here_if_you_change"))
        return
    end
    local destination, why = Economy.transaction(Economy.money, 500, function()
        return G.GivePokemon(129, 5)
    end)
    if why == "funds" then Q.say(L("moon.youll_need_500_to_buy_it")) return end
    if not destination then Q.say(L("moon.make_room_in_your_party_or")) return end
    state.boughtMagikarp = true
    partnerReward(129, L("moon.magikarp"), 5)
    if destination == "box" then return Q.say(L("moon.your_new_magikarp_was_sent_to")) end
    Q.say(L("moon.magikarp_joined_your_team"))
    if Q.ask(L("moon.would_you_like_to_give_magikarp")) ~= 1 then return end
    local mon = G.GetPartyMember(G.PartyCount())
    local name = Q.textInput(L("moon.nickname_for_magikarp"), 10)
    if not name or not name:find("%S") then return end
    if not mon or mon.species ~= 129 or not mon:Rename(name) then
        return Q.say(L("moon.that_nickname_didnt_stick_the_name"))
    end
    Q.say(L("moon.take_good_care_of_1", name))
end)

trainer(GROUND, "moonGround1", hiker, L("moon.marcos"), 15, 22, 1, 2,
    {{74,10,69,33,111,300}, {74,10,69,33,111,300}, {95,10,69,33,103,20}},
    L("moon.youre_deep_in_my_mountain_now"), L("moon.you_rock"), L("moon.that_ladder_leads_to_the_lower"))
trainer(GROUND, "moonGround2", boy, L("moon.josh"), 19, 30, 3, 3,
    {{19,10,50,33,39,98}, {19,10,50,33,39,98}, {41,10,39,141,310}},
    L("moon.i_came_here_to_catch_a"), L("moon.mine_needs_more_training"), L("moon.i_can_hear_them_even_when"))
trainer(GROUND, "moonGround3", lass, L("moon.miriam"), 41, 16, 1, 3,
    {{43, 11, 34, 71, 230}, {69, 11, 34, 22, 74, 35}},
    L("moon.does_a_plant_need_sunlight_to"), L("moon.i_think_it_does"), L("moon.the_way_out_is_on_the"))
trainer(GROUND, "moonGround4", scientist, L("moon.jovan"), 38, 47, 0, 3,
    {{81,11,42,319,33,84,48}, {100,11,43,268,33,103}},
    L("moon.careful_my_equipment_carries_a_charge"), L("moon.short_circuit"), L("moon.my_magnets_keep_picking_up_bits"))
trainer(GROUND, "moonGround5", lass, L("moon.iris"), 28, 38, 1, 2,
    {{35,14,56,45,227,47,3}},
    L("moon.i_found_a_clefairy_in_this"), L("moon.my_little_star"), L("moon.ive_heard_a_moon_stone_makes"))
trainer(GROUND, "moonGround6", bug, L("moon.kent"), 15, 38, 1, 3,
    {{13,11,19,40,81}, {14,11,61,106}},
    L("moon.looking_for_bugs_down_here_too"), L("moon.no_luck_today"), L("moon.paras_likes_dark_places_like_this"))
trainer(GROUND, "moonGround7", bug, L("moon.robby"), 44, 42, 3, 2,
    {{10,10,19,33,81}, {11,10,61,106}, {10,10,19,33,81}},
    L("moon.ill_show_you_my_best_catch"), L("moon.back_to_the_forest_for_me"), L("moon.metapod_can_take_a_lot_of"))
pickup(GROUND, "moonPotion1", 10, 34, items.potion, L("moon.a_potion"))
pickup(GROUND, "moonPotion2", 34, 40, items.potion, L("moon.a_potion"))
pickup(GROUND, "moonStone", 11, 19, 81, L("moon.a_moon_stone"))
pickup(GROUND, "moonCandy", 50, 47, 50, L("moon.a_rare_candy"))
pickup(GROUND, "moonRope", 52, 33, 78, L("moon.an_escape_rope"))
pickup(GROUND, "moonWaterGun", 19, 47, items.tm12, L("moon.tm12_water_gun"))

trainer(DEEP, "moonRocket1", rocket.male, L("moon.grunt"), 20, 31, 1, 4,
    {{19,13,50,33,39,98,158}, {41,13,39,141,310,48}},
    L("moon.youre_trespassing_on_a_team_rocket"), L("moon.you_got_past_me"), L("moon.were_here_for_the_fossils"))
trainer(DEEP, "moonRocket2", rocket.female, L("moon.grunt"), 26, 39, 1, 4,
    {{27,11,8,10,111,28}, {19,11,50,33,39,98}, {41,11,39,141,310,48}},
    L("moon.hand_over_whatever_you_found"), L("moon.keep_it"), L("moon.a_fossil_could_make_us_rich"))
trainer(DEEP, "moonRocket3", rocket.male, L("moon.grunt"), 43, 24, 0, 4,
    {{41,11,39,141,310,48}, {23,11,22,35,43,40}},
    L("moon.this_tunnel_belongs_to_team_rocket"), L("moon.who_sent_you"), L("moon.someone_beat_us_to_the_dig"))
trainer(DEEP, "moonRocket4", rocket.female, L("moon.grunt"), 45, 33, 2, 4,
    {{19,13,50,33,39,98,158}, {27,13,8,10,111,28}},
    L("moon.turn_back_you_saw_nothing"), L("moon.i_wont_forget_this"), L("moon.team_rocket_has_bigger_plans"))
pickup(DEEP, "moonHpUp", 38, 38, 45, L("moon.an_hp_up"))
pickup(DEEP, "moonMegaPunch", 43, 17, items.tm01, L("moon.tm01_mega_punch"))

local function scientistBattle(actor)
    if state.moonFossil then
        Q.say(L("moon.the_lab_on_cinnabar_island_studies"))
    elseif state.beatMoonScientist then
        Q.say(L("moon.you_pick_one_fossil_ill_take"))
    else
        local info = actor:Inspect()
        if not info then return end
        Q.say(L("moon.stop_i_dug_up_those_fossils"))
        if Trainer.fight(Q.map(DEEP):npc(info.object), L("moon.miguel"), scientist[2],
            {{88,12,1,139,1,106,50}, {100,12,43,268,33,103}, {109,12,26,139,33,123}}, {id = "moonScientist"}) then
            state.beatMoonScientist = true
            Q.say(L("moon.all_right_well_split_the_find"))
        end
    end
end
place(DEEP, "moonScientist", scientist[1], 21, 21, 3, scientistBattle)
Q.map(DEEP):onStep(function(e)
    if state.beatMoonScientist or state.moonFossil or Q.active() then return end
    if (e.x == 22 and e.z == 21) or ((e.x == 21 or e.x == 22) and e.z == 20) then
        local actor = Patrol.GetNPC("moonScientist")
        if actor then Q.run("moonScientist", function() speak(actor, scientistBattle, actor) end) end
    end
end)

local function takeOtherFossil(choseDome)
    local actor, M = Patrol.GetNPC("moonScientist"), Patrol.Move
    if actor then
        local steps = choseDome and {M.right(1), M.up(1)} or {M.up(1)}
        Q.walk(actor, steps, 90)
    end
    Q.say(L("moon.ill_keep_the_other_one_for"))
    local other = Patrol.GetNPC(choseDome and "moonHelix" or "moonDome")
    if other then other:Despawn() end
end

local function fossil(id, sprite, x, item, token, name)
    place(DEEP, id, sprite, x, 19, 1, function(actor)
        if not state.beatMoonScientist then
            local owner = Patrol.GetNPC("moonScientist")
            if owner then speak(owner, scientistBattle, owner) end
            return
        end
        if Q.ask(L("moon.take_the_1_fossil", name)) ~= 1 then return end
        if not Q.player:receiveItem(item) then Q.say(L("moon.make_room_in_your_bag_first")) return end
        state.moonFossil = token
        actor:Despawn()
        Q.say(L("moon.1_obtained_the_2_fossil", G.GetPlayer().name, name))
        Q.reward(item, L("moon.1_fossil", name), L("moon.mt_moon"), items.keyItemJingle)
        takeOtherFossil(token == "Dome")
    end, function() return not state.moonFossil end)
end
fossil("moonDome", 143, 21, items.domeFossil, "Dome", L("moon.dome"))
fossil("moonHelix", 144, 22, items.helixFossil, "Helix", L("moon.helix"))

Q.map(EAST):onInteract(70, 80, function() Q.say(L("moon.route_4_mt_moon_to_cerulean")) end)
trainer(EAST, "moonRoute4", lass, L("moon.crissy"), 40, 12, 2, 3,
    {{46,31,27,77,141,147,163}, {46,31,27,77,141,147,163}, {47,31,27,78,77,141,147}},
    L("moon.you_climbed_back_up_here_lets"), L("moon.even_my_mushrooms_wilted"), L("moon.paras_grows_mushrooms_on_its_back"))
pickup(EAST, "moonWhirlwind", 30, 14, items.tm04, L("moon.tm04_whirlwind"))

-- The two rivals west of Cerulean teach one move each, as on FireRed's Route 4.
local specialists = require("characters.move_specialists")
actors.place {zone=454, id="route4-punch", sprite=46, x=76, z=79, dir=3,
    talk=specialists.tutor("taughtMegaPunch", 5, L("moon.mega_punch"),
        L("moon.a_punch_packed_with_power_dont"), specialists.machine(5))}
-- FireRed tutor learnset for Kanto species. Black has no Mega Kick machine.
local kick = {}
for _, species in ipairs({4,5,6,7,8,9,25,26,31,34,35,36,39,40,54,55,56,57,61,62,63,64,65,66,67,68,
    76,80,94,96,97,104,105,106,107,108,112,113,115,122,124,125,126,141,143,150,151}) do
    kick[species] = true
end
actors.place {zone=454, id="route4-kick", sprite=46, x=80, z=80, dir=2,
    talk=specialists.tutor("taughtMegaKick", 25, L("moon.mega_kick"),
        L("moon.now_thats_a_kick_who_needs"),
        function(mon) return kick[mon.species] end)}
