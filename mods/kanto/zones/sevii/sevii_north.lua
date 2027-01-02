local L = require("campaign.kanto_text")
-- Mt. Ember, Four Island and the Seven Island trail.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Patrol, healParty = require("mods.actors.patrol"), require("systems.services.heal_party")
local actors, Trainer = require("characters.actors"), require("systems.trainers.trainer")
local s, seven = Q.data, Q.map(816)
local function resident(zone,id,sprite,x,z,text,when,dir)
    return actors.place {zone=zone,id="north-"..id,sprite=sprite,x=x,z=z,dir=dir or 1,when=when,
        talk=type(text)=="function" and text or function() Q.say(text) end}
end
local function sign(zone,x,z,text)
    Q.map(zone):onInteract(x,z,function() Q.say(text) end)
end

-- Seven Island uses a single matrix for two trails and the ruins. Swap
-- actors on the empty bend between the trails, releasing old slots first.
local groups = {n={},s={}}
local sector, pending
local function region(z) return z<104 and "n" or "s" end
actors.onEnter(816,function()
    local p=Q.player:position()
    if not p then return false end
    sector,pending=region(p.z),nil
end)
local function update()
    pending=nil
    for _,key in ipairs({sector=="n" and "s" or "n",sector}) do
        for _,refresh in ipairs(groups[key]) do
            if refresh()==false then pending=true end
        end
    end
end
seven:onStep(function(e)
    local key=region(e.z)
    if sector~=key then sector=key update() end
end)
seven:onIdle(function() if pending then update() end end)
local function active(key)
    if key~="m" then return function() return sector==key end end
end
local function walker(key,i,sprite,x,z,text)
    groups[key][i]=resident(816,key..i,sprite,x,z,text,active(key))
end
local function duel(key,i,x,z,dir,name,sprite,class,party,before,after,partner)
    local id="north-"..key..i
    local when=active(key)
    local refresh,challenge=Trainer.place {zone=key=="m" and 870 or 816,id=id,x=x,z=z,dir=dir,
        sight=2,stationary=true,when=when,sprite=sprite,class=class,name=name,
        double=partner~=nil,party=party,before=before,after=after}
    if key~="m" then groups[key][i]=refresh end
    if not partner then return end
    local function talk(actor) challenge(actor,partner[2]) end
    walker(key,i+1,partner[1],x+1,z,talk)
    Trainer.watch(seven,"north-"..key..(i+1),x+1,z,1,2,talk,function() return not when() or s[id] end,true,partner[1])
end

duel("m",1,17,36,1,L("sevii_north.logan"),36,24,{{102,37,34,79,77,78,93}, {103,40,34,121,23,93,95}},
    L("sevii_north.this_grove_grows_in_volcanic_ash"), L("sevii_north.the_first_shower_turns_all_that"))
duel("m",2,16,48,1,L("sevii_north.beth"),37,25,{{69,38,34,78,51,230,75}, {44,38,34,78,79,51,236}, {44,38,34,78,79,51,236}},
    L("sevii_north.stand_downwind_my_partners_are_flowerin"), L("sevii_north.that_scent_carries_all_the_way"))
duel("m",3,22,42,1,L("sevii_north.jocelyn"),47,64,{{107,38,51,8,7,327,5,item=241}, {107,38,51,8,7,327,5,item=241}},
    L("sevii_north.one_glove_for_the_heat_and"), L("sevii_north.sometimes_they_trade_gloves_to_fool"))

duel("n",4,50,24,1,L("sevii_north.dario"),183,35,{{203,52,39,242,60,316,97}},
    L("sevii_north.i_can_see_the_tower_reflected"), L("sevii_north.my_partner_can_see_it_even"))
duel("n",5,48,41,1,L("sevii_north.rodette"),184,36,{{177,48,28,101,109,273,248}, {96,48,15,94,50,244,248}, {97,50,15,94,95,244,248}},
    L("sevii_north.do_you_dream_in_letters_i"), L("sevii_north.the_dreams_started_when_i_visited"))
duel("n",6,47,75,1,L("sevii_north.miah"),14,5,{{182,50,34,230,78,345,80}, {182,50,34,230,78,345,80}},
    L("sevii_north.follow_the_scent_of_flowers"), L("sevii_north.my_team_prefers_dancing_to_hiking"))
duel("n",7,54,80,1,L("sevii_north.mason"),54,32,{{100,47,43,129,113,209,49}, {204,47,5,191,117,229,36}, {100,47,43,129,113,209,49}, {204,47,5,191,117,229,153}},
    L("sevii_north.catch_wait_which_one_did_i"), L("sevii_north.next_time_ill_juggle_empty_pok"))
