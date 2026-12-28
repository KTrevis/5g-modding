local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Trainer = require("actors"), require("trainer")
local s = Q.data
local function person(zone,id,sprite,x,z,text,when,dir)
    actors.place {zone=zone,id="west-"..id,sprite=sprite,x=x,z=z,dir=dir or 1,when=when,
        talk=type(text)=="function" and text or function() Q.say(text) end}
end
local journal=require("field_journal")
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
local woman, man, belt, girl, crush = {41,85},{40,84},{46,51},{31,49},{47,64}
local function rival(zone,name,x,z,kind,team,before,after,when,partner,dir,swims,sight)
    local id="west-"..name:lower()
    local _,battle=Trainer.place {zone=zone,id=id,x=x,z=z,dir=dir or 1,sight=sight or 2,stationary=not swims,seviiRematch=true,
        name=partner and name.." & "..partner.name or name,class=kind[2],sprite=kind[1],
        party=team,double=partner~=nil,before=before,after=after,when=when}
    if partner then
        local function talk(actor) battle(actor,partner.before) end
        local second=partner.name:lower()
        person(zone,second,partner.sprite,x+1,z,talk)
        Trainer.watch(Q.map(zone),"west-"..second,x+1,z,1,2,talk,function() return s[id] end,true,partner.sprite)
    end
end

rival(810,"Amara",8,167,woman,{{86,36,47,45,196,62,156},{86,36,47,45,196,62,156},{87,36,47,196,62,156,329}},"Race me to the sandbar!","The spring must run under this beach. Even the shallows are warm.",function() return not s.seviiArrival end,nil,3,true)
rival(810,"Maria",46,34,woman,{{117,37,38,108,43,55,239},{117,37,38,108,43,55,239}},"Watch that wave!","There goes my waterproof makeup.",nil,nil,2,true)
rival(810,"Abigail",52,134,woman,{{54,35,6,50,93,103,244},{54,36,6,50,93,103,244},{55,37,6,50,93,103,244}},"I could use a break from the sun.","I need a cap like yours.",nil,nil,1,true)
rival(810,"Finn",42,41,man,{{121,38,35,229,105,129,109}},"The clouds are racing us!","You can see the whole sky out here.",nil,nil,3,true)
rival(810,"Garrett",53,88,man,{{90,35,75,333,48,62,182},{91,35,75,110,48,62,182},{8,38,67,44,229,182,240}},"Ever tried racing a Pokémon on foot?","Try swimming beside your partner next time.",nil,nil,2,false,3)
rival(810,"Tommy",45,27,{63,29},{{118,33,33,48,30,175,31},{118,33,33,48,30,175,31},{119,35,33,48,30,175,31},{119,35,33,48,30,175,31},{119,35,33,48,30,175,31}},"Something's tugging my line!","I lost the match and the catch.")
rival(810,"Sharon",44,72,crush,{{56,37,72,116,69,238,207,item=241}, {57,37,72,116,69,99,238,item=241}},"Spar with me before I head to the spa.","I like the way you time your attacks.")
rival(810,"Tanya",50,114,crush,{{106,38,7,116,136,170,193,item=241}, {107,38,51,8,7,327,5,item=241}},"Show me your strongest move!","Another hundred kicks before dinner!")
rival(810,"Shea",43,87,belt,{{66,38,62,193,279,233,66,item=241}, {67,38,62,69,193,279,233,item=241}},"That's my tenth lap. Your turn!","I should have saved a little strength.")
rival(810,"Hugh",49,86,belt,{{66,37,62,193,279,233,66,item=241}, {67,37,62,69,193,279,233,item=241}},"See my new gloves?","A good fit matters as much as style.")
rival(810,"Bryce",44,93,{30,50},{{33,36,38,40,30,270,31},{20,36,50,98,158,184,228},{28,36,8,28,40,163,129}},"Refill your flask before we fight.","The water tastes different near the volcano.")
rival(810,"Claire",46,120,girl,{{52,35,53,44,6,185,103},{52,35,53,44,6,185,103},{25,35,9,104,21,85,97},{35,35,56,107,111,118,322}},"Can we finish before lunch?","I ate half my picnic on the way here.")
rival(810,"Mik",45,122,{46,51},{{67,39,62,69,193,279,233,item=241},{57,39,72,116,69,99,238,item=241}},"My sister covers my blind side.","We need to work on our timing.",nil,
    {name="Kia",sprite=47,before="My brother and I train as a pair!"})

