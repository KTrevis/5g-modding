local slidingGate = require("sliding_gate")
local lighting = require("field_lighting")
local cutscene = require("mods.cutscene-kit.cutscene")
local Patrol = require("mods.actors.patrol")
local healParty = require("heal_party")
local Trainer = require("trainer")
local Q = require("mods.scenario-kit.quest")
local state, actors = Q.data, require("actors")
local rocket, items = require("rocket"), require("items")

-- Stairs, lift entrances and warp panels are native connections. The lift
-- panel handles return trips. A double security door has one reader.
local function door(index, floor, x, z, width)
    local open
    local reader = width==2 and {x-1,z+1} or {x+1,z-1}
    -- The side shutter retracts north. Keep its reader on the adjacent
    -- wall so it stays visible throughout the opening animation.
    open = slidingGate {
        key="silphDoor" .. index, zone=480 + floor, x=x, z=z, width=width,
        panels=width==2 and {{x+.5,z+.75,-1.25,0}, {x+1.5,z+.8125,1.25,0}}
                         or {{x+.6875,z+.8125,0,-1.75}},
        reader=reader, silentLatch=true,
        inspect=function()
            local valid = Q.player:hasItem(items.cardKey)
            lighting.shot(reader[1],reader[2],10,function(camera,_,glow)
                if not camera then return end
                cutscene.wait(18)
                Mod.Game.PlaySound(1367)
                cutscene.animate(22,function(t)
                    glow(valid and 0x28ff86 or 0xff241a, 2, 8, math.min(200,t*40,(23-t)*32), 0, -6)
                end)
                local player = Q.player:position()
                if player then
                    camera.pan(player.x,player.z,10)
                    cutscene.wait(18)
                end
            end)
            if not valid then
                return Q.say("The security light is red. You need a Card Key from the fifth floor.")
            end
            open()
            Q.say("The reader beeps. Your Card Key unlocked the door!")
        end,
    }
end
door(1, 2, 18, 8, 2)
door(2, 2, 18, 15, 2)
door(3, 3, 26, 12, 1)
door(4, 3, 37, 12, 1)
door(5, 4, 26, 16, 2)
door(6, 4, 37, 11, 2)
door(7, 5, 25, 9, 1)
door(8, 5, 25, 18, 1)
door(9, 5, 36, 13, 1)
door(10, 6, 22, 15, 1)
door(11, 7, 28, 8, 2)
door(12, 7, 41, 7, 2)
door(13, 7, 42, 13, 2)
door(14, 8, 24, 10, 1)
door(15, 9, 14, 10, 1)
door(16, 9, 24, 16, 1)
door(17, 9, 33, 6, 2)
door(18, 9, 33, 12, 2)
door(19, 10, 19, 11, 2)
door(20, 11, 12, 16, 2)

local groundItem = require("pickup")
local function pickup(index, floor, x, z, item, name)
    local flag = index == 7 and "gotCardKey" or "silphItem" .. index
    groundItem(480 + floor, flag, x, z, item, name, {
        key = index == 7 and {title = "Card Key", location = "Silph Co."},
        full = "Your Bag is full. Leave this here for now.",
    })
end
pickup(1, 3, 25, 10, 25, "a Hyper Potion")
pickup(2, 4, 25, 13, 27, "a Full Heal")
pickup(3, 4, 26, 11, 29, "a Max Revive")
pickup(4, 4, 27, 12, 78, "an Escape Rope")
pickup(5, 5, 19, 18, items.tm09, "TM09 Take Down")
pickup(6, 5, 22, 9, 46, "a Protein")
pickup(7, 5, 40, 21, items.cardKey, "the Card Key")
pickup(8, 6, 19, 14, 45, "an HP Up")
pickup(9, 6, 18, 17, 60, "an X Accuracy")
pickup(10, 7, 17, 12, 49, "a Calcium")
pickup(11, 7, 47, 11, items.tm03, "TM03 Swords Dance")
pickup(12, 10, 9, 15, function()
    -- Before the swap Giovanni gave Fissure, even if this ball was still here.
    if Q.player:hasItem(items.tm27) then return items.tm26, "TM26 Earthquake" end
    return items.tm27, "TM27 Fissure"
end)
pickup(13, 10, 10, 17, 50, "a Rare Candy")
pickup(14, 10, 12, 15, 48, "a Carbos")

