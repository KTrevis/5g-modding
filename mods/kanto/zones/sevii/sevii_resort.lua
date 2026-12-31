local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("characters.actors"), require("mods.actors.patrol")
local World, Trainer = require("mods.world-kit.world"), require("systems.trainers.trainer")
local s, M = Q.data, Patrol.Move
local function thanks()
    if s.memorialTM then return Q.say(L("sevii_resort.i_still_bring_a_spare_can")) end
    if not s.memorialDrink then return Q.say(L("sevii_resort.tectonix_and_i_shared_a_lemonade")) end
    if not Q.player:hasItem(369) and not Q.player:receiveItem(369) then
        return Q.say(L("sevii_resort.thank_you_for_remembering_tectonix_ill"))
    end
    s.memorialTM = true
    Q.say(L("sevii_resort.tectonix_fought_hardest_when_the_odds"))
    Q.reward(369,L("sevii_resort.tm42_facade"),L("sevii_resort.memorial_pillar"))
end
actors.place {zone=814,id="memorialFriend",sprite=44,x=110,z=108,dir=2,talk=thanks}
local function memorial()
    if s.memorialDrink then
        Q.say(L("sevii_resort.two_cans_of_lemonade_stand_side"))
        if not s.memorialTM then thanks() end
        return
    end
    Q.say(L("sevii_resort.for_tectonix_my_partner_on_every"))
    if not Q.player:hasItem(32) or Q.ask(L("sevii_resort.leave_another_lemonade_here")) ~= 1 then return end
    if not Q.player:handOverItem(32) then return end
    s.memorialDrink = true
    Q.say(L("sevii_resort.you_set_your_lemonade_next_to"))
    thanks()
end
for x=108,109 do for z=107,108 do Q.map(814):onInteract(x,z,memorial) end end

local escort = World.warp {zone=814,x=91,z=15,dir=0,retry=require("systems.field.scene_retry")(16),
    accepted=function() s.selphyStage=2 end}
local function lost() return (s.selphyStage or 0) < 2 end
local function rescue(lady)
    if (s.selphyStage or 0)==0 then
        local p = Q.player:position()
        if p.x == 15 and p.z == 16 then
            Q.walk(lady,{M.left(1),M.right(2),M.left(1),M.down(1)})
        end
        Q.say(L("sevii_resort.selphy_that_sound_again_i_know"))
        local info = lady:Inspect()
        if not info or not Trainer.fight(Q.map(915):npc(info.object),L("sevii_resort.selphy"),3,
            {{53,49,7,6,44,269,259,item=92}, {53,49,7,6,10,259,269,item=92}}, {id="selphyRescue"}) then return end
        s.selphyStage = 1
        Q.say(L("sevii_resort.selphy_oh_youre_here_to_help"))
    end
    if not escort() then Q.say(L("sevii_resort.selphy_give_me_a_moment_ill")) end
end
actors.place {zone=915,id="selphyCave",sprite=15,x=15,z=14,dir=1,when=lost,talk=rescue}
Q.map(915):onIdle(function()
    if not lost() then return end
    local lady,p = Patrol.GetNPC("selphyCave"),Q.player:position()
    if lady and p and p.x==15 and p.z==16 then Q.run("selphyRescue",function() rescue(lady) end) end
end)
local function returning() return s.selphyStage == 2 end
local function arrive(lady)
    Q.say(L("sevii_resort.selphy_home_at_last_do_come"))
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
Q.map(814):onInteract(93,13,function() Q.say(L("sevii_resort.selphys_residence_please_wipe_the_sand")) end)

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
        Q.say(L("sevii_resort.butler_a_small_gift_from_the"))
        Q.reward(item,G.ItemName(item),L("sevii_resort.resort_gorgeous"))
    else Q.say(L("sevii_resort.butler_your_bag_is_full_ill")) end
    Q.walk(butler,back)
    butler:Face(2)
end
local function request()
    if s.selphyGift then return deliver() end
    if (s.selphySteps or 0) == 0 then
        if s.selphySteps then Q.say(L("sevii_resort.selphy_its_been_so_long_a")) end
        if not sample() then return Q.say(L("sevii_resort.selphy_come_back_when_youve_seen")) end
        return Q.say(L("sevii_resort.selphy_id_love_to_see_1", s.selphyName))
    end
    local species = s.selphySpecies or legacy[s.selphyRequest]
    local name = s.selphyName or ({L("sevii_resort.pikachu"),L("sevii_resort.meowth"),L("sevii_resort.psyduck"),L("sevii_resort.magikarp"),L("sevii_resort.eevee")})[s.selphyRequest]
    for _,mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.species == species then
            G.PlayCry(species)
            Q.say(L("sevii_resort.selphy_1_look_how_it_follows", name))
            s.selphyGift = true
            return deliver()
        end
    end
    Q.say(L("sevii_resort.selphy_have_you_found_1_you", name, s.selphySteps))
end
actors.place {zone=855,id="selphyHome",sprite=15,x=4,z=5,dir=3,
    when=function() return s.selphyStage == 3 end,talk=request}
actors.place {zone=855,id="selphyButler",sprite=44,x=10,z=8,dir=2,
    talk=function()
        Q.say(s.selphyStage == 3 and L("sevii_resort.nothing_cheers_her_up_like_meeting")
            or L("sevii_resort.lady_selphy_went_to_lost_cave"))
    end}
