local keys, items = require("sevii_items"), require("items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, moves = require("mods.world-kit.world"), require("field_moves")
local Trainer, rocket = require("trainer"), require("rocket")
local fx, rivalMusic = require("mods.visual-effects.field"), require("rival_music")
local s, M = Q.data, Patrol.Move
local function stage() return s.seviiNetwork or 0 end
local function wait(n) for _ = 1, n do coroutine.yield() end end
local function face(dir)
    for _ = 1, 16 do
        if G.GetPlayerFacing() == dir then break end
        G.HoldDirections(dir)
        coroutine.yield()
    end
    G.HoldDirections()
end

local depot = Q.map(967)
local function occupied() return not s.depotClear and stage() < 6 end
local function grunt(zone, id, pair, x, z, dir, party, before, after)
    Trainer.place {zone=zone, id=id, sprite=pair[1], class=pair[2], x=x, z=z, dir=dir,
        when=occupied, stationary=true, sight=2, name="Grunt", party=party, before=before, after=after}
end
grunt(814, "meadowWest", rocket.male, 87,69,3,
    {{19,48,50,116,228,162,283}, {88,48,1,107,103,151,188}, {89,48,60,107,103,151,188}},
    "This meadow belongs to our delivery crew!", "Our cargo comes from Four Island.")
grunt(814, "meadowSouth", rocket.male, 88,73,0,
    {{109,49,26,262,114,108,124}, {110,49,26,114,108,124,120}},
    "We'll signal the ship with a smoke plume!", "Looks like the wind changed.")
grunt(814, "meadowEast", rocket.female, 90,72,2,
    {{23,48,22,254,256,255,114}, {44,48,34,79,51,236,80}, {44,48,34,79,51,236,80}},
    "The boss pays me to keep tourists out.", "I'd quit, but he still owes me for last month.")
grunt(967, "depotHounds", rocket.female, 6,5,3,
    {{228,49,48,316,185,53,242}, {228,49,18,316,185,53,242}},
    "My hounds can pick out a stranger by scent.", "How am I going to feed all these Pokémon?")
grunt(967, "depotLifters", rocket.male, 15,11,1,
    {{66,48,62,233,66,238,184}, {66,48,62,233,66,238,184}, {67,48,62,279,233,66,238}},
    "We lift crates all day. Want to try us?", "Those cages weigh a ton.")
grunt(967, "depotSleep", rocket.male, 17,15,3,
    {{97,49,15,96,94,244,207}, {97,49,15,96,94,244,207}},
    "One little nap and you'll wake up on the mainland.", "I could use a nap myself.")

-- The console occupies the easternmost tile. Leave the aisle beside it free.
Trainer.place {zone=967, id="depotSwitch", sprite=rocket.female[1], class=rocket.female[2],
    x=26, z=16, dir=1, stationary=true, sight=3, when=occupied, name="Admin",
    party={{89,52,60,188,103,107,317}, {24,53,22,188,44,89,231}, {45,54,34,188,202,79,78}},
    before="You've made it this far. Let's see how you handle my best team.",
    defeat="I owe you a fair shot at our leader.", after="The two arrows by the east wall are yours to use.",
    onVictory=function()
        local admin = Patrol.GetNPC("depotSwitch")
        if admin then admin:Face(3) end
        wait(20)
        Q.say("Click! The two panels in the southeast now lead north. You'll have a shortcut if you come back.")
    end}

local function office()
    return World.block(22,10,occupied()) and World.block(23,10,occupied())
end
actors.onEnter(967, office)
local function release()
    for _, id in ipairs({"depotHounds","depotLifters","depotSleep","depotSwitch","depotChief"}) do
        local actor = Patrol.GetNPC(id)
        if actor then actor:Despawn() end
    end
    office()
end
local function duel(actor, name, class, id, party)
    local info = actor:Inspect()
    return info and Trainer.fight(depot:npc(info.object), name, class, party, {id=id})
end
local function chief(actor)
    if not s.depotSwitch then return Q.say("The floor manager hasn't cleared you. Find her beside the switch.") end
    Q.say("No one leaves with our shipment! I answer to Giovanni alone.")
    if not duel(actor, "Admin", rocket.male[2], "depotChief",
        {{42,53,39,109,188,314,247}, {110,54,26,188,85,153,247}, {229,55,18,53,242,231,247}}) then return end
    Q.say("That Earth Badge... Giovanni gave it to you himself? Then the order to disband really did come from him.")
    Q.say("Open the cages. We're leaving. I'll find Giovanni and get Team Rocket back together someday.")
    s.depotClear = true
    if not fx.run(36, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*17, (37-t)*17))
        if t == 18 then release() end
    end) then release() end
    G.PlayCry(86)
    Q.say("The last Pokémon slipped out of its cage. Someone is still typing in the back office.")
