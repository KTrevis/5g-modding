local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Trainer = require("characters.actors"), require("systems.trainers.trainer")
local s = Q.data
local function person(zone,id,sprite,x,z,text,when,dir)
    actors.place {zone=zone,id="west-"..id,sprite=sprite,x=x,z=z,dir=dir or 1,when=when,
        talk=type(text)=="function" and text or function() Q.say(text) end}
end
local journal=require("systems.field.field_journal")
local function witness(zone,id,sprite,x,z,title,text,when,dir)
    local i=#journal.notes+1
    journal.notes[i]={zone,title,sprite,x,z,text}
    person(zone,id,sprite,x,z,journal.interview(i),when,dir)
end
local function linked() return s.seviiNetwork==7 end
local function safe() return (s.lostelleStage or 0)>=4 or (s.seviiTrip or 0)>=2 end
local function quiet() return s.seviiTrip~=1 or (s.lostelleStage or 0)>=3 end

-- Treasure Beach, Kindle Road and Bond Bridge share their island matrices.
-- Swimmers approach the player only across water. Garrett stays one tile
-- farther offshore and sees one tile farther to cover the same beach.
-- Avoid placing swimmers directly below a bank (see maps/audit_people.py).
local woman, man, belt, girl, crush = {12578,85},{12577,84},{46,51},{31,49},{47,64}
local function rival(zone,name,x,z,kind,team,before,after,when,partner,dir,swims,sight)
    local id="west-"..name:lower()
    name=L("sevii_west.name."..name)
    local _,battle=Trainer.place {zone=zone,id=id,x=x,z=z,dir=dir or 1,sight=sight or 2,stationary=not swims,
        name=partner and name.." & "..L("sevii_west.name."..partner.name) or name,class=kind[2],sprite=kind[1],
        party=team,double=partner~=nil,before=before,after=after,when=when}
    if partner then
        local function talk(actor) battle(actor,partner.before) end
        local second=partner.name:lower()
        person(zone,second,partner.sprite,x+1,z,talk)
        Trainer.watch(Q.map(zone),"west-"..second,x+1,z,1,2,talk,function() return s[id] end,true,partner.sprite)
    end
end

