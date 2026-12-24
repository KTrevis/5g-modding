local actors = require("actors")
local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local healParty = require("heal_party")

local function resident(zone, name, sprite, x, z, line)
    actors.place {
        zone = zone, id = "south-" .. name, sprite = sprite, x = x, z = z, dir = 1,
        talk = type(line) == "function" and line or function() Q.say(line) end,
    }
end

-- Cinnabar. The Center staff and both trade partners are already present.
resident(727, "evolution", 31, 9, 15, "I stopped my Oddish from evolving. I like her just the way she is.")
resident(727, "trades", 44, 4, 16, "The Seel I got in a trade grows so fast! I can barely keep up.")
resident(728, "x-attack", 26, 11, 6, "No X Attack today? I'll have to think of another way to beat Blaine.")
resident(728, "supplies", 73, 4, 8, "My assistant used our only Escape Rope. Next time, we each get one!")
resident(730, "fossil", 12, 6, 4, "See that spiral in the rock? I found it on Mt. Moon. It might be a shell!")
resident(731, "eevee", 73, 4, 5, "Three stones, three different results. Will my Eevee become Vaporeon, Jolteon or Flareon?")

-- Sevii. Use the same stock as the Cinnabar supplier. These markets occupy
-- furnished houses, so the clerks can be approached directly.
local supplies = Shop.counter {
    prompt = "What do you need for the crossing?",
    offers = {
        {item = 2, label = "Ultra Ball", price = 1200},
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 28, label = "Revive", price = 1500},
        {item = 78, label = "Escape Rope", price = 550},
    },
    success = "Safe travels!",
    funds = "You don't have enough money.",
    failed = "I couldn't put that in your Bag. Here's your money back.",
}

-- One Island
resident(829, "ember-boy", 8, 5, 17, "I thought Mt. Ember was a cloud. Then the wind blew the top off!")
resident(829, "ember-hiker", 64, 3, 16, "I wore out a pair of boots on Mt. Ember. The soles went first.")
resident(829, "ember-athlete", 31, 9, 15, "A long climb, a hot bath and a good night's sleep. That's my training routine.")
resident(831, "old-captain", 28, 4, 6, "We used to count the days between ships. Now we count the ships each day.")
resident(831, "captains-wife", 29, 10, 7, "He still sets a place for every sailor he knows. Good thing they take turns visiting!")
resident(832, "beachcomber", 15, 10, 5, "The tide washed up a blue bottle on Treasure Beach. There was a tiny ship inside.")

-- Two Island
resident(833, "game-boy", 10, 9, 15, "I almost beat my high score. Then the ferry horn made me jump!")
resident(833, "bug-hunter", 11, 4, 16, "Every leaf on Cape Brink was moving. Half of them were Caterpie!")
resident(835, "arcade-owner", 25, 5, 6, "I built these games for my daughter. She beats me at every one.")
resident(835, "arcade-regular", 18, 9, 4, "I've got the timing down. Watch the lights, not your hands.")
resident(836, "cape-elder", 29, 4, 6, "Up here, I can hear a Trainer calling from the foot of the cape. So can their Pokémon.")
resident(837, "cape-neighbor", 25, 10, 7, "I tried to grow my own berries. The Pidgey ate better than I did.")

-- Three Island
resident(838, "bond-hiker", 15, 4, 16, "I cross Bond Bridge before breakfast. It's the best time to see the sea mist.")
resident(838, "deckhand", 63, 9, 15, "I can sleep through a storm at sea. One night on dry land and I'm wide awake.")
resident(840, "three-clerk", 77, 4, 5, supplies)
resident(840, "picnic", 21, 4, 8, "I packed a picnic for Berry Forest. I left room in the basket for dessert.")
resident(840, "net", 11, 10, 5, "My net tore on a branch. Do you think they sell thread here?")
resident(840, "errand", 12, 9, 8, "Mom said to bring back the change. There goes my spare Poké Ball.")
resident(842, "bridge-builder", 24, 10, 6, "I helped lay the planks on Bond Bridge. My son likes to count them.")
resident(843, "berry-baker", 17, 10, 5, "I cool my pies on the windowsill. That's how I met all the neighbors.")
resident(844, "tunnel-dad", 25, 10, 6, "My boy came home with a pocket full of gravel. He's digging a tunnel of his own.")
resident(844, "tunnel-kid", 8, 4, 5, "One more scoop and I'll hit the sea! Dad says that's far enough.")
resident(845, "berry-girl", 9, 4, 7, "My fingers are purple! Now everyone knows who picked the berries.")