rival(812,"Nikki",29,28,{84,65},{{69,37,34,78,51,230,75},{70,37,34,77,78,51,230}},"Try to spot my partner among the flowers.","The forest is just north of here.")
rival(812,"Violet",91,29,{84,65},{{1,36,65,79,75,230,74},{2,36,65,77,79,75,230},{2,36,65,77,79,75,230}},"Can you hear the leaves rustle?","Careful on the bridge. Sound carries.")
rival(812,"Amira",37,31,girl,{{60,34,11,55,3,240,34},{61,35,11,55,3,240,34},{60,34,11,55,3,240,34}},"My float doubles as a battle ring!","Poliwag loves those little pools.")
rival(812,"Alexis",68,29,girl,{{120,34,35,293,129,61,107},{120,34,35,293,129,61,107},{98,34,52,106,341,23,12},{98,34,52,106,341,23,12}},"Guess who hides in the spray!","I always get soaked first.")
rival(812,"Tisha",49,22,woman,{{99,38,52,106,341,23,12}},"Last one into the water loses!","Something nibbled my swimsuit. I'd better stay in the water!",nil,nil,1,true)
rival(812,"Joy",100,29,{9,16},{{35,37,56,111,118,322,236},{35,37,56,111,118,322,236}},"My twin knows what I'm thinking.","We both picked the same plan.",nil,
    {name="Meg",sprite=9,before="Joy and I can battle together!"})

person(810,"grandfather",28,19,143,function()
    if linked() then return Q.say("My granddaughter traded with Hoenn this morning. Celio finally got through!") end
    if s.seviiDetour or (s.seviiTrip or 0)>1 then return Q.say("Even this far out at sea, our PCs can reach Kanto now.") end
    Q.say("Celio keeps our computers running. We're lucky he stayed on the island.")
end,nil,3)
person(810,"sun",44,24,139,"Come to thaw out? Even the winter wind feels warm here.")
person(812,"woman3",26,115,27,"This is our busiest island. I hope the next visitors leave their bikes at home.",quiet,3)
person(812,"boy3",8,119,36,"I'm training Doduo in Berry Forest. With one more head, we can pick three Berries at once!",quiet,3)
person(812,"doduo",4181,120,36,function() G.PlayCry(84) Q.say("Doduo: Kwee! Kwee!") end,quiet,2)

-- Local ferries all lead to the same deck. The purser checks passes before departure.
local boarding = require("ferry_boarding")
for i=1,3 do
    local board,zone,x,z=boarding(i+1,-1)
    person(zone,"sailor"..i,67,x,z,function()
        if not s.seviiTrip or s.seviiTrip==0 then return Q.say("Ask Bill about a pass before boarding.") end
        if Q.ask("Board the ferry? Pick your destination on deck.")~=1 then return end
        if not board() then Q.say("The gangway is busy. You can also board at the end of the pier.") end
    end,nil,3)
end
person(810,"shells",11,16,149,"I comb Treasure Beach after the tide goes out. Look south of One Island for the sandbar.",nil,2)
local function riders() return not quiet() end
person(812,"port-biker1",62,117,74,"Kanto Riders! Vrrrooom! My engine's so quiet I have to do the noise myself.",riders,3)
person(812,"port-biker2",62,126,74,"Hey! Who's paying for the gang's holiday? You?",riders,2)

