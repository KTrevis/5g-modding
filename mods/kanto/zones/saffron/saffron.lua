local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("systems.services.partner_reward")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("characters.actors"), require("data.items")
local rocket, encounterMusic = require("characters.rocket"), require("systems.trainers.encounter_music")
local CITY, DOJO = 473, 476

-- The Silph guard moves earlier, when Fuji returns. The other guards stay
-- until Giovanni leaves. Close the door cells as well as their approaches.
local P = require("mods.progression-kit.progression")
local free = P.define("saffron.city", {P.flag(state, "beatSilphBoss", L("saffron.defeat_giovanni_at_silph_co"))})
local function occupied() return not free() end
local function citizen(id, x, z, sprite, dir, text, when)
    actors.place {zone = CITY, id = id, x = x, z = z, sprite = sprite, dir = dir,
        when = when, talk = function() Q.say(text) end}
end
actors.onEnter(CITY, World.barrier({{48,12}, {17,26}, {38,26}}, occupied))
citizen("saffron-gym", 48, 13, rocket.male[1], 1,
    L("saffron.no_challengers_today_our_boss_is"), occupied)
citizen("saffron-copycat", 17, 27, rocket.female[1], 1,
    L("saffron.that_kid_copied_my_voice_and"), occupied)
citizen("saffron-bird", 38, 27, rocket.male[1], 1,
    L("saffron.were_checking_every_letter_that_leaves"), occupied)
citizen("saffron-north", 33, 18, rocket.male[1], 3,
    L("saffron.two_gyms_one_of_them_lost"), occupied)
citizen("saffron-east", 54, 41, rocket.female[1], 0,
    L("saffron.dont_stop_here_i_have_a"), occupied)
citizen("saffron-west", 5, 30, rocket.male[1], 1,
    L("saffron.the_boss_wants_the_presidents_new"), occupied)
citizen("saffron-south", 24, 53, rocket.female[1], 3,
    L("saffron.the_guards_let_you_in_ill"), occupied)

citizen("saffron-engineer", 5, 30, 73, 1, L("saffron.back_to_the_lab_weve_got"), free)
citizen("saffron-staff", 24, 53, 52, 3, L("saffron.the_president_is_safe_have_you"), free)
citizen("saffron-worker", 54, 41, 53, 0, L("saffron.i_can_finally_walk_to_work"), free)
citizen("saffron-owner", 33, 18, 44, 1, L("saffron.my_pidgeot_brought_word_that_the"), free)
citizen("saffron-pidgeot", 34, 18, 4114, 1, L("saffron.pidgeot_keeeyah"), free)
citizen("saffron-fan", 15, 28, 0x312B, 3, L("saffron.copycat_collects_pok_dolls_theres_a"), free)

-- Four lines of sight span the mat. The master also intercepts visitors
-- trying to walk around him to either of the gifts.
local dojo = Q.map(DOJO)
local function karate(index, x, z, dir, range, name, party, before, after)
    local flag = index == 0 and "beatKarateMaster" or "beatDojo" .. index
    local function challenge(actor)
        if not state[flag] and not state.beatKarateMaster then
            local info = actor:Inspect()
            if not info then return end
            Q.say(name .. ": " .. before)
            if not Trainer.fight(dojo:npc(info.object), name, 51, party, {id = flag}) then return end
            state[flag] = true
            if index == 0 then
                for i = 1, 4 do state["beatDojo" .. i] = true end
            end
        end
        if index == 0 and state.dojoGift then
            Q.say(L("saffron.train_together_every_day_a_good"))
        else
            Q.say(name .. ": " .. after)
        end
    end
    actors.place {zone = DOJO, id = flag, sprite = 12575, x = x, z = z, dir = dir, talk = challenge}
    if index ~= 0 then
        Trainer.watch(dojo, flag, x, z, dir, range, challenge, function() return state.beatKarateMaster end, false, 12575)
        return
    end
    dojo:onStep(function(e)
        if state[flag] or Q.active() then return end
        if not (e.x == x and e.z == z + 1 or e.z == z and math.abs(e.x - x) == 1) then return end
        local actor = Patrol.GetNPC(flag)
        if actor then Q.run(flag, function()
            local facing = e.x == x and dir or (e.x < x and 2 or 3)
            local restore = encounterMusic(12575)
            if actor:ApproachPlayer(1, facing) then challenge(actor) end
            if restore then restore() end
            if actor:IsValid() then actor:Face(dir) end
        end) end
    end)
end

karate(1, 3, 8, 3, 4, L("saffron.aaron"), {{57,36,72,116,69,99,238,item=241}},
    L("saffron.try_to_keep_up_with_my"), L("saffron.i_left_myself_wide_open"))