-- Four Island
resident(846, "skater", 24, 9, 15, "I stepped onto the ice in that cave and slid right past the exit.")
resident(846, "ice-guide", 26, 4, 16, "See the wet footprints? Someone else just got back from Icefall Cave.")
resident(846, "ice-collector", 44, 5, 17, "Lorelei collects dolls. I collect the little tags that come with them.")
resident(848, "four-clerk", 77, 4, 5, supplies)
resident(848, "ice-elder", 28, 4, 8, "I never leave for the cave without a spare rope. My grandson carries the other end.")
resident(848, "camper", 27, 10, 5, "I came here to camp. Nobody said I'd need a winter coat!")
resident(850, "day-care", 29, 4, 6, "The little ones nap after lunch. Even the loudest Pokémon tiptoe past this room.")
resident(851, "body-slam", 25, 10, 5, "I tried to show him how Body Slam works. Now we need a new mattress.")
resident(851, "body-slam-pal", 24, 4, 6, "I asked him to explain the move. I never asked for a demonstration!")
resident(852, "sticker", 18, 10, 6, "I've got a sticker from every island. The one from Four Island looks like a snowflake.")

-- Five Island
resident(853, "cave-visitor", 31, 9, 15, "I walked through the same room in Lost Cave three times. I recognized my own footprints.")
resident(853, "cook", 25, 4, 16, "A pinch of sea salt makes a sweet berry taste even sweeter.")
resident(856, "meadow", 26, 10, 5, "The grass in the meadow bends before I feel the wind. That's my cue to bring in the laundry.")
resident(857, "memorial", 28, 4, 6, "I take flowers to Memorial Pillar. Sometimes I find a fresh bunch already there.")

-- Six Island
resident(858, "ruins-hiker", 64, 9, 15, "I rubbed a pencil over the marks on that old door. They came out in neat little dots.")
resident(858, "ruins-elder", 69, 4, 16, "A sailor taught me to read with my fingertips. The trick is to touch the dots lightly.")
resident(860, "six-clerk", 77, 4, 5, supplies)
resident(860, "water-grandma", 29, 10, 5, "My shopping list got soaked on Water Path. All I can read is 'two of them'.")
resident(860, "water-picnic", 21, 9, 8, "I seal my map in a bag before I go out. I learned that the hard way.")
resident(861, "pattern", 28, 10, 7, "I drew the paths through Pattern Bush from memory. It looks just like a circuit board.")
resident(862, "west-window", 17, 4, 6, "When the sun sets, the whole path turns gold. I can see it from my window.")
resident(863, "east-window", 24, 10, 5, "I wave to the house across the water every morning. Today a Wingull waved back.")

-- Seven Island
resident(864, "ruin-counter", 28, 9, 15, "Seven islands and seven chambers in the ruins. Do you think that's a coincidence?")
resident(864, "boatman", 63, 5, 17, "I tie up here when the sea gets rough. The southern current can turn a boat right around.")
resident(864, "tower-fan", 17, 3, 16, "I tried running up the Trainer Tower stairs. I was out of breath by the second floor.")
resident(866, "seven-clerk", 77, 4, 5, supplies)
resident(866, "souvenir", 15, 10, 5, "I want a souvenir for my sister. She'd probably like a Poké Ball more than a postcard.")
resident(866, "angler", 63, 10, 8, "I've got the bait and the line. Now where did I leave my rod?")
resident(866, "canyon-hiker", 64, 4, 7, "I bought enough supplies for two days. The canyon took me three.")
resident(867, "back-room", 29, 4, 6, "I put that box there to keep the draft out. The wind whistles right through this house.")
resident(869, "dance", 25, 4, 6, "When my feet hurt after a long walk, Chansey gets me dancing. Somehow it helps!")
resident(869, "chansey", 4210, 10, 5, "Chaaaan! Chan-chan!")

-- Keep both the narrow spa stairs and the tunnel crossing clear.
resident(889, "bather", 28, 11, 31, "My knees used to tell me when rain was coming. After a soak here, I have to look outside.")
resident(889, "steam", 25, 20, 32, "My glasses fogged up. I just spent five minutes talking to a rock.")
resident(889, "spa-lady", 29, 24, 19, "Dip a toe in first. The water is much hotter near the spring.")
resident(889, "spring", 69, 10, 20, "Listen to the water bubbling up through the stone. That's Mt. Ember at work.")
resident(889, "towel", 24, 14, 33, "I brought a clean towel for every member of my team. Guess who forgot his own?")
resident(890, "digger", 25, 23, 16, "I dug this passage one shovel at a time. See those marks on the wall? One for each day.")

resident(956, "tower-nurse", 78, 6, 11, function()
    if Q.ask("Would you like me to heal your Pokémon?") ~= 1 then return end
    healParty()
    Q.say("Your team is feeling better!")
end)
resident(956, "tower-clerk", 77, 14, 11, supplies)
resident(956, "tower-desk", 79, 12, 11, "The stairs lead to the upper floors. Please leave the landing clear.")
resident(956, "tower-ace", 31, 16, 13, "My partner and I raced up the stairs. I should have picked a Pokémon without wings.")
resident(956, "tower-visitor", 25, 3, 13, "I came for the view from the roof. I stayed for the elevator.")
