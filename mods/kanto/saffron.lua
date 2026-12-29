local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("partner_reward")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")
local rocket, encounterMusic = require("rocket"), require("encounter_music")
local CITY, DOJO = 473, 476

-- The Silph guard moves earlier, when Fuji returns. The other guards stay
-- until Giovanni leaves. Close the door cells as well as their approaches.
local P = require("mods.progression-kit.progression")
local free = P.define("saffron.city", {P.flag(state, "beatSilphBoss", "Defeat Giovanni at Silph Co.")})
local function occupied() return not free() end
local function citizen(id, x, z, sprite, dir, text, when)
    actors.place {zone = CITY, id = id, x = x, z = z, sprite = sprite, dir = dir,
        when = when, talk = function() Q.say(text) end}
end
actors.onEnter(CITY, World.barrier({{48,12}, {17,26}, {38,26}}, occupied))
citizen("saffron-gym", 48, 13, rocket.male[1], 1,
    "No challengers today. Our boss is still at Silph Co.", occupied)
citizen("saffron-copycat", 17, 27, rocket.female[1], 1,
    "That kid copied my voice and gave the whole squad orders! Nobody gets in.", occupied)
citizen("saffron-bird", 38, 27, rocket.male[1], 1,
    "We're checking every letter that leaves this house.", occupied)
citizen("saffron-north", 33, 18, rocket.male[1], 3,
    "Two Gyms? One of them lost the right to give out Badges.", occupied)
citizen("saffron-east", 54, 41, rocket.female[1], 0,
    "Don't stop here. I have a shipment to collect.", occupied)
citizen("saffron-west", 5, 30, rocket.male[1], 1,
    "The boss wants the president's new invention.", occupied)
citizen("saffron-south", 24, 53, rocket.female[1], 3,
    "The guards let you in? I'll have a word with them.", occupied)

citizen("saffron-engineer", 5, 30, 73, 1, "Back to the lab! We've got a mountain of work to catch up on.", free)
citizen("saffron-staff", 24, 53, 52, 3, "The president is safe. Have you been up to his office?", free)
citizen("saffron-worker", 54, 41, 53, 0, "I can finally walk to work without being searched.", free)
citizen("saffron-owner", 33, 18, 44, 1, "My Pidgeot brought word that the city is safe again!", free)
citizen("saffron-pidgeot", 34, 18, 4114, 1, "Pidgeot: Keeeyah!", free)
citizen("saffron-fan", 15, 28, 11, 3, "Copycat collects Poké Dolls. There's a toy seller at the Pokémon Center.", free)

-- Four lines of sight span the mat. The master also intercepts visitors
-- trying to walk around him to either of the gifts.
local dojo = Q.map(DOJO)
local function karate(index, x, z, dir, range, name, party, before, after)
    local flag = index == 0 and "beatKarateMaster" or "beatDojo" .. index
    local function challenge(actor)
        if not state[flag] and not state.beatKarateMaster then
            local info = actor:Inspect()
            if not info then return end
            Q.say(name .. ": " .. before)
            if not Trainer.fight(dojo:npc(info.object), name, 51, party, {id = flag}) then return end
            state[flag] = true
            if index == 0 then
                for i = 1, 4 do state["beatDojo" .. i] = true end
            end
        end
        if index == 0 and state.dojoGift then
            Q.say("Train together every day. A good partner is worth more than a trophy.")
        else
            Q.say(name .. ": " .. after)
        end
    end
    actors.place {zone = DOJO, id = flag, sprite = 12575, x = x, z = z, dir = dir, talk = challenge}
    if index ~= 0 then
        Trainer.watch(dojo, flag, x, z, dir, range, challenge, function() return state.beatKarateMaster end, false, 12575)
        return
    end
    dojo:onStep(function(e)
        if state[flag] or Q.active() then return end
        if not (e.x == x and e.z == z + 1 or e.z == z and math.abs(e.x - x) == 1) then return end
        local actor = Patrol.GetNPC(flag)
        if actor then Q.run(flag, function()
            local facing = e.x == x and dir or (e.x < x and 2 or 3)
            local restore = encounterMusic(12575)
            if actor:ApproachPlayer(1, facing) then challenge(actor) end
            if restore then restore() end
            if actor:IsValid() then actor:Face(dir) end
        end) end
    end)
end

karate(1, 3, 8, 3, 4, "Aaron", {{57,36,72,116,69,99,238,item=241}},
    "Try to keep up with my punches!", "I left myself wide open.")