karate(2, 3, 11, 3, 4, L("saffron.mike"), {{56,31,72,154,116,69,238,item=241}, {56,31,72,154,116,69,238,item=241}, {57,31,72,154,116,69,99,item=241}},
    L("saffron.step_onto_the_mat_and_show"), L("saffron.good_footwork_beats_brute_force"))
karate(3, 9, 9, 2, 3, L("saffron.hideki"), {{66,32,62,69,193,279,233,item=241}, {67,32,62,2,69,193,279,item=241}},
    L("saffron.keep_your_eyes_on_my_partner"), L("saffron.not_even_a_flinch"))
karate(4, 9, 12, 2, 3, L("saffron.hitoshi"), {{66,31,62,69,193,279,233,item=241}, {56,31,72,154,116,69,238,item=241}, {57,31,72,154,116,69,99,item=241}},
    L("saffron.welcome_to_the_fighting_dojo"), L("saffron.our_master_trains_at_the_far"))
karate(0, 6, 5, 1, 1, L("saffron.koichi"), {{106,37,7,116,136,170,193,item=241}, {107,37,51,9,8,7,327,item=241}},
    L("saffron.my_two_partners_have_trained_together"),
    L("saffron.you_earned_a_partner_choose_one"))

local function partner(x, species, id, name)
    actors.place {zone = DOJO, id = id, sprite = 110, x = x, z = 4, dir = 1,
        when = function() return state.dojoGift ~= species end,
        talk = function(actor)
            if not state.beatKarateMaster then Q.say(L("saffron.ask_the_master_first")) return end
            if state.dojoGift then Q.say(L("saffron.the_other_pok_mon_will_stay")) return end
            if Q.ask(L("saffron.choose_1_as_your_partner", name)) ~= 1 then return end
            local destination = G.GivePokemon(species, 25)
            if not destination then Q.say(L("saffron.make_room_in_your_party_or")) return end
            state.dojoGift = species
            actor:Despawn()
            partnerReward(species, name, 25)
            Q.say(destination == "box" and L("saffron.to_box", name) or L("saffron.to_party", name))
        end}
end
partner(5, 106, "dojo-Hitmonlee", L("saffron.hitmonlee"))
partner(7, 107, "dojo-Hitmonchan", L("saffron.hitmonchan"))

-- Extra toy counter at the Pokémon Center, separate from both native shops.
actors.place {zone = 492, id = "saffron-toys", sprite = 77, x = 5, z = 15, dir = 3,
    talk = Shop.counter {
        prompt = L("saffron.would_you_like_a_pok_doll"),
        offers = {{item = items.pokeDoll, label = L("saffron.pok_doll"), price = 1000}},
        success = L("saffron.heres_your_pok_doll_copycat_collects"),
        funds = L("saffron.you_need_1_000_to_buy"),
        failed = L("saffron.no_room_heres_your_money_back"),
    }}

local function resident(zone, id, x, z, sprite, text, dir)
    actors.place {zone = zone, id = id, x = x, z = z, sprite = sprite, dir = dir or 1,
        talk = function() Q.say(text) end}
end
-- The line is under construction. Visitors can already see the train.
resident(981, "station-attendant", 15, 10, 75,
    L("saffron.the_magnet_train_will_take_you"))
resident(981, "station-worker", 9, 15, 67,
    L("saffron.i_set_this_clock_by_the"), 2)
resident(981, "station-passenger", 18, 5, 24,
    L("saffron.my_daughters_in_johto_when_the"), 3)
resident(982, "platform-worker", 12, 15, 67,
    L("saffron.mind_the_barrier_were_checking_the"), 0)
Q.map(981):onInteract(15, 8, function()
    Q.say(L("saffron.saffron_city_to_goldenrod_city_under"))
end)
Q.map(982):onInteract(17, 11, function()
    Q.say(L("saffron.the_doors_are_closed_there_are"))
end)

actors.onTalk(Q.map(474):npc(0), function()
    Q.say(L("saffron.my_daughter_is_upstairs_shes_so"))
end)
resident(474, "copycat-father", 4, 5, 24, L("saffron.i_bought_her_a_pok_doll"), 3)
resident(474, "copycat-chansey", 11, 6, 4210, L("saffron.chansey_chaan"), 2)
resident(475, "copycat-doduo", 5, 6, 4181, L("saffron.doduo_copy_copy"))
local room = Q.map(475)
room:onInteract(4, 3, function() Q.say(L("saffron.copycat_has_a_list_of_the")) end)
for x = 6, 7 do
    room:onInteract(x, 4, function() Q.say(L("saffron.a_tiny_doll_is_tucked_under")) end)
