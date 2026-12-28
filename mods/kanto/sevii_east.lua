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
local lass, boy, bird, hiker, swimmer, diver = {15,3},{11,2},{30,50},{64,74},{40,84},{41,85}
local painter,lady,breeder,psychic = {28,33},{17,42},{35,18},{184,36}
-- Swimmers come up to the player. Their line of sight stays over water.
local function fight(group,n,name,x,z,kind,party,before,after,when,dir)
    local register = group:sub(1,1)=="5" and five or six
    local spec = {name=name,x=x,z=z,dir=dir or 1,sprite=kind[1],class=kind[2],party=party,
        sight=2,seviiRematch=not when,stationary=kind~=swimmer and kind~=diver,before=before,after=after,when=when}
    register(group,n,spec,Trainer.place)
end
fight("5N",1,"Damian",95,15,painter,{{235,50,20,223,146,264,5}},"Hold still! I'm painting your battle stance.","I never knew a pose could change so fast.")
fight("5N",2,"Cedric",84,16,painter,{{235,50,20,19,91,291,340}},"My model keeps dipping its tail in the paint.","Maybe I'll let Smeargle sign this one.")
fight("5N",3,"Raymond",64,15,painter,{{235,50,20,238,224,38,120}},"I came here to paint a storm.","That battle gave me enough inspiration.")
fight("5N",4,"Jacki",75,14,lady,{{187,48,34,79,73,178,72,item=90}, {188,50,34,79,73,178,72,item=90}},"My little friends arrived on the breeze.","They'll be gone when the wind changes.")
fight("5N",5,"Gillian",85,12,lady,{{179,47,9,86,178,113,87,item=90}, {179,48,9,86,178,113,87,item=90}, {180,49,9,86,178,113,87,item=92}},"My wool sweater crackles when I move.","I knitted it myself. It still holds a charge.")
fight("5N",6,"Destin",86,9,boy,{{20,48,50,158,184,228,162}, {17,48,51,18,17,297,97}},"I've got the whole beach to myself!","I could use a little company.",nil,0)
fight("5N",7,"Toby",100,15,swimmer,{{61,48,11,3,240,34,187}, {72,48,29,61,35,112,103}, {73,48,29,61,35,112,103}},"Race me to Lost Cave!","Don't let the current carry you past the entrance.")
fight("5N",8,"Alize",12,32,breeder,{{25,48,9,21,85,97,87}, {35,48,56,322,236,113,309}, {183,48,37,61,38,240,56}},"Everyone wants a turn on my lap.","I raised all three from Eggs.")
fight("5M",1,"Milo",112,69,bird,{{16,47,51,17,297,97,119}, {17,49,51,18,17,297,97}},"My flock can see the next island.","They follow the shoreline home.")
fight("5M",2,"Chaz",114,82,bird,{{21,47,51,332,119,65,97}, {22,49,51,228,119,65,97}},"Hear that sharp whistle?","That's our signal to land.")
fight("5M",3,"Harold",117,95,bird,{{163,47,15,95,115,36,93}, {164,49,15,95,115,36,93}},"I keep watch at night.","The owls take over when I fall asleep.")
fight("6R",1,"Stanly",73,181,hiker,{{75,48,69,120,205,350,89}, {95,48,69,225,201,21,231}, {75,48,69,120,205,350,89}},"Every layer of rock tells a story.","Keep an eye out for carved dots.")
fight("6R",2,"Foster",74,186,hiker,{{76,50,69,120,205,350,89}},"I need a partner for the next dig.","Golem can shift a whole hillside.")
fight("6R",3,"Larry",73,194,hiker,{{67,49,62,279,233,66,238}, {67,49,62,279,233,66,238}},"My crew carries stones in pairs.","We never touch the carvings.")
fight("6R",4,"Daryl",55,180,hiker,{{185,50,69,157,335,185,21}},"That tree just winked at me.","Sudowoodo fooled me again.")
fight("6R",5,"Hector",62,200,{54,32},{{111,49,31,184,350,32,36}, {115,49,48,99,203,146,179}},"I followed some enormous footprints.","They led right back to my team.",nil,0)
fight("6C",1,"Rose",101,103,lass,{{191,49,34,283,241,235,202}, {192,49,34,331,241,80,76}},"I grow flowers for their scent.","The breeze brings it all the way to town.")
fight("6C",2,"Edward",101,142,{54,32},{{100,46,9,129,113,209,49}, {100,46,9,129,113,209,49}, {101,47,43,129,209,120,49}, {122,48,43,94,272,115,227}},"I can keep four balls in the air!","One of them floated away on its own.")
fight("6C",3,"Samir",100,118,swimmer,{{130,50,22,239,56,240,349}},"See that wake behind me?","Gyarados hates swimming slowly.")
fight("6C",4,"Denise",103,140,diver,{{170,49,10,109,36,56,268}, {171,49,10,55,209,109,36}},"My partners light the way after dark.","Look for little lights below the waves.",nil,3)
fight("6C",7,"Earl",100,166,hiker,{{95,49,69,225,201,21,231}, {67,49,62,279,233,66,238}},"My boots are full of sand.","The ruins lie beyond this bend.",nil,0)
fight("6W",1,"Tylor",29,25,{63,29},{{211,49,38,279,36,56,194}, {211,49,38,279,36,56,194}},"Careful with my catch!","Those spines go straight through a glove.")
fight("6W",2,"Mymo",27,43,swimmer,{{99,49,52,341,23,12,182}, {8,49,67,229,182,240,130}},"You made it through the reefs!","Follow the rocks north to the cave.")
fight("6W",3,"Nicole",28,70,diver,{{183,50,37,61,38,240,56}},"I learned to float by watching Marill.","Its tail always bobs up first.")
fight("6W",6,"Grunt",23,33,require("rocket").male,{{89,48,60,107,103,151,188}, {42,48,39,17,109,314,212}, {20,48,50,158,184,228,162}},
    "Empty nets again! You'd better have something rare.","Did you see anything unusual in that cave?",
    function() return not s.depotClear and (s.seviiNetwork or 0)<6 end)
