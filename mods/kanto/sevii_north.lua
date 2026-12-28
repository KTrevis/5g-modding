-- Mt. Ember, Four Island and the Seven Island trail.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Patrol, healParty = require("mods.actors.patrol"), require("heal_party")
local actors, Trainer = require("actors"), require("trainer")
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
        sight=2,stationary=true,seviiRematch=true,when=when,sprite=sprite,class=class,name=name,
        double=partner~=nil,party=party,before=before,after=after}
    if key~="m" then groups[key][i]=refresh end
    if not partner then return end
    local function talk(actor) challenge(actor,partner[2]) end
    walker(key,i+1,partner[1],x+1,z,talk)
    Trainer.watch(seven,"north-"..key..(i+1),x+1,z,1,2,talk,function() return not when() or s[id] end,true,partner[1])
end

duel("m",1,17,36,1,"Logan",36,24,{{102,37,34,79,77,78,93}, {103,40,34,121,23,93,95}},
    "This grove grows in volcanic ash. So does my team!", "The first shower turns all that ash into mud.")
duel("m",2,16,48,1,"Beth",37,25,{{69,38,34,78,51,230,75}, {44,38,34,78,79,51,236}, {44,38,34,78,79,51,236}},
    "Stand downwind. My partners are flowering!", "That scent carries all the way to the spa.")
duel("m",3,22,42,1,"Jocelyn",47,64,{{107,38,51,8,7,327,5,item=241}, {107,38,51,8,7,327,5,item=241}},
    "One glove for the heat and one for the cold!", "Sometimes they trade gloves to fool me.")

duel("n",4,50,24,1,"Dario",183,35,{{203,52,39,242,60,316,97}},
    "I can see the tower reflected in your eyes.", "My partner can see it even with its back turned.")
duel("n",5,48,41,1,"Rodette",184,36,{{177,48,28,101,109,273,248}, {96,48,15,94,50,244,248}, {97,50,15,94,95,244,248}},
    "Do you dream in letters? I keep seeing an eye.", "The dreams started when I visited the ruins.")
duel("n",6,47,75,1,"Miah",14,5,{{182,50,34,230,78,345,80}, {182,50,34,230,78,345,80}},
    "Follow the scent of flowers!", "My team prefers dancing to hiking.")
duel("n",7,54,80,1,"Mason",54,32,{{100,47,43,129,113,209,49}, {204,47,5,191,117,229,36}, {100,47,43,129,113,209,49}, {204,47,5,191,117,229,153}},
    "Catch! Wait, which one did I throw?", "Next time I'll juggle empty Poké Balls.")
duel("n",8,48,85,0,"Nicolas",36,24,{{70,51,34,75,51,230,35}, {71,51,34,75,51,79,78}},
    "Those leaves look sharp. Can you get past them?", "I wear thick gloves when we train.")
duel("n",9,52,90,1,"Madeline",37,25,{{44,51,34,80,51,230,77}, {45,51,34,80,236,51,78}},
    "Is your team ready for pollen season?", "Carry a handkerchief in the canyon.")
duel("n",10,44,96,1,"Eve & Jon",31,49,{{55,50,13,93,103,244,154}, {54,50,13,103,244,154,56}},
    "We met by this very stream.", "Neither of us remembers who won that day.",{30,"Two ducks against two of yours!"})

duel("s",1,78,115,1,"Cyndy",47,64,{{57,48,72,69,99,238,207,item=241}, {237,48,22,229,68,97,197,item=241}, {67,48,62,279,233,66,238,item=241}},
    "I ran all the way here. Ready for round two?", "Maybe I should rest before the tower.")
duel("s",2,67,120,1,"Evan",36,24,{{28,48,8,40,163,129,154}, {108,48,20,35,50,21,103}, {217,49,62,156,163,173,37}},
    "Careful where you step. The sand is moving!", "Sandslash digs a bed every time we stop.")
duel("s",3,72,125,1,"Jackson",36,24,{{114,49,34,21,72,20,275}, {102,49,34,93,77,140,115}, {103,49,34,93,121,79,23}},
    "Take a look at the roots on that cliff!", "My Tangela blends right in.")
