local L = require("campaign.kanto_text")
local speak = require("mods.actors.speaker")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Trainer, World = require("systems.trainers.trainer"), require("mods.world-kit.world")
local heal, retry = require("systems.services.heal_party"), require("systems.field.scene_retry")(16)
local Patrol, actors = require("mods.actors.patrol"), require("characters.actors")
local courses, display = require("zones.sevii.sevii_courses"), require("zones.sevii.sevii_clock")
local scene, music = require("mods.scenario-kit.scene"), require("systems.trainers.encounter_music")

local s, clock = Q.data, display.format
local formats = {L("sevii_tower.singles"),L("sevii_tower.doubles"),L("sevii_tower.knockout"),L("sevii_tower.mixed")}
local prizes = {{252,L("sevii_tower.up_grade")}, {235,L("sevii_tower.dragon_scale")}, {233,L("sevii_tower.metal_coat")}, {221,L("sevii_tower.kings_rock")}}
-- Strict time limits in minutes, in course order.
local limits = {15,12,35,20}
local function bonusDue(mode)
    local time=s.towerTimeCs or (s.towerTime and s.towerTime*100)
    return not s["towerCandy"..mode] and time and time<limits[mode]*6000
end
local function target(mode)
    return L("sevii_tower.rare_candy_finish_in_under_1", limits[mode])
end
local stock = {
    {item=2,label=L("sevii_tower.ultra_ball"),price=1200}, {item=3,label=L("sevii_tower.great_ball"),price=600},
    {item=23,label=L("sevii_tower.full_restore"),price=3000}, {item=24,label=L("sevii_tower.max_potion"),price=2500},
    {item=25,label=L("sevii_tower.hyper_potion"),price=1200}, {item=28,label=L("sevii_tower.revive"),price=1500},
    {item=27,label=L("sevii_tower.full_heal"),price=600}, {item=78,label=L("sevii_tower.escape_rope"),price=550},
    {item=77,label=L("sevii_tower.max_repel"),price=700},
}

-- Older saves keep whole seconds. A new session resumes from the saved
-- offset, without counting the time spent outside the game.
local offset = 0
local function best(mode)
    return s["towerBestCs"..mode] or (s["towerBest"..mode] and s["towerBest"..mode]*100)