-- The nurse and the two sales staff downstairs belong to the native Center.
person(829,"pallet",8,5,16,"You came from Pallet Town? I've never seen that name on our ferry board.",nil,3)
person(829,"volcano",64,11,12,"Mt. Ember has been quiet for years. Try the trail beyond Kindle Road.",nil,2)
person(829,"trade",31,9,15,function()
    Q.say(linked() and "I traded with my boyfriend in Hoenn! Tell Celio we both said thanks."
        or "My boyfriend lives too far away to trade. I hope Celio can do something about that.")
end,nil,3)
person(833,"gamer",11,9,15,"Lostelle's dad collects rare stones. He keeps his favorites at the Game Corner.",nil,3)
person(833,"bug",12,5,16,"I've been chasing bugs all the way up Cape Brink. That teacher has lived there for ages.",nil,2)
person(838,"tide",56,11,12,"The current between islands is too strong for Surf. Take the ferry instead.",nil,2)
person(838,"crush",15,5,16,"A Berry fell right into my hand in Berry Forest!",nil,3)
person(838,"news",67,9,15,function()
    Q.say(s.seviiDetour and "I checked my PC on the ship. The Kanto link is back!" or "The crew says they're fixing the PC link.")
end,nil,3)
person(831,"couple1",28,4,8,"Every clear morning I take my tea outside and watch the steam rise from Mt. Ember.",nil,3)
person(831,"couple2",29,9,8,"When did the volcano last erupt? My husband and I can't agree on a year.",nil,2)
person(832,"home",15,10,6,"My friends want to move to the city. I want to wake up to these waves forever.")
person(841,"friend",154,4,8,function()
    Q.say(safe() and "I'm going to play with Lostelle today. We're packing lunch together!"
        or "I'm not Lostelle! Have you checked Berry Forest? She picks fruit there.")
end)
witness(842,"fan",56,4,8,"Sabrina and the spoon","Sabrina in Saffron City can move things with her mind. I'm starting with a teaspoon.",nil,3)
person(842,"spoon",24,9,8,"Bend... Bend! Nothing. Do you think a smaller spoon would work?",nil,2)
person(843,"fishing",84,10,6,"I bought this place for the quiet. The fish are the only ones who know my favorite spot.")
person(844,"ghost",44,4,8,"I tell my son there are ghosts in Berry Forest. I don't want him going alone.",nil,3)
person(844,"child",8,9,8,"Dad made up those ghosts. I just want to play outside!")
person(845,"berry-girl",9,4,7,"My fingers are purple! Now everyone knows who picked the berries.")
person(840,"department",31,10,6,"Could this whole shop really fit inside a single floor of Celadon Department Store?",nil,2)
person(840,"medicine",11,9,9,"We often use Berries from the forest instead of buying medicine.",nil,0)
person(840,"relief",30,3,6,function()
    Q.say(quiet() and "I'm glad those bikers left before they smashed our windows!" or "Those bikers are making the windows shake!")
end,nil,3)

person(889,"spa-elder",28,10,31,"The warmest spot is in the middle. Stand there a moment and your team will feel better.",nil,3)
person(889,"chowder",24,19,32,"I have a bowl of chowder after my bath. That warms me on the inside, too!",nil,2)
witness(889,"bruno",46,15,34,"Bruno at the spa","Bruno sometimes comes here to rest after training. I can never match his pace.",nil,0)
person(889,"spring",29,18,31,"The mineral water keeps my skin soft. Try it for yourself.")
person(889,"spa-entry",18,13,35,"A hot soak is just what sore muscles need after the long climb.",nil,3)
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
            Q.say("The water is perfectly warm. It feels exquisite…")
            Q.say("You and your Pokémon were fully refreshed!")
        end)
    end
end)