duel("s",4,80,130,1,"Katelyn",37,25,{{113,52,30,121,111,107,135}},
    "We carry enough supplies for two.", "Chansey always packs an extra egg.")
duel("s",5,74,145,1,"Leroy",30,50,{{112,47,69,36,32,350,184}, {80,48,20,94,29,133,50}, {115,47,48,146,44,203,179}, {67,48,62,238,233,279,69}, {217,50,62,163,185,173,156}},
    "Five different ways to cross a canyon. Pick one!", "The long way round gave us time to train.")
duel("s",6,78,155,1,"Michelle",31,49,{{53,47,7,163,103,185,44}, {87,47,47,58,36,196,45}, {38,48,18,53,109,261,288}, {78,48,50,340,97,83,36}, {203,50,39,242,60,23,316}},
    "I race the tide to the last chamber every morning.", "You beat me there today.")
duel("s",7,72,110,1,"Lex & Nya",30,50,{{241,52,47,34,208,45,111}, {128,52,22,37,30,228,207}},
    "Hear those hooves? Here comes the herd!", "Time to let them graze.",{26,"Stay together and watch our flanks!"})
duel("s",10,47,180,2,"Brandon",64,74,{{95,50,69,225,201,21,231}},
    "A stone just moved behind you!", "Onix keeps rearranging my excavation.")
duel("s",11,60,175,2,"Benjamin",64,74,{{74,48,69,89,350,205,120}, {75,48,69,89,350,88,120}, {75,48,69,89,350,88,120}},
    "Help me sort these rocks by weight!", "They keep climbing out of the scale.")
duel("s",12,118,175,3,"Edgard",28,33,{{235,50,20,252,245,182,98}},
    "Hold that pose! I need a model for my mural.", "Smeargle paints faster than I do.")
duel("s",13,135,185,0,"Clifford",44,76,{{105,49,69,155,99,206,37}, {55,49,13,93,103,244,154}},
    "A battle among the ruins? What a splendid setting!", "I must bring a folding chair next time.")

local journal = require("field_journal")
local function testimony(zone,title,sprite,x,z,text)
    local i=#journal.notes+1
    journal.notes[i]={zone,title,sprite,x,z,text}
    return journal.interview(i)
end
local dolls=testimony(813,"Lorelei's dolls",9,39,39,
    "I peeked into Lorelei's house. Her dolls have their own chairs! Please don't tell her I looked.")
local lapras=testimony(813,"First partners",46,29,37,
    "Lorelei has left for the League. She was just a girl when she met Lapras in Icefall Cave.")
local bruno=testimony(816,"The sparring ledge",46,72,135,
    "Bruno and Brawly used to train on that ledge. You can still see the marks their feet left in the stone.")
local moves=require("move_specialists")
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
walker("n",1,30,46,60,moves.tutor("northDance",14,"Swords Dance",
    "Keep the rhythm steady. Swords Dance sharply raises Attack.",moves.machine(14)))
walker("n",2,46,50,55,"Our oldest story says the islands rose one at a time. Seven islands in seven days.")
walker("n",3,73,55,60,"The tower draws visitors north. South of here, whole stretches of canyon are still wild.")
walker("s",9,46,72,135,bruno)
resident(870,"blaster",64,36,48,moves.tutor("northExplosion",153,"Explosion",
    "Explosion knocks out the user. Always have a partner in reserve.",moves.machine(153)))
resident(851,"slam",18,4,8,moves.tutor("northSlam",34,"Body Slam",
    "Bend your knees when you land. The floorboards will thank you!",slam),nil,3)
resident(851,"cushion",18,10,8,"Oof! My brother calls that practice. I call it a very short nap.",nil,2)
resident(813,"dolls",9,39,39,dolls,nil,2)
resident(813,"snow",18,35,35,"A handful of clean ice from the cave, a splash of juice... instant slush!",nil,3)
resident(813,"neighbor",46,29,37,function()
    if s.seviiNetwork==7 then return lapras() end
    Q.say("Lorelei is back! When the city gets too noisy she comes home to the sound of the falls.")
end,nil,2)
sign(813,21,34,"Four Island. A warm welcome at the foot of the ice.")
sign(813,42,38,"Lorelei's house. Please wipe your feet.")
sign(816,57,59,"Seven Island. The canyon trail starts at the southern bridge.")
sign(816,48,18,"Trainer Tower. Race the clock in the course of your choice.")
sign(816,42,40,"Trainer Tower ahead. Follow the north shore.")
sign(816,54,96,"Sevault Canyon. Rest before you cross the ridge.")
sign(816,80,161,"Tanoby Ruins. Seven chambers across the water.")

