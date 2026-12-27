local keys, items = require("sevii_items"), require("items")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Patrol = require("actors"), require("mods.actors.patrol")
local World, moves = require("mods.world-kit.world"), require("field_moves")
local Trainer, rocket = require("trainer"), require("rocket").male
local fx, rivalMusic = require("mods.visual-effects.field"), require("rival_music")
local s, M = Q.data, Patrol.Move
local function stage() return s.seviiNetwork or 0 end

local function vanish(group)
    local function remove()
        for _, actor in ipairs(group) do actor:Despawn() end
    end
    if not fx.run(26, function(t, rect)
        rect(-256, 0, 896, 216, 0, math.min(255, t*26, (27-t)*26))
        if t == 13 then remove() end
    end) then remove() end
end

local function fight(actor, zone, id, party, defeat)
    local info = actor:Inspect()
    if not info then return false end
    return Trainer.fight(Q.map(zone):npc(info.object), "Grunt", rocket[2], party, {id=id, defeat=defeat})
end

-- The two guards stand diagonally across the entrance, leaving the summit path open.
-- Nobody stands right below the opening: a sprite leans back and its head would sink into it.
local function guards() return stage() < 2 and not (s.emberBones and s.emberClaws) end
local function password()
    if stage() ~= 1 or s.seviiPassword1 then return end
    local left, right = Patrol.GetNPC("emberBones"), Patrol.GetNPC("emberClaws")
    if not left or not right then return end
    left:Face(3)
    right:Face(2)
    Q.say("Grunt: That's the last of the rock. Now remind me how we get into the warehouse.")
    Q.say("Grunt: Two passwords. The first is GOLDEEN need log. The second is...")
    left:Face(1)
    right:Face(1)
    Q.say("Grunt: Hold it! We've got company!")
    s.seviiPassword1 = true
end
Q.map(870):onStep(function(e)
    if e.x == 39 and (e.z == 25 or e.z == 26) and stage() == 1 and not s.seviiPassword1 then
        Q.run("ember-password", password)
    end
end)
local function guard(id, x, z, dir, party, before, after)
    actors.place {zone=870, id=id, sprite=rocket[1], x=x, z=z, dir=dir, when=guards,
        talk=function(actor)
            if stage() ~= 1 then return Q.say("We're digging a test shaft. Stay back from the loose stone!") end
            if s[id] then return Q.say(after) end
            password()
            Q.say(before)
            if not fight(actor, 870, id, party, after) then return end
            s[id] = true
            if guards() then return end
            Q.say("Grunt: Both of us? Forget the stone. Back to the warehouse!")
            vanish({Patrol.GetNPC("emberBones"), Patrol.GetNPC("emberClaws")})
        end}
end
guard("emberBones", 41, 25, 3, {{104,37,69,125,155,29},{105,37,69,125,155,116}},
    "I'll keep you out of this tunnel!", "That stone is more trouble than it's worth.")
guard("emberClaws", 42, 26, 2, {{19,35,50,98,44},{20,35,50,158,98,44},{27,35,8,210,28},{28,35,8,163,28,40}},
    "You heard the password. Now we have to stop you!", "I knew we should have written it down.")

actors.place {zone=880, id="ember-boulder", sprite=206, x=14, z=17, dir=1,
    when=function() return not s.emberStrength end,
    talk=function(actor)
        if not moves.strength("Push this boulder into the crack with Strength?") then return end
        local p = Q.player:position()
        if not p or not Q.walk(actor, {p.x > 14 and M.left(1) or M.right(1)}) then return end
        if actor:Despawn() then
            Mod.Game.PlaySound(1370) -- SEQ_SE_WALL_HIT
            s.emberStrength = true
            Q.say("The boulder dropped through the floor. The passage is clear!")
        end
    end}

-- Raised dot numbers are legible with the game's Latin font.
local cells = {"1","12","14","145","15","124","1245","125","24","245","13","123","134","1345",
    "135","1234","12345","1235","234","2345","136","1236","2456","1346","13456","1356"}
