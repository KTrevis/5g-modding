-- Shops share the Center's ground floor in Black. Leave the nurse, the two
-- sales counters and the upstairs services under native control.
local actors = require("actors")
local Q = require("mods.scenario-kit.quest")
-- Visitors look at what they talk about: the shop counter, the magazine rack,
-- the PC, the nurse or each other. Avoid sharing a sprite within one Center.
local function visitor(zone, id, sprite, x, z, line, dir)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir or 1,
        talk=type(line) == "function" and line or function() Q.say(line) end}
end

-- Viridian's other regular is native object 7. The parcel quest owns both clerks.
visitor(439, "viridian-pc", 44, 3, 12, "The receptionist showed me how to use the PC in the corner. She was so kind!", 3)
visitor(439, "viridian-antidote", 11, 9, 15, "I always buy Antidotes before walking through Viridian Forest. Watch out for Weedle!", 3)
visitor(439, "viridian-shopper", 31, 5, 16, function()
    Q.say(Q.data.chenParcel == "delivered" and "They've got Potions in stock again!"
        or "No Potions left on the shelf! I hope the next delivery comes soon.")
end, 3)

visitor(447, "pewter-phone", 44, 3, 12, "What?! Team Rocket's at Mt. Moon? Hey, I'm on the phone here!", 2)
visitor(447, "pewter-jigglypuff", 4136, 11, 12, function()
    Mod.Game.PlayCry(39)
    Q.say("Jigglypuff: Puu pupuu!")
end, 2)
visitor(447, "pewter-buyer", 11, 9, 17, "An old man sold me a fish for ¥500! All it does is splash around.", 3)
visitor(447, "pewter-collector", 73, 5, 16, "Even a weak Pokémon can surprise you if you stick with it.", 3)

visitor(453, "moon-belt", 11, 3, 12, "See the six Poké Balls on my belt? Six is all you can carry on your team.")
visitor(453, "moon-phenomena", 26, 13, 13, "Rustling grass, dust clouds in caves, ripples on the water... Hurry over when you see one! Rare Pokémon hide there.")
visitor(453, "moon-news", 44, 10, 13, "Team Rocket struck again in Cerulean City. They're always in the news!", 2)

visitor(463, "cerulean-collector", 73, 3, 12, "They say Bill will do anything to get his hands on a rare Pokémon!", 2)
visitor(463, "cerulean-bill", 44, 11, 12, "People call Bill a Poké Maniac. I think they're jealous of his collection.", 2)
visitor(463, "cerulean-repel", 31, 9, 15, "Using Repel? Put your strongest Pokémon first. It'll keep weaker wild Pokémon away.", 3)
visitor(463, "cerulean-candy", 15, 5, 16, "Have you ever found a Rare Candy? One bite makes a Pokémon grow a level!", 3)

visitor(547, "vermilion-stats", 63, 3, 12, "Two Pokémon at the same level can have very different stats. How you train them matters!", 3)
visitor(547, "vermilion-poison", 67, 11, 12, "My Pokémon got poisoned at sea. I came straight here for treatment!", 2)
visitor(547, "vermilion-rocket", 18, 9, 15, "Team Rocket sells stolen Pokémon. They make a fortune off rare ones.", 3)
visitor(547, "vermilion-trust", 69, 5, 16, "Is a Pokémon good or bad? I think it depends on the Trainer.", 3)

visitor(510, "tunnel-types", 44, 3, 12, "Every type has strengths and weaknesses. Try a Water-type move against a Rock-type Pokémon.", 2)
visitor(510, "tunnel-nugget", 63, 10, 13, "I nearly threw away a Nugget. The shop paid me ¥5,000 for it!")

visitor(497, "lavender-gold", 44, 3, 12, "Team Rocket would do anything for money.", 3)
visitor(497, "lavender-witness", 14, 11, 12, "I saw Cubone's mother trying to get away from Team Rocket. She didn't make it.", 2)
visitor(497, "lavender-battle", 30, 9, 15, "I'm looking for X Attack and X Defense. They give a Pokémon a boost for one battle.", 3)
visitor(497, "lavender-shopper", 31, 5, 16, function()
    Q.say(Q.data.rescuedFuji and "I found a Nugget in the mountains. It sold for ¥5,000!"
        or "A Revive gets a fainted Pokémon back on its feet. I always carry one.")
end, 3)

visitor(596, "celadon-flute", 44, 3, 12, "The Poké Flute can wake up a sleeping Pokémon. Even a Snorlax!", 3)
visitor(596, "celadon-cyclist", 30, 10, 13, "I rode all the way up Cycling Road from Fuchsia. My legs are still shaking!", 2)

visitor(492, "saffron-growth", 18, 3, 12, "My Pokémon train together, but some grow much faster than others.", 3)
visitor(492, "saffron-silph", 44, 11, 12, "Everyone's heard of Silph Co. No wonder Team Rocket took an interest.")
visitor(492, "saffron-repel", 73, 9, 15, "Max Repel lasts longer than Super Repel. I use it on long trips.", 3)
visitor(492, "saffron-revive", 15, 5, 17, "Revives cost a lot, but they're worth it when your best Pokémon faints.", 0)

visitor(625, "fuchsia-training", 18, 3, 12, "I used to rely on one strong Pokémon. Now I train the whole team.", 2)
visitor(625, "fuchsia-league", 28, 11, 12, "A little trail west of Viridian City leads to the Pokémon League. That's where all the best Trainers go!")
visitor(625, "fuchsia-flags", 24, 9, 15, "Do you have any Safari Zone flags? How about postcards or calendars?", 3)
visitor(625, "fuchsia-speed", 26, 5, 16, "Try an X Speed in battle. Your Pokémon might get the first move next time!", 3)

visitor(727, "cinnabar-evolution", 26, 3, 12, "Want your Pokémon to stay the way it is? Press B while it's evolving.", 3)
visitor(727, "cinnabar-trades", 73, 11, 12, "Pokémon you get in trades grow quickly. Ask around at the lab!", 2)

-- HeartGold's nurse says this one. Black keeps its own nurse.
visitor(978, "silver-climber", 32, 5, 16, "Trainers who want to grow stronger climb Mt. Silver, however dangerous it is. With Pokémon you trust, you can go anywhere.", 3)
