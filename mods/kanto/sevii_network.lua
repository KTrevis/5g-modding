local speak = require("mods.actors.speaker")
local releaseRoamer = require("sevii_roamer")
local keys = require("sevii_items")
-- See CinnabarIsland and OneIsland_PokemonCenter_1F.
-- Trip 1 carries Bill's Meteorite and the Tri-Pass. Trip 2 is the return
-- journey, 3 frees the Kanto routes. Network 2 and 6 carry the two gems.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, items = require("mods.world-kit.world"), require("items")
local crossing, lighting = require("ferry_scene"), require("field_lighting")
local Movement, M = require("mods.actors.movement"), Patrol.Move
local fx, scene = require("mods.visual-effects.field"), require("mods.scenario-kit.scene")
local BLACK = string.pack("<i2i2I2I2>I3B", -256, 0, 896, 216, 0, 255)
local kit = require("mods.cutscene-kit.cutscene")
local Seeker = require("vs_seeker")
local s, retry = Q.data, require("scene_retry")(16)
local function trip() return s.seviiTrip or 0 end
local function network() return s.seviiNetwork or 0 end
local function name() return G.GetPlayer().name or "Trainer" end
local function waiting() return s.beatBlaine and trip() == 0 and not s.seviiArrival and not s.seviiSailing end
local function face(id, dir)
    local actor = Patrol.GetNPC(id)
    if actor then actor:Face(dir) end
end
-- Bill travels on foot between the towns and the ferry at the end of their
-- piers. The town and its pier share a map. Every map change uses a native
-- door, gangway or the crossing. The saved leg
-- (1 out, 2 back) starts when Bill sets off and ends at the landing pier.
-- Warps below only recover from a blocked path.
local function recover(zone, x, z, dir) return World.warp {zone=zone,x=x,z=z,dir=dir,retry=retry} end
local onward = {
    [727]=recover(726,48,406,1), [726]=recover(828,3,4,1), [829]=recover(810,22,135,1),
}
local function onwardFrom(zone)
    if zone == 810 then
        return s.seviiSailing and recover(828,5,4,1) or recover(829,7,18,0)
    end
    return onward[zone]
end
-- The last waypoint is a door, a gangway or the tile past an exit mat. It
-- changes the map and ends the scene there. Bill waits beside it, one lane
-- away from the player.
local function lead(bill, steps, waypoints, headStart)
    Movement.escort {actor=bill, optional=true, steps=steps, waypoints=waypoints,
        headStart=headStart or 0, timeout=900}
    kit.wait(30)
    return onwardFrom(G.Zone())()
end
-- Bill can only be placed once the player has stepped through the door, after
-- the native fade. Keep the screen black from the first frame of the new map
-- until then, so nobody pops in. Give up after a second of free control.
local veil = 0
scene.onDisplay(function()
    if veil == 0 then return end
    if G.FieldReady() then veil = veil - 1 end
    G.FieldOverlay(veil > 0 and BLACK or "")
end)
local function cover()
    veil = 60
    G.FieldOverlay(BLACK)
end
local function curtain(actorId)
    if veil == 0 then return end
    scene.onEnd(function() veil = 0 G.FieldOverlay("") end)
    for _ = 1, 45 do
        if Patrol.GetNPC(actorId) then break end
        kit.wait(1)
    end
    veil = 0
    fx.run(12, function(t, rect) rect(-256, 0, 896, 216, 0, 255 - t*21) end)
end
-- One attempt per visit. A blocked path hands control back to the player,
-- who can still walk on alone or talk to Bill.
local function stage(zone, name, actorId, when, play)
    local map, tried = Q.map(zone), false
    map:onEnter(function(previous)
        tried = false
        -- Two stages can share a map. Only the one about to play covers it.
        if previous and (when() or zone == 810 and previous == 828 and s.seviiArrival) then cover() end
    end)
    map:onIdle(function()
        if tried or not when() then return end
        Q.run(name, function()
            tried = true
            curtain(actorId)
            play()
        end)
    end)
end
local function sailing() return s.seviiSailing ~= nil end

