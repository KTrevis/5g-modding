local keys = require("sevii_items")
-- See scenario/sevii-islands.md, CinnabarIsland and OneIsland_PokemonCenter_1F.
-- Trip 1 carries Bill's Meteorite and the Tri-Pass. Trip 2 is the return
-- journey, 3 frees the Kanto routes. Network 2 and 6 carry the two gems.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, items = require("mods.world-kit.world"), require("items")
local s, retry = Q.data, require("scene_retry")(16)
local function trip() return s.seviiTrip or 0 end
local function network() return s.seviiNetwork or 0 end
local function name() return G.GetPlayer().name or "Trainer" end
local function waiting() return s.beatBlaine and trip() == 0 and not s.seviiArrival end
local function face(id, dir)
    local actor = Patrol.GetNPC(id)
    if actor then actor:Face(dir) end
end
local sail = World.warp {zone=810,x=20,z=147,dir=0,retry=retry,
    accepted=function() s.seviiArrival, s.sailedWithBill = true, true end}
local center = World.warp {zone=829,x=6,z=13,dir=2,retry=retry}
local home = World.warp {zone=726,x=48,z=406,dir=1,retry=retry,
    accepted=function() s.seviiTrip, s.seviiFarewell = 3, true end}

local function invite()
    s.seviiInvited = true
    if Q.ask("Bill: Hey, " .. name() .. "! I'm visiting a friend on One Island. Ready to set sail with me?") ~= 1 then
        return Q.say("Bill: Still busy? I'll wait in the Cinnabar Pokémon Center.")
    end
    Q.say("Bill: My pal sent his boat specially to pick me up. All right, then. Let's go!")
    if not sail() then Q.say("Bill: The boat isn't ready. Meet me in the Pokémon Center.") end
end
actors.place {zone=727,id="island-pilot",sprite=118,x=9,z=15,dir=1,when=waiting,talk=invite}
local function farewell()
    Q.say("Bill: My buddy Celio really enjoyed your company. Use your Tri-Pass at Vermilion Harbor to see him again!")
    if not s.beatGiovanniGym then Q.say("Bill: One Badge left? Try the Gym in Viridian City!") end
    s.seviiFarewell = nil
    local bill = Patrol.GetNPC("sevii-bill-home")
    if bill then actors.leave(bill,{Patrol.Move.up(4)}, "warp") end
end
actors.place {zone=726,id="sevii-bill-home",sprite=118,x=49,z=406,dir=2,
    when=function() return s.seviiFarewell end,talk=farewell}
local street = Q.map(726)
local exiting
street:onEnter(function(previous) exiting = previous == 739 end)
street:onIdle(function()
    if s.seviiFarewell then
        Q.run("sevii-farewell",farewell)
    elseif exiting and waiting() and not s.seviiInvited then
        Q.run("sevii-invitation",function()
            local bill = Patrol.GetNPC("sevii-bill-outside")
            if bill then
                local p = Q.player:position()
                if p and p.x == 55 and p.z == 395 then Q.walk(bill,{Patrol.Move.right(1)},120) end
                bill:Face(3)
            end
            invite()
            if bill and bill:IsValid() then bill:Despawn() end
        end)
    end
end)
actors.place {zone=726,id="sevii-bill-outside",sprite=118,x=53,z=395,dir=3,
    when=function() return waiting() and not s.seviiInvited end,
    talk=function(actor) invite() if actor:IsValid() then actor:Despawn() end end}

local function landing()
    Q.say("Bill: Here we are! This is One Island. Come meet my friend Celio. He looks after all the PCs here.")
    if not center() then Q.say("Bill: Meet me inside the Pokémon Net Center.") end
end
actors.place {zone=810,id="sevii-bill-pier",sprite=118,x=21,z=147,dir=0,
    when=function() return s.seviiArrival end,talk=landing}