local function hidden(zone, x, z, flag, item, title, label)
    groundItem(zone, flag, x, z, item, label, {hidden = true, title = title, full = "Your Bag is full!"})
end
hidden(485, 30, 4, "silphElixir", 40, "Elixir", "an Elixir under the desk")
hidden(489, 14, 15, "silphMaxPotion", 24, "Max Potion", "a Max Potion behind the bed")

local scientist, juggler = {73, 52}, {54, 32}
local m, f = rocket.male, rocket.female
local function trainer(index, floor, x, z, dir, range, role, name, party, before, after)
    local flag, zone = "silphTrainer" .. index, 480 + floor
    Trainer.place {zone = zone, id = flag, x = x, z = z, dir = dir, sprite = role[1],
        when = function() return not state.beatSilphBoss end, sight = range,
        name = name, class = role[2], party = party, fieldText = true, before = before, after = after}
end

trainer(1, 2, 18, 18, 3, 3, scientist, "Connor", {{88,26,1,103,107,124,50}, {110,26,26,108,124,123,33}, {109,26,26,108,124,123,120}, {110,26,26,108,124,123,33}},
    "The lab's closed for a little experiment.", "I should have checked the ventilation.")
trainer(2, 2, 41, 18, 1, 3, scientist, "Jerry", {{81,28,42,48,49,86,209}, {100,28,43,103,49,209,120}, {82,28,42,48,49,86,209}},
    "How did you get past security?", "Those warp panels put us all at risk.")
trainer(3, 2, 33, 13, 0, 2, m, "Grunt", {{104,29,69,43,116,155,99}, {41,29,39,48,44,17,109}},
    "Team Rocket runs this place now!", "I was supposed to watch the hall.")
