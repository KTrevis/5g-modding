local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, Trainer = require("mods.world-kit.world"), require("trainer")
local s, M = Q.data, Patrol.Move
local function thanks()
    if s.memorialTM then return Q.say("I still bring a spare can when I come here. It feels like we're having lunch together.") end
    if not s.memorialDrink then return Q.say("Tectonix and I shared a Lemonade after every match. Just looking at the label brings me back.") end
    if not Q.player:hasItem(369) and not Q.player:receiveItem(369) then
        return Q.say("Thank you for remembering Tectonix. I'll keep this TM until you make room.")
    end
    s.memorialTM = true
    Q.say("Tectonix fought hardest when the odds were against us. Please teach its favorite move to a friend.")
    Q.reward(369,"TM42 Facade","Memorial Pillar")
end
actors.place {zone=814,id="memorialFriend",sprite=44,x=110,z=108,dir=2,talk=thanks}
local function memorial()
    if s.memorialDrink then
        Q.say("Two cans of Lemonade stand side by side beneath the name Tectonix.")
        if not s.memorialTM then thanks() end
        return
    end
    Q.say("For Tectonix, my partner on every road. A can of Lemonade rests against the stone.")
    if not Q.player:hasItem(32) or Q.ask("Leave another Lemonade here?") ~= 1 then return end
    if not Q.player:handOverItem(32) then return end
    s.memorialDrink = true
    Q.say("You set your Lemonade next to the first can.")
    thanks()
end
for x=108,109 do for z=107,108 do Q.map(814):onInteract(x,z,memorial) end end

local escort = World.warp {zone=814,x=91,z=15,dir=0,retry=require("scene_retry")(16),
    accepted=function() s.selphyStage=2 end}
local function lost() return (s.selphyStage or 0) < 2 end
local function rescue(lady)
    if (s.selphyStage or 0)==0 then
        local p = Q.player:position()
        if p.x == 15 and p.z == 16 then
            Q.walk(lady,{M.left(1),M.right(2),M.left(1),M.down(1)})
        end
        Q.say("Selphy: That sound again! I know someone's behind me. Persian, protect me!")
        local info = lady:Inspect()
        if not info or not Trainer.fight(Q.map(915):npc(info.object),"Selphy",3,
            {{53,49,7,6,44,269,259,item=92}, {53,49,7,6,10,259,269,item=92}}, {id="selphyRescue"}) then return end
        s.selphyStage = 1
        Q.say("Selphy: Oh! You're here to help. I've walked past that rock six times. Please take me home.")
    end
    if not escort() then Q.say("Selphy: Give me a moment. I'll be ready to leave in a second.") end
end
actors.place {zone=915,id="selphyCave",sprite=15,x=15,z=14,dir=1,when=lost,talk=rescue}
Q.map(915):onIdle(function()
    if not lost() then return end
    local lady,p = Patrol.GetNPC("selphyCave"),Q.player:position()
    if lady and p and p.x==15 and p.z==16 then Q.run("selphyRescue",function() rescue(lady) end) end
end)
local function returning() return s.selphyStage == 2 end
local function arrive(lady)
    Q.say("Selphy: Home at last! Do come inside when you have a minute.")
    lady:Face(0)
    actors.leave(lady,{M.up(1)},"fade")
    s.selphyStage = 3
end
actors.place {zone=814,id="selphyDoor",sprite=15,x=91,z=14,dir=1,when=returning,talk=arrive}
Q.map(814):onIdle(function()
    if not returning() then return end
    local lady = Patrol.GetNPC("selphyDoor")
    if lady then Q.run("selphyArrival",function() arrive(lady) end) end
end)
Q.map(814):onInteract(93,13,function() Q.say("Selphy's residence. Please wipe the sand off your shoes.") end)

-- Legacy saves used a 1..5 index. Keep their outstanding requests and gifts.
local legacy = {25, 52, 54, 129, 133}
local deluxe = {89, 88, 90, 91, 92, 50}
local function sample()
    -- Fisher-Yates without materializing the full pool of Gen V IDs.
    local remaining = {}
    for n=649,1,-1 do
        local index = math.random(n)
        local id = remaining[index] or index
        remaining[index] = remaining[n] or n
        local name = G.SeenSpeciesName(id)
        if name then
            s.selphySpecies, s.selphyName, s.selphySteps = id, name, 250
            s.selphyReward = math.random(100) <= 70 and 11 or deluxe[math.random(#deluxe)]
            s.selphyRequest = nil
            return true
        end
    end
end
local function tick()
    if (s.selphySteps or 0) > 0 and not s.selphyGift then s.selphySteps=s.selphySteps-1 end
end
for _,zone in ipairs(require("geography").zones) do Q.map(zone):onStep(tick) end
local function deliver()
    local butler = Patrol.GetNPC("selphyButler")
    if not butler then return end
    local p = Q.player:position()
    local dx = 10-p.x
    local route,back
    if p.z == 6 or p.x == 3 then
        local dz = 7-p.z
        route,back = {M.left(dx),M.up(dz)},{M.down(dz),M.right(dx)}
    else
        route,back = {M.up(4),M.left(5)},{M.right(5),M.down(4)}
    end
    if Q.walk(butler,route) then butler:Face(p.z == 4 and 2 or p.x == 5 and 1 or 0) end
    local item = s.selphyReward or 11
    if Q.player:receiveItem(item) then
        s.selphySteps,s.selphyGift,s.selphyReward = nil,nil,nil
        s.selphyRequest,s.selphyName,s.selphySpecies = nil,nil,nil
        Q.say("Butler: A small gift from the lady of the house.")
        Q.reward(item,G.ItemName(item),"Resort Gorgeous")
    else Q.say("Butler: Your Bag is full. I'll hold the gift for you.") end
    Q.walk(butler,back)
    butler:Face(2)
end
local function request()
    if s.selphyGift then return deliver() end
    if (s.selphySteps or 0) == 0 then
        if s.selphySteps then Q.say("Selphy: It's been so long! A different Pokémon caught my eye.") end
        if not sample() then return Q.say("Selphy: Come back when you've seen some Pokémon!") end
        return Q.say("Selphy: I'd love to see " .. s.selphyName .. " up close. Can you bring one within 250 steps?")
    end
    local species = s.selphySpecies or legacy[s.selphyRequest]
    local name = s.selphyName or ({"Pikachu","Meowth","Psyduck","Magikarp","Eevee"})[s.selphyRequest]
    for _,mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.species == species then
            G.PlayCry(species)
            Q.say("Selphy: " .. name .. "! Look how it follows your every move. Please give our guest a present.")
            s.selphyGift = true
            return deliver()
        end
    end
    Q.say("Selphy: Have you found " .. name .. "? You still have " .. s.selphySteps .. " steps.")
end
actors.place {zone=855,id="selphyHome",sprite=15,x=4,z=5,dir=3,
    when=function() return s.selphyStage == 3 end,talk=request}
actors.place {zone=855,id="selphyButler",sprite=44,x=10,z=8,dir=2,
    talk=function()
        Q.say(s.selphyStage == 3 and "Nothing cheers her up like meeting a new Pokémon."
            or "Lady Selphy went to Lost Cave. She should have been home hours ago.")
    end}