local landed
Q.map(810):onEnter(function() landed = false end)
Q.map(810):onIdle(function()
    if s.seviiArrival and not landed then
        Q.run("sevii-landing",function()
            landed = true
            local bill = Patrol.GetNPC("sevii-bill-pier")
            if bill then bill:Play(Patrol.Move.sequence({Patrol.Move.up(3)})) end
            Q.player:walkTo(20,144)
            if bill then bill:Face(2) end
            landing()
        end)
    end
end)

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
    Q.say("Bill: Let me take a look. " .. name() .. ", could you deliver this Meteorite to the owner of the Game Corner on Two Island?")
    if not Q.player:hasItem(items.meteorite) then
        if not keys.give(items.meteorite) then return end
        keys.show(items.meteorite)
    end
    if not keys.give(items.triPass) then return end
    s.seviiTrip, s.seviiArrival = 1, nil
    keys.show(items.triPass)
    Q.say("Celio: Take this Tri-Pass. It lets you travel by ferry between One, Two and Three Island.")
    mapPage()
    Q.say("Bill: I'll catch you later! Say hi to the guy for me!")
end
local function returnHome()
    Q.say("Bill: We got the PCs working! Ready to head back to Cinnabar?")
    Q.say("Celio: I'm sorry I kept Bill so long. Come visit again when you have time!")
    if not home() then Q.say("Bill: The boat will be ready soon. Talk to me again.") end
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
        Q.say("Celio: That's the Ruby! There's a second stone that goes with it.")
        repeat
            if Q.ask("Celio: Could I ask you to find its partner, too?") == 1 then break end
            Q.say("Celio: Please reconsider. You're the only person I can ask.")
        until false
        if not keys.exchange({items.ruby,items.triPass},items.rainbowPass) then return end
        s.seviiNetwork = 3
        actor:Face(0)
        keys.show(items.rainbowPass)
        Q.say("You handed over the Ruby and exchanged the Tri-Pass for a Rainbow Pass!")
        actor:Face(3)
        return Q.say("Celio: I've added the other four islands to your map. You can visit all seven now.")
    elseif stage == 6 then
        if not keys.exchange({items.sapphire}) then return end
        s.seviiNetwork, s.seviiComplete, s.seviiLinkedNow = 7, true, true
        Q.say("You handed the Sapphire to Celio.")
        actor:Face(0)
        Q.say("Celio: So this is the gem that forms a pair with the Ruby... Give me a moment.")
        actor:Face(2)
        Q.say("Celio: Okay, this is good...")
        actor:Face(0)
        Q.say("Celio: I did it! I linked up with Lanette! Kanto and Hoenn are connected!")
        actor:Face(3)
        return Q.say("Celio: Thank you, " .. name() .. "! I couldn't have done this without you.")
    elseif stage == 7 then
        if s.seviiLinkedNow then return Q.say("Celio: I... I'm not crying. Thank you for everything!") end
        return Q.say("Celio: Did you know Bill's first Pokémon was an Abra? He's loved every kind of Pokémon ever since.")
    end
    Q.say("Celio: " .. tips[stage])
end
actors.place {zone=829,id="sevii-celio",sprite=73,x=3,z=12,dir=3,talk=celio}
actors.place {zone=829,id="sevii-bill",sprite=118,x=3,z=13,dir=0,
    when=function() return s.seviiArrival or trip()==1 or trip()==2 end,talk=bill}
local net, attempted = Q.map(829)
net:onEnter(function()
    attempted = false
    s.seviiLinkedNow = nil
end)
net:onIdle(function()
    if attempted or not (s.seviiArrival or trip()==2) then return end
    Q.run("sevii-net-center",function()
        attempted = true
        local p = Q.player:position()
        if p and p.x == 6 and p.z == 13 then Q.player:walkTo(4,13) end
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
local ferry = Q.map(828)
for x=3,23,2 do
    local function closed() return not access(x) end
    actors.onEnter(828,function() return World.block(x,3,closed()) end)
    ferry:onInteract(x,3,function()
        if trip() == 0 then return Q.say("Meet Bill on Cinnabar Island after winning the Volcano Badge.") end
        if x == 3 or x == 23 then return Q.say("Bill is waiting for you at the Net Center on One Island.") end
        if x == 19 then return Q.say("The ship to Navel Rock requires a MysticTicket.") end
        if x == 21 then return Q.say("The ship to Birth Island requires an AuroraTicket.") end
        if x <= 9 then return Q.say("Show your Tri-Pass or Rainbow Pass to board.") end
        Q.say("You'll need a Rainbow Pass for this crossing. Speak to Celio on One Island.")
    end,closed)
end
return {access=access, trip=trip, network=network}