local piers = require("piers")
local cinnabar, one = piers[1], piers[2]
local function onPier(pier, margin)
    local p = Q.player:position()
    return p and p.z >= pier.quay-(margin or 0) and math.abs(p.x-pier.x) <= 6
end
-- Down to the gangway, Bill one lane beside the player. He stops next to it
-- and lets the player board first.
local function aboard(bill, pier, side)
    local at, steps = bill and bill:Inspect(), {}
    if at and at.x == pier.x+side and at.z < pier.gangway-1 then
        steps[1] = M.down(pier.gangway-1-at.z)
    end
    lead(bill, steps, {{pier.x,pier.gangway-1},{pier.x,pier.gangway}}, 8)
end

-- At sea. The boat drops its passengers at the pier of the other town.
local legs = {
    World.warp {zone=one.zone,x=one.x,z=one.gangway-1,dir=0,retry=retry,
        accepted=function() s.seviiSailing, s.seviiArrival, s.sailedWithBill = nil, true, true end},
    World.warp {zone=cinnabar.zone,x=cinnabar.x,z=cinnabar.gangway-1,dir=0,retry=retry,
        accepted=function() s.seviiSailing, s.seviiTrip, s.seviiFarewell = nil, 3, true end},
}
local cabin = {zone=828,id="sevii-bill-cabin",sprite=12552,x=4,z=4,dir=2}
cabin.when = function()
    cabin.x = s.seviiSailing == 2 and 6 or 4
    return sailing()
end
local function voyage()
    Q.say(s.seviiSailing == 1 and "Bill: All aboard! Next stop, One Island!"
        or "Bill: All aboard! Next stop, Cinnabar Island!")
    for _ = 1, 3 do
        if crossing(legs[s.seviiSailing]) then return end
        Q.say("Bill: We can't dock yet. Hold on a moment.")
    end
end
cabin.talk = voyage
actors.place(cabin)
stage(828, "sevii-voyage", cabin.id, sailing, voyage)

local function invite()
    s.seviiInvited = true
    if Q.ask("Bill: Hey, " .. name() .. "! I'm visiting a friend on One Island. Ready to set sail with me?") ~= 1 then
        Q.say("Bill: Still busy? I'll wait in the Cinnabar Pokémon Center.")
        return false
    end
    Q.say("Bill: All right, then. Let's go!")
    s.seviiSailing = 1
    return true
end
-- Bill heads west along the shore road toward the Pokémon Center, past the
-- edge of the screen. Step aside first if the player stands below him.
local function depart(bill)
    if not bill or not bill:IsValid() then return end
    local at, p = bill:Inspect(), Q.player:position()
    local steps = {M.down(2), M.left(12)}
    if at and p and p.x == at.x and p.z > at.z then
        steps = {M.left(1), M.down(2), M.left(11)}
    end
    actors.leave(bill, steps)
end
-- Bill stops where the bridge meets the quay, then goes on to the ferry.
local function toFerry(bill, steps, waypoints, headStart)
    if waypoints then
        Movement.escort {actor=bill, optional=true, steps=steps, waypoints=waypoints,
            headStart=headStart, timeout=900}
    end
    speak(bill, Q.say, "Bill: Looks like my pal's boat arrived, too. He sent it specially to pick me up!")
    aboard(bill, cinnabar, -1)