end
actors.place {zone=967, id="depotChief", sprite=rocket.male[1], x=24, z=11, dir=2, when=occupied, talk=chief}
depot:onStep(function(e)
    if occupied() and s.depotSwitch and e.z == 11 and (e.x == 22 or e.x == 23) then
        local actor = Patrol.GetNPC("depotChief")
        if actor then Q.run("depotChief", function() face(3) chief(actor) end) end
    end
end)
actors.place {zone=967, id="depotGideon", sprite=73, x=27, z=4, dir=2,
    when=function() return stage() >= 5 end,
    talk=function(actor)
        if stage() >= 7 then return Q.say("Gideon: I once saw Giovanni's child. I remember a flash of red hair as the kid ran past my desk.") end
        if stage() == 6 then return Q.say("Gideon: Celio thinks that stone will link his machine to Hoenn? I'd like to see him try.") end
        if occupied() then return Q.say("Gideon: I'm waiting for the boss to count my money.") end
        if not s.seviiGideonWon then
            Q.say("Gideon: They left without paying me! At least I still have the Sapphire. You'll have to fight me for it.")
            if not duel(actor, "Gideon", 52, "depotGideon",
                {{100,46,9,129,103,209,49}, {101,46,43,209,49,103,268}, {81,46,42,103,129,209,86}, {82,46,42,161,209,86,49}, {137,46,36,161,160,105,60}}) then return end
            s.seviiGideonWon = true
        end
        Q.say("Gideon: All right. Take it. I can't afford another fight.")
        if not keys.give(items.sapphire) then return end
        s.seviiNetwork, s.seviiGideonWon = 6, nil
        keys.show(items.sapphire)
        Q.say("You recovered the Sapphire! Bring it to Celio on One Island.")
    end}
local function cage()
    if occupied() then Q.say("A frightened Pokémon is scratching at the latch from the inside.")
    else Q.say("There's a tuft of fur on the latch. The cage is empty.") end
end
for _, x in ipairs({7,8,9,10,11,12}) do depot:onInteract(x,2,cage) end
for _, x in ipairs({7,8,10,11}) do depot:onInteract(x,4,cage) end
local function report()
    Q.say("Research log: Exposure to the radio signal triggered evolution in every subject. The signal has yet to be tested over a long distance.")
end
for z=10,12 do depot:onInteract(26,z,report) end

-- Coordinate strings start at x=1 and z=8 in the warehouse plan.
local belts = {
    ".^^......vv................",
    ".^^......vv................",
    ".^^......v..<<..vv.........",
    ".^o...vv...<<..vvv.........",
    ".^^..v...<v<<..voo.........",
    ".^^..v..v<<..v.v...........",
    ".^^>..>..>>o.v.v...........",
    ".^^.....v....v.v...........",
    ".^^.....v....v.v...........",
    ".^^.....v....v.v.>>..o.....",
    ".^^..v.......v.v...........",
    ".^^..v.>...o>..v.....oo..oo",
    ".^...>>>.>>>>.ov.....vv..vv",
    ".^o<<<<<.<<<<v.......oo..oo",
    ".^..........^.<.<<<........",
    ".^....o<<<<<<<..>>>..o.....",
    "...........................",
    "...............o...........",
}
local directions = {["^"]={0,-1}, v={0,1}, ["<"]={-1,0}, [">"]={1,0}}
local function panel(x,z)
    if s.depotSwitch and z == 20 and (x == 26 or x == 27) then return "^" end
    local row = belts[z-7]
    if row and x > 0 and x <= #row then return row:sub(x,x) end