karate(2, 3, 11, 3, 4, "Mike", {{56,31,72,154,116,69,238,item=241}, {56,31,72,154,116,69,238,item=241}, {57,31,72,154,116,69,99,item=241}},
    "Step onto the mat and show me your stance!", "Good footwork beats brute force.")
karate(3, 9, 9, 2, 3, "Hideki", {{66,32,62,69,193,279,233,item=241}, {67,32,62,2,69,193,279,item=241}},
    "Keep your eyes on my partner!", "Not even a flinch!")
karate(4, 9, 12, 2, 3, "Hitoshi", {{66,31,62,69,193,279,233,item=241}, {56,31,72,154,116,69,238,item=241}, {57,31,72,154,116,69,99,item=241}},
    "Welcome to the Fighting Dojo!", "Our master trains at the far end of the mat.")
karate(0, 6, 5, 1, 1, "Koichi", {{106,37,7,116,136,170,193,item=241}, {107,37,51,9,8,7,327,item=241}},
    "My two partners have trained together for years. Can you beat them both?",
    "You earned a partner. Choose one Poké Ball behind me, left for Hitmonlee or right for Hitmonchan.")

local function partner(x, species, name)
    actors.place {zone = DOJO, id = "dojo-" .. name, sprite = 110, x = x, z = 4, dir = 1,
        when = function() return state.dojoGift ~= species end,
        talk = function(actor)
            if not state.beatKarateMaster then Q.say("Ask the master first.") return end
            if state.dojoGift then Q.say("The other Pokémon will stay with the master.") return end
            if Q.ask("Choose " .. name .. " as your partner?") ~= 1 then return end
            local destination = G.GivePokemon(species, 25)
            if not destination then Q.say("Make room in your party or your PC and try again.") return end
            state.dojoGift = species
            actor:Despawn()
            partnerReward(species, name, 25)
            Q.say(name .. (destination == "box" and " was sent to your PC!" or " joined your team!"))
        end}
end
partner(5, 106, "Hitmonlee")
partner(7, 107, "Hitmonchan")

-- Extra toy counter at the Pokémon Center, separate from both native shops.
actors.place {zone = 492, id = "saffron-toys", sprite = 77, x = 5, z = 15, dir = 3,
    talk = Shop.counter {
        prompt = "Would you like a Poké Doll for 1,000?",
        offers = {{item = items.pokeDoll, label = "Poké Doll", price = 1000}},
        success = "Here's your Poké Doll. Copycat collects these!",
        funds = "You need 1,000 to buy a doll.",
        failed = "No room? Here's your money back.",
    }}

local function resident(zone, id, x, z, sprite, text, dir)
    actors.place {zone = zone, id = id, x = x, z = z, sprite = sprite, dir = dir or 1,
        talk = function() Q.say(text) end}
end
-- The line is under construction. Visitors can already see the train.
resident(981, "station-attendant", 15, 10, 75,
    "The Magnet Train will take you straight to Goldenrod City in Johto! We're still building the line. You can visit the platform, though. Just turn left past the gates.")
resident(981, "station-worker", 9, 15, 67,
    "I set this clock by the one in Goldenrod. Now all we need is a departure time!", 2)
resident(981, "station-passenger", 18, 5, 24,
    "My daughter's in Johto. When the line opens, I'll be able to visit her and still get home for dinner.", 3)
resident(982, "platform-worker", 12, 15, 67,
    "Mind the barrier! We're checking the track before the first test run.", 0)
Q.map(981):onInteract(15, 8, function()
    Q.say("Saffron City to Goldenrod City — Under construction. Platform open to visitors.")
end)
Q.map(982):onInteract(17, 11, function()
    Q.say("The doors are closed. There are no scheduled departures.")
end)

actors.onTalk(Q.map(474):npc(0), function()
    Q.say("My daughter is upstairs. She's so good at copying voices that her father keeps answering himself.")
end)
resident(474, "copycat-father", 4, 5, 24, "I bought her a Poké Doll at the Pokémon Center. Now she wants a whole shelf of them.", 3)
resident(474, "copycat-chansey", 11, 6, 4210, "Chansey: Chaan!", 2)
resident(475, "copycat-doduo", 5, 6, 4181, "Doduo: Copy! Copy!")
local room = Q.map(475)
room:onInteract(4, 3, function() Q.say("Copycat has a list of the dolls she's still missing.") end)
for x = 6, 7 do
    room:onInteract(x, 4, function() Q.say("A tiny doll is tucked under the covers.") end)