rival(810,"Amara",8,167,woman,{{86,36,47,45,196,62,156},{86,36,47,45,196,62,156},{87,36,47,196,62,156,329}},L("sevii_west.race_me_to_the_sandbar"),L("sevii_west.the_spring_must_run_under_this"),function() return not s.seviiArrival end,nil,3,true)
rival(810,"Maria",46,34,woman,{{117,37,38,108,43,55,239},{117,37,38,108,43,55,239}},L("sevii_west.watch_that_wave"),L("sevii_west.there_goes_my_waterproof_makeup"),nil,nil,2,true)
rival(810,"Abigail",52,134,woman,{{54,35,6,50,93,103,244},{54,36,6,50,93,103,244},{55,37,6,50,93,103,244}},L("sevii_west.i_could_use_a_break_from"),L("sevii_west.i_need_a_cap_like_yours"),nil,nil,1,true)
rival(810,"Finn",42,41,man,{{121,38,35,229,105,129,109}},L("sevii_west.the_clouds_are_racing_us"),L("sevii_west.you_can_see_the_whole_sky"),nil,nil,3,true)
rival(810,"Garrett",53,88,man,{{90,35,75,333,48,62,182},{91,35,75,110,48,62,182},{8,38,67,44,229,182,240}},L("sevii_west.ever_tried_racing_a_pok_mon"),L("sevii_west.try_swimming_beside_your_partner_next"),nil,nil,2,false,3)
rival(810,"Tommy",45,27,{63,29},{{118,33,33,48,30,175,31},{118,33,33,48,30,175,31},{119,35,33,48,30,175,31},{119,35,33,48,30,175,31},{119,35,33,48,30,175,31}},L("sevii_west.somethings_tugging_my_line"),L("sevii_west.i_lost_the_match_and_the"))
rival(810,"Sharon",44,72,crush,{{56,37,72,116,69,238,207,item=241}, {57,37,72,116,69,99,238,item=241}},L("sevii_west.spar_with_me_before_i_head"),L("sevii_west.i_like_the_way_you_time"))
rival(810,"Tanya",50,114,crush,{{106,38,7,116,136,170,193,item=241}, {107,38,51,8,7,327,5,item=241}},L("sevii_west.show_me_your_strongest_move"),L("sevii_west.another_hundred_kicks_before_dinner"))
rival(810,"Shea",43,87,belt,{{66,38,62,193,279,233,66,item=241}, {67,38,62,69,193,279,233,item=241}},L("sevii_west.thats_my_tenth_lap_your_turn"),L("sevii_west.i_should_have_saved_a_little"))
rival(810,"Hugh",49,86,belt,{{66,37,62,193,279,233,66,item=241}, {67,37,62,69,193,279,233,item=241}},L("sevii_west.see_my_new_gloves"),L("sevii_west.a_good_fit_matters_as_much"))
rival(810,"Bryce",44,93,{30,50},{{33,36,38,40,30,270,31},{20,36,50,98,158,184,228},{28,36,8,28,40,163,129}},L("sevii_west.refill_your_flask_before_we_fight"),L("sevii_west.the_water_tastes_different_near_the"))
rival(810,"Claire",46,120,girl,{{52,35,53,44,6,185,103},{52,35,53,44,6,185,103},{25,35,9,104,21,85,97},{35,35,56,107,111,118,322}},L("sevii_west.can_we_finish_before_lunch"),L("sevii_west.i_ate_half_my_picnic_on"))
rival(810,"Mik",45,122,{46,51},{{67,39,62,69,193,279,233,item=241},{57,39,72,116,69,99,238,item=241}},L("sevii_west.my_sister_covers_my_blind_side"),L("sevii_west.we_need_to_work_on_our"),nil,
    {name="Kia",sprite=47,before=L("sevii_west.my_brother_and_i_train_as")})

rival(812,"Nikki",29,28,{84,65},{{69,37,34,78,51,230,75},{70,37,34,77,78,51,230}},L("sevii_west.try_to_spot_my_partner_among"),L("sevii_west.the_forest_is_just_north_of"))
rival(812,"Violet",91,29,{84,65},{{1,36,65,79,75,230,74},{2,36,65,77,79,75,230},{2,36,65,77,79,75,230}},L("sevii_west.can_you_hear_the_leaves_rustle"),L("sevii_west.careful_on_the_bridge_sound_carries"))
rival(812,"Amira",37,31,girl,{{60,34,11,55,3,240,34},{61,35,11,55,3,240,34},{60,34,11,55,3,240,34}},L("sevii_west.my_float_doubles_as_a_battle"),L("sevii_west.poliwag_loves_those_little_pools"))
rival(812,"Alexis",68,29,girl,{{120,34,35,293,129,61,107},{120,34,35,293,129,61,107},{98,34,52,106,341,23,12},{98,34,52,106,341,23,12}},L("sevii_west.guess_who_hides_in_the_spray"),L("sevii_west.i_always_get_soaked_first"))
rival(812,"Tisha",49,22,woman,{{99,38,52,106,341,23,12}},L("sevii_west.last_one_into_the_water_loses"),L("sevii_west.something_nibbled_my_swimsuit_id_better"),nil,nil,1,true)
rival(812,"Joy",100,29,{9,16},{{35,37,56,111,118,322,236},{35,37,56,111,118,322,236}},L("sevii_west.my_twin_knows_what_im_thinking"),L("sevii_west.we_both_picked_the_same_plan"),nil,
    {name="Meg",sprite=9,before=L("sevii_west.joy_and_i_can_battle_together")})

