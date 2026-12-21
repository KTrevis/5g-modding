local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local moves, items, fight = require("field_moves"), require("items"), require("pewter_npcs")
local GYM, RAINBOW = 576, 3
local gym = Q.map(GYM)

actors.place {id = "celadon-gym-tree", zone = 575, x = 81, z = 211, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.cutCeladonGym end,
    talk = function(actor)
        if moves.cut("Use Cut on this tree?") and actor:Despawn() then
            state.cutCeladonGym = true
            Q.say("The path into the garden is clear!")
        end
    end}

local function trainer(index, x, z, dir, range, sprite, name, class, party, before, after)
    local flag = "beatGarden" .. index
    local function challenge(actor)
        if not state[flag] and not state.beatErika then
            local info = actor:Inspect()
            if not info then return end
            Q.say(name .. ": " .. before)
            if not fight(gym:npc(info.object), name, class, party) then return end
            state[flag] = true
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {id = flag, zone = GYM, x = x, z = z, dir = dir, sprite = sprite, talk = challenge}
    gym:onStep(function(e)
        if state[flag] or state.beatErika then return end
        local distance
        if dir == 1 and e.x == x then distance = e.z - z
        elseif dir == 2 and e.z == z then distance = x - e.x
        elseif dir == 3 and e.z == z then distance = e.x - x end
        if not distance or distance < 1 or distance > range then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

local function sprout(level) return {69, level, 34, 22, 35, 77} end
local function bell(level) return {70, level, 34, 75, 35, 78} end
local function oddish(level) return {43, level, 34, 72, 51, 78} end
local function gloom(level) return {44, level, 34, 72, 51, 79} end
local function ivy() return {2, 24, 65, 75, 73, 33} end

trainer(1, 6, 17, 3, 2, 15, "Fern", 3, {sprout(23), bell(23)},
    "Watch those roots! My Bellsprout planted itself in the path.", "Up ahead, stay on the path between the hedges.")
trainer(2, 10, 14, 2, 2, 17, "Viola", 42, {oddish(21), sprout(21), oddish(21), sprout(21)},
    "I planted two rows of flowers. Then both rows got up and followed me!", "The ones in the pots are real flowers. I think.")
trainer(3, 12, 8, 1, 4, 37, "Dawn", 25, {{1, 24, 65, 22, 73, 33}, ivy()},
    "See that bud opening? We trained all spring for this.", "Ivysaur turns to catch the light, even indoors.")
trainer(4, 4, 8, 1, 4, 17, "Rose", 42, {sprout(24), sprout(24)},
    "My two partners sway in perfect time. Can you keep up?", "They both started swaying when you walked in.")
trainer(5, 10, 7, 1, 2, 15, "Daisy", 3, {oddish(23), gloom(23)},
    "I grew up in this garden. So did my Oddish!", "Gloom smells sweet to me. You get used to it.")
trainer(6, 6, 7, 1, 2, 17, "Hazel", 42, {{102, 26, 34, 93, 73, 115}},
    "I count six on my team. How many do you see?", "Six faces, but they make every decision together.")
trainer(7, 9, 7, 1, 2, 31, "Laurel", 49, {bell(24), gloom(24), ivy()},
    "I tend the toughest patch in the garden. Let's see how you fare!", "Erika is right beside me. Watch out for Mega Drain.")

actors.place {id = "erika", zone = GYM, x = 8, z = 7, dir = 1, sprite = 142,
    talk = function(actor)
        if not state.beatErika then
            local info = actor:Inspect()
            if not info then return end
            Q.say("Erika: Welcome to my garden. Can you hear the leaves stirring? My team knows a challenger is here.")
            if not fight(gym:npc(info.object), "Erika", 21, {
                {71, 29, 34, 75, 35, 77}, {114, 24, 34, 20, 72, 78}, {45, 29, 34, 72, 80, 79},
            }) then return end
            state.beatErika = true
            Q.say("Erika: What a lovely battle! You gave each of your partners room to shine.")
        end
        if G.BadgeHas(RAINBOW) ~= 1 then
            G.BadgeSet(RAINBOW)
            if G.BadgeHas(RAINBOW) ~= 1 then
                Q.say("Erika: Please speak to me again to collect your Badge.")
                return
            end
            Q.say("You received the Rainbow Badge!")
            Q.say("Erika: Once a partner learns Strength, you can move boulders outside battle.")
        end
        if not state.gotTM21 then
            if not Q.player:receiveItem(items.tm21) then
                Q.say("Erika: Your Bag is full. I'll keep the TM here for you.")
                return
            end
            state.gotTM21 = true
            Q.reward(items.tm21, "TM21", "Mega Drain", items.keyItemJingle)
            Q.say("You received TM21, Mega Drain!")
        end
        Q.say("Erika: Mega Drain restores half the damage you deal as HP. Try it when your partner needs a little care.")
    end}
