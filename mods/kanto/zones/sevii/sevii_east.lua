local L = require("campaign.kanto_text")
local classes = require("data.classes")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local Trainer, moves = require("systems.trainers.trainer"), require("systems.field.field_moves")
local Patrol, World = require("mods.actors.patrol"), require("mods.world-kit.world")
local pickup, s = require("systems.field.pickup"), Q.data

-- One outdoor map includes several routes. Reserve up to sixteen simultaneous
-- actors. Release the old sector before spawning the new one, far off camera.
-- Water Path spans two banks with different sprite sets. Loading both
-- at once exhausts the field heap in the central sea chunk.
local function bank(z) return z<128 and "6C-north" or "6C-south" end
local function island(zone, locate)
    local current, groups, pending = nil, {}, false
    local function selectGroup()
        local p = Q.player:position()
        if not p then return false end
        current = locate(p.x,p.z)
    end
    actors.onEnter(zone,selectGroup)
    Q.map(zone):onIdle(function()
        local old = current
        if selectGroup()==false then return end
        if old ~= current then
            for _,refresh in ipairs(groups[old] or {}) do refresh() end
            pending = true
        end
        if pending then
            pending = false
            for _,refresh in ipairs(groups[current]) do
                if refresh()==false then pending=true end
            end
        end
    end)
    return function(group,n,spec,register)
        local extra = spec.when
        spec.zone,spec.id = zone,"east"..group..n
        if group=="6C" then group=bank(spec.z) end
        spec.when = function() return current==group and (not extra or extra()) end
        groups[group]=groups[group] or {}
        local refresh,challenge = (register or actors.place)(spec)
        table.insert(groups[group],refresh)
        return challenge
    end
end
local five = island(814,function(x,z)
    if z<40 then return "5N" end
    return x>=100 and "5M" or "5V"
end)
local six = island(815,function(x,z)
    if x<45 and z<135 then return "6W" end
    return z>=173 and "6R" or bank(z)
end)
local lass, boy, bird, hiker, swimmer, diver = {15,3},{0x312B,classes.youngster},{30,50},{64,74},{12577,84},{12578,85}
local painter,lady,breeder,psychic = {28,33},{17,42},{35,18},{184,36}
-- Swimmers come up to the player. Their line of sight stays over water.
local function fight(group,n,name,x,z,kind,party,before,after,when,dir)
    local register = group:sub(1,1)=="5" and five or six
    local spec = {name=name,x=x,z=z,dir=dir or 1,sprite=kind[1],class=kind[2],party=party,
        sight=2,stationary=kind~=swimmer and kind~=diver,before=before,after=after,when=when}
    register(group,n,spec,Trainer.place)