-- Expand by one visit at a time even when the first visit is after the League.
local aisles={
    {{item=3,label="Great Ball",price=600},{item=26,label="Super Potion",price=700}},
    {{item=2,label="Ultra Ball",price=1200},{item=25,label="Hyper Potion",price=1200}},
    {{item=23,label="Full Restore",price=3000},{item=28,label="Revive",price=1500}},
    {{item=51,label="PP Up",price=9800},{item=52,label="Zinc",price=9800}},
}
local welcome={
    "My brother and I just opened this stall. We only have a couple of things so far.",
    "Thanks for finding Lostelle! Our friends on Three Island have sent new supplies.",
    "A Champion at my stall! The latest shipment includes Full Restores.",
    "The Hoenn link opened up new trade routes. Have a look at these imports!",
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
    counters[i]=Shop.counter{prompt="What would you like?",offers=offers,success="Thanks for shopping on Two Island!",
        funds="You need more money.",failed="Check the space in your Bag."}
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
person(811,"seller",26,39,50,"The shopkeeper's brother works at the Game Corner to pay for new stock.",function() return shopLevel()>=2 end,2)
witness(811,"beauty",84,44,44,"Bruno on Two Island","I saw Bruno carrying his own luggage off the ship. One training weight in each hand!",function() return shopLevel()>=3 end)
person(811,"collector",73,35,52,"I check this stall after every shipment. They get some rare imports.",function() return shopLevel()>=4 end,3)
person(811,"stall-sailor",67,33,57,"The brothers who started this stall came all the way from Celadon.",nil,3)
person(811,"jumper",8,46,57,"Lostelle picks Berries on Three Island. I wish I could go with her!",nil,2)
person(811,"cape-boy",30,26,58,"The teacher at Cape Brink wants to see the first Pokémon in your party.",nil,0)

Q.map(837):onInteract(7,5,function() Q.say("Rare stones gleam inside the display case.") end)

local function sign(zone,x,z,line)
    Q.map(zone):onInteract(x,z,function() Q.say(line) end)
end
sign(810,22,142,"One Island. Follow the steam north to Mt. Ember.")
sign(810,23,135,"Pokémon Net Center. Regional links and team care.")
sign(810,45,68,"Ember Spa. Look for an Ether one step west and three south of this sign.")
sign(810,40,124,"Kindle Road. Check the trail three steps east, then seven and eighteen steps north, for supplies.")
sign(811,16,49,"Fast current! Stay ashore. No fishing beyond this point.")
sign(811,37,54,"Two Island. Visit the market stall to the north.")
sign(811,47,57,"Joyful Game Corner")
sign(812,121,50,"Three Island. A Zinc is hidden three steps west and seven north of this sign.")
sign(812,104,28,"Bond Bridge. Tread softly as you cross.")
sign(812,27,26,"Berry Forest ahead. Leave some fruit for the wild Pokémon!")
sign(887,10,35,"Berry Forest. Watch out for wild Pokémon hiding among the Berries!")

-- All sixteen actor slots are in use on One and Three Island. Their signposts
-- give precise directions to hidden tiles instead of using additional balls.
local pickup=require("pickup")
pickup(810,"westEther",44,71,38,"an Ether",{hidden=true})
pickup(810,"westRepel",43,106,77,"a Max Repel",{hidden=true})
pickup(810,"westCarbos",43,117,48,"a Carbos",{hidden=true})
pickup(812,"westZinc",118,43,52,"a Zinc",{hidden=true})
pickup(811,"westRevive",48,56,28,"a Revive")
pickup(887,"westMaxEther",10,13,39,"a Max Ether")
pickup(887,"westHeal",27,14,27,"a Full Heal")
pickup(887,"westMaxElixir",12,46,41,"a Max Elixir")

-- These small trees grow back on the next visit, like the temporary trees
-- in the scenario. Leave a path to Lostelle even without a Cut user.
local moves=require("field_moves")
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
                Q.say("The path is clear!")
            end
        end}
end
