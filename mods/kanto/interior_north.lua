local Q = require("mods.scenario-kit.quest")
local actors = require("actors")
local state = Q.data

local function speaker(line)
    return function()
        if type(line) == "function" then return Q.say(line()) end
        Q.say(line)
    end
end

local function resident(zone, id, sprite, x, z, dir, line)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir, talk = speaker(line)}
end

local function native(zone, index, line)
    actors.onTalk(Q.map(zone):npc(index), speaker(line))
end

-- The Route 2 gate and trade house share one room in Kanto.
resident(435, "viridian-speary", 4117, 9, 8, 2, "Speary: Ch-chirp!")
resident(437, "viridian-customer", 30, 4, 6, 3, "I came for Potions. Looks like everyone else had the same idea!")
resident(441, "route2-flash-tip", 11, 5, 8, 3, "Rock Tunnel is pitch-black. Teach Flash to a Pokémon before you go!")
resident(441, "route2-cut-tip", 73, 10, 4, 1, "A Pokémon can still use Cut even when it's too tired to battle.")

-- Pewter Museum. The research wing has its own entrance past the tree.
resident(444, "museum-welcome", 73, 15, 7, 1, "Take your time with the fossils. The space exhibit is upstairs.")
resident(444, "museum-visitor", 25, 8, 6, 2, "Look at the teeth on that fossil! Imagine meeting one alive!")
resident(444, "museum-amber", 73, 22, 6, 3, "Keep this between us. I think there's ancient Pokémon DNA inside that amber!")
resident(444, "museum-researcher", 74, 26, 8, 2, "Amber is tree sap that hardened millions of years ago.")
resident(445, "museum-moonstone", 11, 6, 9, 0, "A Moon Stone? It looks like an ordinary rock to me.")
resident(445, "museum-landing", 28, 3, 5, 1, "July 20, 1969! I bought a color TV just to watch that first Moon landing.")
resident(445, "museum-curator", 73, 10, 5, 1, "Our new space exhibit starts here. That meteorite came from Mt. Moon.")
resident(445, "museum-daughter", 14, 16, 9, 3, "Daddy, you promised you'd catch me a Pikachu!")
resident(445, "museum-dad", 24, 17, 9, 2, "A Pikachu, right. I haven't forgotten. We'll try Viridian Forest.")

native(448, 0, "Pokémon learn moves as they grow. Some moves need a trainer's help, though.")
native(448, 1, "Try putting a Pokémon to sleep before you throw a Poké Ball. It helps!")
native(449, 0, "Even a weak Pokémon can surprise you if you take the time to raise it.")
resident(449, "pewter-buyer", 11, 4, 5, 1, "I paid 500 for a fish Pokémon. All it does is splash!")
resident(450, "pewter-outsider", 24, 4, 5, 1, "Our Nidoran came from a trade. He grew so fast! Now we need more Badges to get him to listen.")
resident(450, "pewter-boy", 8, 5, 8, 3, "Nidoran, sit! ...Please?")
resident(450, "pewter-nidoran", 4129, 6, 8, 2, "Nidoran: Bow wow!")

-- Keep the existing shop clerk and the seven bicycles on display.
native(459, 0, "The Cascade Badge lets you use Cut outside battle.")
native(459, 1, "You can check the Badges you've earned on your Trainer Card.")
native(460, 0, "The path north of town crosses Nugget Bridge. Bill lives beyond it.")
native(462, 0, "I collect Pokémon through trades. I'd love to find a Poliwhirl.")
resident(462, "cerulean-collector", 29, 4, 8, 3, "My husband loves trading Pokémon. That's how he built his collection.")
resident(465, "bike-basket", 26, 9, 8, 2, "I like a city bike. Where would I put my shopping basket on a mountain bike?")
resident(465, "bike-admirer", 11, 4, 8, 0, function()
    return state.gotBicycle and "Whoa! I love your Bicycle!" or "These bikes look so cool! Have you seen the price, though?"
end)
native(466, 0, "A Rare Candy will raise a Pokémon by one level.")
native(466, 1, "Put your strongest Pokémon first when you use a Repel.")
native(467, 0, "The house just south of town is a Pokémon Day Care.")

resident(491, "silph-secretary", 53, 12, 9, 1, function()
    return state.beatSilphBoss and "Thank you for protecting the president and everyone at Silph!" or "Please help the president! Team Rocket is after our research!"
end)
resident(499, "lavender-name-rater", 44, 6, 5, 2, "I'm the Name Rater. My favorite nicknames have a story that only the trainer and Pokémon know.")
resident(500, "lavender-cubone", 4201, 6, 8, 0, "Cubone: Kyarugoo!")
resident(500, "lavender-caretaker", 14, 5, 7, 3, function()
    return state.beatGhostMarowak and "The ghost is gone from Pokémon Tower. Someone helped Cubone's mother find peace."
        or "Cubone lost its mother while they were escaping from Team Rocket. I wish I could comfort it."
end)
resident(501, "lavender-battle-items", 25, 9, 6, 1, "I'm looking for X Attack and X Speed. You use them during a battle.")
resident(501, "lavender-revive", 30, 4, 8, 3, "I always pack a Revive for the trip through Rock Tunnel. It gets a fainted Pokémon back on its feet!")

-- Native Center staff and Viridian's backpacker stay in place.
resident(439, "viridian-pc", 44, 9, 14, 2, "The receptionist showed me how to use the PC over there. She's very kind!")
resident(447, "pewter-phone", 44, 4, 14, 2, "Team Rocket? At Mt. Moon? Hold on, someone's listening in!")
resident(447, "pewter-jigglypuff", 4136, 9, 14, 1, "Jigglypuff: Puu pupuu!")
resident(453, "moon-belt", 11, 4, 14, 3, "Six Poké Balls fit on my belt. That's a full team!")
resident(453, "moon-news", 44, 9, 14, 2, "Another attack in Cerulean City. Team Rocket is always in the news.")
resident(463, "cerulean-rare", 12, 4, 14, 3, "Bill will do just about anything to find a rare Pokémon!")
resident(463, "cerulean-bill", 44, 9, 14, 2, "They call Bill a Poké Maniac. I think they're jealous of his collection.")
resident(492, "saffron-growth", 17, 4, 14, 3, "My Pokémon train together, but they grow at different rates.")
resident(492, "saffron-company", 44, 9, 14, 2, "Silph Co. is famous all over Kanto. That caught Team Rocket's attention.")
resident(492, "saffron-max-repel", 12, 5, 17, 3, "Max Repel lasts longer than Super Repel.")
resident(492, "saffron-revive", 31, 8, 17, 2, "A Revive costs a lot, but it can save a long walk back to town.")
resident(497, "lavender-gold", 44, 4, 14, 3, "Team Rocket would do anything for money.")
resident(497, "lavender-witness", 9, 9, 14, 2, "I saw Cubone and its mother running from Team Rocket. Only Cubone got away.")
resident(510, "tunnel-types", 44, 4, 14, 3, "A type advantage can turn a battle around. Try Water moves against Rock Pokémon.")
resident(510, "tunnel-nugget", 63, 9, 14, 2, "I nearly threw away a Nugget. The shop paid me 5,000 for it!")