duel("n",8,48,85,0,L("sevii_north.nicolas"),36,24,{{70,51,34,75,51,230,35}, {71,51,34,75,51,79,78}},
    L("sevii_north.those_leaves_look_sharp_can_you"), L("sevii_north.i_wear_thick_gloves_when_we"))
duel("n",9,52,90,1,L("sevii_north.madeline"),37,25,{{44,51,34,80,51,230,77}, {45,51,34,80,236,51,78}},
    L("sevii_north.is_your_team_ready_for_pollen"), L("sevii_north.carry_a_handkerchief_in_the_canyon"))
duel("n",10,44,96,1,L("sevii_north.eve_jon"),31,49,{{55,50,13,93,103,244,154}, {54,50,13,103,244,154,56}},
    L("sevii_north.we_met_by_this_very_stream"), L("sevii_north.neither_of_us_remembers_who_won"),{30,L("sevii_north.two_ducks_against_two_of_yours")})

duel("s",1,78,115,1,L("sevii_north.cyndy"),47,64,{{57,48,72,69,99,238,207,item=241}, {237,48,22,229,68,97,197,item=241}, {67,48,62,279,233,66,238,item=241}},
    L("sevii_north.i_ran_all_the_way_here"), L("sevii_north.maybe_i_should_rest_before_the"))
duel("s",2,67,120,1,L("sevii_north.evan"),36,24,{{28,48,8,40,163,129,154}, {108,48,20,35,50,21,103}, {217,49,62,156,163,173,37}},
    L("sevii_north.careful_where_you_step_the_sand"), L("sevii_north.sandslash_digs_a_bed_every_time"))
duel("s",3,72,125,1,L("sevii_north.jackson"),36,24,{{114,49,34,21,72,20,275}, {102,49,34,93,77,140,115}, {103,49,34,93,121,79,23}},
    L("sevii_north.take_a_look_at_the_roots"), L("sevii_north.my_tangela_blends_right_in"))
duel("s",4,80,130,1,L("sevii_north.katelyn"),37,25,{{113,52,30,121,111,107,135}},
    L("sevii_north.we_carry_enough_supplies_for_two"), L("sevii_north.chansey_always_packs_an_extra_egg"))
duel("s",5,74,145,1,L("sevii_north.leroy"),30,50,{{112,47,69,36,32,350,184}, {80,48,20,94,29,133,50}, {115,47,48,146,44,203,179}, {67,48,62,238,233,279,69}, {217,50,62,163,185,173,156}},
    L("sevii_north.five_different_ways_to_cross_a"), L("sevii_north.the_long_way_round_gave_us"))
duel("s",6,78,155,1,L("sevii_north.michelle"),31,49,{{53,47,7,163,103,185,44}, {87,47,47,58,36,196,45}, {38,48,18,53,109,261,288}, {78,48,50,340,97,83,36}, {203,50,39,242,60,23,316}},
    L("sevii_north.i_race_the_tide_to_the"), L("sevii_north.you_beat_me_there_today"))
duel("s",7,72,110,1,L("sevii_north.lex_nya"),30,50,{{241,52,47,34,208,45,111}, {128,52,22,37,30,228,207}},
    L("sevii_north.hear_those_hooves_here_comes_the"), L("sevii_north.time_to_let_them_graze"),{26,L("sevii_north.stay_together_and_watch_our_flanks")})
duel("s",10,47,180,2,L("sevii_north.brandon"),64,74,{{95,50,69,225,201,21,231}},
    L("sevii_north.a_stone_just_moved_behind_you"), L("sevii_north.onix_keeps_rearranging_my_excavation"))
duel("s",11,60,175,2,L("sevii_north.benjamin"),64,74,{{74,48,69,89,350,205,120}, {75,48,69,89,350,88,120}, {75,48,69,89,350,88,120}},
    L("sevii_north.help_me_sort_these_rocks_by"), L("sevii_north.they_keep_climbing_out_of_the"))
duel("s",12,118,175,3,L("sevii_north.edgard"),28,33,{{235,50,20,252,245,182,98}},
    L("sevii_north.hold_that_pose_i_need_a"), L("sevii_north.smeargle_paints_faster_than_i_do"))
duel("s",13,135,185,0,L("sevii_north.clifford"),44,76,{{105,49,69,155,99,206,37}, {55,49,13,93,103,244,154}},
    L("sevii_north.a_battle_among_the_ruins_what"), L("sevii_north.i_must_bring_a_folding_chair"))

