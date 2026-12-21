local Q, G = Mod.Quest(), Mod.Game
local state, actors, fight = Q.data, require("actors"), require("pewter_npcs")
local FLOOR, LOWER = 512, 513

local function flashUser()
    if G.BadgeHas(0) ~= 1 then return end
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then
            for i = 1, 4 do
                if mon["move" .. i] == 148 then return mon end
            end
        end
    end
end

local function offerLight()
    if state.tunnelLit then return end
    local mon = flashUser()
    if not mon or Q.ask("Use Flash to light both floors of the tunnel?") ~= 1 then return end
    if not G.SetCaveDarkness(false) then return end
    state.tunnelLit = true
    Q.say((mon:Name() or "Your Pokémon") .. " used Flash!")
end

-- Keep the light across ladders and saves, but never across separate visits.
Mod.On("route.change", function(e)
    if e.zone ~= FLOOR and e.zone ~= LOWER then state.tunnelLit = nil end
end)
for _, zone in ipairs({FLOOR, LOWER}) do
    Q.map(zone):onEnter(function(from)
        G.SetCaveDarkness(not state.tunnelLit)
        if from ~= FLOOR and from ~= LOWER and not state.tunnelLit then
            Q.run("tunnel-flash", offerLight)
        end
    end)
end

actors.place {zone = FLOOR, id = "tunnelGuide", sprite = 67, x = 27, z = 16, dir = 2,
    talk = function()
        Q.say("The first ladder is east. Keep a hand on the wall if you're walking in the dark.")
        if not state.tunnelLit and not flashUser() then
            Q.say("With a Boulder Badge, a Pokémon that knows Flash can light the way.")
        else
            offerLight()
        end
    end}
Q.map(FLOOR):onInteract(22, 45, function()
    Q.say("South entrance. Follow Route 10 downhill to Lavender Town.")
    offerLight()
end)

local hiker, scout, researcher = {64, 74}, {15, 3}, {73, 52}
local function trainer(zone, index, kind, name, x, z, dir, range, party, before, defeat, after)
    local map, key = Q.map(zone), "beatTunnel" .. index
    local function challenge(actor)
        if state[key] then Q.say(after) return end
        local pos = actor:Inspect()
        if not pos then return end
        Q.say(before)
        if fight(map:npc(pos.object), name, kind[2], party) then
            state[key] = true
            Q.say(defeat)
        end
    end
    actors.place {zone = zone, id = key, sprite = kind[1], x = x, z = z, dir = dir, talk = challenge}
    -- All lookouts face across a corridor. Stop the sight line at the far wall.
    local dx = dir == 2 and -1 or 1
    map:onStep(function(e)
        if e.z ~= z or state[key] or Q.active() then return end
        local distance = (e.x - x) * dx
        if distance < 1 or distance > range then return end
        local actor = G.GetNPC(key)
        if actor then Q.run(key, function() challenge(actor) end) end
    end)
end

local function rock(lv) return {74, lv, 69, 88, 33, 111} end
local function onix(lv) return {95, lv, 69, 88, 20, 103} end
local function cubone(lv) return {104, lv, 69, 125, 29, 45} end
local function slowpoke(lv) return {79, lv, 12, 55, 93, 50} end
local function bat(lv) return {41, lv, 39, 44, 17, 48} end

trainer(FLOOR, 1, researcher, "Eli", 32, 21, 3, 3, {cubone(23), slowpoke(22)},
    "Hear that tapping? Cubone is counting your steps!", "We lost count!", "Try tapping twice. The echo answers from the east.")
trainer(FLOOR, 2, hiker, "Flint", 50, 18, 3, 3, {rock(21), {75, 21, 69, 88, 222, 111}},
    "Which of these boulders can roll uphill?", "Both rolled right back!", "The ladder behind me goes down.")
trainer(FLOOR, 3, hiker, "Cairn", 12, 17, 3, 3, {onix(23)},
    "Wait! That ledge is my Onix's tail!", "He's tucked it in now.", "Onix sleeps in a spiral to keep warm.")
trainer(FLOOR, 4, hiker, "Alden", 17, 23, 3, 3, {{66, 22, 62, 67, 43, 116}, rock(22)},
    "We're hauling spare rungs. How strong is your team?", "You could carry the whole ladder!", "Our next repair is southeast of here.")
trainer(FLOOR, 5, scout, "Pia", 51, 36, 2, 4, {{69, 22, 34, 22, 74, 35}, {35, 22, 56, 1, 3, 47}},
    "My partners dance when the wind blows in!", "The wind changed!", "Feel that draft? It comes from the south exit.")
trainer(FLOOR, 6, scout, "Jill", 39, 41, 2, 3, {{52, 23, 53, 44, 10, 45}},
    "Did you drop a coin? Meowth wants to keep it.", "All yours! Oh, it's a pebble.", "Even a pebble glitters down here.")
trainer(FLOOR, 7, scout, "Bea", 23, 46, 3, 3, {{16, 21, 51, 16, 98, 28}, bat(21)},
    "Let's race the last stretch!", "You made it first!", "Lavender Town is just down the road.")

trainer(LOWER, 8, scout, "Reed", 43, 41, 2, 2, {{39, 22, 56, 1, 47, 3}, {52, 21, 53, 44, 10, 45}},
    "Shh! Jigglypuff is testing the acoustics.", "What a finale!", "The long way around starts to the south.")
trainer(LOWER, 9, hiker, "Cliff", 29, 49, 3, 3, {rock(22), onix(21)},
    "This seam runs for miles. Let's see how far you get!", "You struck gold!", "The seam turns north at the bend.")
trainer(LOWER, 10, researcher, "Ivo", 34, 42, 3, 3, {slowpoke(24)},
    "I timed Slowpoke's last attack. Care to beat it?", "Thirty seconds to spare!", "I think it's still deciding what to do.")
trainer(LOWER, 11, researcher, "Jules", 51, 30, 2, 3, {{4, 22, 66, 52, 10, 108}, cubone(22)},
    "Look at the shadows our team makes on the wall!", "That one looked like a dragon!", "A tiny flame makes a huge shadow.")
trainer(LOWER, 12, hiker, "Wade", 39, 20, 3, 3, {{75, 24, 69, 88, 222, 111}},
    "Stand clear! Here comes my rolling stone!", "Stopped cold!", "A few steps north and you're back upstairs.")
trainer(LOWER, 13, researcher, "Bert", 32, 25, 2, 2, {bat(21), slowpoke(22)},
    "One partner hears everything. The other sleeps through it!", "Now they're both awake!", "Walk west, then skirt the wall to the south.")
trainer(LOWER, 14, scout, "Ada", 19, 26, 2, 3, {{43, 22, 34, 71, 77, 51}, {16, 22, 51, 16, 98, 28}},
    "I'm taking these two out for some sun!", "Time for a picnic!", "The last ladder is in the northwest corner.")
trainer(LOWER, 15, hiker, "Rory", 12, 19, 2, 2, {onix(23), rock(21)},
    "Last stop for a battle below ground!", "Up you go!", "At the top, head south until you can turn west.")
