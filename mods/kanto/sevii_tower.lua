local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Trainer, World = require("trainer"), require("mods.world-kit.world")
local heal, retry = require("heal_party"), require("scene_retry")(16)
local Patrol = require("mods.actors.patrol")
local s = Q.data
local formats = {"Singles","Doubles","Knockout","Mixed"}
local prizes = {{252,"Up-Grade"}, {235,"Dragon Scale"}, {233,"Metal Coat"}, {221,"King's Rock"}}
local athletes = {
    {"Sol",   {106,57,7,136,183,299,116}},
    {"Mai",   {45,58,34,80,92,202,79}},
    {"Oren",  {107,59,51,327,183,7,9}},
    {"Rae",   {94,60,26,247,85,138,95}},
    {"Ken",   {62,61,11,57,66,95,34}},
    {"Jin",   {110,62,26,188,53,92,85}},
    {"Uma",   {31,63,38,89,188,58,242}},
    {"Ivo",   {68,65,62,223,157,238,66}},
}
local function format(round)
    return s.towerMode == 4 and (round-1)%3+1 or s.towerMode
end
local function clock(seconds)
    return string.format("%d:%02d",seconds//60,seconds%60)
end
local function elapsed() return math.max(0,G.PlaySeconds()-s.towerStart) end
local function nextStop()
    return s.towerWins == 8 and "the owner on the roof" or ("the coach on "..(s.towerWins+2).."F")
end
local function guide()
    local roof=s.towerWins==8
    local warp=World.warp{zone=957+s.towerWins,x=roof and 7 or 5,z=roof and 8 or 12,dir=3,retry=retry}
    if not warp() then Q.say("Take the stairs to "..nextStop()..".") end
end
local function stop()
    s.towerMode,s.towerStart,s.towerWins=nil,nil,nil
end
local function cancel()
    stop()
    s.towerInterrupted=true
end
local function viable()
    local count=0
    for _,mon in ipairs(G.GetParty()) do
        if mon.isEgg==0 and mon.hp>0 then count=count+1 end
    end
    return count
end
local function records()
    for i,mode in ipairs(formats) do
        local best=s["towerBest"..i]
        Q.say(mode.." time trial: "..(best and clock(best) or "No record yet."))
    end
end
local function desk()
    if s.towerInterrupted then
        s.towerInterrupted=nil
        Q.say("Your last run ended early. Your previous records are safe.")
    end
    if s.towerMode then
        local choice=Q.choose(clock(elapsed()).." elapsed. Next up: "..nextStop()..".",{"Continue","Retire","Keep walking"})
        if choice==1 then return guide() end
        if choice==2 and Q.ask("Stop the clock and abandon this run?")==1 then
            stop()
            Q.say("Run cancelled. Your records haven't changed.")
        end
        return
    end
    if s.towerResult and not s["towerAward"..s.towerResult] then
        return Q.say("The owner still has your prize. Take the elevator to the roof.")
    end
    local action=Q.choose("Trainer Tower time trials",{"Enter","Records","Rules","Leave"})
    if action==2 then return records() end
    if action==3 then
        Q.say("Beat one coach on each floor from 2F to 9F. The timer stops when you speak to the owner on the roof. No experience or prize money here.")
        return Q.say("Knockout means three battles in a row. Mixed rotates through all three formats. Leaving the building ends your run.")
    end
    if action~=1 then return end
    local mode=Q.choose("Choose a course.",formats)
    if not formats[mode] then return end
    heal()
    local minimum=(mode==2 or mode==4) and 2 or 1
    if viable()<minimum then return Q.say("Bring at least "..minimum.." Pokémon able to battle.") end
    Q.say(formats[mode].." course. Eight floors to the roof. Ready? Go!")
    s.towerMode,s.towerWins,s.towerStart=mode,0,G.PlaySeconds()
    guide()
end

-- Limit the rewards override to an actual tower duel. The lobby shop stays usable.
local fighting=false
Mod.On("battle.exp",function() if fighting then return false end end)
Mod.On("money.change",function(e) if fighting and e.delta>0 then e.delta=0 end end)
local function challenge(round, actor)
    if not s.towerMode then return Q.say("Sign up for a timed run in the lobby.") end
    if round~=s.towerWins+1 then return Q.say("Next up: "..nextStop()..".") end
    local style=format(round)
    if style==2 and viable()<2 then return Q.say("Bring two fit Pokémon for a Double Battle. The nurse is in the lobby.") end
    if Q.ask(formats[style].." trial "..round.." of 8. Ready to battle?")~=1 then return end
    local npc=Q.map(956+round):npc(actor:Inspect().object)
    for leg=1,style==3 and 3 or 1 do
        local index=(round+leg-2)%8+1
        local coach=athletes[index]
        local party={coach[2]}
        if style==2 then party[2]=athletes[index%8+1][2] end
        local lost=false
        fighting=true
        local won=Trainer.fight(npc,coach[1],51,party,{
            id="tower-"..style.."-"..index,double=style==2,moneyRate=0,
            onDefeat=function() lost=true end,
        })
        fighting=false
        if lost then
            cancel()
            heal()
            Q.say("Time's up. Let's get you back to reception.")
            World.warp{zone=956,x=7,z=12,dir=3,retry=retry}()
            return
        end
        if not won then return end
    end
    s.towerWins=round
    if Q.ask(clock(elapsed())..". Floor cleared! Go straight to "..nextStop().."?")==1 then guide() end
end

return function(person,gift)
    Q.map(956):onInteract(7,10,records)
    local elevator = Q.map(966)
    local roof = false
    elevator:onEnter(function(previous) roof = previous==965 end)
    local toRoof = World.warp{zone=965,x=12,z=6,dir=2,retry=retry}
    local toLobby = World.warp{zone=956,x=17,z=10,dir=2,retry=retry}
    local function floorSelect()
        local choice = Q.choose(roof and "Current floor: Roof" or "Current floor: Lobby",{"Roof","Lobby","Cancel"})
        if choice ~= 1 and choice ~= 2 then return end
        if (choice==1)==roof then return Q.say("You're already on this floor.") end
        local ride = choice==1 and toRoof or toLobby
        if not ride() then Q.say("The elevator doors are blocked. Please try again.") end
    end
    for x=2,4 do elevator:onInteract(x,4,floorSelect) end
    person(956,"tower",52,8,12,desk)
    Q.map(956):onStep(function(e)
        if e.x==10 and e.z==9 and e.dir==0 and not s.towerMode then
            Q.run("tower-entry",function()
                Q.say("Welcome to Trainer Tower! Register here before climbing the stairs.")
                desk()
            end)
        end
    end)
    person(956,"tower-nurse",17,4,11,function()
        if Q.ask("Shall I restore your team?")==1 then heal() Q.say("Ready for another round!") end
    end)
    person(956,"tower-clerk",77,15,11,require("mods.shop-kit.shop")(Q).counter{
        prompt="Stock up before the climb.",offers={{item=25,label="Hyper Potion",price=1200},{item=28,label="Revive",price=1500}},
        success="Good luck!",funds="You're short on money.",failed="Make room in your Bag.",
    })
    person(956,"tower-runner",31,13,14,"Three battles without a break! I'll try the Knockout course next.")
    person(956,"tower-fan",28,3,14,"The stairs wear me out. I ask each coach to take me straight to the next floor.")
    Q.map(816):onEnter(function() if s.towerMode then cancel() end end)
    for round=1,8 do
        local zone=956+round
        local function battle(actor) challenge(round,actor) end
        person(zone,"coach-"..zone,46,6,12,battle)
        person(zone,"partner-"..zone,31,7,12,battle,function() return format(round)==2 end)
        Q.map(zone):onStep(function(e)
            if not s.towerMode or round~=s.towerWins+1 or e.z~=13 then return end
            if e.x~=6 and not (e.x==7 and format(round)==2) then return end
            local coach=Patrol.GetNPC("sevii-coach-"..zone)
            if coach then Q.run("tower-challenge",function() battle(coach) end) end
        end)
    end
    person(965,"referee",52,8,8,function()
        if s.towerMode then
            if s.towerWins~=8 then return Q.say("You still need to face "..nextStop()..".") end
            local mode,time=s.towerMode,elapsed()
            local key="towerBest"..mode
            local best=not s[key] or time<s[key]
            if best then s[key]=time end
            s.towerResult,s.towerTime=mode,time
            stop()
            Q.say(formats[mode].." in "..clock(time).."! "..(best and "A new record for the lobby board!" or "Try beating "..clock(s[key]).." next time."))
        end
        local mode=s.towerResult
        if not mode then return Q.say("Take the elevator down and enter a time trial at reception.") end
        local key="towerAward"..mode
        if s[key] then return Q.say("Your last run took "..clock(s.towerTime)..". One prize per course. Keep training!") end
        gift(prizes[mode][1],prizes[mode][2],key,true)
    end)
end
