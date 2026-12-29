local Trainer = require("trainer")
local gentleman, boy, lass = {44,76}, {11,2}, {15,3}
local fisher, sailor = {12574,29}, {12571,require("classes").sailor}
local function trainer(index, zone, x, z, dir, kind, name, party, before, after)
    local flag = "shipTrainer" .. index
    Trainer.place {id = flag, zone = zone, x = x, z = z, dir = dir, sprite = kind[1],
        sight = 2, stationary = true, native = true, name = name, class = kind[2],
        party = party, before = before, after = after}
end

trainer(1,652,3,5,3,gentleman,"Thomas",{{58,18,22,44,46,52,43}, {58,18,22,44,46,52,43}},
    "Excuse me! This is a private cabin!", "A spirited pair, my Growlithe. They even bark at the waves.")
trainer(2,653,6,5,2,gentleman,"Arthur",{{32,19,38,64,116,24,40}, {29,19,38,10,39,24,40}},
    "I travel alone, apart from these two.", "I met both of them on a walk outside Viridian.")
trainer(3,656,3,5,3,boy,"Tyler",{{32,21,38,116,24,40,30}},
    "My Nidoran came all the way from home!", "Its horn can poison you. Careful!")
trainer(4,656,6,6,2,lass,"Ann",{{16,18,51,33,28,16,98}, {29,18,38,10,39,24,40}},
    "We're sailing around the world!", "I wish I could take all the Pokémon I meet back home.")
trainer(5,668,3,6,3,gentleman,"Brooks",{{25,23,9,86,98,104,21}},
    "I've trained this little fellow for years.", "A Thunder Stone? No, I like Pikachu just as it is.")
trainer(6,668,7,7,2,fisher,"Dale",{{118,17,33,39,346,48,30}, {72,17,29,40,48,132}, {118,17,33,39,346,48,30}},
    "I had three bites before breakfast!", "There's a Fishing Guru back in Vermilion.")
trainer(7,670,3,6,3,gentleman,"Lamar",{{58,17,22,44,46,52,43}, {77,17,50,98,45,39,52}},
    "My partners like the heat. How about yours?", "Ponyta needs more room to run than this cabin offers.")
trainer(8,670,7,7,2,lass,"Dawn",{{19,18,50,33,39,98,158}, {25,18,9,39,86,98,104}},
    "Have you seen my little friends?", "I can tell which one is hiding under the bed by its tail.")
trainer(9,662,3,6,3,sailor,"Duncan",{{116,17,33,145,108,43}, {90,17,75,33,110,333,48}, {72,17,29,40,48,132}},
    "You there! Show me what you learned ashore!", "A Shellder's shell is harder than the hull.")
trainer(10,662,7,7,2,sailor,"Leonard",{{90,21,75,33,110,333,48}},
    "My whole crew came out of the sea!", "Ever tried fishing off the pier?")
trainer(11,664,3,6,3,sailor,"Dylan",{{116,17,33,145,108,43}, {116,17,33,145,108,43}, {116,17,33,145,108,43}},
    "Three little jets of water, coming right up!", "I can tell my Horsea apart. Can you?")
trainer(12,663,3,6,3,sailor,"Huey",{{72,18,29,40,48,132}, {120,18,35,106,55,229,105}},
    "I caught these in a net!", "A Staryu can grow back a lost arm.")
trainer(13,665,3,6,3,sailor,"Phillip",{{66,20,62,43,116,2,69}},
    "Machop and I just finished loading the cargo!", "That was quite a workout.")
trainer(14,665,7,7,2,fisher,"Barny",{{72,17,29,40,48,132}, {120,17,30,106,55,229,105}, {90,17,75,33,110,333,48}},
    "Quiet! You'll scare off the fish!", "The best catches come to those who wait.")
trainer(15,675,20,18,1,sailor,"Trevor",{{66,17,62,67,43,116,2}, {72,17,29,40,48,132}},
    "Got your sea legs yet?", "Keep your eyes on the horizon. That helps.")
trainer(16,675,12,20,0,sailor,"Edmond",{{66,18,62,67,43,116,2}, {90,18,75,33,110,333,48}},
    "Nothing beats a battle in the sea breeze!", "The captain's still in his cabin. Even he gets seasick.")