person(810,"grandfather",28,19,143,function()
    if linked() then return Q.say(L("sevii_west.my_granddaughter_traded_with_hoenn_this")) end
    if s.seviiDetour or (s.seviiTrip or 0)>1 then return Q.say(L("sevii_west.even_this_far_out_at_sea")) end
    Q.say(L("sevii_west.celio_keeps_our_computers_running_were"))
end,nil,3)
person(810,"sun",44,24,139,L("sevii_west.come_to_thaw_out_even_the"))
person(812,"woman3",26,115,27,L("sevii_west.this_is_our_busiest_island_i"),quiet,3)
person(812,"boy3",8,119,36,L("sevii_west.im_training_doduo_in_berry_forest"),quiet,3)
person(812,"doduo",4181,120,36,function() G.PlayCry(84) Q.say(L("sevii_west.doduo_kwee_kwee")) end,quiet,2)

-- Local ferries all lead to the same deck. The purser checks passes before departure.
local boarding = require("systems.travel.ferry_boarding")
for i=1,3 do
    local board,zone,x,z=boarding(i+1,-1)
    person(zone,"sailor"..i,12571,x,z,function()
        if not s.seviiTrip or s.seviiTrip==0 then return Q.say(L("sevii_west.ask_bill_about_a_pass_before")) end
        if Q.ask(L("sevii_west.board_the_ferry_pick_your_destination"))~=1 then return end
        if not board() then Q.say(L("sevii_west.the_gangway_is_busy_you_can")) end
    end,nil,3)
end
person(810,"shells",153,16,149,L("sevii_west.i_comb_treasure_beach_after_the"),nil,2)
local function riders() return not quiet() end
person(812,"port-biker1",12573,117,74,L("sevii_west.kanto_riders_vrrrooom_my_engines_so"),riders,3)
person(812,"port-biker2",12573,126,74,L("sevii_west.hey_whos_paying_for_the_gangs"),riders,2)

-- The nurse and the two sales staff downstairs belong to the native Center.
person(829,"pallet",8,5,16,L("sevii_west.you_came_from_pallet_town_ive"),nil,3)
person(829,"volcano",64,11,12,L("sevii_west.mt_ember_has_been_quiet_for"),nil,2)
person(829,"trade",31,9,15,function()
    Q.say(linked() and L("sevii_west.i_traded_with_my_boyfriend_in")
        or L("sevii_west.my_boyfriend_lives_too_far_away"))
end,nil,3)
person(833,"gamer",10,9,15,L("sevii_west.lostelles_dad_collects_rare_stones_he"),nil,3)
person(833,"bug",12,5,16,L("sevii_west.ive_been_chasing_bugs_all_the"),nil,2)
person(838,"tide",56,11,12,L("sevii_west.the_current_between_islands_is_too"),nil,2)
person(838,"crush",15,5,16,L("sevii_west.a_berry_fell_right_into_my"),nil,3)
person(838,"news",67,9,15,function()
    Q.say(s.seviiDetour and L("sevii_west.i_checked_my_pc_on_the") or L("sevii_west.the_crew_says_theyre_fixing_the"))
end,nil,3)
person(831,"couple1",28,4,8,L("sevii_west.every_clear_morning_i_take_my"),nil,3)
person(831,"couple2",29,9,8,L("sevii_west.when_did_the_volcano_last_erupt"),nil,2)
person(832,"home",15,10,6,L("sevii_west.my_friends_want_to_move_to"))
person(841,"friend",154,4,8,function()
    Q.say(safe() and L("sevii_west.im_going_to_play_with_lostelle")
        or L("sevii_west.im_not_lostelle_have_you_checked"))
end)
witness(842,"fan",56,4,8,L("sevii_west.sabrina_and_the_spoon"),L("sevii_west.sabrina_in_saffron_city_can_move"),nil,3)
person(842,"spoon",24,9,8,L("sevii_west.bend_bend_nothing_do_you_think"),nil,2)
person(843,"fishing",84,10,6,L("sevii_west.i_bought_this_place_for_the"))
person(844,"ghost",44,4,8,L("sevii_west.i_tell_my_son_there_are"),nil,3)
person(844,"child",8,9,8,L("sevii_west.dad_made_up_those_ghosts_i"))
person(845,"berry-girl",9,4,7,L("sevii_west.my_fingers_are_purple_now_everyone"))
person(840,"department",31,10,6,L("sevii_west.could_this_whole_shop_really_fit"),nil,2)
person(840,"medicine",12,9,9,L("sevii_west.we_often_use_berries_from_the"),nil,0)
person(840,"relief",30,3,6,function()
    Q.say(quiet() and L("sevii_west.im_glad_those_bikers_left_before") or L("sevii_west.those_bikers_are_making_the_windows"))
end,nil,3)