end
-- From the Gym, around the Pokémon Center and down to the harbor.
local function toHarbor(bill)
    local at, p = bill and bill:Inspect(), Q.player:position()
    if not at or not p then return toFerry(nil, nil, {{52,407},{48,407},{48,411}}, 0) end
    local steps, ahead = {}, 48
    local x = at.x
    if p.x == x and p.z > at.z then
        x, ahead = x + 1, 80
        steps[1] = M.right(1)
    end
    steps[#steps+1] = M.down(398 - at.z)
    steps[#steps+1] = M.left(x - 52)
    for _, step in ipairs({M.down(9), M.left(5), M.down(4)}) do steps[#steps+1] = step end
    toFerry(bill, steps, {{p.x,398},{52,398},{52,407},{48,407},{48,411}}, ahead)
end
-- Leave the Pokémon Center through its front door, Bill first.
local function toDoor(bill)
    if not invite() then return end
    local p = Q.player:position()
    local steps = {M.left(2), M.down(3)}
    if p and p.x == 8 then steps = {M.down(1), M.left(2), M.down(2)} end
    local path = {{8,18},{8,20}}
    if p and p.x > 9 then table.insert(path, 1, {9,p.z}) end -- a seat blocks x=10
    lead(bill, steps, path, 56)
end
actors.place {zone=727,id="island-pilot",sprite=12552,x=9,z=15,dir=1,when=waiting,talk=toDoor}

local function farewell()
    local bill, p = Patrol.GetNPC("sevii-bill-home"), Q.player:position()
    local at = bill and bill:Inspect()
    if at and p and at.z > 408 then
        Movement.escort {actor=bill, optional=true, timeout=900, headStart=8,
            steps={M.up(at.z-408)}, waypoints={{48,410}}}
        bill:Face(1)
    end
    Q.say("Bill: Hey, wasn't that a long cruise? My buddy Celio really enjoyed your company.")
    Q.say("Bill: Use your Tri-Pass at Vermilion Harbor to see him again!")
    if not s.beatGiovanniGym then Q.say("Bill: One Badge left? Try the Gym in Viridian City!") end
    s.seviiFarewell = nil
    if bill then actors.leave(bill, {M.up(1), M.left(14)}) end
end
-- Bill walks up from the ferry with the player and takes his leave in town.
local home = {zone=726,id="sevii-bill-home",sprite=12552,x=48,z=408,dir=1,talk=farewell}
home.when = function()
    home.z = onPier(cinnabar) and cinnabar.gangway-3 or 408
    return s.seviiFarewell
end
actors.place(home)
stage(726, "sevii-farewell", "sevii-bill-home", function() return s.seviiFarewell end, farewell)
-- Out of the Center, Bill waits by the door and leads on to the harbor.
local function toPier()
    local bill = Patrol.GetNPC("sevii-bill-shore")
    if onPier(cinnabar) then return toFerry(bill) end
    toFerry(bill, {M.down(3)}, {{48,411}}, 8)
end
local shore = {zone=726,id="sevii-bill-shore",sprite=12552,x=47,z=408,dir=1,talk=toPier}
shore.when = function()
    shore.z = onPier(cinnabar) and cinnabar.gangway-2 or 408
    return s.seviiSailing == 1
end
actors.place(shore)
stage(726, "sevii-embark", "sevii-bill-shore", function() return s.seviiSailing == 1 end, toPier)

-- After the Gym, Bill comes up the road from beyond the screen. On any other
-- visit he is already waiting outside.
local outside, exiting = {zone=726,id="sevii-bill-outside",sprite=12552}, false
outside.when = function()
    if exiting then outside.x, outside.z, outside.dir = 52, 404, 0
    else outside.x, outside.z, outside.dir = 53, 395, 3 end
    return waiting() and not s.seviiInvited
end
outside.when()
outside.talk = function(actor) if invite() then toHarbor(actor) else depart(actor) end end
Q.map(726):onEnter(function(previous) exiting = previous == 739 end)
Q.map(726):onIdle(function()
    if exiting and waiting() and not s.seviiInvited then
        Q.run("sevii-invitation",function()
            local bill, p = Patrol.GetNPC(outside.id), Q.player:position()
            local at = bill and bill:Inspect()
            if at and p and at.z > p.z and at.x < p.x-1 then
                Q.walk(bill,{M.up(at.z-p.z),M.right(p.x-1-at.x)},360)
            end
            if bill then bill:Face(3) end
            if invite() then toHarbor(bill) else depart(bill) end
        end)
    end
end)
actors.place(outside)

-- One Island. Bill leads the way up to the Center and goes in first.
local function landing()
    local bill = Patrol.GetNPC("sevii-bill-pier")
    local at = bill and bill:Inspect()
    Q.say("Bill: Here we are! This is One Island. Come meet my friend Celio. He looks after all the PCs here.")
    Movement.escort {actor=bill, optional=true, timeout=900, headStart=8,
        steps={M.up(at and at.z-139 or 1), M.right(2), M.up(4)}, waypoints={{20,139},{22,139},{22,137}}}
    if bill then
        bill:Face(0)
        kit.wait(10)
        if bill:OpenDoor() then
            kit.wait(20)
            Q.walk(bill, {M.up(1)}, 240)
            kit.wait(16) -- Let the door close before releasing the model.
        end
        bill:Despawn()
    end
    lead(nil, nil, {{22,135},{22,134}})
end
local function fromPier()
    local p = Q.player:position()
    return s.seviiArrival and p and p.z >= 144 and math.abs(p.x-20) <= 1
end
-- Bill's two posts here lie further apart than the island's actor window.
-- Register him halfway and choose his tile when he appears.
local guide = {zone=810,id="sevii-bill-pier",sprite=12552,x=20,z=145,dir=1,talk=landing}
guide.when = function()
    guide.z = onPier(one,-1) and one.gangway-3 or 144
    return fromPier()
end
actors.place(guide)
stage(810, "sevii-landing", "sevii-bill-pier", fromPier, landing)
-- The way back starts at the door of the Center.
local function toBoat()
    local bill = Patrol.GetNPC("sevii-bill-return")
    if onPier(one) then return aboard(bill, one, 1) end
    lead(bill, {M.down(2), M.left(1), M.down(one.gangway-140)},
        {{22,139},{20,139},{20,one.gangway-1},{20,one.gangway}}, 8)
end
local back = {zone=810,id="sevii-bill-return",sprite=12552,x=21,z=145,dir=1,talk=toBoat}
back.when = function()
    if onPier(one) then back.x, back.z = 21, one.gangway-2 else back.x, back.z = 22, 137 end
    return s.seviiSailing == 2
end
actors.place(back)
stage(810, "sevii-return", "sevii-bill-return", function() return s.seviiSailing == 2 end, toBoat)

local function mapPage()
    if s.seviiMap then return end
    if s.townMapReceived or Q.player:hasItem(items.townMap) then
        Q.say("Celio: Here, let me add a page to your Town Map for the islands.")
    elseif Q.player:receiveItem(items.townMap) then
        s.townMapReceived = true
        Q.reward(items.townMap,"Town Map","Celio",items.keyItemJingle)
    else
        return Q.say("Celio: Make room in your Bag and come back for your Town Map.")
    end
    s.seviiMap = true
end
local function commission()
    face("sevii-bill",0)
    face("sevii-celio",1)
    Q.say("Bill: Hey, there! Celio!")
    Q.say("Celio: Bill! I can't believe you came out here.")
    Q.say("Bill: Celio, this is " .. name() .. (s.leagueChampion and ", the reigning Pokémon Champ!" or ", a rising contender for the Pokémon League!"))
    Q.say("Celio: Our PCs still can't link with yours in Kanto.")
    speak("sevii-bill", Q.say, "Bill: Let me take a look. " .. name() .. ", could you deliver this Meteorite to the owner of the Game Corner on Two Island?")
    if not Q.player:hasItem(items.meteorite) then
        if not keys.give(items.meteorite) then return end
        keys.show(items.meteorite)
    end
    if not keys.give(items.triPass) then return end
    s.seviiTrip, s.seviiArrival = 1, nil
    keys.show(items.triPass)
    speak("sevii-celio", Q.say, "Celio: Take this Tri-Pass. It lets you travel by ferry between One, Two and Three Island.")
    mapPage()
    speak("sevii-bill", Q.say, "Bill: I'll catch you later! Say hi to the guy for me!")
end
local function returnHome()
    speak("sevii-bill", Q.say, "Bill: We got the PCs working! Ready to head back to Cinnabar?")
    speak("sevii-celio", Q.say, "Celio: I'm sorry I kept Bill so long. Come visit again when you have time!")
    s.seviiSailing = 2
    -- Bill rounds the player to the south, then both leave by the front door.
    local p = Q.player:position()
    local bill = Patrol.GetNPC("sevii-bill")
    if p and p.x == 3 and p.z == 14 then Q.player:walkTo(4,14) Q.player:walkTo(4,13) end
    lead(bill, {M.down(1), M.right(5), M.down(4)}, {{7,14},{7,18},{7,20}}, 56)
end
local function bill()
    if s.seviiArrival then return commission() end
    if trip() == 2 then return returnHome() end
    Q.say(s.seviiDetour and "Bill: The PCs are working! How's the delivery coming along?"
        or "Bill: Hmm... How about we try this? Don't forget the Game Corner on Two Island.")
end
local tips = {
    [1]="Look for the Ruby in a new passage on Mt. Ember, north of Kindle Road.",
    [3]="Try Four Island. Lorelei knows the caves around here.",
    [4]="A scientist was looking into the ruins on Six Island.",
    [5]="Team Rocket has a warehouse in the meadow on Five Island. Do you know both passwords?",
}
-- Celio works at the console one tile east of his post. A player waiting
-- there steps around to the south first.
local function atMachine(actor, work)
    local p = Q.player:position()
    if p and p.x == 4 and p.z == 12 then Q.player:walkTo(3,13) end
    local walked = Q.walk(actor, {Patrol.Move.right(1)}, 120)
    actor:Face(0)
    work()
    if walked then Q.walk(actor, {Patrol.Move.left(1)}, 120) end
    p = Q.player:position()
    actor:Face(p and p.z > 12 and 1 or p and p.x < 3 and 2 or 3)
end
local function setStone()
    kit.wait(16)
    G.PlaySound(1356)
    kit.wait(30)
end
local function checkMachine(actor)
    actor:Face(3)
    kit.wait(8)
    actor:Face(0)
    kit.wait(16)
end
-- The console lights up with the PC start-up sound while Celio reports.
local function powerOn()
    lighting.shot(4,11,24,function(_,_,glow)
        kit.wait(24)
        G.PlaySound(1371)
        for t=1,30 do
            glow(0x78e0ff, 4, 36, t*6, 0, 4)
            kit.wait(1)
        end
        Q.say("Celio: I did it! I linked up with Lanette!")
    end)
end
local function celio(actor)
    if s.seviiArrival then return commission() end
    if trip() == 0 then return Q.say("Celio: Bill is visiting from Cinnabar. Have you met him there?") end
    if not s.seviiMap then mapPage() end
    if trip() < 3 then return bill() end
    if not keys.migrate() then return Q.say("Celio: Make room in your Bag and come back.") end
    local stage = network()
    if stage == 0 then
        if not s.leagueChampion or G.NationalDex() ~= 1 then
            return Q.say("Celio: Once you're Champion, show Professor Oak 60 Kanto species you've caught. Bring your National Pokédex here.")
        end
        Q.say("Celio: I want to link my machine to a distant region. There's a special gemstone somewhere on One Island.")
        if Q.ask("Celio: Would you help me find it?") ~= 1 then return end
        s.seviiNetwork = 1
        return Q.say("Celio: " .. tips[1])
    elseif stage == 2 then
        if not Q.player:hasItem(items.ruby) then return Q.say("Celio: Please bring the Ruby from Mt. Ember.") end
        if not Q.player:hasItem(items.triPass) then return Q.say("Celio: I'll need your Tri-Pass to upgrade it.") end
        Q.say("Celio: Oh! Th-that's...")
        Q.say("You handed the Ruby to Celio.")
        atMachine(actor, setStone)
        Q.say("Celio: Thank you! " .. name() .. ", you're simply amazing. Um... May I ask one more giant favor of you?")
        while Q.ask("Celio: Will you help me?") ~= 1 do
            Q.say("Celio: It... It's not anything weird. Please, I need your help.")
        end
        Q.say("Celio: There's another gem that forms a pair with this Ruby. It should be in the Sevii Islands. Please find it!")
        Q.say("Celio: May I have your ferry pass and your Town Map?")
        if not keys.exchange({items.ruby,items.triPass},items.rainbowPass) then return end
        s.seviiNetwork = 3
        keys.show(items.rainbowPass)
        Q.say("You returned the Tri-Pass and received the Rainbow Pass!")
        return Q.say("Celio: I've added the other four islands to your map. You can visit all seven now.")
    elseif stage == 6 then
        if not keys.exchange({items.sapphire}) then return end
        -- Commit with the hand-over: an interrupted scene leaves the link made.
        s.seviiNetwork, s.seviiComplete, s.seviiLinkedNow = 7, true, true
        releaseRoamer()
        Q.say("You handed the Sapphire to Celio.")
        Q.say("Celio: So this is the gem that forms a pair with the Ruby... " .. name() .. ", I know it wasn't easy to get. Thank you so much!")
        Q.say("Celio: Now it's my turn to work for you! Please give me a little time.")
        atMachine(actor, function()
            setStone()
            Q.say("Celio: Okay, this is good...")
            kit.wait(60)
            checkMachine(actor)
            kit.wait(30)
            checkMachine(actor)
            kit.wait(40)
            powerOn()
        end)
        Q.say("Celio: " .. name() .. ", I did it! I've managed to link up with Trainers in the Hoenn region! Finally, the Network Machine is fully operational!")
        Q.say("Celio: I owe it all to you! Thanks to you, my dream came true...")
        return Seeker.fromCelio()
    elseif stage == 7 then
        if Seeker.fromCelio() then return end
        if s.seviiLinkedNow then return Q.say("Celio: I... I'm not crying. Thank you for everything!") end
        return Q.say("Celio: Did you know Bill's first Pokémon was an Abra? He's loved every kind of Pokémon ever since.")
    end
    Q.say("Celio: " .. tips[stage])
end
actors.place {zone=829,id="sevii-celio",sprite=73,x=3,z=12,dir=3,talk=celio}
-- On the first visit Bill has just walked in ahead of the player.
local guest = {zone=829,id="sevii-bill",sprite=12552,x=3,z=13,dir=0,talk=bill}
guest.when = function()
    if s.seviiArrival then guest.x, guest.z = 7, 16 else guest.x, guest.z = 3, 13 end
    return s.seviiArrival or (trip()==1 or trip()==2) and not s.seviiSailing
end
actors.place(guest)
local net, attempted = Q.map(829)
net:onEnter(function(previous)
    attempted = false
    if previous and s.seviiArrival then cover() end
    s.seviiLinkedNow = nil
end)
net:onIdle(function()
    if attempted or s.seviiSailing or not (s.seviiArrival or trip()==2) then return end
    Q.run("sevii-net-center",function()
        attempted = true
        curtain("sevii-bill")
        local p = Q.player:position()
        if s.seviiArrival then
            Movement.escort {actor=Patrol.GetNPC("sevii-bill"), optional=true, timeout=600, headStart=8,
                steps={M.up(3), M.left(4)}, waypoints={{7,13},{4,13}}}
        elseif p and p.z >= 13 then Q.player:walkTo(4,13) end
        bill()
    end)
end)

-- The console beside the PC and the wall bulletin show the same status.
-- The PC itself resumes native storage after the player's visit to port 3.
local function machine()
    if network()==7 then
        Q.say("Network Machine — Link Level 2. Connected to Kanto and Hoenn.")
    elseif s.seviiDetour or trip()>=2 then
        Q.say("Network Machine — Link Level 1. Connected to Kanto.")
        if network()>=3 then Q.say("The Ruby is glowing. The second socket is empty.") end
    else
        Q.say("Network Machine — Link Level 0. Pokémon storage is under adjustment.")
    end
end
net:onInteract(5,11,machine)
net:onInteract(1,15,machine)
net:onInteract(1,16,machine)

-- The Gen V terminal uses terrain D6 at (4,11). Let the native
-- storage script handle it again as soon as the party reaches port 3.
for _,zone in ipairs({829,833,838}) do
    Q.map(zone):onInteract(4,11,function()
        Q.say("The storage link to Kanto is down. Bill and Celio are working on it.")
    end,function() return trip() == 1 and not s.seviiDetour end)
end

local function access(x)
    if x == 3 or x == 23 then return trip() ~= 1 and trip() ~= 2 and not s.seviiArrival end
    if x == 19 then return s.mysticTicket and Q.player:hasItem(items.mysticTicket) end
    if x == 21 then return s.auroraTicket and Q.player:hasItem(items.auroraTicket) end
    if x <= 9 then return trip() >= 1 and keys.hasPass() end
    return network() >= 3 and Q.player:hasItem(items.rainbowPass)
end
return {access=access, trip=trip, network=network}