local journal = require("systems.field.field_journal")
local function testimony(zone,title,sprite,x,z,text)
    local i=#journal.notes+1
    journal.notes[i]={zone,title,sprite,x,z,text}
    return journal.interview(i)
end
local dolls=testimony(813,L("sevii_north.loreleis_dolls"),9,39,39,
    L("sevii_north.i_peeked_into_loreleis_house_her"))
local lapras=testimony(813,L("sevii_north.first_partners"),46,29,37,
    L("sevii_north.lorelei_has_left_for_the_league"))
local bruno=testimony(816,L("sevii_north.the_sparring_ledge"),46,72,135,
    L("sevii_north.bruno_and_brawly_used_to_train"))
local moves=require("characters.move_specialists")
-- Body Slam has no machine in Black. Keep the legacy tutor eligibility
-- for the Kanto and Johto species encountered on the islands.
local slamFamilies={
    {1,9},{19,20},{23,40},{45,47},{50,68},{71,71},{74,80},{83,89},{94,99},{104,108},
    {111,115},{122,122},{124,128},{130,131},{133,136},{138,141},{143,143},{147,162},
    {167,168},{172,176},{179,181},{183,186},{190,190},{194,197},{199,199},{203,206},
    {208,210},{213,214},{216,222},{225,226},{228,232},{234,234},{236,249},
}
local function slam(mon)
    local id=mon.species
    if id>251 then return (G.SpeciesLearns(id,mon.form,34,0) or 0)>0 end
    for _,range in ipairs(slamFamilies) do
        if id>=range[1] and id<=range[2] then return true end
    end
    return false
end
walker("n",1,30,46,60,moves.tutor("northDance",14,L("sevii_north.swords_dance"),
    L("sevii_north.keep_the_rhythm_steady_swords_dance"),moves.machine(14)))
walker("n",2,46,50,55,L("sevii_north.our_oldest_story_says_the_islands"))
walker("n",3,73,55,60,L("sevii_north.the_tower_draws_visitors_north_south"))
walker("s",9,46,72,135,bruno)
resident(870,"blaster",64,36,48,moves.tutor("northExplosion",153,L("sevii_north.explosion"),
    L("sevii_north.explosion_knocks_out_the_user_always"),moves.machine(153)))
resident(851,"slam",18,4,8,moves.tutor("northSlam",34,L("sevii_north.body_slam"),
    L("sevii_north.bend_your_knees_when_you_land"),slam),nil,3)
resident(851,"cushion",18,10,8,L("sevii_north.oof_my_brother_calls_that_practice"),nil,2)
resident(813,"dolls",9,39,39,dolls,nil,2)
resident(813,"snow",18,35,35,L("sevii_north.a_handful_of_clean_ice_from"),nil,3)
resident(813,"neighbor",46,29,37,function()
    if s.seviiNetwork==7 then return lapras() end
    Q.say(L("sevii_north.lorelei_is_back_when_the_city"))
end,nil,2)
sign(813,21,34,L("sevii_north.four_island_a_warm_welcome_at"))
sign(813,42,38,L("sevii_north.loreleis_house_please_wipe_your_feet"))
sign(816,57,59,L("sevii_north.seven_island_the_canyon_trail_starts"))
sign(816,48,18,L("sevii_north.trainer_tower_race_the_clock_in"))
sign(816,42,40,L("sevii_north.trainer_tower_ahead_follow_the_north"))
sign(816,54,96,L("sevii_north.sevault_canyon_rest_before_you_cross"))
sign(816,80,161,L("sevii_north.tanoby_ruins_seven_chambers_across_the"))

local pickup=require("systems.field.pickup")
local function ball(i,zone,x,z,item,label)
    pickup(zone,"northBall"..i,x,z,item,label)
end
ball(1,870,26,18,2,L("sevii_north.an_ultra_ball"))
ball(2,870,33,12,82,L("sevii_north.a_fire_stone"))
ball(3,870,45,36,56,L("sevii_north.a_dire_hit"))
ball(4,813,14,28,91,L("sevii_north.a_star_piece"))
ball(5,813,46,40,90,L("sevii_north.stardust"))
ball(6,884,20,9,2,L("sevii_north.an_ultra_ball"))
ball(7,885,14,17,23,L("sevii_north.a_full_restore"))
ball(8,885,22,9,246,L("sevii_north.nevermeltice"))
ball(9,816,73,142,221,L("sevii_north.a_kings_rock"))
ball(10,816,67,126,41,L("sevii_north.a_max_elixir"))
ball(11,816,71,112,require("data.items").nugget,L("sevii_north.a_nugget"))
ball(12,869,10,4,256,L("sevii_north.a_lucky_punch"))

