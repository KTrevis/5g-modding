local actors, Trainer = require("actors"), require("trainer")
local Q = require("mods.scenario-kit.quest")
local caught = require("kanto_caught")

local function resident(zone, id, sprite, x, z, dir, text)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir,
        talk=type(text) == "function" and text or function() Q.say(text) end}
end

resident(440, "forest-evolution", 14, 37, 89, 3,
    "My Caterpie started to glow! I pressed B to stop it evolving. I want to keep it a little longer.")
resident(453, "moon-boxes", 8, 9, 15, 2,
    "My team was full when I caught a Zubat. I checked the PC and there it was, right in the first Box!")
resident(510, "tunnel-rumor", 11, 9, 15, 2,
    "A friend in Lavender says the tower bells ring on their own at night. Do you believe in ghosts?")
resident(522, "gate-name", 72, 10, 4, 1,
    "I named both my Pidgey Pip. The Name Rater in Lavender Town helped me sort that out.")
resident(522, "gate-detour", 72, 10, 8, 0,
    function()
        Q.say(Q.data.clearedRoute12Snorlax and "The pier is clear! Follow the boards north to Lavender Town."
            or "A giant Pokémon is blocking the road by the piers. You can still reach Lavender Town through Rock Tunnel.")
    end)
resident(469, "cape-stroller", 30, 236, 30, 1,
    "Walking the cape on your own? Look behind you. You've got a whole team for company!")

local function aide(flag, minimum, item, name, tip)
    return function()
        if Q.data[flag] then return Q.say(tip) end
        if Q.ask("Professor Oak sent me to find Trainers with " .. minimum ..
            " Kanto species. May I check your Pokédex?") ~= 1 then return end
        local n = caught()
        if not n then return Q.say("I can't read that page. Let's try again later.") end
        if n < minimum then
            return Q.say("You've caught " .. n .. " kinds. Come back after catching " .. (minimum - n) .. " more!")
        end
        if not Q.player:receiveItem(item) then return Q.say("Free up some space in your Bag. I'll wait here.") end
        Q.data[flag] = true
        Q.say("That's " .. n .. " kinds! Here's your " .. name .. " from the lab.")
        Q.reward(item, name, "Professor Oak's aide")
        Q.say(tip)
    end
end
resident(510, "tunnel-aide", 73, 5, 16, 3, aide("gotEverstone", 20, 229, "Everstone",
    "Give it to a Pokémon to stop it evolving. Take it back when you're ready."))
resident(718, "cycling-aide", 73, 11, 6, 2, aide("gotAmuletCoin", 40, 223, "Amulet Coin",
    "Let the holder join a Trainer battle. If you win, the prize money doubles!"))

local function solo(zone, id, sprite, class, name, x, z, party, before, after)
    Trainer.place {zone=zone, id=id, sprite=sprite, class=class, name=name,
        x=x, z=z, dir=1, sight=2, party=party, before=before, after=after}
end

solo(442, "forestLeaf", 11, 2, "Ashwin", 53,22, {{10,7,19,33,81}, {10,8,19,33,81}},
    "Which bug got to that leaf first? Let's settle it with a race!", "Look! They've eaten the finish line!")
solo(442, "forestSilk", 11, 2, "Cory", 21,21, {{11,7,61,106}, {10,7,19,33,81}, {11,7,61,106}},
    "I followed a silk thread all the way here. Ready for a battle?", "I can follow the same thread home.")
solo(495, "route8Spark", 73, 52, "Ren", 211,169, {{88,24,1,106,50,124,107}, {88,24,1,106,50,124,107}},
    "My Grimer crawled out of a drain and followed me here.", "Maybe we should both take a bath.")
solo(495, "route8Smog", 73, 52, "Jules", 237,182, {{109,22,26,124,123,33,139}, {109,22,26,124,123,33,139}, {88,23,1,107,124,50,1}},
    "My air filter is ready for its toughest test!", "I forgot to plug it in.")
solo(735, "mansionScout", 11, 2, "Jack", 8,19, {{23,33,22,44,137,103,51}, {23,33,22,44,137,103,51}, {20,34,50,98,158,184,228}},
    "Did you hear that click? Someone's playing with the switches!", "Now which doors did I leave open?")

-- Both partners stay together. The second uses the same victory flag and
-- challenge callback, so speaking to either one also honors rematches.
local function pair(zone, id, x, z, left, right, class, name, party, hello, reply, after)
    local _, challenge = Trainer.place {id=id, zone=zone, x=x, z=z, dir=1, sight=2, stationary=true,
        sprite=left, class=class, name=name, double=true, party=party, before=hello, after=after}
    local partner = id .. "-partner"
    local function talk(actor) challenge(actor, reply) end
    resident(zone, partner, right, x+1, z, 1, talk)
    Trainer.watch(Q.map(zone), partner, x+1, z, 1, 2, talk, function() return Q.data[id] end, true, right)
end

pair(495, "pair8", 209,182, 9,9,16, "Eve & Flo", {{35,22,56,47,3,266,107}, {39,22,56,111,1,50,205}},
    "Two beats on the tambourine means attack!", "I take the high notes. Eve keeps time!", "We missed a beat!")
pair(524, "pair12", 271,242, 11,11,2, "Bo & Gil", {{32,24,38,24,40,30,270}, {29,24,38,24,40,44,270}},
    "We came here on a date!", "Two hearts, two Pokémon, one battle!", "We still make a good pair!")
pair(530, "pair14", 210,375, 30,30,50, "Cal & Kit", {{4,29,66,52,232,108,184}, {7,29,67,55,44,229,182}},
    "I picked fire, so my sister picked water.", "We always finish each other's battles!", "Fire and water still get along!")
pair(533, "pair15", 150,370, 9,9,16, "Pia & Pip", {{107,29,51,183,9,8,7,item=241}, {106,29,7,26,280,116,136,item=241}},
    "My sister taught me how to punch.", "And my brother taught me how to kick!", "We need more sparring practice.")
pair(536, "pair16", 39,197, 62,62,63, "Max & Mo", {{78,29,50,39,52,23,83}, {38,29,18,52,98,109,219}},
    "It's a relay. I'll take the first stretch!", "Pass me the baton! Here we come!", "You crossed the line first!")
-- One tile of water separates them from the sandbar. Any closer, their
-- sprites cover the sand behind them.
pair(740, "pair19", 90,424, 40,40,84, "Kai & Kim", {{118,30,33,48,30,175,31}, {119,30,33,48,30,175,31}},
    "We've got time for a match before the tide turns!", "My brother thinks he can race the waves!", "Back to the shallows!")
pair(725, "pair21", 42,311, 63,63,29, "Al & Lou", {{117,33,38,108,43,55,239}, {121,33,35,229,105,129,109}},
    "I'll cast upstream, you cast down!", "Mind the splash! Two catches coming in!", "That's quite a catch!")
pair(753, "pairVictory", 8,14, 31,31,49, "Sol & Rae", {{31,45,38,276,34,24,40}, {34,45,38,224,37,24,40}},
    "You moved the boulders. Now try moving us!", "We trained together on every floor.", "There's room at the top for you too.")
