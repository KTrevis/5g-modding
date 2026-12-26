local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local Trainer, moves = require("trainer"), require("field_moves")
local Patrol, World = require("mods.actors.patrol"), require("mods.world-kit.world")
local pickup, s = require("pickup"), Q.data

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
local sets = {
    [16]={51,33,28,16}, [8]={67,55,44,110}, [17]={51,17,28,98}, [19]={50,98,162,242}, [20]={50,98,242,162},
    [21]={51,64,31,43}, [22]={51,65,31,43}, [25]={9,85,98,86}, [35]={56,3,47,107},
    [42]={39,44,109,17}, [61]={11,55,95,34}, [64]={39,60,105,50}, [67]={62,280,69,89},
    [72]={29,51,48,35}, [73]={29,61,51,35}, [75]={69,88,222,111}, [76]={69,89,157,111},
    [80]={12,94,55,50}, [89]={60,188,34,151}, [95]={69,88,20,103}, [99]={52,11,152,43},
    [100]={9,209,129,103}, [101]={43,85,113,129}, [105]={69,125,155,29}, [111]={31,30,23,39},
    [115]={48,44,146,252}, [121]={35,61,105,129}, [122]={43,94,113,115}, [130]={22,44,82,56},
    [163]={15,33,95,64}, [164]={15,93,95,143}, [170]={10,55,86,209}, [171]={10,61,86,85},
    [177]={28,64,101,109}, [178]={28,94,101,109}, [179]={9,84,86,45}, [180]={9,85,86,45},
    [183]={37,55,111,205}, [185]={69,88,67,102}, [187]={34,33,78,73}, [188]={34,72,78,73},
    [191]={34,71,74,73}, [192]={34,75,74,73}, [211]={38,40,55,42}, [235]={20,55,52,84},
}
local function team(...)
    local members = {}
    for i=1,select("#",...),2 do
        local species,level = select(i,...)
        members[#members+1] = {species,level,table.unpack(sets[species])}
    end
    return members
end
local lass, boy, bird, hiker, swimmer, diver = {15,3},{11,2},{30,50},{64,74},{40,84},{41,85}
local painter,lady,breeder,psychic = {28,33},{17,42},{35,18},{184,36}
-- Swimmers come up to the player. Their line of sight stays over water.
local function fight(group,n,name,x,z,kind,party,before,after,when,dir)
    local register = group:sub(1,1)=="5" and five or six
    local spec = {name=name,x=x,z=z,dir=dir or 1,sprite=kind[1],class=kind[2],party=party,
        sight=2,seviiRematch=not when,stationary=kind~=swimmer and kind~=diver,before=before,after=after,when=when}
    register(group,n,spec,Trainer.place)
end
fight("5N",1,"Damian",95,15,painter,team(235,50),"Hold still! I'm painting your battle stance.","I never knew a pose could change so fast.")
fight("5N",2,"Cedric",84,16,painter,team(235,50),"My model keeps dipping its tail in the paint.","Maybe I'll let Smeargle sign this one.")
fight("5N",3,"Raymond",64,15,painter,team(235,50),"I came here to paint a storm.","That battle gave me enough inspiration.")
fight("5N",4,"Jacki",75,14,lady,team(187,48,188,50),"My little friends arrived on the breeze.","They'll be gone when the wind changes.")
fight("5N",5,"Gillian",85,12,lady,team(179,47,179,48,180,49),"My wool sweater crackles when I move.","I knitted it myself. It still holds a charge.")
fight("5N",6,"Destin",86,9,boy,team(20,48,17,48),"I've got the whole beach to myself!","I could use a little company.",nil,0)
fight("5N",7,"Toby",100,15,swimmer,team(61,48,72,48,73,48),"Race me to Lost Cave!","Don't let the current carry you past the entrance.")
fight("5N",8,"Alize",12,32,breeder,team(25,48,35,48,183,48),"Everyone wants a turn on my lap.","I raised all three from Eggs.")
fight("5M",1,"Milo",112,69,bird,team(16,47,17,49),"My flock can see the next island.","They follow the shoreline home.")
fight("5M",2,"Chaz",114,82,bird,team(21,47,22,49),"Hear that sharp whistle?","That's our signal to land.")
fight("5M",3,"Harold",117,95,bird,team(163,47,164,49),"I keep watch at night.","The owls take over when I fall asleep.")
fight("6R",1,"Stanly",73,181,hiker,team(75,48,95,48,75,48),"Every layer of rock tells a story.","Keep an eye out for carved dots.")
fight("6R",2,"Foster",74,186,hiker,team(76,50),"I need a partner for the next dig.","Golem can shift a whole hillside.")
fight("6R",3,"Larry",73,194,hiker,team(67,49,67,49),"My crew carries stones in pairs.","We never touch the carvings.")
fight("6R",4,"Daryl",55,180,hiker,team(185,50),"That tree just winked at me.","Sudowoodo fooled me again.")
fight("6R",5,"Hector",62,200,{54,32},team(111,49,115,49),"I followed some enormous footprints.","They led right back to my team.",nil,0)
fight("6C",1,"Rose",101,103,lass,team(191,49,192,49),"I grow flowers for their scent.","The breeze brings it all the way to town.")
fight("6C",2,"Edward",101,142,{54,32},team(100,46,100,46,101,47,122,48),"I can keep four balls in the air!","One of them floated away on its own.")
fight("6C",3,"Samir",100,118,swimmer,team(130,50),"See that wake behind me?","Gyarados hates swimming slowly.")
fight("6C",4,"Denise",103,140,diver,team(170,49,171,49),"My partners light the way after dark.","Look for little lights below the waves.",nil,3)
fight("6C",7,"Earl",100,166,hiker,team(95,49,67,49),"My boots are full of sand.","The ruins lie beyond this bend.",nil,0)
fight("6W",1,"Tylor",29,25,{63,29},team(211,49,211,49),"Careful with my catch!","Those spines go straight through a glove.")
fight("6W",2,"Mymo",27,43,swimmer,team(99,49,8,49),"You made it through the reefs!","Follow the rocks north to the cave.")
fight("6W",3,"Nicole",28,70,diver,team(183,50),"I learned to float by watching Marill.","Its tail always bobs up first.")
fight("6W",6,"Grunt",23,33,require("rocket").male,team(89,48,42,48,20,48),
    "Empty nets again! You'd better have something rare.","Did you see anything unusual in that cave?",
    function() return not s.depotClear and (s.seviiNetwork or 0)<6 end)
fight("6W",7,"Jaclyn",31,97,psychic,team(177,48,80,48,64,49),"I saw you coming in a dream.","The ending came as a surprise.",nil,0)
local function pair(group,n,x,z,name,kind,other,party)
    local id = "east"..group..n
    local challenge = six(group,n,{name=name,x=x,z=z,dir=1,sprite=kind[1],class=kind[2],party=party,
        double=true,seviiRematch=true,sight=2,stationary=true,before="Two of us, two of yours. Ready?",after="We need to practice our timing."},Trainer.place)
    local function talk(actor) challenge(actor,"We always battle together!") end
    six(group,n+1,{sprite=other,x=x+1,z=z,dir=1,talk=talk})
    Trainer.watch(Q.map(815), "east"..group..(n+1),x+1,z,1,2,talk,function() return s[id] end,true,other)
end
pair("6C",5,95,111,"Miu & Mia",{9,16},9,team(25,50,25,50))
pair("6W",4,25,53,"Ava & Geb",{41,85},40,team(61,50,121,50))
Trainer.place {zone=906,id="eastLawson",name="Lawson",x=15,z=15,dir=1,sprite=64,class=74,sight=2,
    party=team(95,47,75,48,105,49),before="Did we pass each other before?",after="Count the rocks and think of a clock."}
Trainer.place {zone=909,id="eastLaura",name="Laura",x=16,z=15,dir=1,sprite=184,class=36,sight=2,
    party=team(177,48,177,48,178,49),before="I can sense a fork in your path.",after="Sometimes a wrong turn leads to treasure."}

-- The eight pushable stones reset on leaving the valley. The pickups persist.
local directions = {[0]=Patrol.Move.up,Patrol.Move.down,Patrol.Move.left,Patrol.Move.right}
local function rock(index,x,z)
    six("6R",index,{sprite=206,x=x,z=z,dir=1,talk=function(actor)
        local dir = Mod.Game.GetPlayerFacing()
        if not moves.strength("Push this boulder with Strength?") then return end
        if not Q.walk(actor,{directions[dir](1)}) then Q.say("There's no room to move it that way.") end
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
            if not Q.player:receiveItem(item) then return Q.say("There's no room in your Bag.") end
            s[flag]=true
            actor:Despawn()
            Q.say("You found "..label.."!")
            Q.reward(item,label,"Sevii Islands")
        end})
end
ball("5V",5,88,56,24,"a Max Potion")
ball("5V",6,80,67,51,"a PP Up")
ball("5M",4,105,110,233,"a Metal Coat")
ball("6W",8,18,28,51,"a PP Up")
ball("6C",10,101,112,40,"an Elixir")
ball("6C",11,97,170,235,"a Dragon Scale")
ball("6R",14,47,203,45,"an HP Up")
ball("6R",15,59,180,23,"a Full Restore")
pickup(815,"eastSun",82,201,80,"a Sun Stone",{hidden=true})
pickup(967,"eastBigPearl",8,25,89,"a Big Pearl")
pickup(967,"eastTM36",17,3,363,"TM36 Sludge Bomb")
pickup(967,"eastPearl",1,16,88,"a Pearl")
pickup(967,"eastUpgrade",4,5,252,"an Up-Grade")
pickup(915,"eastCave10",15,13,251,"a Silk Scarf",{when=function() return s.selphyStage==3 end})
pickup(916,"eastCave11",15,15,255,"a Lax Incense")
pickup(917,"eastCave12",15,15,254,"a Sea Incense")
pickup(918,"eastCave13",15,15,29,"a Max Revive")
pickup(919,"eastCave14",15,15,50,"a Rare Candy")

local function text(line) return function() Q.say(line) end end
local function resident(zone,id,sprite,x,z,dir,line)
    actors.place {zone=zone,id="east-"..id,sprite=sprite,x=x,z=z,dir=dir,
        talk=type(line)=="function" and line or text(line)}
end
local function sign(zone,x,z,line) Q.map(zone):onInteract(x,z,text(line)) end
local function sailor(island,register,group,n)
    local board,_,x,z = require("ferry_boarding")(island+1,2)
    register(group,n,{sprite=75,x=x,z=z,dir=2,talk=function()
        if (s.seviiNetwork or 0)<3 then return Q.say("Celio issues Rainbow Passes at the Net Center on One Island.") end
        if Q.ask("Ready to board? You can choose your destination on the ferry.")~=1 then return end
        if not board() then Q.say("The gangway is busy. Please try again.") end
    end})
end
sailor(5,five,"5V",7)
sailor(6,six,"6C",12)
five("5V",1,{sprite=11,x=68,z=57,dir=1,talk=function()
    Q.say(s.depotClear and "The meadow is ours again! I'm going to look for bugs behind the old warehouse."
        or "I used to chase bugs through the meadow. Now the people at that warehouse keep shooing me away.")
end})
six("6C",8,{sprite=11,x=76,z=149,dir=2,talk=text("Follow Water Path to the east. Take the southern fork if you're looking for Ruin Valley.")})
six("6C",9,{sprite=64,x=81,z=144,dir=1,talk=text("In town I can count a few stars. Out here the whole sky is white with them.")})
resident(856,"dinner",28,10,5,2,"My husband went fishing before dawn. I put the soup on just in case he brings back another boot.")
resident(857,"meadow",44,4,8,1,function()
    Q.say(s.depotClear and "I opened the gate to our meadow again. All I ask is that you leave the wildflowers alone."
        or "My family has tended that meadow for generations. Nobody asked us before they built the warehouse.")
end)
resident(853,"chef",66,5,16,3,"I'm cooking for a lady at Resort Gorgeous. Her two Persian have their own menu!")
resident(853,"collector",31,10,12,2,"You're filling a Pokédex? Tell me which of your catches put up the biggest fight.")
resident(858,"ruins",64,10,12,2,"Ten years of looking for ruins, and that sealed door in the valley still has me stumped.")
resident(858,"trades",44,5,16,3,"Some Pokémon change when you trade them. A Seadra needs to hold a Dragon Scale for it to work.")
resident(860,"agatha",45,10,5,2,"Agatha made it to the Elite Four and kept battling for years. I aim to outlast her.")
resident(860,"mail",15,10,8,0,"Maybe I should write to him. If I buy some Mail today I'll have no excuse tomorrow.")
sign(814,72,53,"Five Island. The ferries keep time here.")
sign(815,74,147,"Six Island. Follow the old paths to the ruins.")
sign(815,97,104,"Wanted: the biggest Heracross on the islands. Measurements taken next door.")
sign(815,101,144,"Water Path. South to Ruin Valley.")
sign(815,57,100,"Green Path. Take your litter home.")
sign(815,86,100,"Green Path. Pattern Bush ahead.")
for _,x in ipairs({7,8}) do
    sign(855,x,3,"Pokémon Journal: A Persian uses its whiskers to judge the width of a gap. Watch them twitch before it leaps!")
end
for _,x in ipairs({3,4}) do
    sign(853,x,10,"Pokémon Journal: In Lost Cave the rocks form part of a clock. Count them to find the hour, then follow the hand.")
end
sign(926,15,11,"Raised dots tell a story. A red stone and a blue stone carry voices across time. Two friends bring them together and open a window to another world.")
local function cage()
    Q.say((s.depotClear or (s.seviiNetwork or 0)>=6) and "The door hangs open. Every Pokémon is free."
        or "Something small stirs behind the bars. The door is locked.")
end
for _,p in ipairs({{11,5},{10,5},{8,5},{7,5},{5,3},{4,3},{5,4},{4,4},{3,4},{2,4},{2,5},{3,5}}) do
    Q.map(967):onInteract(p[1],p[2],cage)
end