end
fight("5N",1,L("sevii_east.damian"),95,15,painter,{{235,50,20,223,146,264,5}},L("sevii_east.hold_still_im_painting_your_battle"),L("sevii_east.i_never_knew_a_pose_could"))
fight("5N",2,L("sevii_east.cedric"),84,16,painter,{{235,50,20,19,91,291,340}},L("sevii_east.my_model_keeps_dipping_its_tail"),L("sevii_east.maybe_ill_let_smeargle_sign_this"))
fight("5N",3,L("sevii_east.raymond"),64,15,painter,{{235,50,20,238,224,38,120}},L("sevii_east.i_came_here_to_paint_a"),L("sevii_east.that_battle_gave_me_enough_inspiration"))
fight("5N",4,L("sevii_east.jacki"),75,14,lady,{{187,48,34,79,73,178,72,item=90}, {188,50,34,79,73,178,72,item=90}},L("sevii_east.my_little_friends_arrived_on_the"),L("sevii_east.theyll_be_gone_when_the_wind"))
fight("5N",5,L("sevii_east.gillian"),85,12,lady,{{179,47,9,86,178,113,87,item=90}, {179,48,9,86,178,113,87,item=90}, {180,49,9,86,178,113,87,item=92}},L("sevii_east.my_wool_sweater_crackles_when_i"),L("sevii_east.i_knitted_it_myself_it_still"))
fight("5N",6,L("sevii_east.destin"),86,9,boy,{{20,48,50,158,184,228,162}, {17,48,51,18,17,297,97}},L("sevii_east.ive_got_the_whole_beach_to"),L("sevii_east.i_could_use_a_little_company"),nil,0)
fight("5N",7,L("sevii_east.toby"),100,15,swimmer,{{61,48,11,3,240,34,187}, {72,48,29,61,35,112,103}, {73,48,29,61,35,112,103}},L("sevii_east.race_me_to_lost_cave"),L("sevii_east.dont_let_the_current_carry_you"))
fight("5N",8,L("sevii_east.alize"),12,32,breeder,{{25,48,9,21,85,97,87}, {35,48,56,322,236,113,309}, {183,48,37,61,38,240,56}},L("sevii_east.everyone_wants_a_turn_on_my"),L("sevii_east.i_raised_all_three_from_eggs"))
fight("5M",1,L("sevii_east.milo"),112,69,bird,{{16,47,51,17,297,97,119}, {17,49,51,18,17,297,97}},L("sevii_east.my_flock_can_see_the_next"),L("sevii_east.they_follow_the_shoreline_home"))
fight("5M",2,L("sevii_east.chaz"),114,82,bird,{{21,47,51,332,119,65,97}, {22,49,51,228,119,65,97}},L("sevii_east.hear_that_sharp_whistle"),L("sevii_east.thats_our_signal_to_land"))
fight("5M",3,L("sevii_east.harold"),117,95,bird,{{163,47,15,95,115,36,93}, {164,49,15,95,115,36,93}},L("sevii_east.i_keep_watch_at_night"),L("sevii_east.the_owls_take_over_when_i"))
fight("6R",1,L("sevii_east.stanly"),73,181,hiker,{{75,48,69,120,205,350,89}, {95,48,69,225,201,21,231}, {75,48,69,120,205,350,89}},L("sevii_east.every_layer_of_rock_tells_a"),L("sevii_east.keep_an_eye_out_for_carved"))
fight("6R",2,L("sevii_east.foster"),74,186,hiker,{{76,50,69,120,205,350,89}},L("sevii_east.i_need_a_partner_for_the"),L("sevii_east.golem_can_shift_a_whole_hillside"))
fight("6R",3,L("sevii_east.larry"),73,194,hiker,{{67,49,62,279,233,66,238}, {67,49,62,279,233,66,238}},L("sevii_east.my_crew_carries_stones_in_pairs"),L("sevii_east.we_never_touch_the_carvings"))
fight("6R",4,L("sevii_east.daryl"),55,180,hiker,{{185,50,69,157,335,185,21}},L("sevii_east.that_tree_just_winked_at_me"),L("sevii_east.sudowoodo_fooled_me_again"))
fight("6R",5,L("sevii_east.hector"),62,200,{54,32},{{111,49,31,184,350,32,36}, {115,49,48,99,203,146,179}},L("sevii_east.i_followed_some_enormous_footprints"),L("sevii_east.they_led_right_back_to_my"),nil,0)
fight("6C",1,L("sevii_east.rose"),101,103,lass,{{191,49,34,283,241,235,202}, {192,49,34,331,241,80,76}},L("sevii_east.i_grow_flowers_for_their_scent"),L("sevii_east.the_breeze_brings_it_all_the"))
fight("6C",2,L("sevii_east.edward"),101,142,{54,32},{{100,46,9,129,113,209,49}, {100,46,9,129,113,209,49}, {101,47,43,129,209,120,49}, {122,48,43,94,272,115,227}},L("sevii_east.i_can_keep_four_balls_in"),L("sevii_east.one_of_them_floated_away_on"))
fight("6C",3,L("sevii_east.samir"),100,118,swimmer,{{130,50,22,239,56,240,349}},L("sevii_east.see_that_wake_behind_me"),L("sevii_east.gyarados_hates_swimming_slowly"))
fight("6C",4,L("sevii_east.denise"),103,140,diver,{{170,49,10,109,36,56,268}, {171,49,10,55,209,109,36}},L("sevii_east.my_partners_light_the_way_after"),L("sevii_east.look_for_little_lights_below_the"),nil,3)
fight("6C",7,L("sevii_east.earl"),100,166,hiker,{{95,49,69,225,201,21,231}, {67,49,62,279,233,66,238}},L("sevii_east.my_boots_are_full_of_sand"),L("sevii_east.the_ruins_lie_beyond_this_bend"),nil,0)
fight("6W",1,L("sevii_east.tylor"),29,25,{63,29},{{211,49,38,279,36,56,194}, {211,49,38,279,36,56,194}},L("sevii_east.careful_with_my_catch"),L("sevii_east.those_spines_go_straight_through_a"))
fight("6W",2,L("sevii_east.mymo"),27,43,swimmer,{{99,49,52,341,23,12,182}, {8,49,67,229,182,240,130}},L("sevii_east.you_made_it_through_the_reefs"),L("sevii_east.follow_the_rocks_north_to_the"))
fight("6W",3,L("sevii_east.nicole"),28,70,diver,{{183,50,37,61,38,240,56}},L("sevii_east.i_learned_to_float_by_watching"),L("sevii_east.its_tail_always_bobs_up_first"))
fight("6W",6,L("sevii_east.grunt"),23,33,require("characters.rocket").male,{{89,48,60,107,103,151,188}, {42,48,39,17,109,314,212}, {20,48,50,158,184,228,162}},
    L("sevii_east.empty_nets_again_youd_better_have"),L("sevii_east.did_you_see_anything_unusual_in"),
    function() return not s.depotClear and (s.seviiNetwork or 0)<6 end)