end
actors.onTalk(room:npc(0), function()
    if state.gotTM31 then
        Q.say("Copycat: Stop copying me! Hey, that's my line! Try Mimic in battle.")
        return
    end
    Q.say("Copycat: Hi, I'm " .. G.GetPlayer().name .. "! ...How was that? Did I sound like you?")
    if not player:hasItem(items.pokeDoll) then
        Q.say("I can copy almost anything except a Poké Doll. I'd love a real one!")
        return
    end
    if Q.ask("Copycat: A Poké Doll! Will you trade it for my TM31?") ~= 1 then return end
    local ok, why = Shop.buy({item=items.tm31, price=1}, Shop.items(items.pokeDoll))
    if not ok then
        if why == "inventory" then Q.say("Here's your doll back. Make room for the TM first!") end
        return
    end
    state.gotTM31 = true
    Q.say("Copycat: Now your Pokémon can copy a move too! You received TM31.")
    Q.reward(items.tm31, "TM31", "Mimic", items.keyItemJingle)
end)

actors.onTalk(Q.map(493):npc(0), function()
    if state.gotTM29 then Q.say("Psychic can lower your opponent's Special Defense.") return end
    Q.say("Mr. Psychic: Don't tell me why you're here. You came for this!")
    if not player:hasItem(items.tm29) and not player:receiveItem(items.tm29) then
        Q.say("I see a very full Bag in your future. Or rather, your present.")
        return
    end
    state.gotTM29 = true
    Q.say("You received TM29! It teaches Psychic.")
    Q.reward(items.tm29, "TM29", "Psychic", items.keyItemJingle)
end)

local post = Q.map(479)
actors.onTalk(post:npc(0), function() Q.say("A letter came from the Pokémon League. You can read it on the table.") end)
resident(479, "saffron-pidgey", 5, 7, 4112, "Pidgey: Coo!", 3)
resident(479, "saffron-mail", 6, 5, 14, "My Pidgey delivers messages. Copycat sent a request for a Poké Doll!", 2)
post:onInteract(8, 6, function() Q.say("Trainers! Collect all eight Gym Badges to enter the Pokémon League at Indigo Plateau.") end)
local club = Q.map(478)
-- The Trainers Club follows Kanto's League result, including after a reload.
local fanIndex = 0
local function fan(before, after)
    local index = fanIndex
    fanIndex = fanIndex + 1
    local bit = 1 << index
    return function()
        if not state.leagueChampion then return Q.say(before) end
        if not state.clubMeet then
            state.clubMeet = true
            Q.say("Everyone, look! The new Champion has come to our club!")
        end
        if (state.clubSupport or 0) & bit ~= 0 then return Q.say(after) end
        local wins = state.returnWins or 0
        if wins < index then
            Q.say(before)
            return Q.say("I follow the return matches. Win " .. (index-wins) .. " more and I'll join your cheering section!")
        end
        state.clubSupport = (state.clubSupport or 0) | bit
        Q.say(after)
        Q.say("You have a new supporter!")
    end
end
actors.onTalk(club:npc(0), fan("The Dojo trains Fighting types. Psychic Pokémon have an advantage there.",
    "Did you see the Champion's battles? I've started training at the Dojo again!"))
actors.onTalk(club:npc(1), fan("At the Gym, the floor panels send you from room to room.",
    "I watched you battle all the way to the top. I'm your number one fan!"))
local function member(id, sprite, x, z, dir, before, after)
    actors.place {zone=478, id="club-" .. id, sprite=sprite, x=x, z=z, dir=dir, talk=fan(before, after)}
end
member("sabrina", 9, 5, 4, 2, "I want to be just like Sabrina. Do you think I could be a Gym Leader?",
    "You're the Champion! Could you show me how to train like you?")
member("brock", 11, 3, 5, 3, "Brock's my hero. He never loses his cool!",
    "Champion! Could you autograph my shorts?")
member("gentleman", 44, 10, 4, 0, "Keep winning and soon everyone here will know your name.",
    "I had the pleasure of watching your last match. A magnificent performance!")
member("rocker", 30, 12, 6, 2, "I love the way Lt. Surge talks. You can hear him across the Gym!",
    "I knew you'd win! I kept telling everyone here.")
member("beauty", 21, 11, 8, 2, "Some Trainers look their best in the middle of a battle.",
    "I was cheering so loudly when you won that I lost my voice!")
member("dojo", 46, 5, 8, 0, "My master trains in the Dojo every day. No one works harder.",
    "Congratulations, Champion! I'm still rooting for my master at the Dojo.")
local house = Q.map(480)
actors.onTalk(house:npc(0), function()
    Q.say(occupied() and "I hope everyone at Silph Co. is safe." or "My husband is home from Silph Co. at last!")
end)
actors.onTalk(house:npc(1), function() Q.say("Mr. Psychic lives to the south, near the Pokémon Center.") end)