person(889,"spa-elder",28,10,31,L("sevii_west.the_warmest_spot_is_in_the"),nil,3)
person(889,"chowder",24,19,32,L("sevii_west.i_have_a_bowl_of_chowder"),nil,2)
witness(889,"bruno",46,15,34,L("sevii_west.bruno_at_the_spa"),L("sevii_west.bruno_sometimes_comes_here_to_rest"),nil,0)
person(889,"spring",29,18,31,L("sevii_west.the_mineral_water_keeps_my_skin"))
person(889,"spa-entry",18,13,35,L("sevii_west.a_hot_soak_is_just_what"),nil,3)
local fx,soaked=require("mods.visual-effects.field"),false
Q.map(889):onEnter(function() soaked=false end)
Q.map(889):onStep(function(e)
    if not soaked and e.x==15 and e.z==32 then
        Q.run("west-spring",function()
            soaked=true
            -- FireRed's Ember Spa heals behind a white fade, with no jingle.
            if not fx.run(26,function(t,rect)
                rect(-256,0,896,216,0xffffff,math.min(255,t*26,(27-t)*26))
                if t==13 then Q.player:heal() end
            end) then Q.player:heal() end
            Q.say(L("sevii_west.the_water_is_perfectly_warm_it"))
            Q.say(L("sevii_west.you_and_your_pok_mon_were"))
        end)
    end
end)

-- Expand by one visit at a time even when the first visit is after the League.
local aisles={
    {{item=3,label=L("sevii_west.great_ball"),price=600},{item=26,label=L("sevii_west.super_potion"),price=700}},
    {{item=2,label=L("sevii_west.ultra_ball"),price=1200},{item=25,label=L("sevii_west.hyper_potion"),price=1200}},
    {{item=23,label=L("sevii_west.full_restore"),price=3000},{item=28,label=L("sevii_west.revive"),price=1500}},
    {{item=51,label=L("sevii_west.pp_up"),price=9800},{item=52,label=L("sevii_west.zinc"),price=9800}},
}
local welcome={
    L("sevii_west.my_brother_and_i_just_opened"),
    L("sevii_west.thanks_for_finding_lostelle_our_friends"),
    L("sevii_west.a_champion_at_my_stall_the"),
    L("sevii_west.the_hoenn_link_opened_up_new"),
}
local function shopLevel()
    local unlocked=linked() and 4 or (safe() and (s.leagueChampion and 3 or 2) or 1)
    return math.min(unlocked,(s.westShop or 0)+1)