local function alphabet(first)
    return function()
        local batch = {}
        for i=first,math.min(first+2,26) do batch[#batch+1] = string.char(64+i) .. " = " .. cells[i] end
        Q.say("Braille: number the left column 1, 2, 3 and the right 4, 5, 6 from top to bottom.")
        Q.say(table.concat(batch, "    "))
    end
end
for row = 0,3 do
    for col, x in ipairs({11,15}) do Q.map(881):onInteract(x, 15+row*2, alphabet(1+row*6+(col-1)*3)) end
end
Q.map(881):onInteract(18, 15, alphabet(25))
Q.map(881):onInteract(18, 17, function() Q.say("A question mark has raised dots 2, 3 and 6. A period has 2, 5 and 6.") end)
Q.map(882):onInteract(15, 10, function()
    Q.say("The inscription reads: Two distant places share one light. Let the stones carry it across the sea.")
end)
actors.place {zone=882, id="ember-ruby", sprite=110, x=15, z=15, dir=1,
    when=function() return stage() == 1 and not guards() and s.emberStrength end,
    talk=function(actor)
        if stage() ~= 1 or not keys.give(items.ruby) then return end
        s.seviiNetwork = 2
        actor:Despawn()
        keys.show(items.ruby)
        Q.say("You lifted the Ruby from its setting. It glows like a coal!")
        Q.say("Celio is waiting at the Network Center on One Island.")
    end}

local function rivalWaiting() return stage() >= 3 and not s.seviiRivalFour and not s.seviiRivalSix end
local function rival(actor)
    if not rivalWaiting() then return end
    local restore = rivalMusic()
    local p = Q.player:position()
    if p and p.z == 42 then
        Q.walk(actor, {M.right(p.x-16), M.down(2)})
    end
    Q.say((s.rivalName or "Blue") .. ": Still counting badges? I've already picked up an Egg at the Day Care here.")
    Q.say("I bet you walked right past someone you know. Try looking around for once!")
    s.seviiRivalFour = true
    actors.leave(actor, {M.right(2), M.down(1)}, "fade")
    restore()
end
actors.place {zone=813, id="ember-rival", sprite=202, x=16, z=39, dir=3, when=rivalWaiting, talk=rival}
Q.map(813):onStep(function(e)
    if e.z == 42 and e.x >= 17 and e.x <= 19 and rivalWaiting() then
        local actor = Patrol.GetNPC("ember-rival")
        if actor then Q.run("four-rival", function() rival(actor) end) end
    end
end)

-- Icefall's fragile tiles already drop the player to B1F. The western
-- ladder leads back above the ledge. Black's original Waterfall is HM05.
require("pickup")(884, "icefallMachine", 9, 15, 424, "HM05 Waterfall",
    {key={title="HM05 Waterfall", location="Icefall Cave"}})
local barrier = World.line(16, 28, 5, false, function() return not s.icefallClimbed end)
actors.onEnter(883, barrier)
local function climb()
    local p = Q.player:position()
    if not p or p.z ~= 29 then return end
    for slot, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then
            for i=1,4 do
                if mon["move"..i] == 127 then
                    if moves.use(mon, slot, "Waterfall", "Ride up the falls with Waterfall?") then
                        s.icefallClimbed = true
                        barrier()
                        -- A forced dismount at the lip can interrupt the last Surf step.
                        if not Q.player:walkTo(p.x, 27) and not G.Warp(883, p.x, 27, 0) then
                            s.icefallClimbed = nil
                            barrier()
                        end
                    end
                    return
                end
            end
        end
    end
    Q.say(s.icefallMachine and "Teach Waterfall to a Pokémon and bring it here." or
        "A powerful current blocks the way. Search beyond the fragile ice in the western cave for Waterfall.")
end
for x=16,20 do Q.map(883):onInteract(x, 28, climb, function() return not s.icefallClimbed end) end

local function raid() return stage() == 3 end
local function poachers()
    if not raid() then return end
    local olga, one, two, three = Patrol.GetNPC("ice-lorelei"), Patrol.GetNPC("ice-one"),
        Patrol.GetNPC("ice-two"), Patrol.GetNPC("ice-three")
    if not olga or not one or not two or not three then return end
    local player = Q.player
    if not player:walkTo(15,24) then return end
    Q.say("Lorelei: Put those nets down. These Pokémon are under my protection!")
    Q.say("Grunt: You're outnumbered. Who's going to stop us?")
    olga:Face(1)
    Q.say("Lorelei: Good timing! Take the one on the right. I'll handle the other two.")
    olga:Play(M.sequence({M.left(1)}))
    three:Play(M.sequence({M.left(2), M.down(2)}))
    player:walkTo(15,21)
    Q.waitForWalk(olga)
    Q.waitForWalk(three)
    olga:Face(0)
    Q.say("Grunt: You're getting tangled in the wrong net!")
    if not fight(three, 886, "ice-poacher", {{41,38,39,44,17,48},{41,38,39,141,109,17},{42,38,39,44,17,109}},
        "All right! I'll drop the net!") then return end
    Q.say("Lorelei: Where were you taking these Pokémon?")
    Q.say("Grunt: ...")
    Q.say("Lorelei: Lapras, how about we freeze the lot of them?")
    G.PlayCry(131)
    Q.say("Grunt: Wait! Our warehouse is on Five Island. That's all I know!")
    player:walkTo(14,22)
    player:walkTo(14,23)
    olga:Face(1)
    three:Play(M.sequence({M.down(6)}))
    one:Play(M.sequence({M.right(1), M.down(6)}))
    two:Play(M.sequence({M.wait(30), M.left(1), M.down(4)}))
    Q.waitForWalk(three)
    Q.waitForWalk(one)
    Q.waitForWalk(two)
    vanish({one, two, three})
    Q.walk(olga, {M.right(1), M.down(3)})
    olga:Face(2)
    Q.say("Lorelei: Thank you. I grew up on Four Island. I won't let anyone empty this cave.")
    Q.say("I'll check the ice before I head home. You should investigate Five Island.")
    s.seviiNetwork = 4
    actors.leave(olga, {M.down(3)}, "fade")
end
local function member(id, sprite, x, z, dir)
    actors.place {zone=886, id=id, sprite=sprite, x=x, z=z, dir=dir, when=raid, talk=poachers}
end
member("ice-lorelei", 113, 15,20,0)
member("ice-one", rocket[1], 14,17,1)
member("ice-two", rocket[1], 16,17,1)
member("ice-three", rocket[1], 17,18,1)
Q.map(886):onStep(function(e)
    if raid() and e.z == 24 and e.x >= 14 and e.x <= 16 then Q.run("ice-raid", poachers) end
end)
actors.place {zone=849, id="ice-home", sprite=113, x=4, z=8, dir=2,
    when=function() return stage() >= 4 and stage() < 7 end,
    talk=function()
        Q.say("Lorelei: My first Pokémon came from Icefall Cave. Every time I come home I visit the same little pool.")
        Q.say("These dolls? I take one home after every trip to the mainland.")
    end}
