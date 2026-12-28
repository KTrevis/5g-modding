local Patrol = require("mods.actors.patrol")
local classes = require("classes")
local region = require("region")
local registry = require("mods.regions.registry")
local Trainer = require("trainer")
local Q = require("mods.scenario-kit.quest")
local state, gym, actors = Q.data, Q.map(438), require("actors")
local items = require("items")
local EARTH = 7

-- Retire the plan's five placeholders, including the one on the leader's rug.
for i = 0, 4 do gym:npc(i):visibleWhen(function() return false end) end

-- Straight runs from each arrow to its gold stop on viridian-gym.
local runs = {
    [3] = {[19] = {11,3}}, [4] = {[11] = {17,4}, [18] = {18,14}},
    [10] = {[5] = {5,17}}, [13] = {[16] = {16,15}}, [14] = {[19] = {19,4}},
    [17] = {[6] = {14,17}}, [18] = {[5] = {14,18}},
    [20] = {[1] = {1,11}, [2] = {2,13}},
    [21] = {[14] = {6,21}}, [22] = {[14] = {2,22}},
}
gym:onStep(function(e)
    local stop = runs[e.z] and runs[e.z][e.x]
    if stop then Q.run("viridianArrow", function() Q.player:spinTo(stop[1], stop[2]) end) end
end)

actors.place {id = "viridianGuide", zone = 438, x = 18, z = 19, sprite = 12554, dir = 1,
    talk = function()
        if state.beatGiovanniGym then return Q.say("Eight Badges! Take the road west to the League gates.") end
        Q.say("The arrows carry you to a gold tile. Try the lower left arrow to get behind the first wall.")
        Q.say("See the cracks in the floor? A Water type can give Ground Pokémon a rough time.")
    end}
local function plaque()
    Q.say(state.beatGiovanniGym and "Viridian Gym. Two new names gleam on the winners' plaque. Yours is the second!"
        or "Viridian Gym. Your rival signed the winners' plaque in fresh ink.")
end
gym:onInteract(15, 20, plaque)
gym:onInteract(19, 20, plaque)

local function trainer(n, name, x, z, dir, range, sprite, class, party, before, after)
    Trainer.place {zone = 438, id = "viridianTrainer" .. n,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = name .. ": " .. before, after = name .. ": " .. after, leader = "beatGiovanniGym"}
end

trainer(1, "Yuji", 12,10,1,4,73,52, {{28,38,8,163,129,28,40}, {75,38,69,350,222,300,111}, {95,38,69,225,201,88,20}, {75,38,69,350,222,205,111}, {105,38,69,155,29,43,45}},
    "Listen to the floor. Can you tell where they'll surface?", "That is a lot of ground to cover.")
trainer(2, "Atsushi", 11,14,0,4,61,57, {{66,40,62,279,233,66,238,item=241}, {67,40,62,69,193,279,233,item=241}},
    "I train on moving tiles. Try keeping your balance!", "You planted your feet just in time.")
trainer(3, "Jason", 10,10,1,4,36,24, {{111,43,31,184,350,32,36}},
    "One straight run is all we need!", "Turning is still a work in progress.")
trainer(4, "Kiyo", 3,11,2,2,61,57, {{67,43,62,193,279,233,66,item=241}},
    "A gold tile makes a fine sparring mat.", "Take the narrow path along the wall.")
trainer(5, "Samuel", 13,6,3,3,73,52, {{28,37,8,163,129,28,40}, {28,37,8,163,129,28,40}, {111,38,31,36,350,31,184}, {33,39,38,31,30,40,24}, {34,39,38,37,24,40,116}},
    "My partner can hear your footsteps through the stone.", "That horn can drill through solid rock.")
trainer(6, "Takashi", 10,4,2,3,61,57, {{67,38,62,69,193,279,233,item=241}, {66,38,62,193,279,233,66,item=241}, {67,38,62,69,193,279,233,item=241}},
    "Think you can push past all three of us?", "The leader trains alone these days.")
trainer(7, "Cole", 3,20,3,3,36,24, {{24,39,22,44,137,103,51}, {128,39,22,184,228,207,156}},
    "A coil and a charge. Which comes first?", "Arbok sets the pace for Tauros.")
trainer(8, "Warren", 6,8,2,3,73,52, {{105,37,69,155,29,43,45}, {105,37,69,155,29,43,45}, {111,38,31,36,350,31,184}, {30,39,38,154,44,40,24}, {31,39,38,34,44,40,24}},
    "Those scuffs on the walls are from my team.", "Leave room for the tail when you dodge!")

actors.place {id = "gymGiovanni", zone = 438, x = 4, z = 4, dir = 1, sprite = 12556,
    when = function() return not state.giovanniLeft end,
    talk = function(actor)
        if not state.beatGiovanniGym then
            Q.say("Giovanni: So you found my hideout again! I was going to rebuild Team Rocket right here in this Gym.")
            Q.say("Giovanni: This time I won't hold back. Face Giovanni, the greatest Trainer of all!")
            if not Trainer.fight(gym:npc(actor:Inspect().object), "Giovanni", classes.giovanni, {
                {111,45,31,36,350,184,89},
                {51,42,8,163,328,189,89},
                {31,44,38,34,24,40,89},
                {34,45,38,37,24,40,89},
                {111,50,31,36,350,184,89},
            }) then return end
            state.beatGiovanniGym = true
        end
        local granted, received = registry.receiveBadge(region, EARTH)
        if not granted then return Q.say("Giovanni: Speak to me again for your Badge.") end
        if received then
            Q.say("You received the Earth Badge!")
        end
        if state.gotTM27 then
            Q.say("Giovanni: After a defeat like that, how could I face my men? Team Rocket is disbanded for good.")
            Q.say("Giovanni: From now on, I'll devote my life to studying Pokémon. Perhaps we'll meet again. Farewell!")
            local M, p = Patrol.Move, Q.player:position()
            local path = p.x == 5 and p.z == 4 and {M.down(2), M.right(3), M.down(8)}
                or {M.right(1), M.down(2), M.right(2), M.down(8)}
            if actors.leave(actor, path) then state.giovanniLeft = true end
            return
        end
        -- Older saves could already have picked up Earthquake at Silph Co.
        local legacy = Q.player:hasItem(items.tm26)
        local tm = legacy and items.tm27 or items.tm26
        if not Q.player:hasItem(tm) and not Q.player:receiveItem(tm) then
            return Q.say("Giovanni: Make room in your Bag. I'll hold on to your TM.")
        end
        state.gotTM27 = true
        if legacy then
            Q.reward(tm, "TM27", "Fissure", items.keyItemJingle)
            Q.say("You received TM27, Fissure!")
        else
            Q.reward(tm, "TM26", "Earthquake", items.keyItemJingle)
            Q.say("You received TM26, Earthquake!")
            Q.say("Giovanni: Earthquake hits everyone around you. Choose your partner carefully in a Double Battle.")
        end
    end}