local pickup=require("pickup")
local function ball(i,zone,x,z,item,label)
    pickup(zone,"northBall"..i,x,z,item,label)
end
ball(1,870,26,18,2,"an Ultra Ball")
ball(2,870,33,12,82,"a Fire Stone")
ball(3,870,45,36,56,"a Dire Hit")
ball(4,813,14,28,91,"a Star Piece")
ball(5,813,46,40,90,"Stardust")
ball(6,884,20,9,2,"an Ultra Ball")
ball(7,885,14,17,23,"a Full Restore")
ball(8,885,22,9,246,"NeverMeltIce")
ball(9,816,73,142,221,"a King's Rock")
ball(10,816,67,126,41,"a Max Elixir")
ball(11,816,71,112,require("items").nugget,"a Nugget")
ball(12,869,10,4,256,"a Lucky Punch")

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
    if collection==0 then return Q.say("I make stickers for League Champions, Trainers who hatch Eggs and Trainers who win a rematch.") end
    local names={}
    for i,name in ipairs({"League crown","Hatchling","Rematch star"}) do
        if collection & (1<<(i-1)) ~=0 then names[#names+1]=name end
    end
    if collection~=old then
        Q.say("You've earned a new sticker! I'll add it to your collection.")
        s.northStickers=collection
    end
    Q.say("Your sticker album: "..table.concat(names,", ")..".")
end
resident(852,"stickers",44,4,8,stickers)

for _,pet in ipairs({
    {4181,84,17,31,"Doduo: Kwee! Kwee!",3},{4126,29,19,32,"Nidoran: Nii!",3},
    {4129,32,20,32,"Nidoran: Raaan!",2},{4151,54,22,30,"Psyduck: Kwa?",1},
}) do
    resident(813,"pet"..pet[2],pet[1],pet[3],pet[4],function() G.PlayCry(pet[2]) Q.say(pet[5]) end,nil,pet[6])
end
-- Lorelei starts with six toys. Every subsequent Hall of Fame entry
-- brings another one home, including on saves made before this update.
local collection={
    {4137,2,3,"Wigglytuff"},{4183,11,4,"Seel"},{4121,8,3,"Pikachu"},
    {4176,12,7,"Slowpoke"},{4177,2,9,"Slowbro"},{4151,2,7,"Psyduck"},
    {4149,11,6,"Meowth"},{4210,12,8,"Chansey"},{4136,7,9,"Jigglypuff"},
    {4126,3,9,"Nidoran female"},{4129,3,7,"Nidoran male"},{4114,10,3,"Pidgeot"},
    {4118,12,5,"Fearow"},{4228,11,9,"Lapras"},
}
for i,toy in ipairs(collection) do
    resident(849,"toy"..i,toy[1],toy[2],toy[3],"A soft "..toy[4].." doll. The tag is stitched with Lorelei's initials.",
        function() return i<=6+math.max(0,(s.northWins or 1)-1) end)
end

resident(848,"local",44,10,8,"Lorelei was a regular here long before she joined the Elite Four.",nil,2)
resident(848,"camper",11,10,5,"I packed for a tropical island. Nobody warned me about Icefall Cave!")
resident(866,"nature",15,10,8,"My two Pokémon are the same species. One loves a crowd and the other hides behind me.",nil,2)
resident(866,"angler",63,10,5,"The fish here don't bite like the ones back home. Try a different rod.")
resident(866,"supplies",64,7,4,"Repels, Potions and a partner that knows Surf. I'm ready for the ruins!")
resident(846,"rare",30,3,12,"A rare Ice Pokémon lives in the cave. Please leave enough for the next generation.",nil,3)
resident(846,"eggs",26,11,12,"The Day Care couple once found an Egg between two Pokémon. They still talk about it.",nil,2)
resident(846,"issue",44,3,15,"The ferry brought my fishing magazine. Where's the new Pokémon Journal?",nil,2)
resident(864,"link",44,3,12,"A link between islands can change a whole town. Ask Celio what he's working on.",nil,3)
resident(864,"wake",67,11,12,"Did you come on the ferry? On a clear day you can see all seven islands from the deck.")
resident(864,"tower",14,9,15,"Trainer Tower is north of town. My best time is still on the board!",nil,2)
for _,zone in ipairs({846,864}) do
    for x=3,4 do
        sign(zone,x,10,zone==846 and "Pokémon Journal, last month's issue. The first page is missing." or
            "Pokémon Journal: Trainers are racing the clock on Seven Island. The tower offers four courses.")
    end
end
local World=require("mods.world-kit.world")
local boarding=require("ferry_boarding")
for _,island in ipairs({4,7}) do
    local board,zone,x,z=boarding(island+1,-1)
    resident(zone,"sailor"..island,67,x,z,function()
        if (s.seviiNetwork or 0)<3 then return Q.say("Please show a Rainbow Pass to board here.") end
        if Q.ask("Board the ferry? Choose your destination on deck.")~=1 then return end
        if not board() then Q.say("The gangway is busy. Try again at the end of the pier.") end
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
    if Q.ask("Two steps left and a spin! Dance with Chansey?")~=1 then return Q.say("Join us when you're ready!") end
    step(true)
    healParty()
    s.northDanced=true
    Q.say("Your party looks refreshed. Come back for another dance any time!")
end
resident(869,"dancer",30,4,8,dance,nil,3)
resident(869,"chansey",4210,10,8,function() G.PlayCry(113) Q.say("Chansey: Chaan! Chaan!") end,nil,2)

-- An original visiting Trainer stands in for an e-Reader card. Party
-- management stays on the PC, so the player's team never needs restoring.
local enter=World.warp{zone=868,x=5,z=9,dir=0,retry=require("scene_retry")(16)}
local leave=World.warp{zone=867,x=9,z=4,dir=1,retry=require("scene_retry")(16)}
local function ready()
    if G.PartyCount()<1 or G.PartyCount()>3 then
        Q.say("Each side can bring one to three Pokémon. The PC is in the Pokémon Center.")
        return false
    end
    return true
end
local function hostess()
    if s.northGuest then return Q.say("I saw that last move through the doorway. You gave my guest a splendid match!") end
    if Q.ask("I used to battle on the mainland. Will you take on my guest in the back room?")~=1 then
        return Q.say("Another time, then. I do miss watching a good battle.")
    end
    if not ready() then return end
    Q.say("My guest is called Fern. Take your place on the rug!")
    s.northGuestInvited=true
    if not enter() then Q.say("Go through the door at the back when you're ready.") end
end
resident(867,"hostess",46,4,8,hostess)
sign(867,9,5,"A cool draft slips around the old box.")
local watching,draw
Mod.On("battle.end",function(e)
    if watching then draw=e.outcome==G.OUTCOME_DRAW end
end)
local reactions={
    "You won! That last move took me right back to my days on the mainland.",
    "You lost, but your partners never stopped trying. Come and challenge Fern again.",
    "A draw! It has been years since I saw such an evenly matched pair.",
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
    if s.northGuest then return Q.say("Fern: Thanks for the battle! Our host has been smiling all afternoon.") end
    if not s.northGuestInvited then return Q.say("Fern: Please speak with our host in the front room first.") end
    if not ready() then return end
    Q.say("Fern: Every island has its own style. Show me yours!")
    local info=actor:Inspect()
    if not info then return end
    watching,draw=true,false
    local won=Trainer.fight(Q.map(868):npc(info.object),"Fern",5,
        {{40,49,56,47,3,34},{24,50,22,44,51,35},{135,51,10,85,98,42}},
        {id="northGuest",after="I couldn't keep up!",onDefeat=function() end})
    watching=false
    s.northGuestResult=won and 1 or draw and 3 or 2
    Q.player:heal()
    if won then s.northGuest=true end
    Q.say(won and "Fern: You win! Let's tell our host." or "Fern: That was close. Come back for another match.")
    leave()
end)