fight("6W",7,"Jaclyn",31,97,psychic,{{177,48,28,101,109,248,273}, {80,48,12,94,29,133,281}, {64,49,39,94,248,105,115}},"I saw you coming in a dream.","The ending came as a surprise.",nil,0)
local function pair(group,n,x,z,name,kind,other,party)
    local id = "east"..group..n
    local challenge = six(group,n,{name=name,x=x,z=z,dir=1,sprite=kind[1],class=kind[2],party=party,
        double=true,seviiRematch=true,sight=2,stationary=true,before="Two of us, two of yours. Ready?",after="We need to practice our timing."},Trainer.place)
    local function talk(actor) challenge(actor,"We always battle together!") end
    six(group,n+1,{sprite=other,x=x+1,z=z,dir=1,talk=talk})
    Trainer.watch(Q.map(815), "east"..group..(n+1),x+1,z,1,2,talk,function() return s[id] end,true,other)
end
pair("6C",5,95,111,"Miu & Mia",{9,16},9,{{25,50,9,85,97,87,113}, {25,50,9,85,97,87,113}})
pair("6W",4,25,53,"Ava & Geb",{41,85},40,{{61,50,11,3,240,34,187}, {121,50,35,229,105,129,109}})
Trainer.place {zone=906,id="eastLawson",name="Lawson",x=15,z=15,dir=1,sprite=64,class=74,sight=2,
    party={{95,47,69,225,201,21,231}, {75,48,69,120,205,350,89}, {105,49,69,155,99,206,37}},before="Did we pass each other before?",after="Count the rocks and think of a clock."}
Trainer.place {zone=909,id="eastLaura",name="Laura",x=16,z=15,dir=1,sprite=184,class=36,sight=2,
    party={{177,48,28,100,273,248,109}, {177,48,28,100,273,248,109}, {178,49,28,101,100,273,248}},before="I can sense a fork in your path.",after="Sometimes a wrong turn leads to treasure."}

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
sign(815,97,104,"Water Path. Head west for Pattern Bush.")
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
