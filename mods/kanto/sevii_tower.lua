local speak = require("mods.actors.speaker")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Trainer, World = require("trainer"), require("mods.world-kit.world")
local heal, retry = require("heal_party"), require("scene_retry")(16)
local Patrol, actors = require("mods.actors.patrol"), require("actors")
local courses, display = require("sevii_courses"), require("sevii_clock")
local scene, music = require("mods.scenario-kit.scene"), require("encounter_music")

local s, clock = Q.data, display.format
local formats = {"Singles","Doubles","Knockout","Mixed"}
local prizes = {{252,"Up-Grade"}, {235,"Dragon Scale"}, {233,"Metal Coat"}, {221,"King's Rock"}}
-- Strict time limits in minutes, in course order.
local limits = {15,12,35,20}
local function bonusDue(mode)
    local time=s.towerTimeCs or (s.towerTime and s.towerTime*100)
    return not s["towerCandy"..mode] and time and time<limits[mode]*6000
end
local function target(mode)
    return "Rare Candy: finish in under "..limits[mode].." minutes."
end
local stock = {
    {item=2,label="Ultra Ball",price=1200}, {item=3,label="Great Ball",price=600},
    {item=23,label="Full Restore",price=3000}, {item=24,label="Max Potion",price=2500},
    {item=25,label="Hyper Potion",price=1200}, {item=28,label="Revive",price=1500},
    {item=27,label="Full Heal",price=600}, {item=78,label="Escape Rope",price=550},
    {item=77,label="Max Repel",price=700},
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
    return s.towerWins == 8 and "the owner on the roof" or ("the trainers on "..(s.towerWins+2).."F")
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
        Q.say(mode.." time trial: "..(best(i) and clock(best(i)) or "No record yet.").." "..(s["towerCandy"..i] and "Rare Candy received." or target(i)))
    end
end

local function locked() return not s.towerMode end
local function lobbyGate() return World.block(10,8,locked()) end
local function desk(claim)
    if s.towerInterrupted then
        s.towerInterrupted=nil
        Q.say("Your last run ended early. Your previous records are safe.")
    end
    if s.towerMode then
        local choice=Q.choose(clock(elapsed()).." elapsed. Next up: "..nextStop()..".",{"Continue","Retire"})
        if choice==2 and Q.ask("Stop the clock and abandon this run?")==1 then
            stop()
            lobbyGate()
            Q.say("Run cancelled. Your records haven't changed.")
        end
        return
    end
    if s.towerResult and (not s["towerAward"..s.towerResult] or bonusDue(s.towerResult)) then return claim(s.towerResult) end
    local action=Q.choose("Trainer Tower time trials",{"Enter","Records","Rules","Leave"})
    if action==2 then return records() end
    if action==3 then
        Q.say("Race up eight floors and speak to the owner on the roof. Each opponent matches your highest level. No experience or prize money here.")
        Q.say("Finish for the course prize. Beat the target for a Rare Candy. Each reward is yours once per course.")
        Q.say("Singles and Doubles pit you against two Pokémon. Knockout means three battles in a row. Mixed combines all three formats.")
        return Q.say("You can use items or come back here to heal, but the clock keeps running. Leaving the building ends your run.")
    end
    if action~=1 then return end
    local mode=Q.choose("Choose a course.",formats)
    if not formats[mode] then return end
    heal()
    local minimum=(mode==2 or mode==4) and 2 or 1
    if partyInfo()<minimum then return Q.say("Bring at least "..minimum.." Pokémon able to battle.") end
    if display.rewards(mode,formats[mode],prizes[mode],s,limits[mode]) then
        if Q.choose("Stop the clock on the roof.",{"Start "..formats[mode],"Back"})~=1 then return end
    else
        Q.say(formats[mode].." rewards (once each): "..prizes[mode][2].." for finishing. "..target(mode))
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
    {"The tide waits for no one!", "Catch me if you can!", "Watch out for the blast!", "Try to read my next move!",
     "Mind the horns!", "Let's see how you handle a downpour.", "Every second counts!", "Time for a little nap."},
    {"I'll cover you!", "We trained together!", "We won't budge!", "Ready for a cold snap?",
     "One guards, one strikes!", "Don't blink!", "Ride the current!", "Here comes the heavy pair!"},
    {"I'll take the first leg!", "No time to catch your breath!", "One last hurdle!"},
    {"I know these waters.", "Getting sleepy?", "I've calculated your odds.", "Two crowns, one team!",
     "Watch those claws!", "It's a relay!", "Hands and feet!", "The roof is right behind us!"},
}
local function floor(round)
    local zone=956+round
    local map=Q.map(zone)
    local function blocked() return not s.towerMode or s.towerWins<round end
    local officialId="tower-official-"..round
    actors.place{zone=zone,id=officialId,sprite=82,x=13,z=11,dir=2,
        when=blocked,talk=function() Q.say("Win on the court to reach the next floor.") end}
    local function id(mode,i) return "trial-"..mode.."-"..round.."-"..i end
    local function challenge(automatic)
        local mode=s.towerMode
        if not mode then return Q.say("Sign up for a timed run in the lobby.") end
        if round<=s.towerWins then return Q.say("You cleared this floor. Next up: "..nextStop()..".") end
        if round~=s.towerWins+1 then return Q.say("Next up: "..nextStop()..".") end
        local course=courses[mode][round]
        local double=course.style==2
        if double and partyInfo()<2 then return Q.say("Bring two fit Pokémon for a Double Battle. The nurse is in the lobby.") end
        scene.onEnd(function() fighting=false end)
        local restore=music(course[1].sprite)
        for leg,coach in ipairs(course) do
            local actor=Patrol.GetNPC(id(mode,leg))
            if not actor then return Q.say("Give us a moment to get into position.") end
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
                Q.say(second..": Let's finish this together!")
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
                defeat=leg<#course and "You're up next!" or "The way is clear!",
                onDefeat=function() lost=true end,
            })
            fighting=false
            if lost then
                cancel()
                heal()
                Q.say("Time's up. Let's get you back to reception.")
                if not returnToDesk() then Q.say("Take the stairs back down to sign up again.") end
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
        local pace=remaining and (remaining>0 and clock(remaining).." to beat your record!" or "Your record is ahead.") or "Keep climbing!"
        Q.say(clock(time).."  "..round.."/8 cleared. "..(round==8 and "Find the owner on the roof!" or pace))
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
            Q.say("You beat the "..limits[mode].."-minute target! Here's your bonus.")
            gift(50,"Rare Candy","towerCandy"..mode,true)
        elseif not s["towerCandy"..mode] then
            Q.say(target(mode).." You can try again!")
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
        if Q.ask("Shall I restore your team?")==1 then heal() Q.say("Ready for another round!") end
    end)
    person(956,"tower-clerk",77,15,11,require("mods.shop-kit.shop")(Q).counter{
        prompt="Stock up before the climb.",offers=stock,
        success="Good luck!",funds="You're short on money.",failed="Make room in your Bag.",
    })
    person(956,"tower-runner",31,13,14,"Three battles without a break! I'll try the Knockout course next.",nil,0)
    person(956,"tower-fan",28,3,14,"I lost ten seconds on the stairs. Next time I'll wear my running shoes!",nil,3)
    Q.map(816):onEnter(function() if s.towerMode then cancel() end end)
    for round=1,8 do floor(round) end
    scene.onDisplay(function(zone)
        if s.towerMode and zone>=956 and zone<=965 and G.FieldTimer then
            G.FieldTimer(elapsed(),s.towerWins,8)
        end
    end)
    person(965,"referee",52,8,8,function()
        if s.towerMode then
            if s.towerWins~=8 then return Q.say("You still need to face "..nextStop()..".") end
            local mode,time=s.towerMode,elapsed()
            local previous=best(mode)
            local record=not previous or time<previous
            if record then s["towerBestCs"..mode],s["towerBest"..mode]=time,time//100 end
            s.towerResult,s.towerTimeCs,s.towerTime=mode,time,time//100
            stop()
            Q.say(formats[mode].." in "..clock(time).."! "..(record and "A new record for the lobby board!" or "Try beating "..clock(previous).." next time."))
        end
        local mode=s.towerResult
        if not mode then return Q.say("Take the elevator down and enter a time trial at reception.") end
        if s["towerCandy"..mode] then
            return Q.say("You already earned both prizes for "..formats[mode]..". Can you beat your best time of "..clock(best(mode)).."?")
        end
        claim(mode)
    end)
end