trainer(4, 2, 42, 11, 0, 2, f, "Grunt", {{42,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {41,25,39,310,48,44,17}, {20,25,50,39,98,158,184}, {41,25,39,310,48,44,17}},
    "Think you can handle a whole swarm?", "Even the bats are hiding from you.")

trainer(5, 3, 42, 9, 2, 3, m, "Grunt", {{20,28,50,39,98,158,184}, {97,28,15,50,93,29,139}, {20,28,50,39,98,158,184}},
    "The next room is off limits!", "There's a panel to the seventh floor in there.")
trainer(6, 3, 20, 12, 1, 2, scientist, "Jose", {{101,29,43,209,49,103,33}, {110,29,26,108,124,123,33}},
    "A visitor? Just in time for my trial!", "I need a new test plan.")
trainer(7, 4, 33, 19, 3, 4, f, "Grunt", {{66,29,62,2,69,193,279}, {96,29,15,93,29,139,96}},
    "We're taking every last prototype!", "The storeroom still needs a Card Key.")
trainer(8, 4, 37, 8, 2, 3, scientist, "Rodney", {{101,33,43,103,49,209,120}},
    "This power cell has a nasty temper.", "I can hear it humming through its Ball.")
trainer(9, 4, 56, 16, 0, 4, m, "Grunt", {{23,28,22,40,44,137,103}, {41,28,39,48,44,17,109}, {104,28,69,29,43,116,155}},
    "You picked the wrong panel!", "How did you find this little room?")

trainer(10, 5, 32, 20, 1, 1, m, "Grunt", {{24,33,22,40,44,137,103}},
    "What's that shining behind you?", "Someone dropped a key down this hall.")
trainer(11, 5, 29, 6, 3, 3, scientist, "Beau", {{82,26,42,209,86,49,48}, {109,26,26,108,124,123,33}, {110,26,26,108,124,123,33}, {81,26,42,209,86,49,48}},
    "I sold our research to the highest bidder!", "Don't tell the president.")
trainer(12, 5, 41, 13, 0, 2, juggler, "Dalton", {{64,29,28,50,60,115,105}, {122,29,43,115,345,227,60}},
    "Watch my hands. Which Ball comes next?", "You saw right through my trick.")
trainer(13, 5, 53, 7, 0, 3, f, "Grunt", {{97,33,15,93,29,139,96}},
    "You're getting sleepy...", "No luck. You're still wide awake.")
trainer(14, 6, 39, 5, 1, 3, f, "Grunt", {{66,29,62,2,69,193,279}, {67,29,62,2,69,193,279}},
    "Clear the way! We've got heavy lifting to do.", "I could use a hand with these desks.")
trainer(15, 6, 26, 11, 1, 3, scientist, "Taylor", {{100,25,43,209,49,103,33}, {109,25,26,108,124,123,33}, {82,25,42,86,49,48,84}, {81,25,42,86,49,48,84}, {109,25,26,108,124,123,120}},
    "I know every trick these machines can do!", "That wasn't in the manual.")
trainer(16, 6, 34, 17, 2, 4, m, "Grunt", {{41,28,39,48,44,17,109}, {41,28,39,48,44,17,109}, {42,28,39,48,44,17,109}},
    "The whole floor belongs to us!", "Those workers won't tell us a thing.")

trainer(17, 7, 30, 4, 1, 2, m, "Grunt", {{20,26,50,184,158,98,39}, {24,26,22,137,44,40,43}, {109,26,26,108,124,123,33}, {42,26,39,17,44,310,48}},
    "I'm guarding the offices!", "The employees are still inside.")
trainer(18, 7, 20, 13, 1, 3, scientist, "Joshua", {{101,29,43,103,49,209,120}, {89,29,1,50,124,107,103}},
    "Did the board send you to spy on me?", "My lab notes are a mess.")
trainer(19, 7, 41, 5, 2, 4, f, "Grunt", {{104,29,69,43,116,155,99}, {104,29,69,43,116,155,99}},
    "Did you come up in the lift?", "The boss is across the building.")
trainer(20, 7, 41, 15, 3, 4, m, "Grunt", {{27,29,8,111,28,40,163}, {28,29,8,111,28,40,163}},
    "You stepped right into my patrol!", "This panel goes back to the fifth floor.")

trainer(21, 8, 47, 4, 2, 5, m, "Grunt", {{20,26,50,39,98,158,184}, {41,26,39,48,44,17,109}, {42,26,39,310,48,44,17}, {19,26,50,39,98,158,116}},
    "You can't sneak past me!", "So much for my lookout post.")
trainer(22, 8, 28, 5, 1, 2, scientist, "Parker", {{88,29,1,50,124,107,103}, {101,29,43,103,49,209,120}},
    "The boss promised me my own lab.", "Maybe I should have asked for it in writing.")
trainer(23, 8, 29, 17, 3, 5, f, "Grunt", {{110,28,26,123,120,124,108}, {42,28,39,48,44,17,109}, {109,28,26,123,120,124,108}},
    "A little smoke should slow you down!", "I lost sight of the panel.")
trainer(24, 9, 13, 6, 0, 2, f, "Grunt", {{96,28,15,93,29,139,96}, {88,28,1,50,124,107,103}, {66,28,62,2,69,193,279}},
    "No breaks until we have the Master Ball!", "The rest area is just downstairs from here.")
trainer(25, 9, 38, 16, 1, 2, scientist, "Ed", {{100,28,43,209,49,103,33}, {109,28,26,108,124,33,123}, {82,28,42,209,86,49,48}},
    "I won't let you interrupt our research!", "The president refused to sign over the patent.")
trainer(26, 9, 27, 18, 0, 5, m, "Grunt", {{42,28,39,48,44,17,109}, {96,28,15,93,29,139,96}, {97,28,15,50,93,29,139}},
    "You look tired. Let me help with that!", "The room with the beds is to the west.")

trainer(27, 10, 7, 13, 3, 4, m, "Grunt", {{67,33,62,69,193,279,233}},
    "Hands off our supplies!", "Fine, leave me here to count the boxes.")
trainer(28, 10, 9, 7, 2, 2, scientist, "Travis", {{81,29,42,48,49,86,209}, {109,29,26,123,120,124,108}},
    "You're too young to be on staff!", "I wish I had your nerve.")
trainer(29, 11, 23, 12, 0, 5, f, "Grunt", {{19,25,50,39,98,158,116}, {19,25,50,39,98,158,116}, {41,25,39,310,48,44,17}, {19,25,50,39,98,158,116}, {23,25,22,40,44,137,103}},
    "End of the line! There's no door here.", "You need a warp panel to reach the boss.")
trainer(30, 11, 9, 17, 0, 5, m, "Grunt", {{104,32,69,43,116,155,99}, {96,32,15,29,139,96,94}, {105,32,69,43,116,155,99}},
    "Nobody gets past me to the president!", "The office is still locked.")

local interview = require("field_journal").interview
local function staff(floor, x, z, sprite, dir, before, after, when)
    local function talk() Q.say(state.beatSilphBoss and after or before) end
    local page = sprite == 73 and ({[5]=11, [8]=12})[floor]
    actors.place {zone = 480 + floor, id = "silphStaff-" .. floor .. "-" .. x .. "-" .. z,
        x = x, z = z, dir = dir, sprite = sprite, when = when, talk = page and interview(page, talk) or talk}
end

local lobby = Q.map(481)
local function reception()
    Q.say(state.beatSilphBoss and "Welcome back! The president is expecting you."
        or "Team Rocket took over the offices! The elevator is in the back left corner. The stairs are to the right.")
end
actors.onTalk(lobby:npc(0), reception)
-- Both sides of the L-shaped counter are within earshot.
for x = 21, 23 do lobby:onInteract(x, 7, reception) end
lobby:onInteract(21, 6, reception)
actors.place {id = "silphTechnician", zone = 482, x = 23, z = 4, dir = 1, sprite = 53,
    talk = function()
        if state.gotTM36 then
            Q.say("Self-Destruct makes the user faint, too. Be careful!")
            return
        end
        if not Q.player:receiveItem(items.tm36) then Q.say("Make room in your Bag for this TM.") return end
        state.gotTM36 = true
        Q.say("This TM was meant for our emergency team. You can have it!")
        Q.reward(items.tm36, "TM36", "Self-Destruct")
        Q.say("Self-Destruct knocks out the user. Save it for an emergency.")
    end}
local specialists = require("move_specialists")
actors.place {zone = 482, id = "silph-tutor", x = 21, z = 5, dir = 3, sprite = 74,
    talk = specialists.tutor("taughtThunderWave", 86, "Thunder Wave",
        "Thunder Wave paralyzes its target. It won't work on Ground types.", specialists.machine(86))}
staff(3, 47, 13, 52, 2, "Our Card Key works on every floor.", "I'm changing every door code tomorrow.")
staff(4, 28, 5, 52, 1, "The storeroom is just south of here.", "The supplies are safe now.")
staff(5, 34, 13, 52, 2, "The key went missing in the south hall!", "Did you find the Card Key?")
staff(5, 20, 7, 73, 1, "Our own researchers let them in!", "I'll rebuild the lab with people I can trust.")
staff(6, 40, 9, 52, 0, "Their boss wants our prototype.", "Our work belongs to everyone.")
staff(6, 41, 9, 53, 0, "They're after a Ball that never fails!", "We can get back to testing now.")
staff(6, 39, 13, 52, 1, "I hid the blueprints.", "Time to get the blueprints back out.")
staff(6, 31, 9, 52, 1, "The lift doesn't reach the president's office.", "I can use the lift in peace again.")
staff(6, 32, 12, 53, 2, "Try the warp panel behind the door on the third floor.", "You found the right panel!")
staff(7, 27, 10, 53, 1, "They're searching every desk.", "Thanks for getting us out of here!")
staff(7, 29, 14, 52, 0, "One of our people is hiding with a Lapras.", "I hope that Lapras is all right.")
staff(7, 26, 14, 52, 0, "If they seize this floor, they can reach every office!", "The west wing is safe again.")
staff(8, 21, 5, 52, 1, "The panels can take you past locked doors.", "Those panels saved us.")
staff(8, 48, 9, 73, 2, "A colleague is helping the injured on the ninth floor.", "The rest room is still open.")
actors.place {id = "silphMedic", zone = 489, x = 16, z = 16, sprite = 51, dir = 1,
    talk = function()
        if state.beatSilphBoss then return Q.say("You got everyone out safely. Thank you!") end
        Q.say("Take a break. I'll look after your Pokémon.")
        healParty()
        Q.say("Your team is feeling better now!")
    end}
staff(10, 17, 17, 53, 3, "Please help the president upstairs!", "He'd like to thank you in person.")

local function liberate()
    if not state.beatSilphBoss then return end
    for i = 1, 30 do
        local actor = Patrol.GetNPC("silphTrainer" .. i)
        if actor then actor:Despawn() end
    end
end
return {liberate = liberate}
