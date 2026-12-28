-- One row per Gym Leader, in badge order. `face` is the portrait of the
-- versus screens (a/1/8/0), with its palette 22 members later. `intro` is the
-- native class whose versus screen shows the face. `around` replaces `leave`
-- when the player stands below. `last` waits until the other seven are beaten.
local classes = require("classes")
return {
    {name = "Brock", beaten = "beatBrock", face = 4, hue = 0xb08c48,
        zone = 456, place = "Mt. Moon - B1F", x = 50, z = 15, dir = 1, sprite = 12545, class = classes.brock,
        before = "You made it! No Gym rules this time. My team kicks up a sandstorm, and it never stops!",
        defeat = "Even the sandstorm couldn't wear you down!",
        lost = "Now that's rock hard defense! Let me patch up your Pokémon. Try again whenever you're ready!",
        after = "I'm going back to train at the Gym. Come and find me after you've faced someone else!",
        leave = {{"right", 1}, {"down", 1}, {"right", 2}},
        level = 80, item = 321, prize = "Protector", party = {
            {248, 78, 45, 444, 242, 89, 446, item = 283}, -- Tyranitar, Smooth Rock
            {208, 78, 5, 231, 89, 157, 103},              -- Steelix
            {139, 78, 75, 57, 58, 246, 414},              -- Omastar
            {141, 78, 4, 453, 157, 163, 14},              -- Kabutops
            {142, 79, 46, 157, 332, 89, 242, item = 158}, -- Aerodactyl
            {464, 80, 116, 444, 89, 224, 398, item = 275}, -- Rhyperior, Focus Sash
        }},
    {name = "Misty", beaten = "beatMisty", face = 6, hue = 0x3084e8,
        zone = 469, place = "Route 25 - Cape", x = 232, z = 34, dir = 1, sprite = 12546, class = classes.misty,
        before = "Misty: No pool walls out here, so I'm bringing the rain! Try to keep up!",
        defeat = "Misty: You swam right through my storm!",
        lost = "Misty: Swept away, huh? I'll dry off your Pokémon. Dive back in whenever you're ready!",
        after = "Misty: That was a blast! I'll be at the Gym. Take on someone else, then come and splash around again!",
        leave = {{"down", 2}, {"left", 8}}, around = {{"up", 3}, {"left", 8}},
        level = 80, item = 270, prize = "Life Orb", party = {
            {186, 78, 2, 57, 58, 95, 195, item = 285},    -- Politoed, Drizzle, Damp Rock
            {230, 78, 33, 57, 406, 58, 434},              -- Kingdra, Swift Swim
            {171, 78, 10, 87, 57, 109, 324},              -- Lanturn, Volt Absorb
            {131, 78, 93, 156, 57, 58, 87},               -- Lapras, Hydration and Rest
            {130, 79, 22, 349, 127, 423, 340, item = 158}, -- Gyarados, Sitrus Berry
            {121, 80, 30, 56, 87, 58, 94, item = 270},    -- Starmie, Life Orb
        }},
    {name = "Lt. Surge", beaten = "beatSurge", face = 8, hue = 0xecb820,
        zone = 511, place = "Power Plant", x = 21, z = 27, dir = 1, sprite = 12544, class = classes.surge, double = true,
        before = "Lt. Surge: Ten-hut, Champion! Full power today, so I'm sending out two at a time!",
        defeat = "Lt. Surge: You blew every fuse I've got!",
        lost = "Lt. Surge: Lights out, kid! Let me recharge your Pokémon. Come back for another jolt!",
        after = "Lt. Surge: Now that's what I call a power surge! Go shake up another Leader, then report back to me!",
        leave = {{"down", 1}, {"left", 8}}, around = {{"up", 1}, {"left", 6}},
        level = 80, item = 322, prize = "Electirizer", party = {
            {101, 78, 43, 113, 86, 521, 153, item = 269}, -- Electrode, Soundproof, Light Clay
            {462, 78, 5, 85, 430, 86, 393, item = 234},   -- Magnezone, Sturdy, Leftovers
            {135, 78, 10, 85, 247, 98, 86},               -- Jolteon, Volt Absorb
            {181, 78, 9, 85, 408, 324, 86},               -- Ampharos
            {466, 79, 78, 9, 8, 238, 7, item = 268},      -- Electivire, Motor Drive, Expert Belt
            {26, 80, 31, 344, 252, 411, 231, item = 275}, -- Raichu, Lightning Rod, Focus Sash
        }},
    {name = "Erika", beaten = "beatErika", face = 9, hue = 0x48b058,
        zone = 442, place = "Viridian Forest", x = 20, z = 18, dir = 1, sprite = 12555, class = classes.erika,
        before = "Erika: What a lovely clearing. My Pokémon grow so fast under a bright sun. Shall we begin?",
        defeat = "Erika: Even my brightest flowers must rest.",
        lost = "Erika: Oh my, did you doze off? Your Pokémon are rested now. Please visit us again.",
        after = "Erika: I haven't had this much fun in ages! Let my garden rest. Another Leader would love to meet you.",
        leave = {{"down", 2}, {"right", 6}}, around = {{"up", 1}, {"right", 6}},
        level = 80, item = 234, prize = "Leftovers", party = {
            {38, 78, 70, 53, 261, 412, 109, item = 284},  -- Ninetales, Drought, Heat Rock
            {3, 78, 34, 76, 188, 79, 74},                 -- Venusaur, Chlorophyll
            {71, 78, 34, 348, 389, 398, 14},              -- Victreebel, Chlorophyll
            {103, 78, 34, 76, 94, 121, 95},               -- Exeggutor, Chlorophyll
            {465, 79, 34, 438, 89, 157, 79, item = 158},  -- Tangrowth, Chlorophyll, Sitrus Berry
            {45, 80, 34, 76, 188, 236, 78, item = 275},   -- Vileplume, Chlorophyll, Focus Sash
        }},
    {name = "Koga", beaten = "beatKoga", face = 7, hue = 0xa050c0,
        zone = 530, place = "Route 14", x = 204, z = 373, dir = 1, sprite = 12562, class = classes.koga,
        before = "Koga: Fwahahaha! You walked right past my traps. The poison is already at work!",
        defeat = "Koga: Hmph! You found the way through my smoke.",
        lost = "Koga: The poison was too swift. Here is the antidote. Return when your eyes are sharper.",
        after = "Koga: A ninja never fights twice in the same shadow. Seek out another Leader, then look for me again!",
        leave = {{"down", 2}, {"left", 5}}, around = {{"up", 1}, {"left", 5}},
        level = 80, item = 272, prize = "Toxic Orb", party = {
            {110, 78, 26, 390, 261, 53, 188, item = 281}, -- Weezing, Levitate, Black Sludge
            {49, 78, 110, 483, 405, 79, 94},              -- Venomoth, Tinted Lens
            {89, 78, 1, 441, 425, 8, 7},                  -- Muk, Stench
            {454, 78, 87, 398, 409, 389, 14},             -- Toxicroak, Dry Skin
            {452, 79, 97, 440, 400, 89, 14, item = 232},  -- Drapion, Sniper, Scope Lens
            {169, 80, 39, 413, 440, 369, 269, item = 158}, -- Crobat, Inner Focus, Sitrus Berry
        }},
    {name = "Sabrina", beaten = "beatSabrina", face = 11, hue = 0xe85890,
        zone = 508, place = "Pokémon Tower - 7F", x = 14, z = 10, dir = 1, sprite = 12558, class = classes.sabrina,
        before = "Sabrina: I foresaw you climbing these stairs. Here, the slow strike first. Let me bend the room!",
        defeat = "Sabrina: My vision never showed me this...",
        lost = "Sabrina: It ended as I foresaw. Your Pokémon are well again. The next vision is still unclear.",
        after = "Sabrina: The future changes whenever you walk in. Another Leader waits for you. I have seen it.",
        leave = {{"down", 8}, {"left", 1}, {"down", 1}}, around = {{"right", 1}, {"down", 8}, {"left", 2}, {"down", 1}},
        level = 80, item = 297, prize = "Choice Specs", party = {
            {122, 78, 111, 433, 94, 113, 85, item = 269}, -- Mr. Mime, Filter, Light Clay
            {80, 78, 20, 433, 57, 94, 53, item = 234},    -- Slowbro, Own Tempo, Leftovers
            {437, 78, 26, 433, 360, 89, 157},             -- Bronzong, Levitate
            {199, 78, 20, 57, 94, 126, 247},              -- Slowking, Own Tempo
            {196, 79, 156, 94, 247, 347, 447, item = 158}, -- Espeon, Magic Bounce, Sitrus Berry
            {65, 80, 98, 94, 411, 247, 347, item = 270},  -- Alakazam, Magic Guard, Life Orb
        }},
    {name = "Blaine", beaten = "beatBlaine", face = 12, hue = 0xe45430,
        zone = 735, place = "Pokémon Mansion - 1F", x = 14, z = 23, dir = 1, sprite = 12557, class = classes.blaine,
        before = "Blaine: Pop quiz! What's hotter than my Gym? This old mansion, once my team gets started!",
        defeat = "Blaine: Correct answer! I'm burned out!",
        lost = "Blaine: Wrong answer! Let me cool down your Pokémon. You may retake the quiz anytime!",
        after = "Blaine: Full marks! I need time to write new questions. Go and quiz another Leader!",
        leave = {{"down", 5}}, around = {{"right", 1}, {"down", 4}, {"left", 1}, {"down", 1}},
        level = 80, item = 323, prize = "Magmarizer", party = {
            {324, 78, 73, 446, 281, 436, 261, item = 234}, -- Torkoal, White Smoke, Leftovers
            {78, 78, 49, 394, 340, 528, 224},             -- Rapidash, Flame Body
            {229, 78, 18, 417, 53, 399, 188},             -- Houndoom, Flash Fire
            {6, 78, 66, 126, 403, 411, 337},              -- Charizard, Blaze
            {467, 79, 49, 126, 85, 94, 411, item = 268},  -- Magmortar, Flame Body, Expert Belt
            {59, 80, 22, 394, 245, 370, 528, item = 270}, -- Arcanine, Intimidate, Life Orb
        }},
    {name = "Giovanni", beaten = "beatGiovanniGym", face = 10, hue = 0x966c40, last = true,
        zone = 765, place = "Cerulean Cave - Basement", x = 20, z = 6, dir = 1, sprite = 12556, class = classes.giovanni,
        before = "Giovanni: Seven Leaders fell, and the trail led me here. No Rocket business today. Only strength!",
        defeat = "Giovanni: Magnificent! I have nothing left to teach you.",
        lost = "Giovanni: Is that all a Champion can do? Your Pokémon are healed. Stand up and try again!",
        after = "Giovanni: You remind me why I first raised Pokémon. Test yourself against the others, then return.",
        leave = {{"down", 1}, {"left", 3}, {"down", 3}}, around = {{"left", 3}, {"down", 4}},
        level = 85, item = 1, prize = "Master Ball", party = {
            {53, 82, 101, 252, 369, 332, 389, item = 158}, -- Persian, Technician, Sitrus Berry
            {51, 82, 71, 89, 157, 389, 446, item = 275},  -- Dugtrio, Arena Trap, Focus Sash
            {31, 83, 125, 414, 188, 58, 53, item = 234},  -- Nidoqueen, Sheer Force, Leftovers
            {115, 83, 113, 252, 216, 389, 89},            -- Kangaskhan, Scrappy
            {34, 84, 125, 414, 85, 58, 126, item = 270},  -- Nidoking, Sheer Force, Life Orb
            {464, 85, 116, 89, 444, 224, 8, item = 220},  -- Rhyperior, Solid Rock, Choice Band
        }},
}