end
actors.onTalk(room:npc(0), function()
    if state.gotTM31 then
        Q.say(L("saffron.copycat_stop_copying_me_hey_thats"))
        return
    end
    Q.say(L("saffron.copycat_hi_im_1_how_was", G.GetPlayer().name))
    if not player:hasItem(items.pokeDoll) then
        Q.say(L("saffron.i_can_copy_almost_anything_except"))
        return
    end
    if Q.ask(L("saffron.copycat_a_pok_doll_will_you")) ~= 1 then return end
    local ok, why = Shop.buy({item=items.tm31, price=1}, Shop.items(items.pokeDoll))
    if not ok then
        if why == "inventory" then Q.say(L("saffron.heres_your_doll_back_make_room")) end
        return
    end
    state.gotTM31 = true
    Q.say(L("saffron.copycat_now_your_pok_mon_can"))
    Q.reward(items.tm31, L("saffron.tm31"), L("saffron.mimic"), items.keyItemJingle)
end)

actors.onTalk(Q.map(493):npc(0), function()
    if state.gotTM29 then Q.say(L("saffron.psychic_can_lower_your_opponents_specia")) return end
    Q.say(L("saffron.mr_psychic_dont_tell_me_why"))
    if not player:hasItem(items.tm29) and not player:receiveItem(items.tm29) then
        Q.say(L("saffron.i_see_a_very_full_bag"))
        return
    end
    state.gotTM29 = true
    Q.say(L("saffron.you_received_tm29_it_teaches_psychic"))
    Q.reward(items.tm29, L("saffron.tm29"), L("saffron.psychic"), items.keyItemJingle)
end)

local post = Q.map(479)
actors.onTalk(post:npc(0), function() Q.say(L("saffron.a_letter_came_from_the_pok")) end)
resident(479, "saffron-pidgey", 5, 7, 4112, L("saffron.pidgey_coo"), 3)
resident(479, "saffron-mail", 6, 5, 14, L("saffron.my_pidgey_delivers_messages_copycat_sen"), 2)
post:onInteract(8, 6, function() Q.say(L("saffron.trainers_collect_all_eight_gym_badges")) end)
local club = Q.map(478)
-- The Trainers Club follows Kanto's League result, including after a reload.
local fanIndex = 0
local function fan(before, after)
    local index = fanIndex
    fanIndex = fanIndex + 1
    local bit = 1 << index
    return function()
        if not state.leagueChampion then return Q.say(before) end
        if not state.clubMeet then
            state.clubMeet = true
            Q.say(L("saffron.everyone_look_the_new_champion_has"))
        end
        if (state.clubSupport or 0) & bit ~= 0 then return Q.say(after) end
        local wins = state.returnWins or 0
        if wins < index then
            Q.say(before)
            return Q.say(L("saffron.i_follow_the_return_matches_win", (index-wins)))
        end
        state.clubSupport = (state.clubSupport or 0) | bit
        Q.say(after)
        Q.say(L("saffron.you_have_a_new_supporter"))
    end
end
actors.onTalk(club:npc(0), fan(L("saffron.the_dojo_trains_fighting_types_psychic"),
    L("saffron.did_you_see_the_champions_battles")))
actors.onTalk(club:npc(1), fan(L("saffron.at_the_gym_the_floor_panels"),
    L("saffron.i_watched_you_battle_all_the")))
local function member(id, sprite, x, z, dir, before, after)
    actors.place {zone=478, id="club-" .. id, sprite=sprite, x=x, z=z, dir=dir, talk=fan(before, after)}
end
member("sabrina", 9, 5, 4, 2, L("saffron.i_want_to_be_just_like"),
    L("saffron.youre_the_champion_could_you_show"))
member("brock", 10, 3, 5, 3, L("saffron.brocks_my_hero_he_never_loses"),
    L("saffron.champion_could_you_autograph_my_shorts"))
member("gentleman", 44, 10, 4, 0, L("saffron.keep_winning_and_soon_everyone_here"),
    L("saffron.i_had_the_pleasure_of_watching"))
member("rocker", 30, 12, 6, 2, L("saffron.i_love_the_way_lt_surge"),
    L("saffron.i_knew_youd_win_i_kept"))
member("beauty", 21, 11, 8, 2, L("saffron.some_trainers_look_their_best_in"),
    L("saffron.i_was_cheering_so_loudly_when"))
member("dojo", 46, 5, 8, 0, L("saffron.my_master_trains_in_the_dojo"),
    L("saffron.congratulations_champion_im_still_rooti"))
local house = Q.map(480)
actors.onTalk(house:npc(0), function()
    Q.say(occupied() and L("saffron.i_hope_everyone_at_silph_co") or L("saffron.my_husband_is_home_from_silph"))
end)
actors.onTalk(house:npc(1), function() Q.say(L("saffron.mr_psychic_lives_to_the_south")) end)