fight("6W",7,L("sevii_east.jaclyn"),31,97,psychic,{{177,48,28,101,109,248,273}, {80,48,12,94,29,133,281}, {64,49,39,94,248,105,115}},L("sevii_east.i_saw_you_coming_in_a"),L("sevii_east.the_ending_came_as_a_surprise"),nil,0)
local function pair(group,n,x,z,name,kind,other,party)
    local id = "east"..group..n
    local challenge = six(group,n,{name=name,x=x,z=z,dir=1,sprite=kind[1],class=kind[2],party=party,
        double=true,sight=2,stationary=true,before=L("sevii_east.two_of_us_two_of_yours"),after=L("sevii_east.we_need_to_practice_our_timing")},Trainer.place)
    local function talk(actor) challenge(actor,L("sevii_east.we_always_battle_together")) end
    six(group,n+1,{sprite=other,x=x+1,z=z,dir=1,talk=talk})
    Trainer.watch(Q.map(815), "east"..group..(n+1),x+1,z,1,2,talk,function() return s[id] end,true,other)
end
pair("6C",5,95,111,L("sevii_east.miu_mia"),{9,16},9,{{25,50,9,85,97,87,113}, {25,50,9,85,97,87,113}})
pair("6W",4,25,53,L("sevii_east.ava_geb"),diver,12577,{{61,50,11,3,240,34,187}, {121,50,35,229,105,129,109}})
Trainer.place {zone=906,id="eastLawson",name=L("sevii_east.lawson"),x=15,z=15,dir=1,sprite=64,class=74,sight=2,
    party={{95,47,69,225,201,21,231}, {75,48,69,120,205,350,89}, {105,49,69,155,99,206,37}},before=L("sevii_east.did_we_pass_each_other_before"),after=L("sevii_east.count_the_rocks_and_think_of")}
Trainer.place {zone=909,id="eastLaura",name=L("sevii_east.laura"),x=16,z=15,dir=1,sprite=184,class=36,sight=2,
    party={{177,48,28,100,273,248,109}, {177,48,28,100,273,248,109}, {178,49,28,101,100,273,248}},before=L("sevii_east.i_can_sense_a_fork_in"),after=L("sevii_east.sometimes_a_wrong_turn_leads_to")}

-- The eight pushable stones reset on leaving the valley. The pickups persist.
local directions = {[0]=Patrol.Move.up,Patrol.Move.down,Patrol.Move.left,Patrol.Move.right}
local function rock(index,x,z)
    six("6R",index,{sprite=206,x=x,z=z,dir=1,talk=function(actor)
        local dir = Mod.Game.GetPlayerFacing()
        if not moves.strength(L("sevii_east.push_this_boulder_with_strength")) then return end
        if not Q.walk(actor,{directions[dir](1)}) then Q.say(L("sevii_east.theres_no_room_to_move_it")) end
    end})
end
rock(6,54,181)
rock(7,56,182)
rock(8,57,180)
rock(9,47,201)
rock(10,48,202)
rock(11,80,202)
rock(12,82,203)
rock(13,83,202)

local function tree(index,x,z)
    local flag="east5V"..index
    five("5V",index,{sprite=moves.cutTreeSprite,x=x,z=z,dir=1,
        when=function() return not s[flag] end,talk=function(actor)
            if moves.cut() and actor:Despawn() then s[flag]=true end
        end})
end
tree(2,80,54)
tree(3,85,54)
tree(4,92,51)

local function ball(group,n,x,z,item,label)
    local register = group:sub(1,1)=="5" and five or six
    local flag = "east"..group..n
    register(group,n,{sprite=110,x=x,z=z,dir=1,when=function() return not s[flag] end,
        talk=function(actor)
            if s[flag] then return end
            if not Q.player:receiveItem(item) then return Q.say(L("sevii_east.theres_no_room_in_your_bag")) end
            s[flag]=true
            actor:Despawn()
            Q.say(L("sevii_east.you_found_1", label))
            Q.reward(item,label,L("sevii_east.sevii_islands"))
        end})