end
local Shop=require("mods.shop-kit.shop")(Q)
local counters={}
for i=1,4 do
    local offers={}
    for j=1,i do for _,row in ipairs(aisles[j]) do offers[#offers+1]=row end end
    counters[i]=Shop.counter{prompt=L("sevii_west.what_would_you_like"),offers=offers,success=L("sevii_west.thanks_for_shopping_on_two_island"),
        funds=L("sevii_west.you_need_more_money"),failed=L("sevii_west.check_the_space_in_your_bag")}
end
local level
Q.map(811):onEnter(function() level=shopLevel() end)
person(811,"stall",77,37,50,function()
    level=level or shopLevel()
    if (s.westShop or 0)<level then
        Q.say(welcome[level])
        s.westShop=level
    end
    counters[level]()
end)
person(811,"seller",26,39,50,L("sevii_west.the_shopkeepers_brother_works_at_the"),function() return shopLevel()>=2 end,2)
witness(811,"beauty",84,44,44,L("sevii_west.bruno_on_two_island"),L("sevii_west.i_saw_bruno_carrying_his_own"),function() return shopLevel()>=3 end)
person(811,"collector",73,35,52,L("sevii_west.i_check_this_stall_after_every"),function() return shopLevel()>=4 end,3)
person(811,"stall-sailor",12571,33,57,L("sevii_west.the_brothers_who_started_this_stall"),nil,3)
person(811,"jumper",8,46,57,L("sevii_west.lostelle_picks_berries_on_three_island"),nil,2)
person(811,"cape-boy",30,26,58,L("sevii_west.the_teacher_at_cape_brink_wants"),nil,0)

Q.map(837):onInteract(7,5,function() Q.say(L("sevii_west.rare_stones_gleam_inside_the_display")) end)

local function sign(zone,x,z,line)
    Q.map(zone):onInteract(x,z,function() Q.say(line) end)
end
sign(810,22,142,L("sevii_west.one_island_follow_the_steam_north"))
sign(810,23,135,L("sevii_west.pok_mon_net_center_regional_links"))
sign(810,45,68,L("sevii_west.ember_spa_look_for_an_ether"))
sign(810,40,124,L("sevii_west.kindle_road_check_the_trail_three"))
sign(811,16,49,L("sevii_west.fast_current_stay_ashore_no_fishing"))
sign(811,37,54,L("sevii_west.two_island_visit_the_market_stall"))
sign(811,47,57,L("sevii_west.joyful_game_corner"))
sign(812,121,50,L("sevii_west.three_island_a_zinc_is_hidden"))
sign(812,104,28,L("sevii_west.bond_bridge_tread_softly_as_you"))
sign(812,27,26,L("sevii_west.berry_forest_ahead_leave_some_fruit"))
sign(887,10,35,L("sevii_west.berry_forest_watch_out_for_wild"))

-- All sixteen actor slots are in use on One and Three Island. Their signposts
-- give precise directions to hidden tiles instead of using additional balls.
local pickup=require("systems.field.pickup")
pickup(810,"westEther",44,71,38,L("sevii_west.an_ether"),{hidden=true})
pickup(810,"westRepel",43,106,77,L("sevii_west.a_max_repel"),{hidden=true})
pickup(810,"westCarbos",43,117,48,L("sevii_west.a_carbos"),{hidden=true})
pickup(812,"westZinc",118,43,52,L("sevii_west.a_zinc"),{hidden=true})
pickup(811,"westRevive",48,56,28,L("sevii_west.a_revive"))
pickup(887,"westMaxEther",10,13,39,L("sevii_west.a_max_ether"))
pickup(887,"westHeal",27,14,27,L("sevii_west.a_full_heal"))
pickup(887,"westMaxElixir",12,46,41,L("sevii_west.a_max_elixir"))

-- These small trees grow back on the next visit, like the temporary trees
-- in the scenario. Leave a path to Lostelle even without a Cut user.
local moves=require("systems.field.field_moves")
local trees={
    {811,44,56}, {812,119,28}, {812,87,30}, {812,97,27},
    {887,16,13}, {887,25,13}, {887,31,23}, {887,39,30}, {887,46,31},
    {887,45,33}, {887,19,49}, {887,25,36}, {887,14,37}, {887,10,38},
}
local cut={}
Mod.On("route.change",function() cut={} end)
Mod.On("game.new",function() cut={} end)
Mod.On("save.load",function() cut={} end)
for i,t in ipairs(trees) do
    actors.place {zone=t[1],id="west-tree-"..i,sprite=moves.cutTreeSprite,x=t[2],z=t[3],dir=1,
        when=function() return not cut[i] and (t[1]~=812 or quiet()) end,
        talk=function(actor)
            if moves.cut() and actor:Despawn() then
                cut[i]=true
                Q.say(L("sevii_west.the_path_is_clear"))
            end
        end}
end