-- Local achievements replace the link-battle counters of the old card.
Mod.On("game.cleared",function(e)
    if e.team_count>0 then s.northWins=(s.northWins or (s.leagueChampion and 1 or 0))+1 end
end)
Mod.On("egg.hatch",function(e)
    if e.species and e.species>0 then s.northHatched=true end
end)
local function stickers()
    local earned=(s.leagueChampion and 1 or 0) | (s.northHatched and 2 or 0) | ((s.returnWins or 0)>0 and 4 or 0)
    local old=s.northStickers or 0
    local collection=old|earned
    if collection==0 then return Q.say(L("sevii_north.i_make_stickers_for_league_champions")) end
    local names={}
    for i,name in ipairs({L("sevii_north.league_crown"),L("sevii_north.hatchling"),L("sevii_north.rematch_star")}) do
        if collection & (1<<(i-1)) ~=0 then names[#names+1]=name end
    end
    if collection~=old then
        Q.say(L("sevii_north.youve_earned_a_new_sticker_ill"))
        s.northStickers=collection
    end
    Q.say(L("sevii_north.your_sticker_album_1", table.concat(names,", ")))
end
resident(852,"stickers",44,4,8,stickers)

for _,pet in ipairs({
    {4181,84,17,31,L("sevii_north.doduo_kwee_kwee"),3},{4126,29,19,32,L("sevii_north.nidoran_nii"),3},
    {4129,32,20,32,L("sevii_north.nidoran_raaan"),2},{4151,54,22,30,L("sevii_north.psyduck_kwa"),1},
}) do
    resident(813,"pet"..pet[2],pet[1],pet[3],pet[4],function() G.PlayCry(pet[2]) Q.say(pet[5]) end,nil,pet[6])
end
-- Lorelei starts with six toys. Every subsequent Hall of Fame entry
-- brings another one home, including on saves made before this update.
local collection={
    {4137,2,3,L("sevii_north.wigglytuff")},{4183,11,4,L("sevii_north.seel")},{4121,8,3,L("sevii_north.pikachu")},
    {4176,12,7,L("sevii_north.slowpoke")},{4177,2,9,L("sevii_north.slowbro")},{4151,2,7,L("sevii_north.psyduck")},
    {4149,11,6,L("sevii_north.meowth")},{4210,12,8,L("sevii_north.chansey")},{4136,7,9,L("sevii_north.jigglypuff")},
    {4126,3,9,L("sevii_north.nidoran_female")},{4129,3,7,L("sevii_north.nidoran_male")},{4114,10,3,L("sevii_north.pidgeot")},
    {4118,12,5,L("sevii_north.fearow")},{4228,11,9,L("sevii_north.lapras")},
}
for i,toy in ipairs(collection) do
    resident(849,"toy"..i,toy[1],toy[2],toy[3],L("sevii_north.a_soft_1_doll_the_tag", toy[4]),
        function() return i<=6+math.max(0,(s.northWins or 1)-1) end)
end

resident(848,"local",44,10,8,L("sevii_north.lorelei_was_a_regular_here_long"),nil,2)
resident(848,"camper",0x312A,10,5,L("sevii_north.i_packed_for_a_tropical_island"))
resident(866,"nature",15,10,8,L("sevii_north.my_two_pok_mon_are_the"),nil,2)
resident(866,"angler",12574,10,5,L("sevii_north.the_fish_here_dont_bite_like"))
resident(866,"supplies",64,7,4,L("sevii_north.repels_potions_and_a_partner_that"))
resident(846,"rare",30,3,12,L("sevii_north.a_rare_ice_pok_mon_lives"),nil,3)
resident(846,"eggs",26,11,12,L("sevii_north.the_day_care_couple_once_found"),nil,2)
resident(846,"issue",44,3,15,L("sevii_north.the_ferry_brought_my_fishing_magazine"),nil,2)
resident(864,"link",44,3,12,L("sevii_north.a_link_between_islands_can_change"),nil,3)
resident(864,"wake",67,11,12,L("sevii_north.did_you_come_on_the_ferry"))
resident(864,"tower",14,9,15,L("sevii_north.trainer_tower_is_north_of_town"),nil,2)
for _,zone in ipairs({846,864}) do
    for x=3,4 do
        sign(zone,x,10,zone==846 and L("sevii_north.pok_mon_journal_last_months_issue") or
            L("sevii_north.pok_mon_journal_trainers_are_racing"))
    end
end
local World=require("mods.world-kit.world")
local boarding=require("systems.travel.ferry_boarding")
for _,island in ipairs({4,7}) do
    local board,zone,x,z=boarding(island+1,-1)
    resident(zone,"sailor"..island,12571,x,z,function()
        if (s.seviiNetwork or 0)<3 then return Q.say(L("sevii_north.please_show_a_rainbow_pass_to")) end
        if Q.ask(L("sevii_north.board_the_ferry_choose_your_destination"))~=1 then return end
        if not board() then Q.say(L("sevii_north.the_gangway_is_busy_try_again")) end
    end)
end

local function turn(dir)
    for _=1,16 do
        if G.GetPlayerFacing()==dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end
local function dance(actor)
    local chansey=Patrol.GetNPC("north-chansey")
    local function step(along)
        for _,dir in ipairs({2,1,3,1,0,1}) do
            actor:Face(dir)
            if chansey then chansey:Face(dir) end
            if along then turn(dir) end
            for _=1,14 do coroutine.yield() end
        end
    end
    if not s.northDanced then step(false) end
    if Q.ask(L("sevii_north.two_steps_left_and_a_spin"))~=1 then return Q.say(L("sevii_north.join_us_when_youre_ready")) end
    step(true)
    healParty()
    s.northDanced=true
    Q.say(L("sevii_north.your_party_looks_refreshed_come_back"))
end
resident(869,"dancer",30,4,8,dance,nil,3)
resident(869,"chansey",4210,10,8,function() G.PlayCry(113) Q.say(L("sevii_north.chansey_chaan_chaan")) end,nil,2)

-- An original visiting Trainer stands in for an e-Reader card. Party
-- management stays on the PC, so the player's team never needs restoring.
local enter=World.warp{zone=868,x=5,z=9,dir=0,retry=require("systems.field.scene_retry")(16)}
local leave=World.warp{zone=867,x=9,z=4,dir=1,retry=require("systems.field.scene_retry")(16)}
local function ready()
    if G.PartyCount()<1 or G.PartyCount()>3 then
        Q.say(L("sevii_north.each_side_can_bring_one_to"))
        return false
    end
    return true
end
local function hostess()
    if s.northGuest then return Q.say(L("sevii_north.i_saw_that_last_move_through")) end
    if Q.ask(L("sevii_north.i_used_to_battle_on_the"))~=1 then
        return Q.say(L("sevii_north.another_time_then_i_do_miss"))
    end
    if not ready() then return end
    Q.say(L("sevii_north.my_guest_is_called_fern_take"))
    s.northGuestInvited=true
    if not enter() then Q.say(L("sevii_north.go_through_the_door_at_the")) end
end
resident(867,"hostess",46,4,8,hostess)
sign(867,9,5,L("sevii_north.a_cool_draft_slips_around_the"))
local watching,draw
Mod.On("battle.end",function(e)
    if watching then draw=e.outcome==G.OUTCOME_DRAW end
end)
local reactions={
    L("sevii_north.you_won_that_last_move_took"),
    L("sevii_north.you_lost_but_your_partners_never"),
    L("sevii_north.a_draw_it_has_been_years"),
}
Q.map(867):onIdle(function()
    if not s.northGuestResult then return end
    Q.run("north-host-reaction",function()
        local host=Patrol.GetNPC("north-hostess")
        if host then host:Face(3) end
        Q.say(reactions[s.northGuestResult])
        if host then host:Face(1) end
        s.northGuestResult=nil
    end)
end)
resident(868,"visitor",15,8,6,function(actor)
    if s.northGuest then return Q.say(L("sevii_north.fern_thanks_for_the_battle_our")) end
    if not s.northGuestInvited then return Q.say(L("sevii_north.fern_please_speak_with_our_host")) end
    if not ready() then return end
    Q.say(L("sevii_north.fern_every_island_has_its_own"))
    local info=actor:Inspect()
    if not info then return end
    watching,draw=true,false
    local won=Trainer.fight(Q.map(868):npc(info.object),L("sevii_north.fern"),5,
        {{40,49,56,47,3,34},{24,50,22,44,51,35},{135,51,10,85,98,42}},
        {id="northGuest",after=L("sevii_north.i_couldnt_keep_up"),onDefeat=function() end})
    watching=false
    s.northGuestResult=won and 1 or draw and 3 or 2
    Q.player:heal()
    if won then s.northGuest=true end
    Q.say(won and L("sevii_north.fern_you_win_lets_tell_our") or L("sevii_north.fern_that_was_close_come_back"))
    leave()
end)