end
ball("5V",5,88,56,24,L("sevii_east.a_max_potion"))
ball("5V",6,80,67,51,L("sevii_east.a_pp_up"))
ball("5M",4,105,110,233,L("sevii_east.a_metal_coat"))
ball("6W",8,18,28,51,L("sevii_east.a_pp_up"))
ball("6C",10,101,112,40,L("sevii_east.an_elixir"))
ball("6C",11,97,170,235,L("sevii_east.a_dragon_scale"))
ball("6R",14,47,203,45,L("sevii_east.an_hp_up"))
ball("6R",15,59,180,23,L("sevii_east.a_full_restore"))
pickup(815,"eastSun",82,201,80,L("sevii_east.a_sun_stone"),{hidden=true})
pickup(967,"eastBigPearl",8,25,89,L("sevii_east.a_big_pearl"))
pickup(967,"eastTM36",17,3,363,L("sevii_east.tm36_sludge_bomb"))
pickup(967,"eastPearl",1,16,88,L("sevii_east.a_pearl"))
pickup(967,"eastUpgrade",4,5,252,L("sevii_east.an_up_grade"))
pickup(915,"eastCave10",15,13,251,L("sevii_east.a_silk_scarf"),{when=function() return s.selphyStage==3 end})
pickup(916,"eastCave11",15,15,255,L("sevii_east.a_lax_incense"))
pickup(917,"eastCave12",15,15,254,L("sevii_east.a_sea_incense"))
pickup(918,"eastCave13",15,15,29,L("sevii_east.a_max_revive"))
pickup(919,"eastCave14",15,15,50,L("sevii_east.a_rare_candy"))

local function text(line) return function() Q.say(line) end end
local function resident(zone,id,sprite,x,z,dir,line)
    actors.place {zone=zone,id="east-"..id,sprite=sprite,x=x,z=z,dir=dir,
        talk=type(line)=="function" and line or text(line)}
end
local function sign(zone,x,z,line) Q.map(zone):onInteract(x,z,text(line)) end
local function sailor(island,register,group,n)
    local board,_,x,z = require("systems.travel.ferry_boarding")(island+1,2)
    register(group,n,{sprite=12571,x=x,z=z,dir=2,talk=function()
        if (s.seviiNetwork or 0)<3 then return Q.say(L("sevii_east.celio_issues_rainbow_passes_at_the")) end
        if Q.ask(L("sevii_east.ready_to_board_you_can_choose"))~=1 then return end
        if not board() then Q.say(L("sevii_east.the_gangway_is_busy_please_try")) end
    end})
end
sailor(5,five,"5V",7)
sailor(6,six,"6C",12)
five("5V",1,{sprite=12,x=68,z=57,dir=1,talk=function()
    Q.say(s.depotClear and L("sevii_east.the_meadow_is_ours_again_im")
        or L("sevii_east.i_used_to_chase_bugs_through"))
end})
six("6C",8,{sprite=10,x=76,z=149,dir=2,talk=text(L("sevii_east.follow_water_path_to_the_east"))})
six("6C",9,{sprite=64,x=81,z=144,dir=1,talk=text(L("sevii_east.in_town_i_can_count_a"))})
resident(856,"dinner",28,10,5,2,L("sevii_east.my_husband_went_fishing_before_dawn"))
resident(857,"meadow",44,4,8,1,function()
    Q.say(s.depotClear and L("sevii_east.i_opened_the_gate_to_our")
        or L("sevii_east.my_family_has_tended_that_meadow"))
end)
resident(853,"chef",66,5,16,3,L("sevii_east.im_cooking_for_a_lady_at"))
resident(853,"collector",31,10,12,2,L("sevii_east.youre_filling_a_pok_dex_tell"))
resident(858,"ruins",64,10,12,2,L("sevii_east.ten_years_of_looking_for_ruins"))
resident(858,"trades",44,5,16,3,L("sevii_east.some_pok_mon_change_when_you"))
resident(860,"agatha",45,10,5,2,L("sevii_east.agatha_made_it_to_the_elite"))
resident(860,"mail",15,10,8,0,L("sevii_east.maybe_i_should_write_to_him"))
sign(814,72,53,L("sevii_east.five_island_the_ferries_keep_time"))
sign(815,74,147,L("sevii_east.six_island_follow_the_old_paths"))
sign(815,97,104,L("sevii_east.water_path_head_west_for_pattern"))
sign(815,101,144,L("sevii_east.water_path_south_to_ruin_valley"))
sign(815,57,100,L("sevii_east.green_path_take_your_litter_home"))
sign(815,86,100,L("sevii_east.green_path_pattern_bush_ahead"))
for _,x in ipairs({7,8}) do
    sign(855,x,3,L("sevii_east.pok_mon_journal_a_persian_uses"))
end
for _,x in ipairs({3,4}) do
    sign(853,x,10,L("sevii_east.pok_mon_journal_in_lost_cave"))
end
sign(926,15,11,L("sevii_east.raised_dots_tell_a_story_a"))
local function cage()
    Q.say((s.depotClear or (s.seviiNetwork or 0)>=6) and L("sevii_east.the_door_hangs_open_every_pok")
        or L("sevii_east.something_small_stirs_behind_the_bars"))
end
for _,p in ipairs({{11,5},{10,5},{8,5},{7,5},{5,3},{4,3},{5,4},{4,4},{3,4},{2,4},{2,5},{3,5}}) do
    Q.map(967):onInteract(p[1],p[2],cage)
end