end
depot:onStep(function(e)
    local x,z = e.x,e.z
    local d = directions[panel(x,z)]
    if not d then return end
    Q.run("depot-belts", function()
        while d do
            repeat x,z = x+d[1],z+d[2] until panel(x,z) ~= "."
            if not panel(x,z) or not Q.player:spinTo(x,z) then break end
            d = directions[panel(x,z)]
        end
    end)
end)

-- The warehouse leaf is its own prop (maps/plans/sevii-island-5.json).
-- It slides east, behind the wall of the cut facade.
local leafX, openX, leafZ = 88.5, 88.5+136/256, 65.5
local function slideLeaf()
    local x = leafX
    for i=1,30 do
        local nextX = leafX + (openX-leafX)*i/30
        nextX = math.floor(nextX*256+0.5)/256
        if G.MoveProp(x,leafZ,nextX,leafZ) then x = nextX end
        coroutine.yield()
    end
end
-- Field blocks reload as the player walks, which puts the leaf back.
local function keepOpen()
    if s.depotDoor then G.MoveProp(leafX,leafZ,openX,leafZ) end
end
actors.onEnter(814,keepOpen)
Q.map(814):onStep(keepOpen)
Q.map(814):onIdle(keepOpen)

local function lock(zone,x,z,key,attempt,sound)
    local function closed() return not s[key] end
    actors.onEnter(zone, function() return World.block(x,z,closed()) end)
    Q.map(zone):onInteract(x,z,function()
        if attempt() and World.block(x,z,false) then
            s[key] = true
            if sound then sound() end
            Q.say("The door slid open.")
        end
    end,closed)
end
lock(814,88,66,"depotDoor",function()
    if not s.seviiPassword1 then return Q.say("A speaker crackles. Two passwords required.") end
    Q.say("GOLDEEN need log. First password accepted.")
    if stage() < 5 then return Q.say("Second password required. The door stays shut.") end
    Q.say("Yes, nah, CHANSEY. Second password accepted.")
    wait(60)
    return true
end,function()
    G.PlaySound(1365) -- SEQ_SE_OPEN2
    slideLeaf()
    G.PlaySound(1367) -- SEQ_SE_BEEP, the latch clicks.
    wait(30)
end)
actors.place {zone=815,id="dottedGuard",sprite=73,x=65,z=196,dir=0,
    when=function() return stage() < 4 end,
    talk=function() Q.say("I'm tracing these dots. Stand back! Your shadow is falling across my notes.") end}
lock(815,65,194,"dottedDoor",function()
    if stage() < 4 then return false end
    Q.say("A row of raised dots spells out a word in Braille: CUT.")
    return moves.cut("Use Cut on the seam in the door?")
end)
local function sealed() return stage() < 5 end
actors.onEnter(921,function() return World.block(21,16,sealed()) end)
Q.map(921):onInteract(21,16,function() Q.say("The ladder is hooked up from below.") end,sealed)
for index, direction in ipairs({"UP","LEFT","RIGHT","DOWN"}) do
    local map = Q.map(921+index)
    local function hint() Q.say("The dots around the landing spell " .. direction .. ".") end
    map:onEnter(function() Q.run("dotted-hint",hint) end)
    map:onInteract(15,15,hint)
end

-- Snap one tile at a time, with no walking animation, like FireRed's fall-in slide.
-- The drop starts above the north wall, whose collision is opened for its duration.
local function fall(x, top, bottom)
    local function wall(mode) for z = top, bottom do G.SetTileCollision(x, z, mode) end end
    wall("open")
    local thief = Patrol.SpawnNPC {id="dottedThief",zone=926,sprite=73,x=x,z=top,dir=1}
    if thief then
        G.PlaySound(1374) -- SEQ_SE_DANSA
        for z = top+1, bottom do
            thief:Teleport(x, z)
            wait(2)
        end
        G.PlaySound(1459) -- SEQ_SE_W088_01, a heavy impact.
    end
    wall("default")
    return thief