end
local function elapsed()
    return math.min(359999,offset+G.TimerMs()//10)
end
local function resume()
    if not s.towerMode then return end
    offset=s.towerElapsedCs or math.max(0,G.PlaySeconds()-s.towerStart)*100
    G.TimerStart()
end
Q.onReady(resume)
Q.onBeforeSave(function()
    if s.towerMode then s.towerElapsedCs=elapsed() end
end)
local function nextStop()
    return s.towerWins == 8 and L("sevii_tower.the_owner_on_the_roof") or (L("sevii_tower.the_trainers_on_1_f", (s.towerWins+2)))
end
local function stop()
    G.TimerStop()
    s.towerMode,s.towerStart,s.towerWins,s.towerElapsedCs=nil,nil,nil,nil
end
local function cancel()
    stop()
    s.towerInterrupted=true
end
local function partyInfo()
    local count,level=0,1
    for _,mon in ipairs(G.GetParty()) do
        if mon.isEgg==0 then
            level=math.max(level,mon.level)
            if mon.hp>0 then count=count+1 end
        end
    end
    return count,level
end
local function records()
    if display.board(formats,best,prizes,s,limits) then return end
    for i,mode in ipairs(formats) do
        Q.say(L("sevii_tower.1_time_trial_2_3", mode, (best(i) and clock(best(i)) or L("sevii_tower.no_record_yet")), (s["towerCandy"..i] and L("sevii_tower.rare_candy_received") or target(i))))
    end
end

local function locked() return not s.towerMode end
local function lobbyGate() return World.block(10,8,locked()) end
local function desk(claim)
    if s.towerInterrupted then
        s.towerInterrupted=nil
        Q.say(L("sevii_tower.your_last_run_ended_early_your"))
    end
    if s.towerMode then
        local choice=Q.choose(L("sevii_tower.1_elapsed_next_up_2", clock(elapsed()), nextStop()),{L("sevii_tower.continue"),L("sevii_tower.retire")})
        if choice==2 and Q.ask(L("sevii_tower.stop_the_clock_and_abandon_this"))==1 then
            stop()
            lobbyGate()
            Q.say(L("sevii_tower.run_cancelled_your_records_havent_chang"))
        end
        return
    end
    if s.towerResult and (not s["towerAward"..s.towerResult] or bonusDue(s.towerResult)) then return claim(s.towerResult) end
    local action=Q.choose(L("sevii_tower.trainer_tower_time_trials"),{L("sevii_tower.enter"),L("sevii_tower.records"),L("sevii_tower.rules"),L("sevii_tower.leave")})
    if action==2 then return records() end
    if action==3 then
        Q.say(L("sevii_tower.race_up_eight_floors_and_speak"))
        Q.say(L("sevii_tower.finish_for_the_course_prize_beat"))
        Q.say(L("sevii_tower.singles_and_doubles_pit_you_against"))
        return Q.say(L("sevii_tower.you_can_use_items_or_come"))
    end
    if action~=1 then return end
    local mode=Q.choose(L("sevii_tower.choose_a_course"),formats)
    if not formats[mode] then return end
    heal()
    local minimum=(mode==2 or mode==4) and 2 or 1
    if partyInfo()<minimum then return Q.say(L("sevii_tower.bring_at_least_1_pok_mon", minimum)) end
    if display.rewards(mode,formats[mode],prizes[mode],s,limits[mode]) then
        if Q.choose(L("sevii_tower.stop_the_clock_on_the_roof"),{L("sevii_tower.start_1", formats[mode]),L("sevii_tower.back")})~=1 then return end
    else
        Q.say(L("sevii_tower.1_rewards_once_each_2_for", formats[mode], prizes[mode][2], target(mode)))
    end
    s.towerMode,s.towerWins,s.towerStart,s.towerElapsedCs=mode,0,G.PlaySeconds(),0
    resume()
    retry(lobbyGate)
end

local fighting=false
Mod.On("battle.exp",function() if fighting then return false end end)
Mod.On("money.change",function(e) if fighting and e.delta>0 then e.delta=0 end end)
local returnToDesk=World.warp{zone=956,x=8,z=13,dir=0,retry=retry}

-- Trainers approach the center from three sides and return after each bout.
local positions={{8,9,1,"up"},{8,13,0,"down"},{10,11,2,"right"}}
local intros={
    {L("sevii_tower.the_tide_waits_for_no_one"), L("sevii_tower.catch_me_if_you_can"), L("sevii_tower.watch_out_for_the_blast"), L("sevii_tower.try_to_read_my_next_move"),
     L("sevii_tower.mind_the_horns"), L("sevii_tower.lets_see_how_you_handle_a"), L("sevii_tower.every_second_counts"), L("sevii_tower.time_for_a_little_nap")},
    {L("sevii_tower.ill_cover_you"), L("sevii_tower.we_trained_together"), L("sevii_tower.we_wont_budge"), L("sevii_tower.ready_for_a_cold_snap"),
     L("sevii_tower.one_guards_one_strikes"), L("sevii_tower.dont_blink"), L("sevii_tower.ride_the_current"), L("sevii_tower.here_comes_the_heavy_pair")},
    {L("sevii_tower.ill_take_the_first_leg"), L("sevii_tower.no_time_to_catch_your_breath"), L("sevii_tower.one_last_hurdle")},
    {L("sevii_tower.i_know_these_waters"), L("sevii_tower.getting_sleepy"), L("sevii_tower.ive_calculated_your_odds"), L("sevii_tower.two_crowns_one_team"),
     L("sevii_tower.watch_those_claws"), L("sevii_tower.its_a_relay"), L("sevii_tower.hands_and_feet"), L("sevii_tower.the_roof_is_right_behind_us")},
}
local function floor(round)
    local zone=956+round
    local map=Q.map(zone)
    local function blocked() return not s.towerMode or s.towerWins<round end
    local officialId="tower-official-"..round
    actors.place{zone=zone,id=officialId,sprite=82,x=13,z=11,dir=2,
        when=blocked,talk=function() Q.say(L("sevii_tower.win_on_the_court_to_reach")) end}
    local function id(mode,i) return "trial-"..mode.."-"..round.."-"..i end
    local function challenge(automatic)
        local mode=s.towerMode
        if not mode then return Q.say(L("sevii_tower.sign_up_for_a_timed_run")) end
        if round<=s.towerWins then return Q.say(L("sevii_tower.you_cleared_this_floor_next_up", nextStop())) end
        if round~=s.towerWins+1 then return Q.say(L("sevii_tower.next_up_1", nextStop())) end
        local course=courses[mode][round]
        local double=course.style==2
        if double and partyInfo()<2 then return Q.say(L("sevii_tower.bring_two_fit_pok_mon_for")) end
        scene.onEnd(function() fighting=false end)
        local restore=music(course[1].sprite)
        for leg,coach in ipairs(course) do
            local actor=Patrol.GetNPC(id(mode,leg))
            if not actor then return Q.say(L("sevii_tower.give_us_a_moment_to_get")) end
            local function approach(who,i)
                if automatic then
                    who:ApproachPlayer(2,positions[i][3])
                    who:Face(positions[i][3])
                end
            end
            local function retreat(who,i)
                local p,at=positions[i],who:Inspect()
                if at and (p[1]~=at.x or p[2]~=at.z) then
                    Q.walk(who,{Patrol.Move[p[4]](1)})
                    who:Face(p[3])
                end
            end
            local partner=double and Patrol.GetNPC(id(mode,2))
            approach(actor,leg)
            local line=intros[mode][mode==3 and leg or round]
            if double and partner then
                local first,second=coach.name:match("^(.-)%s*&%s*(.+)$")
                Q.say(first..": "..line)
                approach(partner,2)
                Q.say(L("sevii_tower.1_lets_finish_this_together", second))
            else
                Q.say(coach.name..": "..(leg==1 and line or intros[3][leg]))
            end
            local _,level=partyInfo()
            for _,mon in ipairs(coach.team) do mon[2]=level end
            local lost=false
            local npc=map:npc(actor:Inspect().object)
            fighting=true
            local won=Trainer.fight(npc,coach.name,coach.class,coach.team,{
                id=id(mode,leg),double=double,moneyRate=0,ai=7,
                defeat=leg<#course and L("sevii_tower.youre_up_next") or L("sevii_tower.the_way_is_clear"),
                onDefeat=function() lost=true end,
            })
            fighting=false
            if lost then
                cancel()
                heal()
                Q.say(L("sevii_tower.times_up_lets_get_you_back"))
                if not returnToDesk() then Q.say(L("sevii_tower.take_the_stairs_back_down_to")) end
                return
            end
            if not won then return end
            retreat(actor,leg)
            if partner then retreat(partner,2) end
        end
        s.towerWins=round
        local official=Patrol.GetNPC(officialId)
        if official then
            if Q.walk(official,{Patrol.Move.right(2),Patrol.Move.up(1)}) then
                official:Face(2)
            else
                official:Despawn()
            end
        end
        if restore then restore() end
        local target=best(mode)
        local time=elapsed()
        local remaining=target and target-time
        local pace=remaining and (remaining>0 and L("sevii_tower.1_to_beat_your_record", clock(remaining)) or L("sevii_tower.your_record_is_ahead")) or L("sevii_tower.keep_climbing")
        Q.say(L("sevii_tower.1_2_8_cleared_3", clock(time), round, (round==8 and L("sevii_tower.find_the_owner_on_the_roof") or pace)))
    end
    for mode,list in ipairs(courses) do
        local entry=list[round]
        for i=1,entry.style do
            local p=positions[i]
            actors.place{zone=zone,id=id(mode,i),x=p[1],z=p[2],dir=p[3],
                sprite=entry[i] and entry[i].sprite or entry[1].partner,
                when=function() return s.towerMode==mode end,
                talk=function() challenge(false) end}
        end
    end
    map:onStep(function(e)
        if not s.towerMode or round~=s.towerWins+1 then return end
        if e.x==6 and e.z==11 and e.dir==3 then
            Q.run("tower-challenge",function()
                if Q.player:walkTo(8,11) then challenge(true) end
            end)
        end
    end)
end

return function(person,gift)
    local function claim(mode)
        local key="towerAward"..mode
        if not s[key] then
            gift(prizes[mode][1],prizes[mode][2],key,true)
            if not s[key] then return end
        end
        if bonusDue(mode) then
            Q.say(L("sevii_tower.you_beat_the_1_minute_target", limits[mode]))
            gift(50,L("sevii_tower.rare_candy"),"towerCandy"..mode,true)
        elseif not s["towerCandy"..mode] then
            Q.say(L("sevii_tower.1_you_can_try_again", target(mode)))
        end
    end
    local function register() desk(claim) end
    local function entry() speak("sevii-tower", register) end
    local lobby=Q.map(956)
    actors.onEnter(956,lobbyGate)
    lobby:onInteract(7,10,records)
    lobby:onInteract(10,8,entry,locked)
    person(956,"tower",52,8,12,register)
    lobby:onStep(function(e)
        if e.x==10 and e.z==9 and e.dir==0 and locked() then Q.run("tower-entry",entry) end
    end)
    person(956,"tower-nurse",17,4,11,function()
        if Q.ask(L("sevii_tower.shall_i_restore_your_team"))==1 then heal() Q.say(L("sevii_tower.ready_for_another_round")) end
    end)
    person(956,"tower-clerk",77,15,11,require("mods.shop-kit.shop")(Q).counter{
        prompt=L("sevii_tower.stock_up_before_the_climb"),offers=stock,
        success=L("sevii_tower.good_luck"),funds=L("sevii_tower.youre_short_on_money"),failed=L("sevii_tower.make_room_in_your_bag"),
    })
    person(956,"tower-runner",31,13,14,L("sevii_tower.three_battles_without_a_break_ill"),nil,0)
    person(956,"tower-fan",28,3,14,L("sevii_tower.i_lost_ten_seconds_on_the"),nil,3)
    Q.map(816):onEnter(function() if s.towerMode then cancel() end end)
    for round=1,8 do floor(round) end
    scene.onDisplay(function(zone)
        if s.towerMode and zone>=956 and zone<=965 and G.FieldTimer then
            G.FieldTimer(elapsed(),s.towerWins,8)
        end
    end)
    person(965,"referee",52,8,8,function()
        if s.towerMode then
            if s.towerWins~=8 then return Q.say(L("sevii_tower.you_still_need_to_face_1", nextStop())) end
            local mode,time=s.towerMode,elapsed()
            local previous=best(mode)
            local record=not previous or time<previous
            if record then s["towerBestCs"..mode],s["towerBest"..mode]=time,time//100 end
            s.towerResult,s.towerTimeCs,s.towerTime=mode,time,time//100
            stop()
            Q.say(L("sevii_tower.1_in_2_3", formats[mode], clock(time), (record and L("sevii_tower.a_new_record_for_the_lobby") or L("sevii_tower.try_beating_1_next_time", clock(previous)))))
        end
        local mode=s.towerResult
        if not mode then return Q.say(L("sevii_tower.take_the_elevator_down_and_enter")) end
        if s["towerCandy"..mode] then
            return Q.say(L("sevii_tower.you_already_earned_both_prizes_for", formats[mode], clock(best(mode))))
        end
        claim(mode)
    end)
end