end
-- Half-tile jolts: reverse the pan before the camera reaches its target.
local function quake(p)
    for i = 1, 12 do
        G.FocusCamera(p.x, p.z + (i%2 == 0 and 1 or -1), 8)
        wait(3)
    end
    G.FocusCamera(p.x, p.z, 4)
    wait(5)
    G.FollowPlayer()
end

-- Fall on the free side, then skirt the player if they stand on the exit route.
local function steal(stone)
    G.PlaySound(items.keyItemJingle)
    Q.say("A blue stone shines in the hollow. You found the Sapphire!")
    local p = Q.player:position()
    local x = p.x == 14 and 16 or 14
    local thief = fall(x, 9, 14)
    if not thief then return end
    face(x < p.x and 2 or 3)
    quake(p)
    wait(20)
    Q.walk(thief,{M.down(2)})
    thief:Face(x==14 and 3 or 2)
    Q.say("Gideon: Fufu... Fufufufu... I guessed right. I was right in tailing you!")
    stone:Despawn()
    s.seviiNetwork = 5
    face(x < p.x and 2 or 3)
    Q.say("Gideon: I knew there was a Sapphire here, so it belongs to me! I'll sell it to Team Rocket for serious money.")
    Q.say("Gideon: ...D-don't glare at me like that! If you want it back, why don't you go get it after I sell it?")
    Q.say("Gideon: I'll even tell you one of the passwords to Team Rocket's warehouse. The one I know is \"Yes, nah, CHANSEY.\"")
    Q.say("Gideon: I'm done. Don't think badly of me!")
    local exit
    if p.x == 16 then exit = {M.run(0,1),M.run(3,3),M.run(1,1)}
    elseif p.z == 15 then exit = {M.run(1,1),M.run(3,3),M.run(0,1)}
    elseif p.z == 17 then exit = {M.run(0,1),M.run(3,3),M.run(1,1)}
    else exit = {M.run(3,3)} end
    face(3)
    actors.leave(thief,exit,"fade",function(actor)
        G.PlaySound(1369) -- SEQ_SE_KAIDAN
        return actor:Despawn()
    end)
    wait(35)
end
actors.place {zone=926,id="dottedSapphire",sprite=110,x=15,z=16,dir=1,
    when=function() return stage()==4 end,talk=steal}

local function rivalHere() return stage() >= 3 and not s.seviiRivalSix end
local function rival(actor)
    local p = Q.player:position()
    local restore = rivalMusic()
    actor:Face(1)
    Q.say("Blue: Hey! You made it out here too?")
    if p.z >= 17 then Q.walk(actor,{M.down(p.z-15)}) end
    actor:Face(p.x < 7 and 2 or p.x > 7 and 3 or 1)
    face(0)
    Q.say("Blue: I spent three days checking every patch of grass. All I got was a longer list of places I haven't tried.")
    Q.say("Blue: One trainer can't search the whole world. Maybe Gramps meant for us to compare notes. See you back in Kanto!")
    s.seviiRivalSix = true
    local side = p.x <= 7 and 3 or 2
    Q.walk(actor,{side==3 and M.right(1) or M.left(1)})
    face(side)
    if p.z <= 18 then Q.walk(actor,{M.down(20-p.z)}) end
    face(1)
    actor:Despawn()
    restore()
end
actors.place {zone=858,id="blueSix",sprite=12548,x=7,z=14,dir=0,when=rivalHere,talk=rival}
Q.map(858):onIdle(function()
    if not rivalHere() then return end
    local actor,p = Patrol.GetNPC("blueSix"),Q.player:position()
    if actor and p and p.z>=17 and p.x>=6 and p.x<=8 then Q.run("blueSix",function() rival(actor) end) end
end)
